# Poyraz P-1 — özgün tandem jet eğitim uçağı (dış gövde + boya + kanopi)
from ucaklib import *
import marti as M
from marti import yazi,bas,koy_yazi,cizgi,poly_sdf,marti_amblem,K_BOYA,K_LASTIK,K_METAL,K_PLASTIK,K_DERI,NAVY,TURK,MERC,BEY
OUT='/home/claude/ucus/models/'
W,H=2048,2048; T=np.zeros((H,W,4),np.float32); T[...,:3]=236; T[...,3]=255; GRI=np.array([196,202,210.])
Z0,Z1=-6.35,4.95
g=Govde([(-6.35,.012,-.30,-.27,2,2,.5),(-6.1,.10,-.40,-.17,2,2,.5),(-5.5,.24,-.55,-.01,2,2,.5),(-4.7,.36,-.67,.17,2.1,2.1,.5),(-3.9,.43,-.74,.33,2.3,2.2,.5),(-3.1,.47,-.78,.42,2.6,2.3,.5),(-2.0,.50,-.80,.47,2.8,2.5,.5),(-.9,.54,-.80,.52,2.8,2.6,.5),(.3,.60,-.78,.64,2.4,2.6,.5),(1.5,.60,-.72,.62,2.2,2.4,.5),(2.8,.54,-.60,.52,2.1,2.2,.5),(4.0,.44,-.46,.42,2,2,.5),(4.95,.35,-.34,.36,2,2,.5)],Z0,Z1)
def boya_govde():
    h=1024; P=g.harita(W,h); X,Y,Z=P[...,0],P[...,1],P[...,2]; A=T[:h]; A[...,:3]=BEY
    d=-.52+.30*sst(-6.2,-3.0,Z)+.10*np.sin(Z*.8)+1.25*sst(-.5,4.6,Z)**1.4; bas(A,NAVY,1-sst(d-.004,d+.004,Y)); bas(A,TURK,sst(d+.02,d+.026,Y)*(1-sst(d+.115,d+.121,Y))); bas(A,MERC,sst(d+.145,d+.150,Y)*(1-sst(d+.18,d+.185,Y)))
    bas(A,(38,42,48),(1-sst(.17,.18,np.abs(X)))*(Y>0)*(1-sst(-3.62,-3.60,Z)))   # parlama önleyici burun
    L=lambda q,w=.0022,a=.5: bas(A,(70,74,82),cizgi(q,w,.003)*a)
    for z in(-5.45,-4.25,-1.05,.55,1.75,2.9,3.9): L(Z-z)
    for y0 in(-.30,.20): L(np.where(np.abs(X)>.2,Y-y0,9),.002,.35)
    for q in([(-5.2,-.46),(-4.5,-.52),(-4.5,-.16),(-5.2,-.16)],[(-2.3,-.55),(-1.5,-.55),(-1.5,-.20),(-2.3,-.20)],[(1.9,-.30),(2.7,-.25),(2.7,.12),(1.9,.12)]): L(np.where(np.abs(X)>.15,poly_sdf(Z,Y,q,.03),9),.003,.6)
    for z in np.arange(-5.4,4.7,.10): bas(A,(180,184,190),(np.hypot(Z-z,Y+.28)<.0045)*.5*(np.abs(X)>.15))
    lf=X<-.1; rg=X>.1
    m=yazi('Poyraz',150,'DejaVuSans-BoldOblique.ttf'); a=m.shape[1]/m.shape[0]; hh=.20; koy_yazi(A,np.where(lf,Z,99),Y,m,-5.25,-5.25+hh*a,-.13,-.13+hh,NAVY); koy_yazi(A,np.where(rg,-Z,99),Y,m,5.25-hh*a,5.25,-.13,-.13+hh,NAVY)
    m=yazi('TC-PYZ',110,'DejaVuSans-Bold.ttf'); a=m.shape[1]/m.shape[0]; hh=.15; koy_yazi(A,np.where(lf,Z,99),Y,m,3.0,3.0+hh*a,.23,.23+hh,NAVY); koy_yazi(A,np.where(rg,-Z,99),Y,m,-3.0-hh*a,-3.0,.23,.23+hh,NAVY)
    bas(A,(110,112,116),sst(4.55,4.65,Z)*.9); T[:h]=A
