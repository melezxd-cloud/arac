# Yükseklik/normal dokusu, dış dünya, gece ışıkları, ağaç yoğunluğu, çarpışma rasteri
from geo import *
from etc import etc
from pak import *
import ctypes, json, zlib, time, sys, subprocess
OUT='/home/claude/work/out/'; GD='/home/claude/ucus/data/'
what=set(sys.argv[1:]) or {'h','o','l','c'}
hv=np.load(D+'hv20.npy')
def ground(x,y):
    u=(x+HALF)/20; v=(HALF-y)/20; i=np.clip(u.astype(int),0,4095); j=np.clip(v.astype(int),0,4095); fu=np.clip(u-i,0,1); fv=np.clip(v-j,0,1)
    return hv[j,i]*(1-fu)*(1-fv)+hv[j,i+1]*fu*(1-fv)+hv[j+1,i]*(1-fu)*fv+hv[j+1,i+1]*fu*fv
if 'h' in what:
    q=np.clip(np.round(hv[:4096,:4096]*100),0,65535).astype(np.uint16); np.stack([q>>8,q&255],-1).astype(np.uint8).tofile(GD+'yukseklik.bin')
    gy,gx=np.gradient(hv[:4096,:4096],20.0); n=np.stack([np.clip(gx*0.5+0.5,0,1),np.clip(gy*0.5+0.5,0,1)],-1); open(GD+'normal.bin','wb').write(etc((n*255+0.5).astype(np.uint8))); print('yükseklik+normal')
if 'o' in what:
    o=np.load(D+'outer_rgb.npy').astype(np.float32); h=np.load(D+'outer_h.npy'); disp=np.clip(o/10000/0.285,0,1)**(1/1.9); g=disp.mean(-1,keepdims=True); disp=np.clip(g+(disp-g)*1.16,0,1)*np.array([1.02,1,0.985],np.float32); im=disp*255
    import scipy.ndimage as ndi
    sea=h<=0.3; lab,nl=ndi.label(sea); sz=ndi.sum(sea,lab,np.arange(nl+1)); sea=(sz>120)[lab]; sea[(o.sum(-1)<1)]=True
    mx=np.maximum(im[...,0],im[...,1]); im[...,2]=np.minimum(im[...,2],mx+4); dist=cv2.distanceTransform(sea.astype(np.uint8),cv2.DIST_L2,5)*60; s=cv2.GaussianBlur(sea.astype(np.float32),(0,0),0.6)[...,None]; W=np.dstack([np.zeros_like(h),np.exp(-dist/250)*55,np.full_like(h,255)]); im=im*(1-s)+W*s
    open(GD+'dis_renk.bin','wb').write(etc(np.clip(im,0,255).astype(np.uint8))); h=np.where(sea,0,np.maximum(h,1)); h2=cv2.resize(h.astype(np.float32),(2048,2048),interpolation=cv2.INTER_AREA); q=np.clip(np.round(h2*20),0,65535).astype(np.uint16); np.stack([q>>8,q&255],-1).astype(np.uint8).tofile(GD+'dis_yukseklik.bin'); print('dış dünya',h2.max())
