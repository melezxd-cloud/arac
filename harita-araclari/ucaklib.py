# Uçak modelleme yardımcıları: gövde/kanat örme, nesne-uzayında boyama
import numpy as np, math, cv2, struct, sys
sys.path.insert(0,'/home/claude/work/bake')
def sst(a,b,x): t=np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)
class Mesh:
    def __init__(s): s.p=[];s.n=[];s.u=[];s.c=[]
    def grid(s,P,U,flip=False,col=(255,255,255,255),N=None,closed=False):
        """P: (a,b,3) nokta ızgarası; yumuşak normal"""
        P=np.asarray(P,float); U=np.asarray(U,float)
        if N is None:
            du=np.gradient(P,axis=0); dv=np.gradient(P,axis=1)
            if closed: dv[:,0]=dv[:,-1]=(P[:,1]-P[:,-2])/2
            N=np.cross(du,dv); l=np.linalg.norm(N,axis=-1,keepdims=True); bad=l[...,0]<1e-9; N=N/np.maximum(l,1e-9)
            if bad.any():
                for i,j in zip(*np.where(bad)): 
                    q=[N[i2,j2] for i2 in (i-1,i,i+1) for j2 in range(P.shape[1]) if 0<=i2<P.shape[0] and not bad[i2,j2]]; v=np.mean(q,0) if q else np.array([0,1,0]); N[i,j]=v/max(np.linalg.norm(v),1e-9)
        if flip: N=-N
        A,B,C,D=[lambda X:X[:-1,:-1],lambda X:X[1:,:-1],lambda X:X[1:,1:],lambda X:X[:-1,1:]]
        order=(A,C,B,A,D,C) if not flip else (A,B,C,A,C,D)
        f=lambda X:np.stack([g(X) for g in order],2).reshape(-1,X.shape[-1]); p,n,u=f(P),f(N),f(U); t=p.reshape(-1,3,3); ar=np.linalg.norm(np.cross(t[:,1]-t[:,0],t[:,2]-t[:,0]),axis=1)>1e-9; k=np.repeat(ar,3); s.p.append(p[k]);s.n.append(n[k]);s.u.append(u[k]); c=np.empty((k.sum(),4),np.uint8); c[:]=col; s.c.append(c)
    def tris(s,P,U=None,col=(255,255,255,255),N=None):
        P=np.asarray(P,float).reshape(-1,3,3); 
        if N is None: n=np.cross(P[:,2]-P[:,0],P[:,1]-P[:,0]); n/=np.maximum(np.linalg.norm(n,axis=1),1e-12)[:,None]; N=np.repeat(n[:,None],3,1)
        if U is None: U=np.zeros((len(P),3,2))
        s.p.append(P.reshape(-1,3)); s.n.append(np.asarray(N,float).reshape(-1,3)); s.u.append(np.asarray(U,float).reshape(-1,2)); c=np.empty((len(P)*3,4),np.uint8); c[:]=col; s.c.append(c)
    def quad(s,a,b,c,d,col=(255,255,255,255),uv=((0,0),(1,0),(1,1),(0,1))): s.tris([[a,b,c],[a,c,d]],[[uv[0],uv[1],uv[2]],[uv[0],uv[2],uv[3]]],col)
    def box(s,c,sz,col,R=None,bev=0.0):
        h=np.array(sz,float)/2; c=np.array(c,float); R=np.eye(3) if R is None else R
        if bev<=0:
            V=np.array([[x*h[0],y*h[1],z*h[2]] for y in(-1,1) for x,z in((-1,-1),(1,-1),(1,1),(-1,1))])@R.T+c
            for f in((0,4,5,1),(1,5,6,2),(2,6,7,3),(3,7,4,0),(4,7,6,5),(0,1,2,3)): s.quad(*[V[k] for k in f],col=col)
        else: # yuvarlatılmış kutu
            k=3; g=np.linspace(-1,1,2*k); 
            for ax in range(3):
                for sg in(-1,1):
                    a,b=[(1,2),(2,0),(0,1)][ax]; t=np.concatenate([np.linspace(-1,-0.999,1),np.linspace(-1,1,6)]); q=np.linspace(-1,1,7); A,Bg=np.meshgrid(q,q,indexing='ij'); X=np.zeros(A.shape+(3,)); X[...,ax]=sg; X[...,a]=A; X[...,b]=Bg; core=np.clip(X*h,-(h-bev),(h-bev)); d=X*h-core; l=np.linalg.norm(d,axis=-1,keepdims=True); N=d/np.maximum(l,1e-9); Pp=core+N*bev; s.grid(Pp@R.T+c,np.zeros(A.shape+(2,)),flip=(sg<0),col=col,N=(N if sg>0 else -N)@R.T)
    def tube(s,a,b,r0,r1,col,n=10,cap=True):
        a,b=np.array(a,float),np.array(b,float); d=b-a; L=np.linalg.norm(d); d/=L; e=np.cross(d,[0.31,0.87,0.2]); e/=np.linalg.norm(e); f=np.cross(d,e); t=np.linspace(0,2*np.pi,n+1); C=np.cos(t)[:,None]*e+np.sin(t)[:,None]*f; P=np.stack([a+C*r0,b+C*r1],0); N=np.stack([C,C],0); s.grid(P,np.zeros((2,n+1,2)),flip=False,col=col,N=N)
        if cap: 
            for c,r,sg in((a,r0,-1),(b,r1,1)): 
                if r>1e-4: 
                    T=[[c,c+C[i]*r,c+C[i+1]*r] if sg>0 else [c,c+C[i+1]*r,c+C[i]*r] for i in range(n)]; T=np.array(T); T=T[:,[0,2,1]]; s.tris(T,col=col,N=np.broadcast_to(d*sg,T.shape))
    def lathe(s,prof,n,col,R=None,c=(0,0,0),uv=None,flip=False):
        """prof: (yarıçap, eksen) ; eksen=z"""
        pr=np.array(prof,float); t=np.linspace(0,2*np.pi,n+1); P=np.stack([pr[:,0:1]*np.cos(t),pr[:,0:1]*np.sin(t),np.repeat(pr[:,1:2],n+1,1)],-1); R=np.eye(3) if R is None else R; U=np.stack(np.meshgrid(np.linspace(0,1,len(pr)),np.linspace(0,1,n+1),indexing='ij'),-1) if uv is None else uv; s.grid(P@R.T+np.array(c,float),U,flip=flip,col=col,closed=True)
    def add(s,o,R=None,t=(0,0,0),mir=False):
        R=np.eye(3) if R is None else np.array(R,float); 
        for p,n,u,c in zip(o.p,o.n,o.u,o.c):
            q=p@R.T+np.array(t,float); m=n@R.T
            if mir: q=q*[-1,1,1]; m=m*[-1,1,1]; q=q.reshape(-1,3,3)[:,[0,2,1]].reshape(-1,3); m=m.reshape(-1,3,3)[:,[0,2,1]].reshape(-1,3); u=u.reshape(-1,3,2)[:,[0,2,1]].reshape(-1,2); c=c.reshape(-1,3,4)[:,[0,2,1]].reshape(-1,4)
            s.p.append(q);s.n.append(m);s.u.append(u);s.c.append(c)
    def out(s): return np.concatenate(s.p),np.concatenate(s.n),np.concatenate(s.c),np.concatenate(s.u)
