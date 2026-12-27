# Boğaziçi B-200 — özgün çift motorlu yolcu jeti (dış gövde + boya)
from ucaklib import *
import marti as M
from marti import yazi,bas,koy_yazi,cizgi,poly_sdf,marti_amblem,K_BOYA,K_LASTIK,K_METAL,K_PLASTIK,NAVY,TURK,MERC,BEY
OUT='/home/claude/ucus/models/'
W,H=4096,2048; T=np.zeros((H,W,4),np.float32); T[...,:3]=238; T[...,3]=255
Z0,Z1=-17.9,19.6
g=Govde([(-17.9,.03,-.80,-.70,2,2,.5),(-17.75,.36,-1.10,-.38,2,2,.5),(-17.3,.80,-1.43,.05,2,2,.5),(-16.6,1.22,-1.68,.52,2,2,.5),(-15.7,1.55,-1.84,1.18,2.1,2,.5),(-14.8,1.75,-1.93,1.66,2.1,2,.48),(-13.6,1.90,-1.985,1.93,2.05,2,.5),(-12.0,1.97,-2.0,2.02,2,2,.5),(-9.0,1.98,-2.0,2.04,2,2,.5),(6.5,1.98,-2.0,2.04,2,2,.5),(9.5,1.92,-1.80,2.04,2,2,.5),(12.5,1.62,-1.10,2.02,2,2,.5),(15.5,1.10,-.18,1.92,2,2,.5),(17.6,.62,.55,1.72,2,2,.5),(19.0,.28,1.0,1.50,2,2,.5),(19.6,.10,1.18,1.38,2,2,.5)],Z0,Z1)
def boya_govde():
    h=1024; P=g.harita(W,h); X,Y,Z=P[...,0],P[...,1],P[...,2]; A=T[:h]
    # alt karın gri-lacivert, kuyruğa yükselen dalga
    d=-1.18+.05*np.sin(Z*.16+1)+2.6*sst(6.5,19.0,Z)**1.7; bas(A,NAVY,1-sst(d-.012,d+.012,Y)); bas(A,TURK,sst(d+.05,d+.07,Y)*(1-sst(d+.30,d+.32,Y))); bas(A,MERC,sst(d+.37,d+.385,Y)*(1-sst(d+.45,d+.465,Y)))
    L=lambda q,w=.007,a=.42: bas(A,(96,100,108),cizgi(q,w,.008)*a)
    for z in(-14.9,-12.2,-7.6,-3.0,1.4,6.0,10.4,14.4): L(Z-z)
    for y0 in(-.62,1.62): L(np.where(np.abs(X)>.5,Y-y0,9),.006,.30)
    yan=np.abs(X)>1.0
    # yolcu pencereleri
    for i,z in enumerate(np.arange(-11.6,13.2,.533)):
        if abs(z+12.4)<.7: continue
        yc=.52; q=np.maximum(np.abs(Z-z)-.055,0)**2+np.maximum(np.abs(Y-yc)-.105,0)**2; q=np.sqrt(q); w1=sst(12.6,11.0,z*np.ones_like(Z)) if False else 1.0
        m=yan&(Z<13.0); bas(A,(176,180,186),(1-sst(.105,.120,q))*m); bas(A,(34,38,46),(1-sst(.085,.095,q))*m); A[...,3]=np.where((q<.088)&m,191,A[...,3])
    def kapi(z,y0,y1,w,al=.75): q=poly_sdf(Z,Y,[(z-w,y0),(z+w,y0),(z+w,y1),(z-w,y1)],.10); L(np.where(yan,q,9),.012,al); bas(A,(34,38,46),(1-sst(.07,.08,np.hypot(Z-z,(Y-.58)*.8)))*yan); bas(A,(150,154,160),(poly_sdf(Z,Y,[(z-w*.7,-.02),(z-w*.2,-.02),(z-w*.2,.03),(z-w*.7,.03)],.01)<0)*yan*1.0)
    kapi(-12.75,-.72,1.02,.42); kapi(13.6,-.52,1.05,.40)
    for z in(-1.9,-.85): q=poly_sdf(Z,Y,[(z-.27,.05),(z+.27,.05),(z+.27,.92),(z-.27,.92)],.08); L(np.where(yan,q,9),.010,.7)
    q=poly_sdf(Z,Y,[(-9.6,-1.60),(-7.8,-1.60),(-7.8,-.55),(-9.6,-.55)],.08); L(np.where(X>.6,q,9),.012,.8); q=poly_sdf(Z,Y,[(7.6,-1.45),(9.2,-1.40),(9.2,-.52),(7.6,-.55)],.08); L(np.where(X>.6,q,9),.012,.8)
    # kokpit camları: ön iki, yan ikişer
    gl=np.full(X.shape,9.0); ax=np.abs(X)
    on=np.maximum.reduce([.045-ax,ax-.86-.10*(Y-.75),.56-Y+.10*ax,Y-1.20+.13*ax,Z+15.2]); y1=poly_sdf(Z,Y,[(-15.98,.62),(-15.30,1.17),(-14.98,1.17),(-14.98,.60)],.03); y2=poly_sdf(Z,Y,[(-14.86,.60),(-14.86,1.16),(-14.42,1.10),(-14.20,.66)],.03); y1=np.where(ax>.90,y1,9); y2=np.where(ax>.90,y2,9)
    on=np.where(Z<-15.2,on,9); gl=np.minimum(np.minimum(on,y1),y2); bas(A,(40,42,46),1-sst(.035,.045,gl)); bas(A,(18,22,27),1-sst(-.004,.004,gl)); A[...,3]=np.where(gl<.10,255*np.clip(.5+gl/.16,0,1),A[...,3])
    # yazılar
    m=yazi('Boğaziçi',220,'DejaVuSerif-BoldItalic.ttf'); a=m.shape[1]/m.shape[0]; hh=1.30; lft=X<-.3; rgt=X>.3
    koy_yazi(A,np.where(lft,Z,99),Y,m,-10.6,-10.6+hh*a,.70+.05,.70+.05+hh,NAVY); koy_yazi(A,np.where(rgt,-Z,99),Y,m,10.6-hh*a,10.6,.75,.75+hh,NAVY)
    m=yazi('TC-BGZ',120,'DejaVuSans-Bold.ttf'); a=m.shape[1]/m.shape[0]; hh=.42; koy_yazi(A,np.where(lft,Z,99),Y,m,10.2,10.2+hh*a,.90,.90+hh,NAVY); koy_yazi(A,np.where(rgt,-Z,99),Y,m,-10.2-hh*a,-10.2,.90,.90+hh,NAVY)
    m=yazi('B-200',90,'DejaVuSans-Bold.ttf'); a=m.shape[1]/m.shape[0]; hh=.26; koy_yazi(A,np.where(lft,Z,99),Y,m,14.4,14.4+hh*a,.62,.62+hh,(70,78,92)); koy_yazi(A,np.where(rgt,-Z,99),Y,m,-14.4-hh*a,-14.4,.62,.62+hh,(70,78,92))
    n=cv2.GaussianBlur(np.random.default_rng(1).normal(size=(h//4,W//4)).astype(np.float32),(0,0),5); n=cv2.resize(n/n.std(),(W,h)); A[...,:3]*=(1-.012*np.clip(n,0,2))[...,None]
SPAN=16.6
def boya_kanat():
    for x0,ust in((0,True),(2048,False)):
        w=2048; h=512; S,C=np.meshgrid(((np.arange(w)+.5)/w-.5)*2*SPAN,(np.arange(h)+.5)/h); A=T[1024:1024+h,x0:x0+w]; a=np.abs(S); A[...,:3]=(188,192,198)
        bas(A,(208,211,216),1-sst(.085,.10,C)); ln=lambda d,q,al=.7: bas(A,(70,74,80),(np.abs(d)<q)*al)
        ln(np.where((a>1.9)&(a<16.2),C-.735,9),.006,.95); [ln(np.where(C>.735,a-q,9),.020,.95) for q in(1.95,6.2,12.35,16.2)]; ln(C-.092,.004,.6); [ln(a-q,.012,.35) for q in(3.4,5.0,7.4,9.0,10.6,13.4,15.0)]; ln(C-.40,.003,.3)
        if ust:
            for q0,q1 in((3.2,5.8),(6.6,8.4),(8.5,10.3),(10.4,12.2)): q=poly_sdf(a,C*4,[(q0,2.24),(q1,2.24),(q1,2.86),(q0,2.86)],0); ln(q,.02,.8)
            bas(A,(60,64,70),((a>2.0)&(a<4.6)&(np.abs(C-.52)<.006))*.8); m=yazi('TC-BGZ',150,'DejaVuSans-Bold.ttf'); aa=m.shape[1]/m.shape[0]; hh=.9; koy_yazi(A,S,(1-C)*4.0,m,9.0,9.0+hh*aa,1.35,2.25,NAVY)
        else: m=yazi('TC-BGZ',150,'DejaVuSans-Bold.ttf'); aa=m.shape[1]/m.shape[0]; hh=.9; koy_yazi(A,-S,(1-C)*4.0,m,8.0,8.0+hh*aa,1.5,2.4,NAVY)
        T[1024:1024+h,x0:x0+w]=A
def boya_kuyruk():
    h=256
    for x0 in(0,1024):
        w=1024; S,C=np.meshgrid(((np.arange(w)+.5)/w-.5)*2*6.3,(np.arange(h)+.5)/h); A=T[1536:1536+h,x0:x0+w]; a=np.abs(S); A[...,:3]=(200,204,209); bas(A,(70,74,80),(np.abs(C-.70)<.010)*.9); bas(A,(70,74,80),(np.abs(a-.62)<.02)*.7*(C>.70)); bas(A,(214,217,221),1-sst(.09,.10,C)); T[1536:1536+h,x0:x0+w]=A
    h=512
    for x0,sg in((2048,1),(3072,-1)):
        w=1024; S,C=np.meshgrid((np.arange(w)+.5)/w,(np.arange(h)+.5)/h); A=T[1536:1536+h,x0:x0+w]; A[...,:3]=NAVY; hh=S*6.1; ch=6.0-3.9*S; z=C*ch+S*4.6; w0=.55*np.sin(z*.62+.4)+1.55+z*.10
        bas(A,TURK,sst(w0-.02,w0,hh)*(1-sst(w0+.42,w0+.44,hh))); bas(A,MERC,sst(w0+.56,w0+.58,hh)*(1-sst(w0+.72,w0+.74,hh))); bas(A,(8,20,44),(np.abs(C-.70)<.004)*.9); d=marti_amblem((z-5.15)*sg,hh-4.35,1.05); bas(A,BEY,1-sst(-.012,.012,d)); T[1536:1536+h,x0:x0+w]=A
def boya_motor():
    h=256; w=1024; A=T[1792:1792+h,0:w]; U,V=np.meshgrid((np.arange(w)+.5)/w,(np.arange(h)+.5)/h); A[...,:3]=NAVY; bas(A,(206,210,215),1-sst(.085,.09,V)); bas(A,TURK,sst(.50,.505,V)*(1-sst(.60,.605,V))); bas(A,(70,74,80),(np.abs(V-.32)<.006)*.8+(np.abs(V-.66)<.006)*.8); bas(A,(150,154,160),sst(.90,.91,V))
    m=yazi('Boğaziçi',90,'DejaVuSerif-BoldItalic.ttf'); aa=m.shape[1]/m.shape[0]
    for c in(.25,.75): koy_yazi(A,np.where(np.abs(U-c)<.2,(V-.38)*4.0*(1 if c<.5 else -1),99),(U-c)*6.6*(1 if c>.5 else -1),m,-.62 if c<.5 else -.62,.62,-.62/aa,.62/aa,BEY)
    T[1792:1792+h,0:w]=A; T[1792:,1024:2048,:3]=255; T[1792:,1024:2048,3]=255
boya_govde(); boya_kanat(); boya_kuyruk(); boya_motor()
B0=(1536/W,1920/H)
def beyaz(m):
    for i,u in enumerate(m.u): m.u[i]=np.tile(np.array(B0),(len(u),1))
    return m
parts={}
m=Mesh(); zs=np.concatenate([np.linspace(-17.9,-14.0,34),np.linspace(-13.6,6.5,30),np.linspace(7.2,19.6,24)]); g.ag(m,0,56,(0,0,1,.5),zs=zs); 
o=Mesh(); gi=Govde([(z,max(w-.06,.01),yb+.05,yt-.05,a,b,c) for z,w,yb,yt,a,b,c in g.t if z<-13.0],-17.75,-13.6); gi.ag(o,16,24,(0,0,0,0),col=(16,18,21,K_PLASTIK)); beyaz(o); m.add(o)
b=Mesh(); b.lathe([(0,0),(.10,.02),(.13,.10),(.09,.20),(0,.23)],12,(230,30,26,100),rx(-math.pi/2),(0,2.02,-1.0)); b.lathe([(0,0),(.10,.02),(.13,.10),(.09,.20),(0,.23)],12,(230,30,26,100),rx(math.pi/2),(0,-1.98,2.0)); beyaz(b); m.add(b)
for z,h in((-9.0,.42),(6.0,.42)): b=Mesh(); b.tris([[(0,2.0,z),(0,2.0,z+.42),(0,2.0+h,z+.50)],[(0,2.0,z),(0,2.0+h,z+.50),(0,2.0+h,z+.32)]],col=(236,238,241,K_BOYA)); beyaz(b); m.add(b)
parts['govde']=m
# kanat
ST=[(0,-6.55,-1.42,9.0,2.0,1.10),(1.95,-5.35,-1.34,7.55,2.0,1.05),(6.2,-3.05,-1.02,4.75,1.2,.95),(11.5,-.15,-.52,3.20,.2,.88),(16.2,2.45,-.06,1.80,-1.0,.82),(16.6,2.68,-.02,1.66,-1.0,.80)]
FO=(.018,.42,.125)
def dil(ST,a,b): q=np.array(ST); f=lambda s:tuple([s]+[float(np.interp(s,q[:,0],q[:,i])) for i in range(1,6)]); return [f(a)]+[tuple(r) for r in ST if a<r[0]<b]+[f(b)]
def ucnok(s,c,dy=0): q=np.array(ST); return (s,float(np.interp(s,q[:,0],q[:,2]))+dy,float(np.interp(s,q[:,0],q[:,1])+c*np.interp(s,q[:,0],q[:,3])))
for sd,mir in(('sag',False),('sol',True)):
    sx=1 if not mir else -1; k=.25*sx; uT=(.25,.5,k,.25); uB=(.75,.5,k,.25); us=(0,SPAN); m=Mesh(); kanat(m,ST,uT,uB,FO,0,.735,ns=30,n=20,uvspan=us)
    kanat(m,dil(ST,0,1.93),uT,uB,FO,.735,1,ns=3,n=6,uvspan=us); kanat(m,dil(ST,16.22,16.6),uT,uB,FO,.735,1,ns=3,n=6,uvspan=us)
    # kanatçık (uç)
    WL=[(-.02,2.72,16.58,1.62,0,1),(.50,3.05,16.86,1.34,0,1),(1.5,3.75,17.18,.98,0,.9),(2.35,4.38,17.40,.60,0,.8)]; w=Mesh(); kanat(w,WL,(0,0,0,0),(0,0,0,0),(0,.4,.09),0,1,ns=10,n=14,vert=True,col=(16,40,82,K_BOYA)); beyaz(w); t=Mesh(); kanat(t,[(1.45,3.70,17.165,1.02,0,1.25),(1.75,3.92,17.24,.90,0,1.25)],(0,0,0,0),(0,0,0,0),(0,.4,.09),0,1,ns=3,n=14,vert=True,col=(22,164,176,K_BOYA)); beyaz(t); w.add(t); m.add(w)
    # flap yatakları
    for s in(3.9,8.0,11.0):
        x,y,z=ucnok(s,.55,-.20); q=Govde([(-.2,.01,-.02,.02,2,2,.5),(.3,.13,-.22,.10,2,2,.5),(1.3,.15,-.28,.12,2,2,.5),(2.3,.07,-.12,.06,2,2,.5),(2.75,.01,-.01,.03,2,2,.5)]); b=Mesh(); q.ag(b,12,12,(0,0,0,0),col=(186,190,196,K_BOYA)); beyaz(b); m.add(b,t=(x,y,z))
    b=Mesh(); b.box((16.72,.02,2.95),(.14,.10,.30),((40,230,90) if not mir else (235,40,36))+(100,),bev=.04); b.box((2.45,-1.36,-5.12),(.30,.18,.10),(255,250,235,100),bev=.04); beyaz(b); m.add(b); o=Mesh(); o.add(m,mir=mir); parts['kanat_'+sd]=o
    for ad,a,bb in(('flap1',1.98,6.17),('flap2',6.23,12.30),('aileron',12.38,16.18)):
        m=Mesh(); kanat(m,dil(ST,a,bb),uT,uB,FO,.742,1,ns=8,n=9,uvspan=us); o=Mesh(); o.add(m,mir=mir); parts[ad+'_'+sd]=o
    m=Mesh(); q=np.array(ST); s=np.linspace(6.6,12.2,10); f=lambda i:np.interp(s,q[:,0],q[:,i]); P=[]
    _,yu,_=naca(*FO,n=40); xf=(1-np.cos(np.linspace(0,np.pi,40)))/2
    for c in(.56,.715): yy=np.interp(c,xf,yu)*f(5)*f(3); tw=np.radians(f(4)); zc=(c-.25)*f(3); P.append(np.stack([s,f(2)+yy*np.cos(tw)-zc*np.sin(tw)+.018,f(1)+.25*f(3)+zc*np.cos(tw)+yy*np.sin(tw)],-1))
    P=np.array(P); U=np.stack([np.stack([.25+k*s/SPAN,0*s+.5+.25*c],-1) for c in(.56,.715)],0); m.grid(P,U,flip=True); m.grid(P-np.array([0,.02,0]),U); o=Mesh(); o.add(m,mir=mir); parts['spoyler_'+sd]=o
    # motor
    m=Mesh(); cx,cy,cz=5.75,-2.02,-6.35; pr=[(.90,.22),(.96,.02),(1.03,-.03),(1.10,.10),(1.18,.55),(1.21,1.2),(1.17,2.2),(1.05,3.1),(.93,3.65)]; pr=np.array(pr); z=pr[:,1]; v=(z-z.min())/(z.max()-z.min()); n=36; U=np.stack(np.meshgrid(v,np.linspace(0,1,n+1),indexing='ij'),-1); U=np.stack([U[...,1]*.25,.875+U[...,0]*.125],-1); m.lathe(pr[2:],n,(255,255,255,K_BOYA),None,(cx,cy,cz),uv=U[2:]); a=Mesh(); a.lathe(pr[:3],n,(206,210,215,K_METAL),None,(cx,cy,cz)); a.lathe([(.86,1.15),(.90,.60),(.90,.22)],n,(150,154,160,K_PLASTIK),None,(cx,cy,cz)); a.lathe([(.93,3.65),(.90,3.60),(.86,3.0)],n,(60,62,66,K_METAL),None,(cx,cy,cz)); a.lathe([(.72,2.9),(.70,3.6),(.52,4.35),(.50,4.30),(.48,3.6)],n,(118,112,106,K_METAL),None,(cx,cy,cz)); a.lathe([(.34,3.5),(.30,4.3),(.10,4.95),(0,5.0)],20,(92,86,80,K_METAL),None,(cx,cy,cz)); a.lathe([(0,1.12),(.88,1.12)],n,(10,11,13,K_PLASTIK),None,(cx,cy,cz)); a.lathe([(0,3.2),(.92,3.2)],n,(10,11,13,K_PLASTIK),None,(cx,cy,cz)); beyaz(a); m.add(a)
    q=Govde([(-5.3,.03,-1.05,-.86,2,2,.5),(-4.4,.14,-1.15,-.72,2,2,.5),(-3.0,.17,-1.3,-.86,2,2,.5),(-1.4,.14,-1.35,-1.02,2,2,.5),(-.4,.03,-1.2,-1.1,2,2,.5)]); b=Mesh(); q.ag(b,14,14,(0,0,0,0),col=(200,204,210,K_BOYA)); beyaz(b); m.add(b,t=(cx,0,0)); o=Mesh(); o.add(m,mir=mir); parts['motor_'+sd]=o
    m=Mesh(); m.lathe([(0,-.42),(.06,-.40),(.17,-.20),(.25,.02),(.27,.10)],20,(30,32,36,K_METAL)); 
    for i in range(20):
        a0=2*math.pi*i/20; b=Mesh(); R=np.linspace(.24,.875,6); tw=np.radians(np.linspace(30,62,6)); c=np.linspace(.15,.26,6); P=np.array([[(r*math.cos(t*.0)+0,s*cc*math.sin(tt)*.5,.04+s*cc*math.cos(tt)*.5) for r,tt,cc,t in zip(R,tw,c,R)] for s in(-1,1)]); b.grid(P,np.zeros((2,6,2)),col=(64,68,74,K_METAL)); beyaz(b); m.add(b,rz(a0))
    sp=Mesh(); t=np.linspace(0,1.6*2*math.pi,30); r=np.linspace(.03,.21,30); Zs=-.42+.40*(np.linspace(0,1,30))**1.1; P=np.array([[(rr*math.cos(tt),rr*math.sin(tt),z-.02) for rr,tt,z in zip(r,t,Zs)],[(rr*math.cos(tt+.25),rr*math.sin(tt+.25),z-.02) for rr,tt,z in zip(r,t,Zs)]]); sp.grid(P,np.zeros((2,30,2)),col=(240,242,244,K_BOYA)); m.add(sp); parts['fan_'+sd]=beyaz(m)
# kuyruk
HT=[(.35,13.55,1.02,4.05,-1,1),(1.0,13.95,1.08,3.75,-1,1),(6.1,17.05,1.55,1.45,-1,.9),(6.3,17.25,1.57,1.20,-1,.8)]
for sd,mir in(('sag',False),('sol',True)):
    sx=1 if not mir else -1; k=.125*sx; uT=(.125,.75,k,.125); uB=(.375,.75,k,.125); m=Mesh(); kanat(m,HT,uT,uB,(0,.4,.10),0,.70,ns=12,n=14,uvspan=(0,6.3)); o=Mesh(); o.add(m,mir=mir); parts['stab_'+sd]=o; m=Mesh(); kanat(m,HT,uT,uB,(0,.4,.10),.71,1,ns=12,n=7,uvspan=(0,6.3)); o=Mesh(); o.add(m,mir=mir); parts['elevator_'+sd]=o
VT=[(1.55,11.4,0,6.1,0,1),(2.6,12.35,0,5.35,0,1),(7.55,16.3,0,2.35,0,.95),(7.75,16.55,0,1.95,0,.85)]
m=Mesh(); kanat(m,VT,(.75,.75,.25,.25),(.5,.75,.25,.25),(0,.4,.11),0,.70,ns=16,n=16,vert=True,uvspan=(1.65,7.75)); d=Mesh(); kanat(d,[(1.85,9.0,0,3.4,0,.6),(2.75,12.2,0,.7,0,.7)],(0,0,0,0),(0,0,0,0),(0,.5,.05),0,1,ns=4,n=10,vert=True,col=(16,40,82,K_BOYA)); beyaz(d); m.add(d); parts['dumen_sabit']=m
m=Mesh(); kanat(m,VT,(.75,.75,.25,.25),(.5,.75,.25,.25),(0,.4,.11),.71,1,ns=16,n=8,vert=True,uvspan=(1.65,7.75)); parts['rudder']=m
b=Mesh(); b.box((0,1.28,19.62),(.12,.12,.10),(255,255,255,100),bev=.04); b.tube((0,1.28,19.2),(0,1.28,19.6),.20,.13,(70,66,62,K_METAL),16); parts['ekler']=beyaz(b)
# karın kaplaması
m=Mesh(); q=Govde([(-7.4,.2,-2.02,-1.7,2.4,2.4,.5),(-6.2,1.5,-2.12,-1.0,2.6,2.6,.5),(-3,2.15,-2.22,-.95,3,2.8,.5),(3.4,2.15,-2.22,-.95,3,2.8,.5),(5.4,1.3,-2.05,-1.2,2.6,2.6,.5),(6.8,.2,-1.95,-1.7,2.4,2.4,.5)]); q.ag(m,24,30,(0,0,0,0),col=(22,46,88,K_BOYA)); parts['karin']=beyaz(m)
# iniş takımı (kapalıyken gövdeye katlanır); kendi menteşesinde modellenir
def teker(r,w):
    m=Mesh(); pr=[(r*.46,-w*.38),(r*.56,-w*.46),(r*.82,-w*.5),(r*.96,-w*.36),(r,-w*.15),(r,w*.15),(r*.96,w*.36),(r*.82,w*.5),(r*.56,w*.46),(r*.46,w*.38)]; m.lathe(pr,28,(28,28,30,K_LASTIK),ry(math.pi/2)); 
    for s in(-1,1): m.lathe([(0,s*w*.20),(r*.18,s*w*.22),(r*.38,s*w*.16),(r*.47,s*w*.38)][::s],20,(206,210,215,K_METAL),ry(math.pi/2))
    return beyaz(m)
def cift(r,w,ar): m=Mesh(); t=teker(r,w); [m.add(t,t=(s*ar,0,0)) for s in(-1,1)]; a=Mesh(); a.tube((-ar,0,0),(ar,0,0),.06,.06,(190,194,200,K_METAL),10); m.add(beyaz(a)); return m
parts['teker_on']=cift(.39,.24,.22); parts['teker_sag']=cift(.56,.40,.44); parts['teker_sol']=cift(.56,.40,.44)
m=Mesh(); m.tube((0,0,0),(0,-1.35,0),.10,.09,(232,234,238,K_BOYA),14); m.tube((0,-1.35,0),(0,-1.78,0),.06,.06,(206,210,216,K_METAL),12); m.tube((0,-.15,-.75),(0,-1.1,-.05),.045,.045,(224,227,231,K_BOYA),8); m.box((0,-1.0,-.12),(.30,.12,.08),(255,250,235,100),bev=.03)
for s in(-1,1): m.box((s*.46,.02,-.2),(.03,.66,1.6),(16,40,82,K_BOYA),rz(s*.12))
parts['takim_on']=beyaz(m)
for sd,s in(('sag',1),('sol',-1)):
    m=Mesh(); m.tube((0,.25,0),(0,-1.30,0),.15,.13,(232,234,238,K_BOYA),14); m.tube((0,-1.30,0),(0,-1.72,0),.085,.085,(206,210,216,K_METAL),12); m.tube((-s*1.1,.10,0),(0,-.75,0),.06,.06,(224,227,231,K_BOYA),8); m.tube((0,.1,.7),(0,-.85,.08),.05,.05,(224,227,231,K_BOYA),8); m.box((s*.22,-.62,0),(.04,1.35,.95),(196,200,206,K_BOYA),bev=.01); parts['takim_'+sd]=beyaz(m)
if __name__=='__main__':
    yaz(OUT+'bogazici.bin',parts); im=np.clip(T,0,255).astype(np.uint8); cv2.imwrite(OUT+'bogazici.png',im[...,[2,1,0,3]]); cv2.imwrite('/tmp/bog_doku.jpg',cv2.resize(im[...,[2,1,0]],(2048,1024),interpolation=cv2.INTER_AREA))
