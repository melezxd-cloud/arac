from icort import *
import bogazici as B
OUT='/home/claude/ucus/models/'; S=2048; I=np.zeros((S,S,4),np.float32); I[...,:3]=255; I[...,3]=255
gi=Govde([(z,max(w-.055,.01),yb+.05,yt-.05,a,b,c) for z,w,yb,yt,a,b,c in B.g.t if z<-11],-17.2,-13.62)
def kabuk():
    H,W=1024,S; P=gi.harita(W,H); X,Y,Z=P[...,0],P[...,1],P[...,2]; ax=np.abs(X); A=I[:H]; A[...,:3]=(120,126,134); bas(A,(150,154,160),sst(1.22,1.25,Y)); bas(A,(62,67,76),1-sst(.36,.37,Y)); bas(A,(92,97,106),sst(.37,.375,Y)*(1-sst(.42,.425,Y)))
    L=lambda q,w=.004,a=.6: bas(A,(30,32,36),cizgi(q,w,.004)*a); [L(Z-z) for z in(-14.05,)]; L(np.where(Z>-15.0,Y-1.25,9))
    on=np.maximum.reduce([.045-ax,ax-.86-.10*(Y-.75),.56-Y+.10*ax,Y-1.20+.13*ax,Z+15.2]); y1=poly_sdf(Z,Y,[(-15.98,.62),(-15.30,1.17),(-14.98,1.17),(-14.98,.60)],.03); y2=poly_sdf(Z,Y,[(-14.86,.60),(-14.86,1.16),(-14.42,1.10),(-14.20,.66)],.03); y1=np.where(ax>.90-.06,y1,9); y2=np.where(ax>.84,y2,9); on=np.where(Z<-15.2,on,9); gl=np.minimum(np.minimum(on,y1),y2); bas(A,(28,30,34),1-sst(.045,.055,gl)); A[...,3]=255*np.clip(.5+gl/.05,0,1)
    n=cv2.GaussianBlur(np.random.default_rng(2).normal(size=(H,W)).astype(np.float32),(0,0),1.2); n/=n.std(); A[...,:3]*=(1+.02*n)[...,None]; I[:H]=A
kabuk()
PW,PH=2.10,.44; P=Panel(PW,PH,S,(58,63,72)); P.rr(-1.04,.004,1.04,.436,.014,(64,69,79),(34,36,41),3)
SC=[(-.71,.25,(0,0,.5,.5),'UÇUŞ'),(-.40,.25,(.5,0,1,.5),'SEYRÜSEFER'),(0,.26,(.75,.5,1,.8333),'MOTOR'),(.40,.25,(.5,0,1,.5),'SEYRÜSEFER'),(.71,.25,(0,0,.5,.5),'UÇUŞ')]
for x,y,uv,ad in SC: P.ekran(x,y,.252 if x else .205,.189 if x else .205,ad)
P.ekran(-.185,.300,.085,.085,'YEDEK'); P.rr(.135,.12,.225,.40,.004,(48,52,60),(28,30,34),2); P.cc(.180,.345,.016,(200,40,34),(20,20,22),2); P.tx(.180,.315,'TAKIM',.010); P.d.line([P.X(.180),P.Y(.30),P.X(.180),P.Y(.18)],fill=(20,20,22),width=8); P.tx(.180,.160,'AŞAĞI',.008); P.tx(.180,.380,'YUKARI',.008)
[P.cam(-.185+i*.030-.03,.225,.026,.016,t,(80,220,110)) for i,t in enumerate(('SOL','ÖN','SAĞ'))]
for sx in(-1,1):
    for i,t in enumerate(('PARLK','PANEL','ZEMİN','HARİTA')): P.dugme_yuv(sx*.56-.09+i*.055,.070,.013,t,.0065)
    P.dugme(sx*.915,.330,'ANA İKAZ',.070,.030,(150,96,16),(255,240,220)); P.dugme(sx*.915,.290,'DİKKAT',.070,.030,(120,24,20),(255,230,225)); P.rr(sx*.93-.055,.06,sx*.93+.055,.22,.05,(24,26,30),(14,14,16),3); [P.d.line([P.X(sx*.93-.04),P.Y(.10+q*.02),P.X(sx*.93+.04),P.Y(.10+q*.02)],fill=(54,58,66),width=4) for q in range(5)]
