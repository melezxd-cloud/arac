# Simge yapılar: köprüler, camiler, kuleler, havalimanı kuleleri, gemiler — kodla üretilen özgün basitleştirilmiş modeller
from geo import *
import struct, json, pickle, math
hv=np.load(D+'hv20.npy'); w5=np.load(D+'water5.npy',mmap_mode='r'); OUT='/home/claude/ucus/data/'
def gz(x,y):
    u=(x+HALF)/20; v=(HALF-y)/20; i,j=int(u),int(v); a,b=u-i,v-j; return float(hv[j,i]*(1-a)*(1-b)+hv[j,i+1]*a*(1-b)+hv[j+1,i]*(1-a)*b+hv[j+1,i+1]*a*b)
STONE=(206,198,180);LEAD=(112,120,128);GOLD=(212,170,80);WHITE=(232,230,224);STEEL=(176,180,184);CONC=(188,186,180);ASPH=(70,70,73);GLASS=(70,90,104);RED=(200,30,24);PINK=(206,170,148)
M_TAS,M_ISIKLI,M_KURSUN,M_CAM,M_LED,M_ALTIN,M_FENER,M_LAMBA,M_ASFALT,M_CELIK=range(10)
class B:
    """x sağ, y yukarı, z güney (Godot). Üçgen listesi; düz ya da yumuşak normal."""
    def __init__(s): s.p=[];s.n=[];s.c=[];s.u=[]
    def tri(s,P,col,m,N=None,U=None):
        P=np.asarray(P,np.float32).reshape(-1,3,3)
        if N is None: n=np.cross(P[:,2]-P[:,0],P[:,1]-P[:,0]); n/=np.maximum(np.linalg.norm(n,axis=1),1e-9)[:,None]; N=np.repeat(n[:,None],3,1)
        if U is None: q=np.abs(N[:,0]); k=np.argmax(q,1); a=np.where(k==0,2,0); b=np.where(k==1,2,1); U=np.stack([np.take_along_axis(P,a[:,None,None].repeat(3,1),2)[...,0],np.take_along_axis(P,b[:,None,None].repeat(3,1),2)[...,0]],-1)
        s.p.append(P.reshape(-1,3)); s.n.append(np.asarray(N,np.float32).reshape(-1,3)); s.u.append(np.asarray(U,np.float32).reshape(-1,2)); c=np.empty((len(P)*3,4),np.uint8); c[:,:3]=col; c[:,3]=m; s.c.append(c)
    def quad(s,a,b,c,d,col,m=0): s.tri([[a,b,c],[a,c,d]],col,m)     # saat yönü (dıştan)
    def box(s,c,sz,col,m=0,yaw=0,top=None,taper=1.0):
        hx,hy,hz=sz[0]/2,sz[1]/2,sz[2]/2; V=np.array([[x*(taper if y>0 else 1)*hx,y*hy,z*(taper if y>0 else 1)*hz] for y in(-1,1) for x,z in((-1,-1),(1,-1),(1,1),(-1,1))],float); ca,sa=math.cos(yaw),math.sin(yaw); V=np.stack([V[:,0]*ca+V[:,2]*sa,V[:,1],-V[:,0]*sa+V[:,2]*ca],1)+np.array(c,float)
        F=[(0,4,5,1),(1,5,6,2),(2,6,7,3),(3,7,4,0),(4,7,6,5),(0,1,2,3)]
        for i,f in enumerate(F): s.quad(*[V[k] for k in f],top if (i==4 and top is not None) else col,m)
    def beam(s,a,b,w,h,col,m=0):
        a,b=np.array(a,float),np.array(b,float); d=b-a; L=np.linalg.norm(d); d/=L; r=np.cross(d,[0,1,0]); r=r/np.linalg.norm(r) if np.linalg.norm(r)>1e-3 else np.array([1,0,0.]); u=np.cross(r,d); q=[(-w/2,-h/2),(w/2,-h/2),(w/2,h/2),(-w/2,h/2)]; A=[a+r*x+u*y for x,y in q]; C=[b+r*x+u*y for x,y in q]
        for i in range(4): j=(i+1)%4; s.quad(A[i],C[i],C[j],A[j],col,m)
        s.quad(A[0],A[1],A[2],A[3],col,m); s.quad(C[0],C[3],C[2],C[1],col,m)
    def lathe(s,prof,n,col,m=0,c=(0,0,0),sx=1,sz=1,smooth=True,a0=0,a1=2*math.pi,cols=None):
        pr=np.array(prof,float); t=np.linspace(a0,a1,n+1); C,S_=np.cos(t),np.sin(t); dr=np.diff(pr[:,0]); dy=np.diff(pr[:,1])
        for i in range(len(pr)-1):
            r0,y0=pr[i];r1,y1=pr[i+1]; L=math.hypot(r1-r0,y1-y0)
            if L<1e-6: continue
            ny=-(r1-r0)/L; nr=(y1-y0)/L
            if nr<0 or (abs(nr)<1e-9 and ny<0 and r1>r0): pass
            A=np.stack([r0*C*sx,np.full(n+1,y0),r0*S_*sz],1)+c; Bb=np.stack([r1*C*sx,np.full(n+1,y1),r1*S_*sz],1)+c; N=np.stack([nr*C,np.full(n+1,ny),nr*S_],1)
            def nrm(k):  # komşu profil parçalarıyla ortalama
                if not smooth: return N
                v=np.array([nr,ny]); 
                if 0<=k<len(pr)-1:
                    q0,q1=pr[k],pr[k+1]; l=math.hypot(*(q1-q0)); 
                    if l>1e-6:
                        w=np.array([(q1[1]-q0[1])/l,-(q1[0]-q0[0])/l]); 
                        if v@w>0.55: v=v+w; v/=np.linalg.norm(v)
                return np.stack([v[0]*C,np.full(n+1,v[1]),v[0]*S_],1)
            N0,N1=nrm(i-1),nrm(i+1); u=t*max(r0,r1)
            P=np.concatenate([np.stack([A[:-1],Bb[1:],Bb[:-1]],1),np.stack([A[:-1],A[1:],Bb[1:]],1)]); NN=np.concatenate([np.stack([N0[:-1],N1[1:],N1[:-1]],1),np.stack([N0[:-1],N0[1:],N1[1:]],1)]); U=np.concatenate([np.stack([np.stack([u[:-1],np.full(n,y0)],1),np.stack([u[1:],np.full(n,y1)],1),np.stack([u[:-1],np.full(n,y1)],1)],1),np.stack([np.stack([u[:-1],np.full(n,y0)],1),np.stack([u[1:],np.full(n,y0)],1),np.stack([u[1:],np.full(n,y1)],1)],1)])
            s.tri(P,cols[i] if cols else col,m if np.isscalar(m) else m[i],NN,U)
    def dome(s,c,r,h,col=LEAD,m=M_KURSUN,n=20,k=7,a0=0,a1=2*math.pi): t=np.linspace(0,math.pi/2,k+1); s.lathe([(r*math.cos(a),h*math.sin(a)) for a in t],n,col,m,c,a0=a0,a1=a1)
    def add(s,o,yaw=0,off=(0,0,0),sc=1):
        ca,sa=math.cos(yaw),math.sin(yaw); R=np.array([[ca,0,sa],[0,1,0],[-sa,0,ca]],np.float32); sc=np.array(sc if np.ndim(sc) else (sc,)*3,np.float32)
        for p,n,c,u in zip(o.p,o.n,o.c,o.u): s.p.append((p*sc)@R.T+np.array(off,np.float32)); q=(n/sc)@R.T; s.n.append(q/np.maximum(np.linalg.norm(q,axis=1),1e-9)[:,None]); s.c.append(c); s.u.append(u)
    def out(s): return np.concatenate(s.p),np.concatenate(s.n),np.concatenate(s.c),np.concatenate(s.u)