SPAN=4.8
def boya_kanat():
    for x0,ust in((0,True),(1024,False)):
        w=1024;h=512; S,C=np.meshgrid(((np.arange(w)+.5)/w-.5)*2*SPAN,(np.arange(h)+.5)/h); A=T[1024:1024+h,x0:x0+w]; a=np.abs(S); A[...,:3]=BEY if ust else NAVY; e=a+C*.55
        if ust: bas(A,NAVY,sst(3.95,3.96,e)); bas(A,TURK,sst(3.55,3.555,e)*(1-sst(3.85,3.855,e))); bas(A,MERC,sst(3.42,3.425,e)*(1-sst(3.49,3.495,e)))
        else: bas(A,TURK,sst(3.55,3.555,e)*(1-sst(3.85,3.855,e))); bas(A,MERC,sst(3.95,3.955,e)*(1-sst(4.02,4.025,e))); bas(A,BEY,sst(1.2,1.21,e)*(1-sst(3.3,3.31,e))*0)
        ln=lambda d,q,al=.7: bas(A,(70,74,82),(np.abs(d)<q)*al); ln(np.where((a>.62)&(a<4.5),C-.745,9),.006,.95); [ln(np.where(C>.745,a-q,9),.010,.95) for q in(.62,2.75,4.5)]; ln(C-.12,.003,.5); [ln(a-q,.004,.35) for q in(1.3,2.1,3.0,3.7)]; ln(C-.45,.003,.3)
        m=yazi('TC-PYZ',150,'DejaVuSans-Bold.ttf'); aa=m.shape[1]/m.shape[0]; hh=.42; koy_yazi(A,S if ust else -S,(1-C)*2.2,m,1.35,1.35+hh*aa,.95,.95+hh,NAVY if ust else BEY); T[1024:1024+h,x0:x0+w]=A
def boya_kuyruk():
    h=256
    for x0 in(0,512):
        w=512; S,C=np.meshgrid(((np.arange(w)+.5)/w-.5)*2*2.3,(np.arange(h)+.5)/h); A=T[1536:1536+h,x0:x0+w]; a=np.abs(S); A[...,:3]=BEY if x0==0 else NAVY; e=a+C*.4; bas(A,NAVY,sst(1.95,1.955,e)); bas(A,TURK,sst(1.68,1.685,e)*(1-sst(1.88,1.885,e))); bas(A,MERC,sst(1.58,1.585,e)*(1-sst(1.63,1.635,e))); T[1536:1536+h,x0:x0+w]=A
    h=512
    for x0,sg in((1024,1),(1536,-1)):
        w=512; S,C=np.meshgrid((np.arange(w)+.5)/w,(np.arange(h)+.5)/h); A=T[1536:1536+h,x0:x0+w]; A[...,:3]=NAVY; hh=S*2.25; z=C*(2.55-1.45*S)+S*1.55; w0=.20*np.sin(z*1.9)+.55+z*.10; bas(A,TURK,sst(w0-.01,w0,hh)*(1-sst(w0+.17,w0+.18,hh))); bas(A,MERC,sst(w0+.225,w0+.235,hh)*(1-sst(w0+.285,w0+.295,hh))); d=marti_amblem((z-1.72)*sg,hh-1.55,.36); bas(A,BEY,1-sst(-.005,.005,d)); bas(A,(8,20,44),(np.abs(C-.72)<.005)*.9); T[1536:1536+h,x0:x0+w]=A
    T[1792:,:1024,:3]=255; T[1792:,:1024,3]=255; T[1792:1920,0:512,3]=0   # kanopi camı (saydam bölge)
boya_govde(); boya_kanat(); boya_kuyruk()
B0=(768/W,1980/H); C0=(256/W,1856/H)
def renk(m,uv=B0):
    for i,u in enumerate(m.u): m.u[i]=np.tile(np.array(uv),(len(u),1))
    return m