P.tx(0,.105,'Boğaziçi B-200   ·   TC-BGZ',.013,(180,186,196)); [P.vida(x,y) for x in np.linspace(-1.02,1.02,9) for y in(.016,.424)]; a=P.np(2.5); hp=a.shape[0]; y=1024; I[y:y+hp,:,:3]=a; vp=(y/S,(y+hp)/S); y+=hp
G=Panel(1.50,.090,S,(58,63,72)); G.rr(-.745,.002,.745,.088,.004,(64,69,79),(34,36,41),2)
for x,t,v in((-.27,'HIZ','250'),(-.09,'BAŞ','330'),(.09,'İRTİFA','3000'),(.27,'DİKEY','+0000')): G.cam(x,.062,.105,.026,v); G.dugme_yuv(x,.026,.0125); G.tx(x-.045,.026,t,.0085)
for x,t in((-.18,'LOC'),(0,'OP 1'),(.18,'ILS'),(-.36,'OTO GAZ'),(.36,'OP 2')): G.dugme(x,.030,t,.046,.022,(34,36,41),(120,230,150) if t in('OP 1','OTO GAZ') else (226,228,232))
for sx in(-1,1): [G.dugme(sx*(.46+i*.050),.058,t,.044,.018) for i,t in enumerate(('UD','YOL','NOK','ALAN','HVA'))]; G.dugme_yuv(sx*.50,.026,.012,''); G.dugme_yuv(sx*.60,.026,.012,'')
a=G.np(2.5); hg=a.shape[0]; I[y:y+hg,:,:3]=a; vg=(y/S,(y+hg)/S); y+=hg
T=Panel(.42,.62,1024,(58,63,72)); T.rr(-.205,.005,.205,.615,.008,(64,69,79),(34,36,41),3)
for r in range(9):
    yy=.575-r*.066; T.rr(-.195,yy-.028,.195,yy+.030,.004,(50,54,62),(30,32,37),2); T.tx(-.150,yy+.021,['ELEKTRİK','YAKIT','HİDROLİK','KLİMA','BUZ ÖNLEME','BASINÇ','DIŞ IŞIKLAR','İÇ IŞIKLAR','KAYIT'][r],.0075,(180,186,196))
    for i in range(7): x=-.165+i*.055; (T.salter(x,yy+.004,['1','2','3','4','5','6','7'][i],(i+r)%3>0) if r in(4,6,7) else T.dugme(x,yy-.004,['AÇIK','OTO','1','2','X','APU','YDK'][i],.034,.026,(30,32,37),[(110,220,140),(226,228,232),(255,176,60)][(i+r)%3]))
a=T.np(2.5); a=cv2.resize(a,(int((S-y)*.42/.62),S-y),interpolation=cv2.INTER_AREA); wt=a.shape[1]; I[y:S,:wt,:3]=a; ut=(0,wt/S,y/S,1)
O=Panel(.40,.74,900,(58,63,72)); O.rr(-.195,.005,.195,.735,.008,(64,69,79),(34,36,41),3); O.rr(-.185,.50,-.02,.725,.004,(24,26,30),(14,14,16),2); O.rr(.02,.50,.185,.725,.004,(24,26,30),(14,14,16),2)
for i in range(3):
    for j in range(5): [O.dugme(sx*.1025-.056+j*.028,.60-i*.030,'QWERTASDFGZXCVB'[i*5+j],.022,.022) for sx in(-1,1)]