# ------------------------------------------------ cami parçaları
def minare(b,c,H,r=1.9,serefe=2,col=WHITE,n=12,m=M_ISIKLI):
    x,y,z=c; pr=[(r*1.55,0),(r*1.55,H*0.13),(r*1.02,H*0.17)]; top=H*0.80; ys=np.linspace(H*0.42 if serefe>1 else H*0.60,H*0.66,serefe) if serefe>1 else [H*0.60]
    rr=r
    for q in ys: pr+=[(rr,q-H*0.028),(rr*1.75,q),(rr*1.75,q+1.1),(rr*0.92,q+1.1)]; rr*=0.92
    pr+=[(rr,top)]; b.lathe(pr,n,col,m,c); b.lathe([(rr*1.22,top),(rr*0.10,H*0.975),(0.0,H*0.98)],n,LEAD,M_KURSUN,c); b.lathe([(0.0,H*0.97),(0.28,H*0.982),(0.0,H)],6,GOLD,M_ALTIN,c)
def kubbe(b,c,r,h,drum=2.0,n=24,col=LEAD,alem=True,pen=True,dcol=STONE):
    x,y,z=c; b.lathe([(r*1.04,0),(r*1.04,drum),(r*1.10,drum),(r*1.0,drum+0.4)],n,dcol,M_ISIKLI,c)
    if pen and r>4:
        for i in range(n): a=2*math.pi*(i+0.5)/n; w=2*math.pi*r*1.05/n*0.42; b.box((x+math.cos(a)*r*1.05,y+drum*0.5,z+math.sin(a)*r*1.05),(0.12,drum*0.62,w),GLASS,M_CAM,-a)
    b.dome((x,y+drum+0.2,z),r,h,col,M_KURSUN,n,8)
    if alem: b.lathe([(0,0),(0.22*max(1,r/6),0.8),(0.05,1.2),(0.16*max(1,r/6),1.9),(0,r*0.28+2)],6,GOLD,M_ALTIN,(x,y+drum+0.1+h,z))
def genel_cami(b,L=1.0):
    """birim cami: 20x20 m harim; +x kıble. Oyunda ölçeklenir."""
    b.box((0,4.5,0),(20,9,20),STONE,M_ISIKLI,top=LEAD); b.box((0,9.6,0),(17,1.6,17),STONE,M_ISIKLI,top=LEAD)
    for x in(-7.6,7.6):
        for z in(-7.6,7.6): kubbe(b,(x,9.0,z),2.1,1.7,0.8,10,pen=False,alem=False)
    kubbe(b,(0,10.2,0),7.6,6.4,2.0,20); b.box((-12.4,3.0,0),(5,6,20),STONE,M_ISIKLI,top=LEAD)
    for z in(-7,-2.4,2.4,7): kubbe(b,(-12.4,5.9,z),2.0,1.5,0.4,10,pen=False,alem=False)
    for s in(-1,1):
        for k in range(4): b.box((-7.2+k*4.8,5.2,s*10.05),(1.5,4.2,0.1),GLASS,M_CAM); 
    for k in range(4): b.box((10.05,5.2,-7.2+k*4.8),(0.1,4.2,1.5),GLASS,M_CAM)
