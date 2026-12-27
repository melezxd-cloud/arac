# Martı M-20 kokpit içi
from marti import *
K_EKRAN=100
IS=2048; I=np.zeros((IS,IS,4),np.float32); I[...,3]=255; I[...,:3]=120
def ic_kabuk():
    H,W=IS//2,IS; gi=g; P=gi.harita(W,H); X,Y,Z=P[...,0],P[...,1],P[...,2]; A=I[:H]; A[...,:3]=(146,146,144)
    bas(A,(176,175,171),sst(.84,.86,Y)); bas(A,(50,54,62),1-sst(.30,.302,Y)); bas(A,(108,108,108),sst(.300,.303,Y)*(1-sst(.315,.318,Y))); bas(A,(44,46,52),1-sst(-.50,-.498,Y))
    L=lambda d,w=.003,a=.7: bas(A,(30,32,36),cizgi(d,w,.003)*a)
    dr=poly_sdf(Z,Y,[(-.30,-.50),(.70,-.52),(.68,.93),(-.02,.93),(-.36,.52)],.03); L(np.where(np.abs(X)>.4,dr,9),.006,.9)
    ar=poly_sdf(Z,Y,[(.05,.02),(.55,.02),(.55,.10),(.05,.10)],.02); bas(A,(28,30,34),(1-sst(-.002,.002,ar))*(np.abs(X)>.3)); kl=poly_sdf(Z,Y,[(-.12,.20),(.02,.20),(.02,.235),(-.12,.235)],.008); bas(A,(170,174,180),(1-sst(-.001,.002,kl))*(np.abs(X)>.3)); cp=poly_sdf(Z,Y,[(-.10,-.42),(.52,-.42),(.52,-.20),(-.10,-.20)],.02); L(np.where(np.abs(X)>.3,cp,9),.004,.8)
    for z in np.arange(-.75,1.9,.05): bas(A,(120,116,108),((np.abs(Z-z)<.002)&(Y>.90))*.25)
    n=cv2.GaussianBlur(np.random.default_rng(2).normal(size=(H,W)).astype(np.float32),(0,0),1.2); n/=n.std(); A[...,:3]*=(1+.03*n)[...,None]
    gl=np.full(X.shape,9.0); on=poly_sdf(Z,Y,[(-.42,.47),(-.055,.885),(.57,.905),(.60,.45)],.025); arr=poly_sdf(Z,Y,[(.735,.45),(.705,.905),(1.22,.89),(1.60,.62),(1.50,.46)],.025); sd=np.abs(X)>.47; gl=np.where(sd,np.minimum(on,arr),gl); ws=np.maximum(np.maximum(np.abs(X)-.50,-.775-Z),Z+.115); ws=np.maximum(ws,-(Y-.455)); gl=np.where((~sd|(Z<-.40))&(Z<0.05)&(Y>.40),np.minimum(gl,ws),gl); rw=np.maximum(np.maximum(np.abs(X)-.34,1.36-Z),Z-1.92); gl=np.where((np.abs(X)<.40)&(Y>.6)&(Z>1.2),np.minimum(gl,rw),gl)
    bas(A,(26,27,30),1-sst(.018,.022,gl)); A[...,3]=255*np.clip(.5+gl/.036,0,1); I[:H]=A