for sx in(-1,1): O.cam(sx*.1025,.675,.140,.062,'IST  35R',(80,220,150))
for i in range(3): O.cam(-.10,.145-i*.040,.100,.022,['118.100','121.500','110.30'][i]); O.cam(.10,.145-i*.040,.100,.022,['120.500','7000','KAPALI'][i]); O.dugme_yuv(-.025,.145-i*.040,.010); O.dugme_yuv(.172,.145-i*.040,.010)
O.tx(.0,.48,'FLAP  0 · 1 · 2 · 3 · TAM',.010); a=O.np(2.5); a=cv2.resize(a,(int((S-y)*.40/.74),S-y),interpolation=cv2.INTER_AREA); wo=a.shape[1]; I[y:S,wt:wt+wo,:3]=a; uo=(wt/S,(wt+wo)/S,y/S,1); BZ=((S-30)/S,(S-30)/S)
def bz(m):
    for i,u in enumerate(m.u): m.u[i]=np.tile(np.array(BZ),(len(u),1))
    return m
ic={}; D=(58,62,70,K_PLASTIK); KO=(30,32,37,K_PLASTIK)
m=Mesh(); gi.ag(m,60,72,(0,0,1,.5),flip=True,col=(255,255,255,K_PLASTIK)); ic['kabuk']=m
y0,y1,z0,z1=.18,.62,-15.22,-15.36; m=Mesh(); yuz(m,(-PW/2,y0,z0),(PW/2,y0,z0),(PW/2,y1,z1),(-PW/2,y1,z1),((0,vp[1]),(1,vp[1]),(1,vp[0]),(0,vp[0])))
yuz(m,(-.75,.640,-15.255),(.75,.640,-15.255),(.75,.728,-15.275),(-.75,.728,-15.275),((0,vg[1]),(1,vg[1]),(1,vg[0]),(0,vg[0])))
yuz(m,(-.21,1.545,-14.05),(.21,1.545,-14.05),(.21,1.44,-14.68),(-.21,1.44,-14.68),((ut[0],ut[3]),(ut[1],ut[3]),(ut[1],ut[2]),(ut[0],ut[2])))
yuz(m,(-.20,.085,-14.36),(.20,.085,-14.36),(.20,.165,-15.10),(-.20,.165,-15.10),((uo[0],uo[3]),(uo[1],uo[3]),(uo[1],uo[2]),(uo[0],uo[2]))); ic['panel']=m
ey=np.array([0,y1-y0,z1-z0]); ey/=np.linalg.norm(ey); nn=np.cross([1,0,0],ey); f=lambda x,y: np.array([x,y0,z0])+ey*y*(np.linalg.norm([y1-y0,z1-z0])/PH)+nn*.004
m=Mesh(); [ekr(m,f(x,y),(1,0,0),ey,.252 if x else .205,.189 if x else .205,uv) for x,y,uv,_ in SC]; ekr(m,f(-.185,.300),(1,0,0),ey,.085,.085,(.25,.5,.5,.8333)); ic['ekranlar']=m
m=Mesh(); xs=np.linspace(-1.12,1.12,41); prof=[(-16.05,.50),(-15.80,.655),(-15.55,.735),(-15.33,.752),(-15.27,.748),(-15.255,.734)]; Q=np.array([[(x*(1-.34*max(0,(-15.4-z)/.65)),y-.10*max(0,abs(x)-.70)**1.2,z+.02) for x in xs] for z,y in prof]); m.grid(Q,np.zeros(Q.shape[:2]+(2,)),col=(26,28,32,K_DERI),flip=True); m.box((0,.632,-15.29),(1.52,.012,.09),(30,32,37,K_PLASTIK)); [m.box((s*.755,.684,-15.29),(.012,.094,.10),(30,32,37,K_PLASTIK)) for s in(-1,1)]; ic['siper']=bz(m)
m=Mesh(); m.box((0,-.02,-14.73),(.42,.20,.80),D,rx(math.radians(6)),bev=.012); m.box((0,-.62,-14.4),(3.4,.04,2.4),(48,52,60,K_KUMAS)); m.box((0,.40,-13.66),(3.4,2.6,.03),(112,118,126,K_PLASTIK)); m.box((.0,.42,-13.68),(.72,1.75,.03),(96,102,110,K_PLASTIK),bev=.02); m.box((0,-.05,-15.32),(2.3,.62,.03),(40,43,50,K_PLASTIK))
for s in(-1,1):
    m.box((s*1.18,.02,-14.75),(.36,.44,1.25),D,bev=.03); m.box((s*1.05,.262,-14.86),(.20,.05,.24),KO,bev=.02)
    x=s*.54; sr=(40,48,66,K_DERI); s2=(66,74,92,K_DERI); m.box((x,-.10,-14.36),(.50,.14,.50),sr,rx(math.radians(-5)),bev=.05); m.box((x,.33,-14.05),(.50,.80,.13),sr,rx(math.radians(12)),bev=.05); m.box((x,.33,-14.07),(.32,.66,.125),s2,rx(math.radians(12)),bev=.045); m.box((x,.82,-13.94),(.28,.18,.10),sr,rx(math.radians(10)),bev=.04); [m.box((x+q*.29,.13,-14.30),(.07,.05,.38),KO,bev=.02) for q in(-1,1)]; m.box((x,-.36,-14.30),(.36,.42,.40),(34,36,42,K_PLASTIK))
    for q in(-.11,.11): m.box((x+q,-.34,-15.16),(.11,.15,.03),(120,124,130,K_METAL),rx(math.radians(-24)),bev=.008)
    m.box((s*.30,1.36,-14.90),(.42,.012,.14),(44,50,58,K_PLASTIK),rx(math.radians(-18)),bev=.003)