def rx(a): c,s=math.cos(a),math.sin(a); return np.array([[1,0,0],[0,c,-s],[0,s,c]])
def ry(a): c,s=math.cos(a),math.sin(a); return np.array([[c,0,s],[0,1,0],[-s,0,c]])
def rz(a): c,s=math.cos(a),math.sin(a); return np.array([[c,-s,0],[s,c,0],[0,0,1]])
def interp(tab,z):
    """istasyon tablosu → yumuşak (monoton kübik) kesit değerleri"""
    from scipy.interpolate import PchipInterpolator
    t=np.array(tab,float); return PchipInterpolator(t[:,0],t[:,1:],axis=0)(z)
class Govde:
    """tab: z, w(yarı genişlik), yAlt, yÜst, nÜst, nAlt, yOrta oranı"""
    def __init__(s,tab,z0=None,z1=None): s.t=tab; s.z0=tab[0][0] if z0 is None else z0; s.z1=tab[-1][0] if z1 is None else z1
    def pt(s,z,th):
        q=interp(s.t,z); w,yb,yt,nt,nb,ym=[q[...,i] for i in range(6)]; yc=yb+(yt-yb)*ym; c,si=-np.sin(th),-np.cos(th)   # th=0 alt orta; artan th → sağ yan → üst
        up=si>0; n=np.where(up,nt,nb); hy=np.where(up,yt-yc,yc-yb); x=np.sign(c)*np.abs(c)**(2/n)*w; y=yc+np.sign(si)*np.abs(si)**(2/n)*hy; return np.stack([-x,y,np.broadcast_to(z,x.shape)],-1)
    def ag(s,m,nz,nt,uv,z0=None,z1=None,col=(255,255,255,255),zs=None,flip=False,sel=None):
        z0=s.z0 if z0 is None else z0; z1=s.z1 if z1 is None else z1; zs=np.linspace(z0,z1,nz) if zs is None else zs; th=np.linspace(0,2*np.pi,nt+1); Z,T=np.meshgrid(zs,th,indexing='ij'); P=s.pt(Z,T); U=np.stack([uv[0]+(Z-s.z0)/(s.z1-s.z0)*uv[2],uv[1]+T/(2*np.pi)*uv[3]],-1); m.grid(P,U,col=col,closed=True,flip=flip)
    def harita(s,W,H):
        """doku pikseli → 3B konum (nesne-uzayında boyama için)"""
        z=s.z0+(np.arange(W)+.5)/W*(s.z1-s.z0); t=(np.arange(H)+.5)/H*2*np.pi; Z,T=np.meshgrid(z,t); return s.pt(Z,T)