PW,PH=1.06,.42; y0p=IS//2; PP=IS/PW; hp=int(PH*PP)
def panel():
    im=Image.new('RGB',(IS,hp),(46,48,53)); d=ImageDraw.Draw(im); X=lambda x:(x+PW/2)*PP; Y=lambda y:(PH-y)*PP; fn=lambda s,b=True: ImageFont.truetype(F+('DejaVuSans-Bold.ttf' if b else 'DejaVuSans.ttf'),s)
    def rr(x0,y0,x1,y1,r,f,o=None,w=1): d.rounded_rectangle([X(x0),Y(y1),X(x1),Y(y0)],r*PP,fill=f,outline=o,width=w)
    def cc(x,y,r,f,o=None,w=1): d.ellipse([X(x)-r*PP,Y(y)-r*PP,X(x)+r*PP,Y(y)+r*PP],fill=f,outline=o,width=w)
    def tx(x,y,t,s=15,c=(226,228,232),b=True,a='mm'): d.text((X(x),Y(y)),t,font=fn(s,b),fill=c,anchor=a)
    def vida(x,y): cc(x,y,.0038,(120,124,130),(20,20,22),2); d.line([X(x)-5,Y(y)-3,X(x)+5,Y(y)+3],fill=(30,30,32),width=2)
    rr(-.525,.004,.525,.416,.012,(52,54,60),(28,29,32),4)
    rr(-.50,.010,.115,.395,.008,(44,46,51),(26,27,30),3); rr(.150,.010,.515,.395,.008,(48,50,56),(26,27,30),3)
    for (cx,cy,lb) in((-.300,.262,'ANA GÖSTERGE'),(-.005,.262,'HARİTA')):
        rr(cx-.140,cy-.108,cx+.140,cy+.112,.008,(24,25,28),(12,12,14),4); rr(cx-.108,cy-.079,cx+.108,cy+.083,.002,(4,4,6))
        for i in range(12): rr(cx-.105+i*.0178,cy-.101,cx-.105+i*.0178+.0135,cy-.090,.0015,(62,65,72),(14,14,16),2)
        for sx in(-1,1):
            for j,q in enumerate((.075,.030,-.018,-.062)): cc(cx+sx*.124,cy+q,.0105,(34,36,40),(8,8,10),3); cc(cx+sx*.124,cy+q,.0062,(66,70,78),(20,20,22),2)
        tx(cx,cy+.099,lb,13,(150,156,166))
    for i,(n,x) in enumerate((('HIZ',-.395),('UFUK',-.300),('İRTİFA',-.205))): cc(x,.082,.041,(16,16,18),(80,84,90),5); cc(x,.082,.036,(4,4,6)); tx(x,.134,n,13,(150,156,166)); [vida(x+a*.036,.082+b*.036) for a in(-1,1) for b in(-1,1)]
    # anahtarlar
    sw=[('AKÜ',(190,40,34)),('ALT',(190,40,34)),('YAKIT P.',(226,228,232)),('ÇAKAR',(226,228,232)),('SEYİR',(226,228,232)),('TAKSİ',(226,228,232)),('İNİŞ',(226,228,232)),('PİTO ISI',(226,228,232))]
    for i,(t,c) in enumerate(sw): x=-.130+i*.0305; rr(x-.0105,.052,x+.0105,.094,.003,c if c[1]<100 else (230,231,234),(10,10,12),3); rr(x-.0085,.074,x+.0085,.092,.002,tuple(int(v*.8) for v in (c if c[1]<100 else (230,231,234)))); tx(x,.042,t,10)
    tx(-.022,.105,'ELEKTRİK / IŞIKLAR',11,(150,156,166)); d.line([X(-.14),Y(.111),X(.10),Y(.111)],fill=(90,94,102),width=2)
    cc(-.475,.360,.026,(20,21,24),(10,10,12),4); [d.line([X(-.475)-44,Y(.360)+q,X(-.475)+44,Y(.360)+q],fill=(60,63,70),width=5) for q in(-24,-8,8,24)]; cc(.482,.360,.026,(20,21,24),(10,10,12),4); [d.line([X(.482)-44,Y(.360)+q,X(.482)+44,Y(.360)+q],fill=(60,63,70),width=5) for q in(-24,-8,8,24)]
    rr(.170,.135,.440,.375,.008,(40,42,47),(22,23,26),4); cc(.305,.160,.007,(150,154,160),(20,20,22),2); tx(.305,.340,'Martı M-20',40,(200,206,214)); tx(.305,.308,'TC-MRT',26,(120,190,196))
    for j,t in enumerate(('AZAMİ KALKIŞ 1100 kg','Vr 100   Vx 110   Vy 135 km/s','Vfe 160   Vno 235   Vne 295 km/s','PERDÖVİTES 86 km/s (flap)','AKROBASİ YASAKTIR')): tx(.305,.272-j*.021,t,15,(196,200,206),False)
    for r in range(2):
        for i in range(12): x=.172+i*.0275; y=.100-r*.042; cc(x,y,.0072,(14,14,16),(100,104,112),3); cc(x,y,.0040,(40,42,46)); tx(x,y-.0125,['PFD','MFD','TRİM','FLAP','YKT','SYR','İNŞ','TKS','ÇKR','RAD','TRP','OP'][i] if r==0 else ['ALT','AKÜ','MAR','GÖS','AVY1','AVY2','ISI','FAN','USB','İÇ','DIŞ','STB'][i],9,(190,194,200),False)
    tx(.33,.118,'SİGORTALAR',11,(150,156,166)); cc(-.470,.060,.017,(30,31,34),(110,114,120),4); d.rectangle([X(-.4715),Y(.075),X(-.4685),Y(.045)],fill=(200,204,210)); tx(-.470,.088,'KONTAK',10); [tx(-.470+.026*np.sin(a),.060+.026*np.cos(a),t,9) for a,t in((-1.2,'0'),(-.4,'R'),(.4,'L'),(1.2,'BAŞ'))]
    rr(.020,.012,.090,.036,.003,(36,37,41),(16,16,18),2); tx(.036,.028,'GAZ',10); tx(.073,.028,'KARIŞIM',10,(236,120,108)); [vida(x,y) for x in(-.49,-.15,.105,.16,.505) for y in(.02,.385)]
    a=np.array(im,np.float32); n=np.random.default_rng(3).normal(size=a.shape[:2])*3.0; a+=n[...,None]; I[y0p:y0p+hp,:,:3]=np.clip(a,0,255)