m.box((0,1.10,-15.52),(.040,.055,.050),KO,bev=.012); m.box((0,1.10,-15.492),(.030,.022,.004),(214,216,210,K_PLASTIK)); ic['doseme']=bz(m)
for sd,s in(('sol',-1),('sag',1)): m=Mesh(); m.lathe([(.045,0),(.036,.025),(.016,.045)],16,KO,rx(-math.pi/2)); m.tube((0,.03,0),(0,.10,0),.012,.012,(60,63,70,K_METAL),10); m.tube((0,.09,0),(0,.20,-.010),.018,.022,(24,25,28,K_LASTIK),14); m.box((0,.215,-.012),(.050,.042,.046),KO,bev=.012); m.box((-.010,.238,-.012),(.012,.008,.012),(206,44,36,K_PLASTIK),bev=.002); ic['kumanda_'+sd]=bz(m)
for sd,s in(('sol',-1),('sag',1)): m=Mesh(); m.box((0,.060,0),(.018,.14,.045),(180,184,190,K_METAL),bev=.005); m.box((0,.140,0),(.048,.046,.066),(220,223,228,K_PLASTIK),bev=.014); m.box((0,.140,.034),(.022,.012,.004),(206,44,36,K_PLASTIK)); ic['gaz_'+sd]=bz(m)
m=Mesh(); m.box((0,.035,0),(.010,.08,.020),(190,194,200,K_METAL),bev=.002); m.box((0,.080,0),(.040,.016,.028),(228,230,234,K_PLASTIK),bev=.005); ic['flap_kolu']=bz(m)
m=Mesh(); m.box((0,.030,0),(.010,.07,.020),(190,194,200,K_METAL),bev=.002); m.box((0,.070,0),(.024,.022,.040),(64,68,76,K_PLASTIK),bev=.005); ic['spoyler_kolu']=bz(m)
m=Mesh(); m.tube((0,0,0),(0,0,.055),.007,.007,(190,194,200,K_METAL),8); m.lathe([(0,.012),(.020,.011),(.026,0),(.020,-.011),(0,-.012)],18,(226,228,232,K_PLASTIK),ry(math.pi/2),(0,0,.070)); ic['takim_kolu']=bz(m)
if __name__=='__main__': yaz(OUT+'bogazici_ic.bin',ic); im=np.clip(I,0,255).astype(np.uint8); cv2.imwrite(OUT+'bogazici_ic.png',im[...,[2,1,0,3]]); cv2.imwrite('/tmp/bic.jpg',cv2.resize(im[...,[2,1,0]],(1400,1400),interpolation=cv2.INTER_AREA)); print('takım kolu',f(.180,.345),'gaz',(0,.13,-14.8))
