# L6..L0 karoları: 2.5 m rasterden
import sys; sys.path.insert(0,'/home/claude/work/bake')
import numpy as np, cv2, time
from etc import etc
from pak import *
D='/home/claude/work/data/'; OUT='/home/claude/work/out/'
R=np.load(D+'l6.npy',mmap_mode='r'); have=np.load(D+'have7.npy')>0; W=Writer(OUT+'zemin6.pak'); t=time.time(); cur=None
h6=have.reshape(64,2,64,2).any((1,3)); n=0; nxt=np.zeros((16384,16384,3),np.uint8)
for y in range(64):
    st=np.asarray(R[y*512:y*512+512])
    for x in range(64):
        if h6[y,x]: W.add(key(6,x,y),etc(st[:,x*512:x*512+512])); n+=1
    nxt[y*256:y*256+256]=cv2.resize(st,(16384,256),interpolation=cv2.INTER_AREA)
print('L6',n,round(time.time()-t),'s',flush=True)
L=5; cur=nxt; h=h6
while L>=0:
    k=2**L; h=h.reshape(k,2,k,2).any((1,3)); c=0
    for y in range(k):
        for x in range(k):
            if h[y,x] or L<=4: W.add(key(L,x,y),etc(cur[y*512:y*512+512,x*512:x*512+512])); c+=1
    print('L',L,c,flush=True)
    if L>0: cur=cv2.resize(cur,(cur.shape[1]//2,cur.shape[0]//2),interpolation=cv2.INTER_AREA)
    else: v=cur.copy(); cv2.imwrite('/tmp/l0.jpg',v[...,::-1])
    L-=1
print(W.close(),round(time.time()-t),'s')