def buyuk_cami(b,W,Lh,Lc,rd,Hd,mins,yan=4,body=STONE,orta=None):
    """W genişlik, Lh harim boyu, Lc avlu boyu (−x yönünde), rd ana kubbe yarıçapı, Hd kubbe tepesi"""
    h1=Hd*0.40; h2=Hd*0.56; hd=Hd-rd*0.92-rd*0.30
    b.box((Lh*0.0,h1/2,0),(Lh,h1,W),body,M_ISIKLI,top=LEAD); b.box((0,(h1+h2)/2,0),(rd*2.9,h2-h1,rd*2.9),body,M_ISIKLI,top=LEAD); b.box((0,(h2+hd)/2,0),(rd*2.16,max(hd-h2,1),rd*2.16),body,M_ISIKLI,top=LEAD)
    dirs=[(1,0),(-1,0),(0,1),(0,-1)][:yan]
    for dx,dz in dirs:
        a=math.atan2(dz,dx); b.lathe([(rd*0.92*math.cos(t),h2*0.98+rd*0.86*math.sin(t)) for t in np.linspace(0,math.pi/2,7)],18,LEAD,M_KURSUN,(dx*rd*1.02,0,dz*rd*1.02),a0=a-math.pi/2,a1=a+math.pi/2); b.lathe([(rd*0.95,h1),(rd*0.95,h2)],18,body,M_ISIKLI,(dx*rd*1.02,0,dz*rd*1.02),a0=a-math.pi/2,a1=a+math.pi/2)
        for q in(-0.75,0.75): b.dome((dx*rd*1.75+math.cos(a+math.pi/2)*rd*q,h1*0.97,dz*rd*1.75+math.sin(a+math.pi/2)*rd*q),rd*0.36,rd*0.34,n=12,k=5)
    for sx in(-1,1):
        for sz in(-1,1): kubbe(b,(sx*rd*1.55,h1,sz*rd*1.55),rd*0.40,rd*0.36,rd*0.14,12,pen=False); b.lathe([(rd*0.17,h1),(rd*0.17,hd+1),(0,hd+rd*0.32)],8,body,M_ISIKLI,(sx*rd*1.10,0,sz*rd*1.10))
    kubbe(b,(0,hd,0),rd,rd*0.92,rd*0.28,32)
    nw=int(W/6)
    for lev in(0.28,0.66):
        for i in range(int(Lh/6)):
            for s in(-1,1): b.box((-Lh/2+3+i*6,h1*lev,s*W/2),(2.0,h1*0.22,0.16),GLASS,M_CAM)
        for i in range(nw): b.box((Lh/2,h1*lev,-W/2+3+i*(W-6)/max(nw-1,1)),(0.16,h1*0.22,2.0),GLASS,M_CAM)
    if Lc>0: # revaklı avlu
        x1=-Lh/2; x0=x1-Lc; ha=h1*0.42; t=6.0
        for cx,cz,sx_,sz_ in((x0+Lc/2,-W/2+t/2,Lc,t),(x0+Lc/2,W/2-t/2,Lc,t),(x0+t/2,0,t,W-2*t),(x1-t/2,0,t,W-2*t)): b.box((cx,ha/2,cz),(sx_,ha,sz_),body,M_ISIKLI,top=LEAD)
        nk=max(4,int(Lc/6.2))
        for i in range(nk):
            for s in(-1,1): b.dome((x0+Lc*(i+.5)/nk,ha,s*(W/2-t/2)),2.5,2.0,n=10,k=4)
        for i in range(max(3,int(W/6.2)-2)):
            for x in(x0+t/2,x1-t/2): b.dome((x,ha,-W/2+t+(W-2*t)*(i+.5)/max(3,int(W/6.2)-2)),2.5,2.0,n=10,k=4)
        b.lathe([(3.2,0),(3.2,4),(3.6,4.2),(0,6)],6,body,M_ISIKLI,(x0+Lc/2,0,0))
    for (mx,mz,H,sr) in mins: minare(b,(mx,0,mz),H,1.55+H/90,sr,WHITE if body!=PINK else STONE)
# ------------------------------------------------ yerleştirme
objs={}; plc=[]
def koy(ad,mesh,x,y,z,yaw=0,sc=1.0,uz=60000,g=1): plc.append(dict(ad=ad,m=mesh,p=[round(float(x),2),round(float(z),2),round(float(-y),2)],r=round(float(yaw),5),s=sc,uz=uz,g=g))
f=np.load(D+'bld_final.npz'); G=shapely.from_wkb(pickle.load(open(D+'bld_geom.pkl','rb'))); A=pickle.load(open(D+'bld_attr.pkl','rb')); ad=A['ad']
KIBLE=math.radians(151.6)  # İstanbul'dan kıble açısı (kuzeyden saat yönü)
kv=(math.sin(KIBLE),math.cos(KIBLE))  # doğu, kuzey
def yaw_of(ux,uy): return math.atan2(uy,ux)     # yerel +x → dünya (doğu,kuzey); Godot'da y ekseni etrafında aynı açı
def iz(name):
    i=max([k for k,v in enumerate(ad) if v==name],key=lambda k:f['ar'][k]); e=shapely.get_coordinates(shapely.oriented_envelope(G[i]))[:4]; c=e.mean(0); u=e[1]-e[0]; v=e[2]-e[1]; return c,u,v,i