ic_kabuk(); panel(); I[IS-120:,:,:3]=255
uvw=(.5,(IS-60)/IS)
def bz(m):
    for i,u in enumerate(m.u): m.u[i]=np.tile(np.array(uvw),(len(u),1))
    return m
ic={}
m=Mesh(); gk=Govde([(z,w*.968,yb+.018,yt-.018,a,b,c) for z,w,yb,yt,a,b,c in g.t]); gk.ag(m,70,56,(0,0,1,.5),z0=-.84,z1=2.0,flip=True,col=(255,255,255,K_PLASTIK)); ic['kabuk']=m
# gösterge paneli yüzü (hafif geriye yatık), üst siperlik
m=Mesh(); zt,zb=-.655,-.600; y1,y0=.405,-.015; X=np.linspace(-PW/2,PW/2,30); 
P=[];U=[]
for q in(0,1): z=zt if q else zb; P.append([(x,y1 if q else y0,z-.05*(abs(x)/.53)**3) for x in X]); U.append([((x+PW/2)/PW,(y0p+(0 if q else hp))/IS) for x in X])
m.grid(np.array(P),np.array(U),col=(255,255,255,K_PLASTIK),flip=False); ic['panel']=m
m=Mesh(); xs=np.linspace(-.555,.555,36); prof=[(-.86,.405),(-.80,.432),(-.70,.450),(-.60,.452),(-.555,.444),(-.540,.428),(-.545,.410),(-.60,.402),(-.66,.400)]; Pp=np.array([[(x,y-.030*(abs(x)/.555)**3,z-.03*(abs(x)/.555)**2) for x in xs] for z,y in prof]); m.grid(Pp,np.zeros(Pp.shape[:2]+(2,)),col=(26,27,30,K_DERI),flip=True); bz(m); ic['siper']=m
# ekran yüzeyleri: gölgelendirici UV'si gösterge dokusuna (0..1)
def ekran(cx,cy,w,h,uv):
    m=Mesh(); xs=np.linspace(cx-w/2,cx+w/2,9); f=lambda x,y:(x,y0+(y1-y0)*(y/PH),zb+(zt-zb)*(y/PH)+.0022-.05*(abs(x)/.53)**3); P=np.array([[f(x,cy-h/2) for x in xs],[f(x,cy+h/2) for x in xs]]); U=np.array([[(uv[0]+(uv[2]-uv[0])*i/8,uv[3]) for i in range(9)],[(uv[0]+(uv[2]-uv[0])*i/8,uv[1]) for i in range(9)]]); m.grid(P,U,col=(255,255,255,K_EKRAN)); return m
m=Mesh(); [m.add(ekran(cx,.264,.212,.159,uv)) for cx,uv in((-.300,(0,0,.5,.5)),(-.005,(.5,0,1,.5)))]
for i,x in enumerate((-.395,-.300,-.205)): m.add(ekran(x,.082,.072,.072,(i*.25,.5,i*.25+.25,.8333)))
ic['ekranlar']=m
# levye (volan)
def volan():
    m=Mesh(); d=(30,31,34,K_PLASTIK); m.tube((0,0,-.30),(0,0,0),.013,.013,(186,190,196,K_METAL),12); m.box((0,0,.012),(.095,.055,.040),d,bev=.014); 
    for s in(-1,1):
        q=[(s*.03,.0,.012),(s*.085,-.018,.014),(s*.125,-.005,.016),(s*.142,.035,.018),(s*.140,.080,.016),(s*.128,.112,.008)]
        for i,(a,b) in enumerate(zip(q[:-1],q[1:])): m.tube(a,b,.0135+.002*(i>1),.0135+.002*(i>0),d if i<2 else (22,23,25,K_LASTIK),12)
        m.tube(q[-1],(s*.126,.118,.007),.015,.009,(40,42,46,K_PLASTIK),12); m.box((s*.139,.100,.032),(.016,.016,.008),(200,40,36,K_PLASTIK) if s<0 else (60,64,70,K_PLASTIK),bev=.003)
    m.box((0,.004,.033),(.046,.020,.003),(24,164,176,K_PLASTIK)); return bz(m)
