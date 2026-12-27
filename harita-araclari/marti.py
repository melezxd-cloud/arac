# Martı M-20 — özgün tek motorlu eğitim uçağı (dış gövde + boya)
from ucaklib import *
from PIL import Image, ImageDraw, ImageFont
OUT='/home/claude/ucus/models/'; F='/usr/share/fonts/truetype/dejavu/'
K_BOYA,K_LASTIK,K_METAL,K_PLASTIK,K_DERI,K_KUMAS=255,210,190,170,150,130
TS=2048
T=np.zeros((TS,TS,4),np.float32); T[...,:3]=236; T[...,3]=255
NAVY=np.array([16,40,82.]);TURK=np.array([22,164,176.]);MERC=np.array([240,104,62.]);BEY=np.array([238,239,241.]);KOYU=np.array([34,36,40.])
def yazi(t,h,font='DejaVuSans-BoldOblique.ttf'):
    f=ImageFont.truetype(F+font,h*2); b=f.getbbox(t); im=Image.new('L',(b[2]-b[0]+8,b[3]-b[1]+8),0); ImageDraw.Draw(im).text((4-b[0],4-b[1]),t,font=f,fill=255); return np.array(im,np.float32)/255
def bas(A,c,m): m=np.clip(m,0,1)[...,None]; A[...,:3]=A[...,:3]*(1-m)+np.asarray(c,np.float32)*m
def koy_yazi(A,S,Tt,mask,s0,s1,t0,t1,col):
    """S,Tt düzleminde (s→sağ, t→yukarı) dikdörtgene yazı bas"""
    u=(S-s0)/(s1-s0)*(mask.shape[1]-1); v=(t1-Tt)/(t1-t0)*(mask.shape[0]-1); ok=(u>=0)&(u<=mask.shape[1]-1)&(v>=0)&(v<=mask.shape[0]-1); m=cv2.remap(mask,u.astype(np.float32),v.astype(np.float32),cv2.INTER_LINEAR,borderValue=0)*ok; bas(A,col,m)
def cizgi(d,w,aa=0.004): return 1-sst(w,w+aa,np.abs(d))
def poly_sdf(X,Y,pts,r=0.0):
    p=np.array(pts,float); n=len(p); d=np.full(X.shape,1e9); s=np.ones(X.shape)
    for i in range(n):
        a=p[i];b=p[(i+1)%n]; e=b-a; wx,wy=X-a[0],Y-a[1]; t=np.clip((wx*e[0]+wy*e[1])/(e@e),0,1); d=np.minimum(d,(wx-e[0]*t)**2+(wy-e[1]*t)**2); c1=(a[1]<=Y);c2=(b[1]>Y);c3=(e[0]*wy>e[1]*wx); s=np.where((c1&c2&c3)|(~c1&~c2&~c3),-s,s)
    return s*np.sqrt(d)-r
def marti_amblem(X,Y,s=1.0):
    """özgün süzülen martı işareti: iki kanat yayı"""
    d=np.full(X.shape,1e9)
    for sg in(-1,1):
        x=X*sg/s; y=Y/s; c=np.hypot(x-0.50,y+0.42); arc=np.abs(c-0.60)-0.075*np.clip(1.15-x,0.05,1.2)*np.clip(0.35+x*2.2,0.2,1.0); a=np.maximum(arc,-(y+0.02)); a=np.maximum(a,x-1.04); a=np.maximum(a,-x-0.02); d=np.minimum(d,a)
    return d*s