def kible_eksen(u,v): c=[u/np.hypot(*u),-u/np.hypot(*u),v/np.hypot(*v),-v/np.hypot(*v)]; return max(c,key=lambda q:q[0]*kv[0]+q[1]*kv[1])
def cami(name,mk,shift=0):
    c,u,v,i=iz(name); k=kible_eksen(u,v); LL=abs(u@k)+abs(v@k); WW=abs(u@np.array([-k[1],k[0]]))+abs(v@np.array([-k[1],k[0]])); b=B(); sx=mk(b,LL,WW); key='cami_'+name.replace(' ','_'); objs[key]=b; p=c+np.array(k)*sx; koy(name,key,p[0],p[1],gz(*c)-0.5,yaw_of(*k))
def sultanahmet(b,L,W): lh=L*0.50; lc=L*0.46; w=W*0.86; x0=-lh/2-lc; buyuk_cami(b,w,lh,lc,11.75,43,[(lh/2,-w/2-1,64,3),(lh/2,w/2+1,64,3),(-lh/2,-w/2-1,64,3),(-lh/2,w/2+1,64,3),(x0,-w/2-1,54,2),(x0,w/2+1,54,2)],4,(206,204,198)); return L/2-lh/2-1
def suleymaniye(b,L,W): lh=L*0.53; lc=L*0.43; w=W*0.92; x0=-lh/2-lc; buyuk_cami(b,w,lh,lc,13.3,53,[(-lh/2,-w/2,76,3),(-lh/2,w/2,76,3),(x0,-w/2,56,2),(x0,w/2,56,2)],2,(208,202,188)); return L/2-lh/2-1
def camlica(b,L,W): lh=L*0.50; lc=L*0.42; w=W*0.92; x0=-lh/2-lc; buyuk_cami(b,w,lh,lc,17,72,[(lh/2,-w/2-3,107,3),(lh/2,w/2+3,107,3),(-lh/2,-w/2-3,107,3),(-lh/2,w/2+3,107,3),(x0,-w/2-2,90,2),(x0,w/2+2,90,2)],4,(224,222,216)); return L/2-lh/2-2
def ortakoy(b,L,W): 
    b.box((3,9,0),(16,18,16),(224,216,200),M_ISIKLI,top=LEAD); b.box((3,19,0),(13.5,3,13.5),(224,216,200),M_ISIKLI,top=LEAD); kubbe(b,(3,20.3,0),6.2,5.6,1.8,24,dcol=(224,216,200)); b.box((-10,6,0),(12,12,24),(224,216,200),M_ISIKLI,top=LEAD)
    for s in(-1,1):
        minare(b,(-6,0,s*10.5),38,1.0,1,(236,230,218)); [b.box((3+q,10,s*8.05),(2.4,10,0.1),GLASS,M_CAM) for q in(-4.5,0,4.5)]
    for q in(-4.5,0,4.5): b.box((11.05,10,q),(0.1,10,2.4),GLASS,M_CAM)
    return 0
def ayasofya(b,L,W):
    P=PINK; b.box((0,11,0),(80,22,72),P,M_ISIKLI,top=LEAD); b.box((0,26,0),(70,12,40),P,M_ISIKLI,top=LEAD); b.box((0,35,0),(38,10,38),P,M_ISIKLI,top=LEAD)
    for s in(-1,1):
        for q in(-13,13): b.box((q,21,s*31),(8,42,22),P,M_ISIKLI,top=LEAD,taper=0.93)
        a=0 if s>0 else math.pi; b.lathe([(16*math.cos(t),30+14*math.sin(t)) for t in np.linspace(0,math.pi/2,7)],20,LEAD,M_KURSUN,(s*17,0,0),a0=a-math.pi/2,a1=a+math.pi/2); b.lathe([(16.4,20),(16.4,30.4)],20,P,M_ISIKLI,(s*17,0,0),a0=a-math.pi/2,a1=a+math.pi/2)
        for z in(-1,1): b.dome((s*31,21.5,z*13),8,7.5,n=14,k=5)
    b.lathe([(17.4,40),(17.4,44.4),(16.2,45.2)],40,P,M_ISIKLI)
    for i in range(40): t=2*math.pi*(i+.5)/40; b.box((17.45*math.cos(t),42.3,17.45*math.sin(t)),(0.14,3.0,1.15),GLASS,M_CAM,-t); b.box((17.9*math.cos(t+math.pi/40),42.6,17.9*math.sin(t+math.pi/40)),(1.6,3.8,1.0),P,M_ISIKLI,-(t+math.pi/40),top=LEAD)
    b.dome((0,44.9,0),16.2,10.4,n=40,k=9); b.lathe([(0,0),(0.5,1),(0.1,1.6),(0.35,2.6),(0,5)],8,GOLD,M_ALTIN,(0,55.2,0)); b.box((-47,8,0),(16,16,66),P,M_ISIKLI,top=LEAD)
    for s in(-1,1): minare(b,(-42,0,s*37),62,2.7,1,WHITE); minare(b,(42,0,s*36),60,2.3 if s>0 else 2.6,1,WHITE if s>0 else (178,96,72))
    for i in range(9):
        for s in(-1,1): b.box((-34+i*8.4,13,s*36.1),(2.6,6,0.2),GLASS,M_CAM)
    return -6