parts={}
for ad,z0,z1,nz in(('govde_on',-6.35,-3.25,36),('govde_orta',-3.25,.95,24)): m=Mesh(); g.ag(m,0,56,(0,0,1,.5),zs=np.linspace(z0,z1,nz)); parts[ad]=m
m=Mesh(); g.ag(m,0,56,(0,0,1,.5),zs=np.linspace(.95,4.95,24))
b=Mesh(); b.tube((0,-.285,-6.33),(0,-.285,-6.95),.018,.008,(190,194,200,K_METAL),8); b.lathe([(.35,4.95),(.345,5.12),(.315,5.30),(.30,5.28),(.30,4.9)],36,(92,88,84,K_METAL)); b.lathe([(.30,5.28),(.28,4.4),(0,4.3)],30,(26,24,24,K_PLASTIK)); b.lathe([(0,4.75),(.10,4.8),(.05,5.15),(0,5.2)],16,(70,64,60,K_METAL)); renk(b); m.add(b); parts['govde']=m
# hava alıkları
for sd,s in(('sag',1),('sol',-1)):
    m=Mesh(); st=[(-1.75,.62,.20,-.42,.30),(-1.0,.70,.24,-.45,.34),(.2,.70,.26,-.46,.38),(1.6,.60,.24,-.38,.36),(2.9,.50,.10,-.22,.28)]; z=np.linspace(-1.75,2.9,18); q=np.array(st); f=lambda i:interp([(r[0],r[i]) for r in st],z)[...,0]; cx,wx,y0,y1=f(1),f(2),f(3),f(4); th=np.linspace(0,2*np.pi,29); n=3.2; X=np.sign(np.cos(th))*np.abs(np.cos(th))**(2/n); Yy=np.sign(np.sin(th))*np.abs(np.sin(th))**(2/n); P=np.stack([np.stack([cx[i]+wx[i]*X*1.0,(y0[i]+y1[i])/2+(y1[i]-y0[i])/2*Yy,np.full(29,z[i])-(.18*X*(i==0))],-1) for i in range(18)]); m.grid(P,np.zeros((18,29,2)),col=(238,239,241,K_BOYA),closed=True,flip=False)
    ic=P[:1].copy(); a=np.concatenate([P[:1],P[:1]*[1,1,1]+0],0); ce=P[0].mean(0); r1=ce+(P[0]-ce)*[.86,.90,1]; r2=ce+(P[0]-ce)*[.80,.84,1]+[-.02,0,.9]; m.grid(np.stack([P[0],r1+[0,0,-.0],r2]),np.zeros((3,29,2)),col=(238,239,241,K_BOYA),closed=True,flip=True); m.tris([[r2.mean(0),r2[i],r2[i+1]] for i in range(28)],col=(8,8,9,K_PLASTIK)); 
    if s<0: pass
    o=Mesh(); o.add(renk(m),mir=(s<0)); parts['alik_'+sd]=o
# kanat (ok açılı, alçak-orta)
ST=[(0,-1.75,-.30,3.55,1.0,1.0),(.62,-1.35,-.30,3.15,1.0,1.0),(4.35,1.35,-.42,1.42,-1.5,.85),(4.70,1.72,-.43,1.02,-1.5,.8),(4.80,1.98,-.43,.70,-1.5,.7)]
FO=(.012,.4,.095)
def dil(ST,a,b): q=np.array(ST); f=lambda s:tuple([s]+[float(np.interp(s,q[:,0],q[:,i])) for i in range(1,6)]); return [f(a)]+[tuple(r) for r in ST if a<r[0]<b]+[f(b)]
for sd,mir in(('sag',False),('sol',True)):
    sx=1 if not mir else -1; k=.25*sx; uT=(.25,.5,k,.25); uB=(.75,.5,k,.25); us=(0,SPAN); m=Mesh(); kanat(m,ST,uT,uB,FO,0,.745,ns=26,n=18,uvspan=us); kanat(m,dil(ST,0,.60),uT,uB,FO,.745,1,ns=3,n=6,uvspan=us); kanat(m,dil(ST,4.52,4.80),uT,uB,FO,.745,1,ns=4,n=6,uvspan=us)
    b=Mesh(); b.box((4.80,-.42,2.1),(.05,.06,.26),((40,230,90) if not mir else (235,40,36))+(100,),bev=.02); renk(b); m.add(b); o=Mesh(); o.add(m,mir=mir); parts['kanat_'+sd]=o
    for ad,a,bb in(('flap',.64,2.73),('aileron',2.77,4.48)): m=Mesh(); kanat(m,dil(ST,a,bb),uT,uB,FO,.752,1,ns=8,n=8,uvspan=us); o=Mesh(); o.add(m,mir=mir); parts[ad+'_'+sd]=o