g=Govde([(-2.02,.34,-.38,.14,2.2,2.2,.5),(-1.93,.46,-.47,.23,2.4,2.4,.5),(-1.6,.54,-.56,.32,2.6,2.6,.48),(-1.1,.575,-.61,.385,2.8,2.8,.48),(-.82,.585,-.625,.43,2.9,2.9,.46),(-.45,.595,-.63,.73,3.0,3.0,.42),(-.08,.60,-.63,.99,3.2,3.0,.40),(.30,.60,-.63,1.045,3.4,3.0,.40),(1.2,.59,-.61,1.04,3.4,2.9,.40),(1.9,.52,-.50,.86,3.0,2.6,.42),(2.6,.42,-.36,.62,2.6,2.4,.45),(3.6,.30,-.20,.46,2.3,2.2,.48),(4.7,.17,-.03,.38,2.1,2.1,.5),(5.35,.07,.08,.34,2,2,.5),(5.5,.02,.15,.29,2,2,.5)])
def boya_govde():
    H,W=TS//2,TS; P=g.harita(W,H); X,Y,Z=P[...,0],P[...,1],P[...,2]; A=T[:H]; 
    yb=-0.36+0.05*sst(-2,-.5,Z)+0.50*sst(1.3,5.0,Z)**1.25; bas(A,NAVY,1-sst(yb-.004,yb+.004,Y)); bas(A,TURK,sst(yb+.018,yb+.026,Y)*(1-sst(yb+.105,yb+.113,Y))); bas(A,MERC,sst(yb+.128,yb+.134,Y)*(1-sst(yb+.150,yb+.156,Y)))
    bas(A,(44,46,50),(1-sst(-.86,-.84,Z))*sst(.20,.215,Y)*(1-sst(.30,.31,np.abs(X))))              # burun parlama önleyici
    L=lambda d,w=.0022,a=.55: bas(A,(70,74,80),cizgi(d,w,.003)*a)
    for z in (-1.12,1.98,2.92,3.95): L(Z-z)
    L(np.where(Z<-1.12,Y-.03,9)); 
    dr=poly_sdf(Z,Y,[(-.30,-.50),(.70,-.52),(.68,.93),(-.02,.93),(-.36,.52)],.03); L(np.where(np.abs(X)>.4,dr,9),.004,.8)
    bas(A,(120,124,130),(np.hypot(Z-.60,Y-.10)<.035)*1.0*(np.abs(X)>.4)); bk=poly_sdf(Z,Y,[(1.42,-.28),(2.0,-.22),(1.98,.28),(1.42,.28)],.02); L(np.where(X<-.3,bk,9),.003,.7)
    for sx in(-1,1): e=np.hypot((X-sx*.205)/.115,(Y-.045)/.085); bas(A,(8,8,9),(1-sst(.96,1.02,e))*(Z<-1.86)); bas(A,(150,154,160),(sst(.98,1.02,e)*(1-sst(1.12,1.16,e)))*(Z<-1.86)*.7)
    e=np.hypot(X/.17,(Y+.30)/.085); bas(A,(8,8,9),(1-sst(.95,1.02,e))*(Z<-1.86))
    for z in np.arange(-1.05,5.2,.115): 
        for y0 in(-.12,.16): bas(A,(196,200,206),(np.hypot(Z-z,Y-y0-.03*Z)<.0045)*.5*(np.abs(X)>.12))
    m=yazi('TC-MRT',90); lft=X<-.05; rgt=X>.05; asp=m.shape[1]/m.shape[0]; h=.24
    koy_yazi(A,np.where(lft,Z,99),Y,m,2.05,2.05+h*asp,.02+.06,.02+.06+h,NAVY*1.0); koy_yazi(A,np.where(rgt,-Z,99),Y,m,-2.05-h*asp,-2.05,.08,.08+h,NAVY)
    m=yazi('Martı',90,'DejaVuSerif-BoldItalic.ttf'); asp=m.shape[1]/m.shape[0]; h=.15; koy_yazi(A,np.where(lft,Z,99),Y,m,-1.78,-1.78+h*asp,.06,.06+h,NAVY); koy_yazi(A,np.where(rgt,-Z,99),Y,m,1.78-h*asp,1.78,.06,.06+h,NAVY)
    m=yazi('M-20',60,'DejaVuSans-Bold.ttf'); asp=m.shape[1]/m.shape[0]; h=.06; koy_yazi(A,np.where(lft,Z,99),Y,m,-1.70,-1.70+h*asp,-.05,.01,TURK); koy_yazi(A,np.where(rgt,-Z,99),Y,m,1.70-h*asp,1.70,-.05,.01,TURK)
    # kir/egzoz
    n=cv2.GaussianBlur(np.random.default_rng(1).normal(size=(H,W)).astype(np.float32),(0,0),9); n/=n.std(); A[...,:3]*=(1-.02*np.clip(n,0,2))[...,None]; bas(A,(60,56,54),np.exp(-((X-.22)/.16)**2)*sst(-1.3,-.9,Z)*(1-sst(-.6,1.6,Z))*(Y<-.45)*.45)
    # camlar
    gl=np.full(X.shape,9.0); on=poly_sdf(Z,Y,[(-.42,.47),(-.055,.885),(.57,.905),(.60,.45)],.025); ar=poly_sdf(Z,Y,[(.735,.45),(.705,.905),(1.22,.89),(1.60,.62),(1.50,.46)],.025); sd=np.abs(X)>.47; gl=np.where(sd,np.minimum(on,ar),gl)
    ws=np.maximum(np.maximum(np.abs(X)-.50,-.775-Z),Z+.115); ws=np.maximum(ws,-(Y-.455)); gl=np.where((~sd|(Z<-.40))&(Z<0.05)&(Y>.40),np.minimum(gl,ws),gl); rw=np.maximum(np.maximum(np.abs(X)-.34,1.36-Z),Z-1.92); gl=np.where((np.abs(X)<.40)&(Y>.6)&(Z>1.2),np.minimum(gl,rw),gl)
    bas(A,(30,31,34),1-sst(.012,.017,gl)); A[...,3]=255*np.clip(.5+gl/.036,0,1); bas(A,(26,32,36),1-sst(-.002,.002,gl)); T[:H]=A