cami('Sultanahmet Camii',sultanahmet); cami('Süleymaniye Camii',suleymaniye); cami('Büyük Çamlıca Camii',camlica); cami('Büyük Mecidiye Camii',ortakoy); cami('Ayasofya',ayasofya)
# --- kuleler
b=B(); b.lathe([(9.2,-3),(8.6,0),(8.3,30),(8.3,42),(8.9,42.4),(8.9,43.6),(8.1,43.6),(8.1,47.5),(8.4,47.6),(8.4,48.6),(9.6,48.8),(9.6,49.9),(7.6,49.9),(7.6,53.0)],28,(196,184,160),M_ISIKLI); b.lathe([(8.6,53.0),(0.3,64.2),(0,64.4)],28,LEAD,M_KURSUN); b.lathe([(0,0),(0.3,1),(0,3.2)],6,GOLD,M_ALTIN,(0,64.2,0))
for y,h in((44,2.8),(50.2,2.4),(35,2.2),(26,2.0),(17,2.0)):
    for i in range(14): t=2*math.pi*i/14; r=8.15 if y>40 else 8.35; r=7.65 if y>50 else r; b.box((r*math.cos(t),y+h/2,r*math.sin(t)),(0.14,h,1.1),GLASS,M_CAM,-t)
objs['galata_kulesi']=b; c,_,_,_=iz('Galata Kulesi'); koy('Galata Kulesi','galata_kulesi',c[0],c[1],gz(*c))
b=B(); b.box((0,0.5,0),(42,3.4,34),(170,164,150),M_ISIKLI); b.box((-6,5.2,0),(24,6,20),(226,218,200),M_ISIKLI,top=LEAD); b.box((9,9.5,0),(9,15,9),(232,226,210),M_ISIKLI); b.box((9,18.2,0),(7.6,3,7.6),(232,226,210),M_ISIKLI); b.lathe([(6.2,17.0),(6.2,17.9),(4.6,18)],16,(226,218,200),M_ISIKLI,(9,0,0)); b.dome((9,19.7,0),3.9,3.4,n=16); b.lathe([(0.35,0),(0.12,6),(0,6.2)],6,WHITE,M_FENER,(9,23,0))
for q in(-13,-8,-3): [b.box((q,5.4,s*10.05),(1.4,2.6,0.1),GLASS,M_CAM) for s in(-1,1)]
objs['kiz_kulesi']=b; kx,ky=ll2xy(29.00409,41.02112); koy('Kız Kulesi','kiz_kulesi',kx,ky,0.2,0.5)
b=B(); b.lathe([(6.2,-2),(5.6,6),(4.6,52),(5.4,53),(5.4,58),(4.7,58.6),(4.7,63),(5.0,63.4),(4.0,64),(4.0,69),(3.0,70),(3.0,75),(0.4,80),(0.3,85)],16,(222,214,196),M_ISIKLI); objs['beyazit_kulesi']=b; c,_,_,_=iz('Beyazıt Kulesi Anıt Müzesi'); koy('Beyazıt Kulesi','beyazit_kulesi',c[0],c[1],gz(*c))
b=B(); pr=[(17,-3),(14,6),(9.5,25),(8.5,60),(9.5,85),(14,105),(17.5,120),(18,135),(15,150),(11,165),(10,180),(8,196),(6.5,205),(4.6,221)]; b.lathe(pr,28,(206,212,218),M_CELIK,sx=1.12,sz=0.86); b.lathe([(18.2,112),(18.9,114),(18.9,137),(18.2,139)],28,GLASS,M_CAM,sx=1.12,sz=0.86); b.lathe([(4.6,221),(3.6,262),(2.8,262),(2.4,312),(1.2,312),(0.9,369),(0,369.2)],10,STEEL,M_CELIK); [b.lathe([(18.95,y),(18.95,y+1.0)],28,(255,255,255),M_LED,sx=1.13,sz=0.87) for y in(111,140,60)]; b.box((0,369.5,0),(1.4,1.4,1.4),RED,M_FENER)
objs['tv_kulesi']=b; c,_,_,_=iz('Çamlıca Televizyon Kulesi'); koy('Çamlıca Kulesi','tv_kulesi',c[0],c[1],gz(*c)-1)
b=B(); b.lathe([(9,-3),(7,10),(4.6,60),(4.2,150),(8.5,158),(12.5,164),(12.5,176),(9,182),(4,184),(2.2,186),(1.6,236),(0,236.5)],20,CONC,M_CELIK); b.lathe([(12.6,166),(12.6,173)],20,GLASS,M_CAM); b.box((0,236.8,0),(1.2,1.2,1.2),RED,M_FENER); objs['endem']=b; c,_,_,_=iz('Endem TV Kulesi'); koy('TV Kulesi (Beylikdüzü)','endem',c[0],c[1],gz(*c))
# --- havalimanı kuleleri
b=B(); b.lathe([(9,-2),(7,6),(5.2,30),(5.0,52),(8.5,64),(12.0,72),(12.6,77),(11.0,82),(9.6,83)],24,(214,216,218),M_CELIK,sx=1.1,sz=0.9); b.lathe([(9.8,83),(10.8,88)],24,GLASS,M_CAM,sx=1.1,sz=0.9); b.lathe([(11.2,88),(9,90),(1,91),(0.4,100),(0,100)],24,STEEL,M_CELIK,sx=1.1,sz=0.9); b.box((0,100.5,0),(1.2,1.2,1.2),RED,M_FENER); objs['kule_ist']=b; x,y=ll2xy(28.7405,41.2636); koy('İstanbul Havalimanı kulesi','kule_ist',x,y,gz(x,y),uz=40000)
b=B(); b.lathe([(6,-2),(4.2,4),(3.8,40),(6.8,46),(7.6,48)],16,WHITE,M_CELIK); b.lathe([(7.0,48),(7.9,52.5)],16,GLASS,M_CAM); b.lathe([(8.4,52.5),(8,53.6),(0.4,54.4),(0.3,62),(0,62)],16,STEEL,M_CELIK); b.box((0,62.4,0),(1,1,1),RED,M_FENER); objs['kule_std']=b
for (lo,la) in((29.3158,40.9052),(28.8229,40.9756)): x,y=ll2xy(lo,la); koy('Kule','kule_std',x,y,gz(x,y),uz=30000)
# ------------------------------------------------ köprüler
def deck(b,P,w,dep,rail=1.1,col=STEEL,serit=3,lamp=True):
    """P: (s, y) profil; x boyunca"""
    P=np.array(P,float)
    for (x0,y0),(x1,y1) in zip(P[:-1],P[1:]):
        for (za,ya,zb,yb,c,m) in((-w/2,0,w/2,0,ASPH,M_ASFALT),(w/2,0,w/2,-dep*0.35,col,M_CELIK),(w/2,-dep*0.35,w*0.36,-dep,col,M_CELIK),(w*0.36,-dep,-w*0.36,-dep,col,M_CELIK),(-w*0.36,-dep,-w/2,-dep*0.35,col,M_CELIK),(-w/2,-dep*0.35,-w/2,0,col,M_CELIK)):
            b.quad((x0,y0+ya,za),(x1,y1+ya,za),(x1,y1+yb,zb),(x0,y0+yb,zb),c,m)
        for z in(-w/2+0.3,w/2-0.3,-0.5,0.5): b.quad((x0,y0,z),(x0,y0+rail,z),(x1,y1+rail,z),(x1,y1,z),(196,198,200),M_CELIK); b.quad((x0,y0,z),(x1,y1,z),(x1,y1+rail,z),(x0,y0+rail,z),(196,198,200),M_CELIK)
        L=x1-x0; k=max(1,int(L/12))
        for i in range(k):
            for t in range(-serit,serit+1):
                if t==0: continue
                z=t*(w/2-2.2)/(serit+0.0); xa=x0+L*i/k; ya=y0+(y1-y0)*i/k; e=abs(t)==serit; xl=(L/k if e else 4.5); yl=ya+(y1-y0)*xl/L; b.quad((xa,ya+0.07,z-0.13),(xa+xl,yl+0.07,z-0.13),(xa+xl,yl+0.07,z+0.13),(xa,ya+0.07,z+0.13),(230,230,226),M_TAS)
        if lamp:
            for i in range(max(1,int(L/40))):
                xa=x0+L*(i+.5)/max(1,int(L/40)); ya=y0+(y1-y0)*(xa-x0)/L
                for z in(-w/2+0.5,w/2-0.5): b.box((xa,ya+5,z),(0.16,10,0.16),STEEL,M_CELIK); b.box((xa,ya+10,z*0.93),(0.5,0.22,2.2),(255,236,205),M_LAMBA)
