from icort import *
OUT='/home/claude/ucus/models/'; S=1024; I=np.zeros((S,S,4),np.float32); I[...,:3]=255; I[...,3]=255
PW,PH=.66,.40; P=Panel(PW,PH,1024,(40,43,49)); P.rr(-.325,.004,.325,.396,.012,(44,47,53),(24,25,28),3)
P.ekran(-.155,.225,.236,.177,'UÇUŞ',8); P.ekran(.155,.225,.236,.177,'HARİTA',8); P.ekran(0,.052,.092,.092,'MOTOR'); 
for i,t in enumerate(('ANA İKAZ','YANGIN')): P.dugme(-.045+i*.09,.375,t,.060,.024,(120,24,20) if i else (150,96,16),(255,240,220))
for i,t in enumerate(('YAKIT','HİD','ELK','YAĞ','OKS','TAKIM','KAPAK','BUZ')): x=-.275+(i%4)*.034; y=.360-(i//4)*.0; P.dugme(-.290+i*.030 if i<4 else .200+(i-4)*.030,.375,t,.027,.018,(26,27,30),(150,120,50) if i%3 else (80,150,90))
for i,(t,o) in enumerate((('AKÜ',1),('JEN',1),('YKT P',1),('ÇAKAR',1),('FAR',1),('BUZ Ö',0))): P.salter(-.300+i*.034,.072,t,o)
for i,(t,o) in enumerate((('AVY',1),('İFF',1),('OKS',1),('KAB',1),('DUMAN',0),('EĞT',1))): P.salter(.130+i*.034,.072,t,o)
P.tx(-.215,.025,'ELEKTRİK',.007,(140,146,156)); P.tx(.215,.025,'SİSTEM',.007,(140,146,156)); [P.vida(x,y) for x in(-.315,.315) for y in(.014,.386,.2)]; P.tx(0,.128,'Poyraz P-1   TC-PYZ',.009,(170,176,186))
a=P.np(); h=a.shape[0]; I[:h,:,:3]=a; ph=h
# yan konsollar 0.14 x 0.86 m
K=Panel(.86,.14,1024,(38,41,47)); K.rr(-.425,.004,.425,.136,.006,(43,46,52),(24,25,28),2)
for j,x0 in enumerate((-.36,-.20,.12,.28)):
    K.rr(x0-.07,.012,x0+.07,.128,.004,(34,36,41),(18,18,20),2)
    for i in range(4): K.dugme_yuv(x0-.045+i*.030,.096,.009,['SES','PAR','KZN','MOD'][i]) if j%2 else K.salter(x0-.045+i*.030,.094,['1','2','3','4'][i],i%2)
    K.cam(x0,.052,.10,.018,['118.10','121.50','7000','FL 120'][j]); [K.dugme(x0-.045+i*.018,.026,str(i),.015,.012) for i in range(6)]
b=K.np(); hk=b.shape[0]; I[ph:ph+hk,:,:3]=b; top=ph+hk
BZ=(900/S,(S-20)/S); 
def bz(m):
    for i,u in enumerate(m.u): m.u[i]=np.tile(np.array(BZ),(len(u),1))
    return m
ic={}; D=(34,36,41,K_PLASTIK); D2=(46,49,55,K_PLASTIK)
# gösterge paneli z=-2.44 (alt) → -2.52 (üst)
y0,y1,z0,z1=.335,.735,-2.42,-2.53
m=Mesh(); m.quad((-PW/2,y0,z0),(PW/2,y0,z0),(PW/2,y1,z1),(-PW/2,y1,z1),(255,255,255,K_PLASTIK),((0,ph/S),(1,ph/S),(1,0),(0,0))); ic['panel']=m
ey=np.array([0,y1-y0,z1-z0]); ey/=np.linalg.norm(ey); nn=np.cross([1,0,0],ey); L=PH; f=lambda x,y: np.array([x,y0,z0])+ey*y+nn*.003
m=Mesh(); ekr(m,f(-.155,.225),(1,0,0),ey,.236,.177,(0,0,.5,.5)); ekr(m,f(.155,.225),(1,0,0),ey,.236,.177,(.5,0,1,.5)); ekr(m,f(0,.052),(1,0,0),ey,.092,.092,(.75,.5,1,.8333)); ic['ekranlar']=m
m=Mesh(); ekr(m,(0,.93,-2.45),(1,0,0),(0,1,0),.22,.165,(0,.5,.5,1)); ic['hud_isik']=m
# siperlik + HUD gövdesi + cam çerçevesi
m=Mesh(); xs=np.linspace(-.37,.37,25); prof=[(-2.98,.560),(-2.86,.690),(-2.72,.755),(-2.56,.775),(-2.49,.770),(-2.475,.755),(-2.48,.738),(-2.54,.732)]; Q=np.array([[(x*(1-.18*max(0,(-2.56-z)/.42)),y-.10*(abs(x)/.37)**2.4,z-.02*(abs(x)/.37)**2) for x in xs] for z,y in prof]); m.grid(Q,np.zeros(Q.shape[:2]+(2,)),col=(22,23,26,K_DERI),flip=True); m.box((0,.80,-2.56),(.150,.070,.20),D,bev=.012); m.box((0,.838,-2.55),(.085,.008,.09),(10,14,16,K_METAL))
for s in(-1,1): m.tube((s*.106,.79,-2.52),(s*.114,1.012,-2.452),.0045,.0045,(30,32,36,K_METAL),8)
m.tube((-.114,1.012,-2.452),(.114,1.012,-2.452),.0035,.0035,(30,32,36,K_METAL),8); ic['siper']=bz(m)
# tekne: duvarlar, zemin, konsollar, koltuk
m=Mesh(); zs=np.linspace(-3.25,.95,24); W=lambda z: float(np.interp(z,[-3.25,-2.8,-2.1,-1.2,-.3,.45,.95],[.30,.375,.43,.445,.43,.36,.22])); Ys=lambda z: float(np.interp(z,[-3.25,-2.8,-2.1,-1.2,-.3,.45,.95],[.30,.36,.42,.48,.53,.58,.62]))
for s in(-1,1):
    G=np.array([[(s*W(z),Ys(z),z),(s*(W(z)-.03),Ys(z)+.012,z),(s*(W(z)-.055),Ys(z)-.01,z),(s*(W(z)-.06),.10,z),(s*(W(z)-.10),-.34,z)] for z in zs]); m.grid(G,np.zeros(G.shape[:2]+(2,)),col=D2,flip=(s>0))
m.box((0,-.36,-1.6),(.9,.02,2.4),(30,32,36,K_PLASTIK)); m.box((0,.0,-3.0),(.8,.8,.02),(18,19,22,K_PLASTIK)); m.box((0,.12,-2.44),(.62,.44,.03),(28,30,34,K_PLASTIK)); m.box((0,.05,-2.25),(.15,.36,.36),D2,bev=.02)
for s in(-1,1): m.box((s*.30,.03,-1.85),(.155,.36,.98),D2,bev=.01); m.box((s*.13,-.20,-2.42),(.10,.13,.03),(120,124,130,K_METAL),rx(math.radians(-20)),bev=.006)
sr=(44,48,56,K_DERI); m.box((0,-.02,-1.62),(.42,.16,.50),sr,rx(math.radians(-4)),bev=.04); m.box((0,.40,-1.34),(.42,.86,.12),sr,rx(math.radians(15)),bev=.04); m.box((0,.88,-1.22),(.28,.22,.12),(34,36,42,K_DERI),rx(math.radians(15)),bev=.04)
for k in range(5): m.box((0,.10+.0*k,-1.90+.018*k*0),(.085,.018,.012),(228,186,30,K_PLASTIK) if k==0 else (228,186,30,K_PLASTIK),bev=.004)
m.tube((-.045,.085,-1.905),(-.045,.030,-1.895),.008,.008,(228,186,30,K_PLASTIK),8); m.tube((.045,.085,-1.905),(.045,.030,-1.895),.008,.008,(228,186,30,K_PLASTIK),8); m.tube((-.045,.095,-1.905),(.045,.095,-1.905),.011,.011,(30,30,32,K_PLASTIK),10)
m.box((-.405,.50,-2.3),(.02,.05,.10),(200,40,34,K_PLASTIK),bev=.006); ic['doseme']=bz(m)
m=Mesh()
for s in(-1,1):
    u=((0,top/S),(0,ph/S),(1,ph/S),(1,top/S)); a_,b_,c_,d_=(s*.30-.07,.214,-1.42),(s*.30+.07,.214,-1.42),(s*.30+.07,.214,-2.28),(s*.30-.07,.214,-2.28); m.quad(a_,b_,c_,d_,(255,255,255,K_PLASTIK),u)
ic['konsol']=m
m=Mesh(); m.tube((0,0,0),(0,.23,.0),.014,.012,(60,63,70,K_METAL),12); m.tube((0,.22,0),(0,.34,-.012),.021,.024,(24,25,28,K_LASTIK),14); m.box((0,.355,-.014),(.052,.040,.044),(30,31,35,K_PLASTIK),bev=.012); m.lathe([(0,.012),(.007,.010),(.008,0)],10,(206,44,36,K_PLASTIK),rx(-math.pi/2),(-.012,.372,-.010)); m.box((.013,.376,-.012),(.012,.012,.012),(180,184,190,K_PLASTIK),bev=.003); m.lathe([(.060,0),(.045,.03),(.018,.055)],16,(26,27,30,K_DERI),rx(-math.pi/2),(0,-.005,0)); ic['lovye']=bz(m)
m=Mesh(); m.box((0,.045,0),(.030,.10,.060),(40,42,48,K_METAL),bev=.008); m.box((.012,.105,0),(.066,.046,.090),(26,27,31,K_PLASTIK),bev=.014); m.box((.046,.112,-.02),(.006,.014,.018),(206,44,36,K_PLASTIK),bev=.002); m.box((.046,.112,.014),(.006,.012,.012),(180,184,190,K_PLASTIK),bev=.002); ic['gaz_kolu']=bz(m)
m=Mesh(); m.tube((0,0,0),(0,.012,.075),.006,.006,(190,194,200,K_METAL),8); m.lathe([(0,.012),(.020,.010),(.024,0),(.020,-.010),(0,-.012)],18,(214,40,34,K_PLASTIK),None,(0,.014,.088)); ic['takim_kolu']=bz(m)
if __name__=='__main__': yaz(OUT+'poyraz_ic.bin',ic); im=np.clip(I,0,255).astype(np.uint8); cv2.imwrite(OUT+'poyraz_ic.png',im[...,[2,1,0,3]]); cv2.imwrite('/tmp/pic.jpg',im[...,[2,1,0]])