HT=[(.30,3.35,.02,1.65,0,1),(2.15,4.55,-.02,.78,0,.9),(2.3,4.75,-.02,.52,0,.8)]
for sd,mir in(('sag',False),('sol',True)):
    sx=1 if not mir else -1; k=.125*sx; m=Mesh(); kanat(m,HT,(.125,.75,k,.125),(.375,.75,k,.125),(0,.4,.075),0,1,ns=12,n=22,uvspan=(0,2.3)); o=Mesh(); o.add(m,mir=mir); parts['elevator_'+sd]=o
VT=[(.35,2.15,0,2.55,0,1),(2.35,3.70,0,1.12,0,.95),(2.55,3.95,0,.78,0,.8)]
m=Mesh(); kanat(m,VT,(.75,.75,.25,.25),(.5,.75,.25,.25),(0,.4,.08),0,.72,ns=14,n=16,vert=True,uvspan=(.35,2.6)); d=Mesh(); kanat(d,[(.40,.7,0,2.2,0,.5),(.95,2.45,0,.4,0,.6)],(0,0,0,0),(0,0,0,0),(0,.5,.06),0,1,ns=4,n=8,vert=True,col=(16,40,82,K_BOYA)); renk(d); m.add(d); b=Mesh(); b.box((0,2.56,4.40),(.05,.05,.12),(255,255,255,100),bev=.02); b.box((0,-.80,-.2),(.10,.05,.14),(230,30,26,100),bev=.02); renk(b); m.add(b); parts['dumen_sabit']=m
m=Mesh(); kanat(m,VT,(.75,.75,.25,.25),(.5,.75,.25,.25),(0,.4,.08),.73,1,ns=14,n=8,vert=True,uvspan=(.35,2.6)); parts['rudder']=m
# kanopi: cam + çerçeve, içte koltuklar ve pilot
kn=Govde([(-3.62,.02,.33,.36,2,2,.5),(-3.35,.24,.30,.56,2,2,.3),(-2.8,.36,.28,.86,2,2,.3),(-2.1,.41,.30,1.08,2.1,2,.3),(-1.2,.42,.34,1.20,2.1,2,.3),(-.3,.40,.38,1.16,2.1,2,.3),(.45,.32,.44,.98,2,2,.3),(.95,.10,.55,.74,2,2,.3)])
m=Mesh(); kn.ag(m,46,40,(0,0,0,0),col=(255,255,255,K_BOYA)); renk(m,C0); parts['kanopi']=m
m=Mesh(); cr=(40,44,52,K_PLASTIK)
for z0,z1,ek in((-2.78,-2.72,.012),(-1.16,-1.06,.010),(.42,.50,.008)):
    t=Govde([(z,w+ek,yb,yt+ek,a,b,c) for z,w,yb,yt,a,b,c in [tuple([zz]+[float(v) for v in interp(kn.t,np.array([zz]))[0]]) for zz in(z0-.001,z0,z1,z1+.001)]]); t.ag(m,3,40,(0,0,0,0),z0=z0,z1=z1,col=cr)