def kablo(b,pts,z,r,led=True):
    for a,c in zip(pts[:-1],pts[1:]): b.beam((a[0],a[1],z),(c[0],c[1],z),r*2,r*2,(206,208,210),M_LED if led else M_CELIK)
def aski(ad,key,A0,B0,span,side,Htop,Hdeck,sag_y,w,leg,towers,endA,endB,hs=18.0,cross=3,portal=True):
    """A0→B0: iki kule ayağı (dünya xy); x ekseni A→B; orijin: orta nokta"""
    A0,B0=np.array(A0,float),np.array(B0,float); mid=(A0+B0)/2; d=(B0-A0)/np.linalg.norm(B0-A0); S=span/2; b=B(); g=lambda s: gz(*(mid+d*s)); camber=lambda x: Hdeck+2.6*(1-(x/S)**2) if abs(x)<=S else None
    pr=[(x,camber(x)) for x in np.linspace(-S,S,31)]
    L=[(x,y) for x,y in endA]; R=[(x,y) for x,y in endB]; deck(b,L+pr[1:-1]+R if L and R else pr,w,3.2)
    zc=w/2+1.2; cable=lambda x: sag_y+(Htop-sag_y)*(x/S)**2; mp=[(x,cable(x)) for x in np.linspace(-S,S,41)]; ax,ay=side[0]; bx,by=side[1]
    for z in(-zc,zc):
        kablo(b,mp,z,0.42); kablo(b,[(ax,ay),(-S,Htop)],z,0.42); kablo(b,[(S,Htop),(bx,by)],z,0.42)
        x=-S+hs
        while x<S-hs*0.5: b.beam((x,camber(x),z),(x,cable(x),z),0.22,0.22,(214,216,220),M_LED); x+=hs
        for s in(-1,1):
            base=max(g(s*S),0)-4 if portal else -6; b.box((s*S,(base+Htop)/2,z*1.05),(leg[0],Htop-base,leg[1]),STEEL,M_CELIK,taper=0.72); b.box((s*S,Htop+1.2,z*1.02),(leg[0]*0.9,2.6,leg[1]*0.9),STEEL,M_CELIK); b.box((s*S,Htop+3.2,z*1.02),(1.2,1.4,1.2),RED,M_FENER)
        b.box((ax,ay-5,z),(14,14,7),CONC,M_TAS); b.box((bx,by-5,z),(14,14,7),CONC,M_TAS)
    for s in(-1,1):
        ys=np.linspace(Hdeck-5,Htop-3,cross); [b.box((s*S,y,0),(leg[0]*0.72,4.2,2*zc),STEEL,M_CELIK) for y in ys]
    for pts in(L,R):
        for (x,y) in pts[1:-1] if len(pts)>2 else []:
            q=g(x); 
            if y-q>7 and abs(abs(x)-S)>20: [b.box((x,(y-3+q-2)/2,z),(3.0,y-3-q+2,3.4),CONC,M_TAS) for z in(-w*0.27,w*0.27)]
    objs[key]=b; koy(ad,key,mid[0],mid[1],0,yaw_of(*d)); return mid,d
