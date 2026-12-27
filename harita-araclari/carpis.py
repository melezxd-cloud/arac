# simge yapılar için çarpışma ızgarası (voksel kabuk)
import numpy as np, struct
f=open('/home/claude/ucus/data/yapilar.bin','rb'); f.read(4); n=struct.unpack('<I',f.read(4))[0]; out=[]
for i in range(n):
    l=f.read(1)[0]; ad=f.read(l).decode(); nv,ni=struct.unpack('<II',f.read(8)); p=np.frombuffer(f.read(nv*12),'<f4').reshape(-1,3).astype(np.float64); f.read(nv*24); ix=np.frombuffer(f.read(ni*4),'<u4').reshape(-1,3)
    if ad.endswith('_u'): continue
    sz=p.max(0)-p.min(0); c=4.0 if sz.max()>280 else (2.0 if sz.max()>60 else 1.0); o=p.min(0)-c*.5; d=(np.ceil((p.max(0)-o)/c)+1).astype(int); V=np.zeros(d,bool)
    T=p[ix]; e=np.maximum(np.linalg.norm(T[:,1]-T[:,0],axis=1),np.maximum(np.linalg.norm(T[:,2]-T[:,0],axis=1),np.linalg.norm(T[:,2]-T[:,1],axis=1))); k=np.clip(np.ceil(e/(c*.5)).astype(int),1,2000)
    for q in np.unique(k):
        t=T[k==q]; a,b=np.meshgrid(np.arange(q+1),np.arange(q+1),indexing='ij'); m=a+b<=q; a=a[m]/q; b=b[m]/q
        for s in range(0,len(t),max(1,int(2e6//len(a)))):
            u=t[s:s+max(1,int(2e6//len(a)))]; P=u[:,None,0]+(u[:,None,1]-u[:,None,0])*a[None,:,None]+(u[:,None,2]-u[:,None,0])*b[None,:,None]; g=np.floor((P.reshape(-1,3)-o)/c).astype(int); V[g[:,0],g[:,1],g[:,2]]=True
    out.append((ad,o,d,c,np.packbits(V.transpose(1,2,0).ravel(),bitorder='little'))); print(ad,d,c,V.sum(),len(out[-1][4]))
with open('/home/claude/ucus/data/carpis.bin','wb') as g:
    g.write(struct.pack('<4sI',b'CRPS',len(out)))
    for ad,o,d,c,b in out: q=ad.encode(); g.write(struct.pack('<B',len(q))+q+struct.pack('<3f3If I',*o,*d,c,len(b))+b.tobytes())
