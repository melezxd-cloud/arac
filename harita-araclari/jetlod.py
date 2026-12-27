# park hâlindeki / uzaktaki yolcu jetleri: sadeleştirilmiş ağ + üç renk şeması
import os; from ucaklib import *
import bogazici as B
from bogazici import g,ST,FO,HT,VT,Govde,K_BOYA,K_METAL,K_PLASTIK,K_LASTIK,beyaz,W,H,T
m=Mesh(); g.ag(m,0,18,(0,0,1,.5),zs=np.array([-17.9,-17.3,-16.4,-15.2,-14.0,-12.0,6.5,10.0,13.0,16.0,19.6]))
o=Mesh(); [o.lathe([(0,-1.0),(1.02,-1.0)],3,(16,18,21,K_PLASTIK))]
for mir in(False,True):
    sx=-1 if mir else 1; q=Mesh(); k=.25*sx; us=(0,16.6); kanat(q,ST,(.25,.5,k,.25),(.75,.5,k,.25),FO,0,1,ns=4,n=7,uvspan=us)
    w=Mesh(); kanat(w,[(-.02,2.72,16.58,1.62,0,1),(2.35,4.38,17.40,.60,0,.8)],(0,0,0,0),(0,0,0,0),(0,.4,.09),0,1,ns=2,n=5,vert=True,col=(16,40,82,K_BOYA)); beyaz(w); q.add(w)
    pr=np.array([(.96,.0),(1.18,.55),(1.17,2.2),(.93,3.65)]); z=pr[:,1]; v=z/3.65; U=np.stack(np.meshgrid(v,np.linspace(0,1,13),indexing='ij'),-1); U=np.stack([U[...,1]*.25,.875+U[...,0]*.125],-1); q.lathe(pr,12,(255,255,255,K_BOYA),None,(5.75,-2.02,-6.35),uv=U); a=Mesh(); a.lathe([(0,.5),(.95,.4)],12,(14,15,17,K_PLASTIK),None,(5.75,-2.02,-6.35)); a.lathe([(.93,3.65),(.5,4.3),(0,4.9)],10,(100,94,90,K_METAL),None,(5.75,-2.02,-6.35)); a.box((5.75,-1.15,-2.9),(.28,.5,4.2),(200,204,210,K_BOYA)); beyaz(a); q.add(a)
    k=.125*sx; kanat(q,HT,(.125,.75,k,.125),(.375,.75,k,.125),(0,.4,.10),0,1,ns=2,n=5,uvspan=(0,6.3)); m.add(q,mir=mir)
kanat(m,VT,(.75,.75,.25,.25),(.5,.75,.25,.25),(0,.4,.11),0,1,ns=3,n=6,vert=True,uvspan=(1.65,7.75))
q=Govde([(-7.4,.2,-2.02,-1.7,2.4,2.4,.5),(-4.5,2.1,-2.2,-.95,2.8,2.8,.5),(3.4,2.15,-2.22,-.95,3,2.8,.5),(6.8,.2,-1.95,-1.7,2.4,2.4,.5)]); a=Mesh(); q.ag(a,6,10,(0,0,0,0),col=(22,46,88,K_BOYA)); beyaz(a); m.add(a)
t=Mesh()
for x,z,r,wd in((0,-13.6,.39,.7),(3.8,1.7,.56,1.2),(-3.8,1.7,.56,1.2)): t.tube((x-wd/2,-3.55+r,z),(x+wd/2,-3.55+r,z),r,r,(28,28,30,K_LASTIK),9); t.tube((x,-3.4,z),(x,-1.4,z),.12,.12,(220,223,228,K_BOYA),5)
beyaz(t); yaz('/home/claude/ucus/models/jetlod.bin',{'jet':m,'teker':t})
im=np.clip(T,0,255).astype(np.uint8); im=cv2.resize(im,(1024,512),interpolation=cv2.INTER_AREA); im[...,3]=np.where(im[...,3]<130,255,im[...,3])
def sema(n,a,b,c):
    x=im.astype(np.float32).copy(); q=x[...,:3]
    nv=np.exp(-((q-B.NAVY)**2).sum(-1)/2600.); tr=np.exp(-((q-B.TURK)**2).sum(-1)/2600.); mr=np.exp(-((q-B.MERC)**2).sum(-1)/2600.)
    for w_,k,(s) in((nv,B.NAVY,a),(tr,B.TURK,b),(mr,B.MERC,c)): q+= (np.array(s,np.float32)-k)*w_[...,None]
    if n>0: q[:256][(slice(None),)][np.abs(np.arange(256)-128)<0]=0; q[52:118,190:380]=q[60,400]; q[128:180,190:380]=q[60,400]    # başlık yazısını kapat
    x[...,:3]=np.clip(q,0,255); cv2.imwrite(f'/home/claude/ucus/models/jetlod{n}.png',x.astype(np.uint8)[...,[2,1,0,3]])
sema(0,B.NAVY,B.TURK,B.MERC); sema(1,(122,24,34),(206,170,86),(236,222,196)); sema(2,(18,84,66),(120,190,130),(244,196,60))