def yan(mid,d,S,sgn,Hd,uz,n=7,end=None):
    """kuleden karaya: güverte profilini araziye bağla"""
    pts=[]; x1=sgn*uz; gy=gz(*(mid+d*x1))+0.6 if end is None else end
    for t in np.linspace(0,1,n): x=sgn*S+(x1-sgn*S)*t; y=Hd+(gy-Hd)*(t*t*(3-2*t) if uz-S>200 else t); pts.append((x,y))
    return pts
def yap(ad,key,Aw,Bw,span,Htop,Hdeck,sag_y,w,leg,sideA,sideB,uzA,uzB,**k):
    Aw,Bw=np.array(Aw,float),np.array(Bw,float); mid=(Aw+Bw)/2; d=(Bw-Aw)/np.linalg.norm(Bw-Aw); S=span/2; L=yan(mid,d,S,-1,Hdeck,uzA)[::-1]; R=yan(mid,d,S,1,Hdeck,uzB); ga=gz(*(mid-d*(S+sideA))); gb=gz(*(mid+d*(S+sideB)))
    aski(ad,key,mid-d*S,mid+d*S,span,((-S-sideA,max(ga,Hdeck-8)),(S+sideB,max(gb,Hdeck-8))),Htop,Hdeck,sag_y,w,leg,None,L,R,**k); return mid,d
# suyu ortala: OSM su geçiş noktaları
m1,d1=yap('15 Temmuz Şehitler Köprüsü','k15t',((2558+2571)/2,(1024+1029)/2),((3200+3209)/2,(213+221)/2),1074,165,64,72,33.4,(7.0,5.2),231,255,760,790)
m2,d2=yap('Fatih Sultan Mehmet Köprüsü','kfsm',((4779+4783)/2,(5685+5669)/2),((5568+5567)/2,(5733+5717)/2),1090,166,64,73,39.4,(5.0,4.0),210,210,640,640,cross=2)
# Yavuz Sultan Selim: eğik askılı + asma melez
def yss():
    A0=np.array([(8927+8943)/2,(18368+18395)/2]);B0=np.array([(9886+9911)/2,(17791+17813)/2]); mid=(A0+B0)/2; d=(B0-A0)/np.linalg.norm(B0-A0); S=704; b=B(); H=322; Hd=66; w=58.5
    g=lambda s:gz(*(mid+d*s)); cam=lambda x:Hd+3.5*(1-(x/S)**2); L=yan(mid,d,S,-1,Hd,1040)[::-1]; R=yan(mid,d,S,1,Hd,1040); deck(b,L+[(x,cam(x)) for x in np.linspace(-S,S,35)][1:-1]+R,w,5.0,serit=4)
    for s in(-1,1):
        base=max(g(s*S),0)-5
        for z in(-1,1): 
            za,zb=z*36,z*17
            for k in range(6): y0=base+(H-base)*k/6; y1=base+(H-base)*(k+1)/6; z0=za+(zb-za)*k/6; z1=za+(zb-za)*(k+1)/6; r0=8.5-3.6*k/6; b.beam((s*S,y0,z0),(s*S,y1,z1),r0,r0*0.95,(214,212,206),M_CELIK)
            b.box((s*S,H+1,z*17),(3,2,3),RED,M_FENER)
        b.box((s*S,Hd-6,0),(6,6,66),(214,212,206),M_CELIK); b.box((s*S,H-14,0),(4,5,36),(214,212,206),M_CELIK)
        for z in(-1,1):
            for i in range(22):
                yt=H-20-i*5.2; xm=s*(S-60-i*21.5); xo=s*(S+min(46+i*13.5,330)); zz=z*(17+(36-17)*(H-yt)/H); b.beam((s*S,yt,zz),(xm,cam(xm),z*27),0.34,0.34,(224,226,228),M_LED); b.beam((s*S,yt,zz),(xo,Hd+(1-0)*0-(abs(xo)-S)*0.0,z*27),0.34,0.34,(224,226,228),M_LED)
    cab=lambda x:Hd+12+(H-Hd-12)*(x/S)**2
    for z in(-1,1):
        kablo(b,[(x,cab(x)) for x in np.linspace(-S,S,41)],z*19,0.5); kablo(b,[(-S-378,Hd+4),(-S,H)],z*19,0.5); kablo(b,[(S,H),(S+378,Hd+4)],z*19,0.5)
        for x in np.arange(-390,391,24.): b.beam((x,cam(x),z*22),(x,cab(x),z*19),0.24,0.24,(214,216,220),M_LED)
    for pts in(L,R):
        for (x,y) in pts:
            q=g(x)
            if y-q>8 and abs(abs(x)-S)>30: [b.box((x,(y-4+q-2)/2,z),(5,y-4-q+2,5),CONC,M_TAS) for z in(-18,18)]
    objs['kyss']=b; koy('Yavuz Sultan Selim Köprüsü','kyss',mid[0],mid[1],0,yaw_of(*d)); return mid,d