if 'l' in what:
    t=time.time(); rng=np.random.default_rng(5)
    G_,A_=load('segment',"class,list_contains(flatten(list_transform(road_flags,x->x.values)),'is_tunnel') as tun,list_min(list_transform(level_rules,x->x.value)) as lv","subtype='road'")
    SP={'motorway':(38,2,13.5),'trunk':(36,2,11.5),'primary':(34,2,10),'secondary':(33,1,9),'tertiary':(33,1,8),'residential':(34,1,6.2),'unclassified':(48,1,6.5),'living_street':(30,1,5.2),'pedestrian':(26,1,6),'service':(52,1,4.4)}
    c_=np.array(A_['class'],dtype=object); bad=np.array([bool(a) or (l is not None and l<0) for a,l in zip(A_['tun'],A_['lv'])]); P_=[];C_=[]
    for k,(sp,sd,w) in SP.items():
        g=G_[(c_==k)&~bad]; L=shapely.length(g); g=g[L>8]; L=L[L>8]; n=np.maximum(1,(L/sp).astype(int)); idx=np.repeat(np.arange(len(g)),n); fr=(np.concatenate([np.arange(m) for m in n])+0.5)/np.repeat(n,n)
        a=shapely.get_coordinates(shapely.line_interpolate_point(g[idx],np.maximum(fr-0.01,0),normalized=True)); b=shapely.get_coordinates(shapely.line_interpolate_point(g[idx],np.minimum(fr+0.01,1),normalized=True)); d=b-a; d/=np.maximum(np.hypot(*d.T),1e-3)[:,None]; nn=np.stack([-d[:,1],d[:,0]],1); c=(a+b)/2
        sod=rng.random(len(g))<(0.30 if k in('motorway','trunk','primary') else 0.55); col=np.where(sod[idx][:,None],np.array([255,176,96]),np.array([255,228,200])); alt=(np.concatenate([np.arange(m) for m in n])%2*2-1)
        for s in ((1,-1) if sd==2 else (0,)): off=(s if s else alt); P_.append(c+nn*(np.asarray(off)*(w/2+0.8)).reshape(-1,1) if s==0 else c+nn*s*(w/2+0.8)); C_.append(np.column_stack([col,np.full(len(c),{'motorway':255,'trunk':240,'primary':225,'secondary':200,'tertiary':180}.get(k,140))]))
    p=np.concatenate(P_); col=np.concatenate(C_).astype(np.uint8); ok=(np.abs(p)<HALF-1).all(1); p=p[ok]; col=col[ok]
    w5=np.load(D+'water5.npy',mmap_mode='r'); sea=np.asarray(w5)[((HALF-p[:,1])/5).astype(int),((p[:,0]+HALF)/5).astype(int)]>0; p=p[~sea]; col=col[~sea]; z=ground(p[:,0],p[:,1])+np.where(col[:,3]>200,11.0,7.5); print('lamba',len(p),round(time.time()-t),'s',flush=True)
    np.savez(D+'lamps.npz',p=p.astype(np.float32),z=z.astype(np.float32),c=col)
    def pack(name,Lv,step,gain):
        S=81920/2**Lv; q=np.arange(len(p)); 
        if step>1: q=q[rng.random(len(q))<1/step]
        tx=((p[q,0]+HALF)/S).astype(int); ty=((HALF-p[q,1])/S).astype(int); k=ty*2**Lv+tx; o=np.argsort(k,kind='stable'); q=q[o]; k=k[o]; u,s=np.unique(k,return_index=True); s=np.append(s,len(q)); W=Writer(OUT+name)
        for i,a in enumerate(u):
            r=q[s[i]:s[i+1]]; X=int(a%2**Lv); Y=int(a//2**Lv); ox=-HALF+(X+.5)*S; oz=-(HALF-(Y+.5)*S)
            for part in range(0,1):
                r=r[:16000]; v=np.stack([p[r,0]-ox,z[r],-p[r,1]-oz],1).astype(np.float32); mn=v.min(0)-0.01; sz=np.maximum(v.max(0)-mn,0.02); qv=np.clip((v-mn)/sz*65535+.5,0,65535).astype(np.uint16); n=len(r); vb=np.zeros((n*4,4),np.uint16); vb[:,:3]=np.repeat(qv,4,0); at=np.zeros((n*4,8),np.uint8); cc=col[r].copy(); cc[:,3]=np.clip(cc[:,3].astype(float)*gain,0,255); at[:,:4]=np.repeat(cc,4,0); at[:,4:]=np.tile(np.array([[0,0],[65535,0],[65535,65535],[0,65535]],np.uint16),(n,1)).view(np.uint8).reshape(-1,4)
                ix=(np.arange(n)[:,None]*4+np.array([0,1,2,0,2,3])).astype(np.uint16).ravel(); W.add(key(Lv,X,Y),struct.pack('<III3f3f',1,n*4,len(ix),*mn,*sz)+vb.tobytes()+at.tobytes()+ix.tobytes())
        print(name,W.close(),flush=True)
    pack('isik0.pak',7,1,1.0); pack('isik1.pak',5,4,1.0)
    # aydınlatma dokusu + ağaç
    open('/tmp/spl.c','w').write('''#include <math.h>
void splat(const float*p,const unsigned char*c,int n,float x0,float y1,float res,int N,float*o){for(int i=0;i<n;i++){float u=(p[2*i]-x0)/res-0.5f,v=(y1-p[2*i+1])/res-0.5f;float s=c[4*i+3]/255.f;float r=(9.f+9.f*s)/res;int R=(int)(r*2.2f)+1;int a=(int)floorf(u),b=(int)floorf(v);for(int y=b-R;y<=b+R+1;y++)for(int x=a-R;x<=a+R+1;x++){if(x<0||y<0||x>=N||y>=N)continue;float d=((x-u)*(x-u)+(y-v)*(y-v))/(r*r);if(d>5)continue;float w=expf(-d)*s;float*q=o+3*(y*N+x);q[0]+=w*c[4*i];q[1]+=w*c[4*i+1];q[2]+=w*c[4*i+2];}}}''')
    subprocess.check_call('gcc -O3 -march=native -ffast-math -shared -fPIC -o /tmp/spl.so /tmp/spl.c -lm',shell=True); L=ctypes.CDLL('/tmp/spl.so'); tr=np.load(D+'tree5.npy',mmap_mode='r'); have=np.load(D+'have7.npy'); W=Writer(OUT+'yardimci.pak'); pf=p.astype(np.float32); tx=((p[:,0]+HALF)/1280).astype(int); ty=((HALF-p[:,1])/1280).astype(int); k=ty*64+tx; o=np.argsort(k,kind='stable'); pf=np.ascontiguousarray(pf[o]); co=np.ascontiguousarray(col[o]); st=np.searchsorted(k[o],np.arange(4097)); PP=lambda a:a.ctypes.data_as(ctypes.c_void_p)
    B=np.load(D+'bld_all.npz'); m=~B['drop']; vol=np.zeros((4096,4096),np.float32); np.add.at(vol,(np.clip(((HALF-B['cy'][m])/20).astype(int),0,4095),np.clip(((B['cx'][m]+HALF)/20).astype(int),0,4095)),np.minimum(B['H'][m]*B['ar'][m],60000)); vol=cv2.GaussianBlur(np.minimum(vol/4000.,3.0),(0,0),1.2); n=0
    for Y in range(64):
        for X in range(64):
            if not have[2*Y:2*Y+2,2*X:2*X+2].any(): continue
            a=np.zeros((256,256,3),np.float32)
            for dy in(-1,0,1):
                for dx in(-1,0,1):
                    i,j=X+dx,Y+dy
                    if 0<=i<64 and 0<=j<64: s,e=st[j*64+i],st[j*64+i+1]; L.splat(PP(pf[s:e]) if e>s else None,PP(co[s:e]) if e>s else None,int(e-s),ctypes.c_float(-HALF+X*1280),ctypes.c_float(HALF-Y*1280),ctypes.c_float(5.0),256,PP(a))
            vv=cv2.resize(vol[Y*64:Y*64+64,X*64:X*64+64],(256,256),interpolation=cv2.INTER_LINEAR)[...,None]; a=a*0.62+vv*np.array([26,18,9],np.float32); a=255*(1-np.exp(-a/210)); rgba=np.dstack([a,np.asarray(tr[Y*256:Y*256+256,X*256:X*256+256]).astype(np.float32)]); W.add(key(6,X,Y),etc(np.clip(rgba,0,255).astype(np.uint8))); n+=1
    print('yardımcı',W.close(),round(time.time()-t),'s',flush=True)
if 'c' in what:
    t=time.time(); B=np.load(D+'bld_all.npz'); ok=np.where(~B['drop'])[0]; ok=ok[np.argsort(B['H'][ok])]; hm=np.zeros((16384,16384),np.uint8); xy,ro,br=B['xy'],B['ro'],B['br']; q=px(xy.astype(np.float64),5.0)
    h=np.clip(np.round((B['zt']-B['z0'])/2),1,255).astype(int)
    for b in ok: r=br[b]; cv2.fillPoly(hm,[q[ro[r]:ro[r+1]]],int(h[b]),cv2.LINE_8,4)
    W=Writer(OUT+'carpisma.pak')
    for Y in range(64):
        for X in range(64):
            a=hm[Y*256:Y*256+256,X*256:X*256+256]
            if a.any(): W.add(key(6,X,Y),zlib.compress(a.tobytes(),6))
    print('çarpışma',W.close(),round(time.time()-t),'s')