UVW=(0,.5,1,.125)
def boya_kanat():
    for k,(y0,ust) in enumerate(((TS//2,True),(TS//2+TS//8,False))):
        H=TS//8; W=TS; S,C=np.meshgrid(((np.arange(W)+.5)/W-.5)*11.4,(np.arange(H)+.5)/H); A=T[y0:y0+H]; a=np.abs(S)
        bas(A,NAVY,sst(4.72,4.74,a+C*.25)); bas(A,TURK,sst(4.50,4.51,a+C*.25)*(1-sst(4.66,4.67,a+C*.25))); bas(A,MERC,sst(4.42,4.425,a+C*.25)*(1-sst(4.465,4.47,a+C*.25)))
        ln=lambda d,w,al=.7: bas(A,(64,68,74),(np.abs(d)<w)*al)
        ln(np.where((a>.62)&(a<5.02),C-.725,9),.012,.95); [ln(np.where(C>.725,a-q,9),.012,.95) for q in(.62,2.78,5.02)]; [ln(a-q,.004,.35) for q in(1.4,2.1,3.4,4.1)]; ln(C-.25,.004,.35)
        for q in np.arange(.7,5.4,.09): bas(A,(188,192,198),(np.hypot((a-q),(C-.27)*1.4)<.006)*.5)
        if ust: bas(A,(190,196,204),(np.hypot(a-1.7,(C-.35)*1.5)<.055)*1.); bas(A,(150,40,36),(np.hypot(a-1.7,(C-.35)*1.5)<.035)*1.)
        m=yazi('TC-MRT',120); asp=m.shape[1]/m.shape[0]; h=.42
        if ust: koy_yazi(A,S,(1-C)*1.5,m,1.9,1.9+h*asp,.42,.42+h,NAVY)
        else: koy_yazi(A,-S,(1-C)*1.5,m,1.6,1.6+h*asp,.42,.42+h,NAVY)
        T[y0:y0+H]=A
def boya_kuyruk():
    H=TS//16
    for y0 in(int(TS*.75),int(TS*.8125)):
        W=TS//2; S,C=np.meshgrid(((np.arange(W)+.5)/W-.5)*3.5,(np.arange(H)+.5)/H); A=T[y0:y0+H,:W]; a=np.abs(S); bas(A,NAVY,sst(1.42,1.43,a+C*.12)); bas(A,TURK,sst(1.33,1.335,a+C*.12)*(1-sst(1.395,1.40,a+C*.12))); bas(A,(64,68,74),(np.abs(C-.60)<.012)*.9); bas(A,(64,68,74),(np.abs(a-.30)<.006)*.8*(C>.6)); T[y0:y0+H,:W]=A
    H=TS//8; W=TS//4; y0=int(TS*.75)
    for x0,sg in((TS//2,1),(TS*3//4,-1)):
        S,C=np.meshgrid((np.arange(W)+.5)/W,(np.arange(H)+.5)/H); A=T[y0:y0+H,x0:x0+W]; A[...,:3]=NAVY; h=S*1.42+.34; z=C*(1.30-.68*S); w=.18*np.sin(z*3.2+1.0)+.62; bas(A,TURK,sst(w-.01,w,h)*(1-sst(w+.10,w+.11,h))); bas(A,MERC,sst(w+.135,w+.14,h)*(1-sst(w+.165,w+.17,h))); bas(A,(8,20,44),(np.abs(C-.64)<.008)*.9); d=marti_amblem((z-.42)*sg,h-1.12,.22); bas(A,BEY,1-sst(-.004,.004,d)); T[y0:y0+H,x0:x0+W]=A
    T[int(TS*.9375):,:TS//2,:3]=255; T[int(TS*.9375):,:TS//2,3]=255
boya_govde(); boya_kanat(); boya_kuyruk()
W0=(.02,.97)  # beyaz bölge
def beyaz(m):
    for i,u in enumerate(m.u): m.u[i]=np.tile(np.array(W0),(len(u),1))
    return m
parts={}
m=Mesh(); g.ag(m,46,56,(0,0,1,.5),z0=-2.02,z1=-.82); parts['burun']=m
m=Mesh(); g.ag(m,90,56,(0,0,1,.5),z0=-.82,z1=5.5); parts['govde']=m
# pervane göbeği + pala
m=Mesh(); m.lathe([(0,-2.50),(.05,-2.485),(.10,-2.43),(.145,-2.33),(.17,-2.20),(.175,-2.06),(.16,-2.03)],28,(238,240,242,K_METAL)); beyaz(m)
def pala(m,R=.95,n=3,z=-2.15):
    for k in range(n):
        a=2*np.pi*k/n; b=Mesh(); st=[]; kanat(b,[(.14,-.055,0,.10,58,1.6),(.28,-.075,0,.155,44,1.0),(.50,-.08,0,.165,30,.75),(.75,-.07,0,.145,22,.6),(.90,-.055,0,.115,18,.5),(R,-.03,0,.05,16,.45)],(0,0,0,0),(0,0,0,0),(0.04,.4,.14),ns=14,n=9,col=(36,37,40,K_PLASTIK)); beyaz(b); m.add(b,rz(a),(0,0,z))
        t=Mesh(); t.box((R-.045,0,0),(.07,.012,.06),(236,190,40,K_PLASTIK),ry(math.radians(17)) if False else rx(math.radians(-17))); beyaz(t); m.add(t,rz(a),(0,0,z))
pala(m); parts['pervane']=m
m=Mesh(); t=np.linspace(0,2*np.pi,49); P=np.stack([np.stack([0*t,0*t,0*t-2.15],-1),np.stack([.95*np.cos(t),.95*np.sin(t),0*t-2.15],-1)],0); U=np.stack([np.stack([t/(2*np.pi),0*t],-1),np.stack([t/(2*np.pi),0*t+1],-1)],0); m.grid(P,U,N=np.broadcast_to(np.array([0,0,-1.]),P.shape)); parts['pervane_disk']=m
# kanatlar
ST=[(.0,-.33,1.075,1.56,1.5,1.0),(2.75,-.33,1.075+2.75*.030,1.56,1.0,1.0),(4.95,-.17,1.075+4.95*.030,1.20,-1.0,.92),(5.30,-.06,1.255,1.02,-1.2,.85),(5.52,.10,1.345,.80,-1.2,.8),(5.66,.30,1.485,.52,-1.2,.75)]
FO=(.024,.4,.135); FL=lambda a,b,q:(a,b,q,.125)
for sd,mir in(('sag',False),('sol',True)):
    k=.5 if not mir else -.5; uT=(.5,.5,k,.125); uB=(.5,.625,k,.125); us=(0,5.7)
    m=Mesh(); kanat(m,ST,uT,uB,FO,0,.725,ns=34,n=18,uvspan=us); 
    # sabit arka kenar parçaları (kök ve uç)
    def dil(st,a,b): 
        q=np.array(ST); f=lambda s:tuple([s]+[float(np.interp(s,q[:,0],q[:,i])) for i in range(1,6)]); return [f(a)]+[tuple(r) for r in ST if a<r[0]<b]+[f(b)]
    kanat(m,dil(ST,0,.60),uT,uB,FO,.725,1,ns=3,n=8,uvspan=us); kanat(m,dil(ST,5.03,5.66),uT,uB,FO,.725,1,ns=8,n=8,uvspan=us)
    st=Mesh(); st.tube((.57,-.44,.12),(2.62,1.10,.12),.036,.036,(240,241,243,K_BOYA),12); st.p=[p*np.array([1,1,1.0]) for p in st.p]; beyaz(st); m.add(st)
    lt=Mesh(); lt.box((5.60,1.44,.34),(.05,.05,.14),((40,230,90) if not mir else (235,40,36))+(100,),bev=.02); beyaz(lt); m.add(lt)
    o=Mesh(); o.add(m,mir=mir); parts['kanat_'+sd]=o
    for ad,a,b in(('flap',.62,2.76),('aileron',2.80,5.01)):
        m=Mesh(); kanat(m,dil(ST,a,b),uT,uB,FO,.735,1,ns=10,n=9,uvspan=us); o=Mesh(); o.add(m,mir=mir); parts[ad+'_'+sd]=o
# kuyruk
HT=[(0,4.30,.27,1.02,0,1),(1.55,4.52,.27,.74,0,1),(1.72,4.62,.27,.55,0,.9)]
for sd,mir in(('sag',False),('sol',True)):
    k=.25 if not mir else -.25; uT=(.25,.75,k,.0625); uB=(.25,.8125,k,.0625); m=Mesh(); kanat(m,HT,uT,uB,(0,.4,.10),0,.60,ns=12,n=14,uvspan=(0,1.75)); o=Mesh(); o.add(m,mir=mir); parts['stab_'+sd]=o; m=Mesh(); kanat(m,HT,uT,uB,(0,.4,.10),.61,1,ns=12,n=8,uvspan=(0,1.75)); o=Mesh(); o.add(m,mir=mir); parts['elevator_'+sd]=o
VT=[(.30,3.70,0,1.42,0,1),(.62,4.02,0,1.16,0,1),(1.60,4.62,0,.72,0,1),(1.76,4.78,0,.50,0,.9)]
m=Mesh(); kanat(m,VT,(.75,.75,.25,.125),(.5,.75,.25,.125),(0,.4,.10),0,.63,ns=14,n=14,vert=True,uvspan=(.30,1.76)); 
d=Mesh(); d.grid(*[np.array(v) for v in ([[[0,.40,2.75],[.0,.40,2.75]],[[.03,.36,3.95],[0,.66,3.98]]],[[[0,0],[0,0]],[[0,0],[0,0]]])]); d.grid(*[np.array(v) for v in ([[[0,.40,2.75],[.0,.40,2.75]],[[-.03,.36,3.95],[0,.66,3.98]]],[[[0,0],[0,0]],[[0,0],[0,0]]])],flip=True); d.c=[np.tile(np.array([16,40,82,255],np.uint8),(len(c),1)) for c in d.c]; beyaz(d); m.add(d)
b=Mesh(); b.lathe([(0,0),(.03,.01),(.035,.05),(.02,.085),(0,.09)],10,(230,30,26,100),rx(-math.pi/2),(0,1.765,4.98)); beyaz(b); m.add(b); b=Mesh(); b.box((0,.22,5.52),(.05,.05,.05),(255,255,255,100),bev=.02); beyaz(b); m.add(b); parts['dumen_sabit']=m
m=Mesh(); kanat(m,VT,(.75,.75,.25,.125),(.5,.75,.25,.125),(0,.4,.10),.64,1,ns=14,n=8,vert=True,uvspan=(.30,1.76)); parts['rudder']=m
# iniş takımı
def teker(r,w): 
    m=Mesh(); pr=[(r*.45,-w*.38),(r*.55,-w*.46),(r*.80,-w*.5),(r*.95,-w*.36),(r,-w*.15),(r,w*.15),(r*.95,w*.36),(r*.80,w*.5),(r*.55,w*.46),(r*.45,w*.38)]; m.lathe(pr,26,(30,30,32,K_LASTIK),ry(math.pi/2)); m.lathe([(0,-w*.30),(r*.30,-w*.30),(r*.46,-w*.38)],18,(196,200,206,K_METAL),ry(math.pi/2)); m.lathe([(r*.46,w*.38),(r*.30,w*.30),(0,w*.30)],18,(196,200,206,K_METAL),ry(math.pi/2)); return beyaz(m)
for sd,s in(('sag',1),('sol',-1)): parts['teker_'+sd]=teker(.215,.17)
parts['teker_on']=teker(.19,.15)
def pantalon(L=.40,H=.20,W=.125):
    t=Govde([(-L,.01,-.02,.03,2,2,.5),(-L*.8,W*.62,-H*.42,H*.62,2,2.4,.5),(-L*.3,W,-H*.55,H*1.12,2.1,3,.5),(L*.25,W*.95,-H*.50,H*1.10,2.1,3,.5),(L*.9,W*.42,-H*.10,H*.62,2,2.4,.5),(L*1.35,.012,H*.16,H*.30,2,2,.5)]); m=Mesh(); t.ag(m,22,20,(0,0,0,0),col=(244,245,246,K_BOYA)); return beyaz(m)
m=Mesh()
for s in(-1,1):
    pts=[(.44,-.56,.42),(.80,-.80,.44),(1.08,-1.02,.47),(1.20,-1.15,.48)]; [m.tube((s*a[0],a[1],a[2]),(s*b[0],b[1],b[2]),.05-.008*i,.045-.008*i,(238,240,243,K_BOYA),10) for i,(a,b) in enumerate(zip(pts[:-1],pts[1:]))]; m.tube((s*1.16,-1.175,.48),(s*1.34,-1.175,.48),.022,.022,(150,154,160,K_METAL),8); o=pantalon(); m.add(o,t=(s*1.30,-1.13,.48))
beyaz(m); parts['takim_ana']=m
m=Mesh(); m.tube((0,-.45,-1.50),(0,-.86,-1.55),.045,.045,(236,238,241,K_BOYA),12); m.tube((0,-.86,-1.55),(0,-1.02,-1.57),.030,.030,(206,210,216,K_METAL),12); [m.box((s*.105,-1.10,-1.585),(.018,.24,.05),(210,214,220,K_METAL)) for s in(-1,1)]; m.box((0,-.995,-1.575),(.23,.03,.06),(210,214,220,K_METAL)); o=pantalon(.34,.18,.105); m.add(o,t=(0,-1.155,-1.59)); beyaz(m); parts['takim_on']=m
# egzoz, anten, merdiven, pitot, iniş farı
m=Mesh(); m.tube((.22,-.50,-1.05),(.24,-.72,-.92),.032,.032,(92,84,78,K_METAL),12); m.tube((0,1.05,.95),(0,1.38,1.12),.011,.005,(240,240,242,K_BOYA),6); m.box((0,1.09,1.35),(.10,.035,.22),(245,245,247,K_BOYA),bev=.016); m.tube((-1.9,1.02,.02),(-1.9,.93,.02),.012,.012,(200,204,210,K_METAL),8); m.tube((-1.9,.93,.02),(-1.9,.93,-.22),.012,.008,(200,204,210,K_METAL),8); m.box((-.20,-.06,-2.0),(.10,.07,.05),(255,250,235,100),bev=.02)
for s in(-1,1): m.box((s*.66,-.60,.10),(.20,.02,.14),(60,62,66,K_PLASTIK)); m.tube((s*.56,-.52,.10),(s*.62,-.60,.10),.012,.012,(200,204,210,K_METAL),6)
beyaz(m); parts['ekler']=m
if __name__=='__main__':
    yaz(OUT+'marti.bin',parts); im=np.clip(T,0,255).astype(np.uint8); cv2.imwrite(OUT+'marti.png',im[...,[2,1,0,3]]); cv2.imwrite('/tmp/marti_doku.jpg',cv2.resize(im[...,[2,1,0]],(1024,1024),interpolation=cv2.INTER_AREA))