m3,d3=yss()
def duz(ad,key,A0,B0,w,y0,ym,y1,dep=2.0,ayak=30,serit=3,col=CONC,extra=None):
    A0,B0=np.array(A0,float),np.array(B0,float); mid=(A0+B0)/2; L=np.linalg.norm(B0-A0); d=(B0-A0)/L; b=B(); P=[(x,(y0+(ym-y0)*math.sin(math.pi/2*min(1,(x+L/2)/(L*0.22)))) if x<-L*0.28 else ((y1+(ym-y1)*math.sin(math.pi/2*min(1,(L/2-x)/(L*0.22)))) if x>L*0.28 else ym)) for x in np.linspace(-L/2,L/2,17)]; deck(b,P,w,dep,col=col,serit=serit)
    n=int(L/ayak)
    for i in range(1,n): x=-L/2+L*i/n; [b.box((x,ym/2-dep-0.5,z),(2.2,ym+1,2.6),CONC,M_TAS) for z in np.linspace(-w*0.36,w*0.36,max(2,int(w/12)))]
    if extra: extra(b,L)
    objs[key]=b; koy(ad,key,mid[0],mid[1],0,yaw_of(*d))
def galata(b,L):
    for s in(-1,1): 
        for z in(-1,1): b.box((s*L*0.29,2.6,z*15),(L*0.34,3.2,11),(150,60,48),M_TAS); [b.box((s*L*0.29-L*0.16+i*6,2.7,z*20.6),(3.6,2.0,0.1),(255,214,150),M_LAMBA) for i in range(int(L*0.33/6))]
        [b.box((s*42,10,z*19),(3,13,3),STONE,M_ISIKLI) for z in(-1,1)]
duz('Galata Köprüsü','kgalata',(-2365,-2418),(-2114,-1970),40,4,6.5,4,1.6,60,3,STEEL,galata); duz('Atatürk Köprüsü','kunkapani',(-3148,-1888),(-2715,-1621),25,3.5,5.0,3.5,1.6,24,2,STEEL)
def metro(b,L):
    for s in(-1,1):
        b.lathe([(2.2,-4),(1.9,20),(1.2,62),(0.2,65)],10,(236,238,240),M_CELIK,(s*90,0,0))
        for i in range(9): [b.beam((s*90,60-i*1.5,0),(s*90+q*(16+i*9.2),13.4,0),0.3,0.3,(236,238,240),M_LED) for q in(-1,1)]
duz('Haliç Metro Köprüsü','kmetro',(-3010,-2010),(-2640,-1640),12.6,9,13.2,9,2.4,90,1,(230,232,234),metro)
duz('Haliç Köprüsü','khalic',(-4702,690),(-5140,5),76,14,22,14,3.0,82,6,CONC)
# ------------------------------------------------ genel camiler (2571)
i=np.where(f['mosque'])[0]; env=shapely.get_coordinates(shapely.oriented_envelope(G[i])).reshape(-1,5,2)[:,:4]; ctr=env.mean(1); u=env[:,1]-env[:,0]; v=env[:,2]-env[:,1]; lu=np.hypot(*u.T); lv=np.hypot(*v.T); rng=np.random.default_rng(4); cl=[]
skip={'Sultanahmet Camii','Süleymaniye Camii','Büyük Çamlıca Camii','Büyük Mecidiye Camii','Ayasofya'}
for k,q in enumerate(i):
    if ad[q] in skip: continue
    kx=kible_eksen(u[k],v[k]); s=np.clip(min(lu[k],lv[k]),9,60); z=gz(*ctr[k]); H=float(np.clip(12+s*1.15,22,66)) if s<30 else float(np.clip(30+s*0.9,45,74)); nm=1 if s<17 else (2 if s<38 else 4); cl.append([round(float(ctr[k,0]),1),round(float(z),1),round(float(-ctr[k,1]),1),round(float(yaw_of(*kx)),4),round(float(s/20),3),round(H,1),nm])
b=B(); genel_cami(b); objs['cami']=b
b=B(); minare(b,(0,0,0),40,1.45,1,WHITE,8); objs['minare']=b
# sade uzak sürümler
b=B(); b.box((0,4.5,0),(20,9,20),STONE,M_ISIKLI,top=LEAD); b.dome((0,9.5,0),7.6,8.0,n=8,k=3); objs['cami_u']=b
b=B(); b.lathe([(1.6,0),(1.4,32),(1.5,32),(0,40)],4,WHITE,M_ISIKLI); objs['minare_u']=b
json.dump(dict(yer=plc,cami=cl),open(OUT+'yapilar.json','w'),ensure_ascii=False)
def yaz(path,objs):
    with open(path,'wb') as o:
        o.write(struct.pack('<4sI',b'YAPI',len(objs)))
        for n,b in objs.items():
            p,nn,c,uv=b.out(); key=np.concatenate([np.round(p,3),np.round(nn,2),c.astype(np.float32),np.round(uv,2)],1).astype(np.float32); _,ix,inv=np.unique(np.ascontiguousarray(key).view(np.dtype((np.void,key.dtype.itemsize*key.shape[1]))).ravel(),return_index=True,return_inverse=True); nb=n.encode(); o.write(struct.pack('<B',len(nb))+nb+struct.pack('<II',len(ix),len(inv))); o.write(p[ix].astype('<f4').tobytes()+nn[ix].astype('<f4').tobytes()+c[ix].tobytes()+uv[ix].astype('<f4').tobytes()+inv.astype('<u4').tobytes()); print(n,'köşe',len(ix),'üçgen',len(inv)//3)
if __name__=='__main__': yaz(OUT+'yapilar.bin',objs); print('yerleşim',len(plc),'cami',len(cl))