for n,x in(('volan_sol',-.275),('volan_sag',.275)): ic[n]=volan()
# gaz ve karışım
for n,c in(('gaz_kolu',(22,23,25,K_PLASTIK)),('karisim_kolu',(196,36,32,K_PLASTIK))): m=Mesh(); m.tube((0,0,-.12),(0,0,0),.0055,.0055,(190,194,200,K_METAL),10); m.lathe([(0,.030),(.014,.029),(.019,.022),(.019,.010),(.012,.001),(0,0)],18,c); ic[n]=bz(m)
m=Mesh(); m.box((0,.015,-.01),(.010,.030,.030),(210,212,216,K_METAL),bev=.003); m.box((0,.018,.016),(.034,.016,.014),(232,233,236,K_PLASTIK),bev=.005); ic['flap_kolu']=bz(m)
# koltuklar, zemin, pedallar, pusula, orta konsol
m=Mesh(); D1=(54,58,68,K_DERI); D2=(170,160,144,K_DERI)
for x in(-.275,.275):
    m.box((x,-.235,.34),(.44,.13,.46),D1,rx(math.radians(-5)),bev=.05); m.box((x,-.225,.33),(.30,.135,.40),D2,rx(math.radians(-5)),bev=.045); m.box((x,.10,.615),(.43,.60,.12),D1,rx(math.radians(13)),bev=.05); m.box((x,.09,.597),(.29,.50,.115),D2,rx(math.radians(13)),bev=.045); m.box((x,.50,.72),(.24,.15,.08),D1,rx(math.radians(10)),bev=.035); m.box((x,-.40,.36),(.36,.20,.36),(30,31,34,K_PLASTIK))
m.box((0,-.20,1.42),(1.0,.14,.44),D1,bev=.05); m.box((0,.10,1.68),(1.0,.52,.13),D1,rx(math.radians(12)),bev=.05); m.box((0,-.52,.45),(1.05,.02,2.6),(38,40,46,K_KUMAS)); m.box((0,-.35,.02),(.13,.34,.55),(46,48,53,K_PLASTIK),bev=.02); m.lathe([(0,-.012),(.055,-.012),(.055,.012),(0,.012)],24,(24,25,28,K_LASTIK),ry(math.pi/2),(0,-.165,.10)); m.box((.0,-.20,-.10),(.10,.006,.10),(70,74,80,K_METAL))
for x in(-.36,-.19,.19,.36): m.box((x,-.40,-.98),(.085,.10,.014),(120,124,130,K_METAL),rx(math.radians(-22)),bev=.005); m.tube((x,-.46,-1.0),(x,-.52,-.93),.008,.008,(150,154,160,K_METAL),6)
m.box((0,.10,-.74),(1.04,.62,.02),(30,31,34,K_PLASTIK)); m.lathe([(0,-.024),(.034,-.022),(.040,-.012),(.040,.016),(.030,.024),(0,.026)],20,(20,21,23,K_PLASTIK),None,(0,.905,-.235)); m.box((0,.955,-.24),(.012,.05,.02),(30,31,34,K_PLASTIK)); m.box((0,.907,-.206),(.050,.022,.004),(214,216,210,K_PLASTIK))
for x in(-.30,.30): m.box((x,.945,-.04),(.30,.006,.12),(44,50,48,K_PLASTIK),rx(math.radians(-14)),bev=.002)
bz(m); ic['doseme']=m
if __name__=='__main__':
    yaz(OUT+'marti_ic.bin',ic); im=np.clip(I,0,255).astype(np.uint8); cv2.imwrite(OUT+'marti_ic.png',im[...,[2,1,0,3]]); cv2.imwrite('/tmp/ic.jpg',im[y0p:y0p+hp][...,[2,1,0]])