parts['cerceve']=renk(m)
m=Mesh(); D=(46,50,58,K_DERI)
for z,y in((-1.75,0),(-.25,.13)):
    m.box((0,.18+y,z),(.46,.10,.44),D,bev=.04); m.box((0,.52+y,z+.30),(.44,.78,.14),D,rx(math.radians(14)),bev=.04); m.box((0,.93+y,z+.42),(.28,.20,.12),(34,36,42,K_DERI),rx(math.radians(14)),bev=.04)
    if y==0 or True: # pilot
        m.box((0,.50+y,z+.12),(.36,.46,.24),(60,78,64,150),rx(math.radians(10)),bev=.09); hl=Mesh(); hl.lathe([(0,.15),(.075,.135),(.125,.07),(.135,0),(.12,-.07),(.07,-.12),(0,-.13)],20,(236,238,241,K_BOYA)); m.add(hl,rx(math.radians(90)),(0,.86+y,z+.10)); m.box((0,.86+y,z-.005),(.21,.10,.10),(16,18,22,K_METAL),bev=.045); m.box((0,.775+y,z+.0),(.12,.10,.12),(44,48,54,K_PLASTIK),bev=.04)
        for s in(-1,1): m.tube((s*.19,.62+y,z+.12),(s*.21,.38+y,z-.10),.055,.045,(60,78,64,150),8); m.tube((s*.21,.38+y,z-.10),(s*.07,.34+y,z-.32),.045,.035,(60,78,64,150),8)
m.box((0,.36,-2.62),(.74,.24,.30),(26,28,32,K_PLASTIK),bev=.04); m.box((0,.52,-.92),(.66,.30,.16),(26,28,32,K_PLASTIK),bev=.04); m.box((0,.20,-1.2),(.80,.14,3.2),(38,40,46,K_PLASTIK)); parts['icerik']=renk(m)
def teker(r,w):
    m=Mesh(); pr=[(r*.46,-w*.38),(r*.56,-w*.46),(r*.82,-w*.5),(r*.96,-w*.36),(r,-w*.15),(r,w*.15),(r*.96,w*.36),(r*.82,w*.5),(r*.56,w*.46),(r*.46,w*.38)]; m.lathe(pr,24,(28,28,30,K_LASTIK),ry(math.pi/2))
    for s in(-1,1): m.lathe([(0,s*w*.20),(r*.18,s*w*.22),(r*.38,s*w*.16),(r*.47,s*w*.38)][::s],18,(206,210,215,K_METAL),ry(math.pi/2))
    return renk(m)
parts['teker_on']=teker(.23,.16); parts['teker_sag']=teker(.31,.20); parts['teker_sol']=teker(.31,.20)
m=Mesh(); m.tube((0,0,0),(0,-.62,0),.05,.045,(232,234,238,K_BOYA),12); m.tube((0,-.62,0),(0,-.86,0),.03,.03,(206,210,216,K_METAL),10); [m.box((s*.115,-.80,0),(.02,.22,.05),(210,214,220,K_METAL)) for s in(-1,1)]; m.box((0,-.69,0),(.25,.03,.06),(210,214,220,K_METAL)); m.box((0,-.42,-.07),(.12,.09,.05),(255,250,235,100),bev=.02); [m.box((s*.22,-.05,-.1),(.015,.34,.95),(16,40,82,K_BOYA)) for s in(-1,1)]; parts['takim_on']=renk(m)
for sd,s in(('sag',1),('sol',-1)): m=Mesh(); m.tube((0,.05,0),(0,-.60,0),.06,.05,(232,234,238,K_BOYA),12); m.tube((0,-.60,0),(0,-.86,0),.038,.038,(206,210,216,K_METAL),10); m.tube((0,-.86,0),(s*.12,-.86,0),.035,.035,(206,210,216,K_METAL),8); m.tube((-s*.40,.05,0),(0,-.38,0),.028,.028,(224,227,231,K_BOYA),8); m.box((s*.17,-.30,0),(.015,.62,.50),(16,40,82,K_BOYA)); parts['takim_'+sd]=renk(m)
if __name__=='__main__':
    yaz(OUT+'poyraz.bin',parts); im=np.clip(T,0,255).astype(np.uint8); cv2.imwrite(OUT+'poyraz.png',im[...,[2,1,0,3]])
    q=np.array(ST)
    def nok(s,c): f=lambda i:np.interp(s,q[:,0],q[:,i]); tw=math.radians(f(4)); zc=(c-.25)*f(3); return np.array([s,f(2)-zc*math.sin(tw)+.01*f(3)*.5,f(1)+.25*f(3)+zc*math.cos(tw)])
    for ad,a,b in(('flap',.64,2.73),('aileron',2.77,4.48)): A,B=nok(a,.752),nok(b,.752); d=(B-A)/np.linalg.norm(B-A); print(ad,A.round(3),d.round(4))