def naca(m,p,t,n=26):
    b=np.linspace(0,np.pi,n); x=(1-np.cos(b))/2; yt=5*t*(0.2969*np.sqrt(x)-0.1260*x-0.3516*x**2+0.2843*x**3-0.1036*x**4); yc=np.where(x<p,m/p**2*(2*p*x-x*x),m/(1-p)**2*((1-2*p)+2*p*x-x*x)) if m>0 else 0*x
    up=np.stack([x,yc+yt],1); lo=np.stack([x,yc-yt],1); return x,yc+yt,yc-yt
def kanat(m,st,uvT,uvB,foil=(0.02,0.4,0.13),x0=0.0,x1=1.0,ns=24,n=22,col=(255,255,255,255),cap=True,vert=False,uvspan=None):
    """st: (açıklık, hücumKenarı z, y, veter, burulma°, kalınlık çarpanı); x0..x1 veter aralığı. Sağ kanat +x"""
    s0,s1=st[0][0],st[-1][0]; ss=np.unique(np.concatenate([np.linspace(s0,s1,ns),[q[0] for q in st]])); q=np.array(st,float); g=lambda k:np.interp(ss,q[:,0],q[:,k]); zl,yy,ch,tw,tk=g(1),g(2),g(3),np.radians(g(4)),g(5)
    x,yu,yl=naca(*foil,n=40); xs=x0+(x1-x0)*(1-np.cos(np.linspace(0,np.pi,n)))/2 if x0==0 else np.linspace(x0,x1,n); YU=np.interp(xs,x,yu); YL=np.interp(xs,x,yl); us=uvspan if uvspan else (s0,s1)
    def surf(Y): 
        X,Sx=np.meshgrid(xs,ss); c=ch[:,None]; yy_=Y[None]*tk[:,None]*c; zz=(X-0.25)*c; ct,st_=np.cos(tw)[:,None],np.sin(tw)[:,None]; zr=zz*ct+yy_*st_; yr=-zz*st_+yy_*ct; Z=zl[:,None]+0.25*c+zr; Yy=yy[:,None]+yr; P=np.stack([Sx,Yy,Z],-1) if not vert else np.stack([yr+yy[:,None],Sx,Z],-1); return P,X,Sx
    PT,X,Sx=surf(YU); PB,_,_=surf(YL); f=lambda uv:np.stack([uv[0]+(Sx-us[0])/(us[1]-us[0])*uv[2],uv[1]+X*uv[3]],-1)
    m.grid(PT,f(uvT),flip=vert,col=col); m.grid(PB,f(uvB),flip=not vert,col=col)
    if cap:
        for i,fl in((-1,False),(0,True)):
            a=np.stack([PT[i],PB[i]],0); m.grid(a if not fl else a[::-1],np.stack([f(uvT)[i],f(uvB)[i]],0),flip=vert,col=col)
        for j,fl in((0,False),(-1,True)):
            if (j==0 and x0>0) or (j==-1): a=np.stack([PT[:,j],PB[:,j]],1); m.grid(a if not fl else a[:,::-1],np.stack([f(uvT)[:,j],f(uvB)[:,j]],1),flip=vert,col=col)
    return dict(ss=ss,zl=zl,ch=ch,y=yy)
def yaz(path,parts):
    with open(path,'wb') as o:
        o.write(struct.pack('<4sI',b'YAPI',len(parts))); tot=0
        for n,b in parts.items():
            p,nn,c,uv=b.out(); key=np.concatenate([np.round(p,4),np.round(nn,2),c.astype(np.float32),np.round(uv,4)],1).astype(np.float32); _,ix,inv=np.unique(np.ascontiguousarray(key).view(np.dtype((np.void,key.dtype.itemsize*key.shape[1]))).ravel(),return_index=True,return_inverse=True); nb=n.encode(); o.write(struct.pack('<B',len(nb))+nb+struct.pack('<II',len(ix),len(inv))); o.write(p[ix].astype('<f4').tobytes()+nn[ix].astype('<f4').tobytes()+c[ix].tobytes()+uv[ix].astype('<f4').tobytes()+inv.astype('<u4').tobytes()); tot+=len(inv)//3
    print(path.split('/')[-1],'parça',len(parts),'üçgen',tot)
