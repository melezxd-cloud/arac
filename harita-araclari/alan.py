# Havalimanları: pist/taksi kaplaması, işaretler, ışıklar, PAPI, park yerleri (OurAirports eşikleri + OSM taksi yolları)
from yapilar import B, yaz, gz, M_TAS
from geo import *
import csv, json, math, struct
from PIL import Image, ImageDraw, ImageFont
import mapbox_earcut as ec
OUT='/home/claude/ucus/data/'; ft=0.3048
FONT='/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf'
ADI={'LTFM':'İstanbul Havalimanı','LTFJ':'Sabiha Gökçen','LTBA':'Atatürk Havalimanı','LTBW':'Hezarfen Havaalanı','LTBX':'Samandıra','LTBP':'Yalova'}
def rakam(txt,h):
    """metni üçgenlere çevir (m, orijin alt orta)"""
    im=Image.new('L',(400,300),0); d=ImageDraw.Draw(im); f=ImageFont.truetype(FONT,200); bb=d.textbbox((0,0),txt,font=f); d.text((200-(bb[0]+bb[2])/2,40),txt,font=f,fill=255); a=np.array(im); ys,xs=np.where(a>128); sc=h/(ys.max()-ys.min()+1); y1=ys.max(); cs,hi=cv2.findContours((a>128).astype(np.uint8),cv2.RETR_CCOMP,cv2.CHAIN_APPROX_TC89_L1); T=[]
    for i,c in enumerate(cs):
        if hi[0][i][3]!=-1 or len(c)<3: continue
        r=[c[:,0].astype(float)]; k=hi[0][i][2]
        while k!=-1: 
            if len(cs[k])>=3: r.append(cs[k][:,0].astype(float))
            k=hi[0][k][0]
        v=np.concatenate(r); idx=ec.triangulate_float64(v,np.cumsum([len(q) for q in r]).astype(np.uint32)); q=v[idx].copy(); q[:,0]=(q[:,0]-200)*sc*0.82; q[:,1]=(y1-q[:,1])*sc; T.append(q.reshape(-1,3,2))
    return np.concatenate(T)
W_=(232,232,228); Y_=(226,178,40); AS=(74,74,77); CN=(150,148,142)
objs={}; J=[]; LI={}
tg,ta=load('infrastructure','class',"class in ('taxiway') and ST_GeometryType(geometry)='LINESTRING'"); ggp,_=load('infrastructure','class',"class='airport_gate' and ST_GeometryType(geometry)='POINT'")
tr=shapely.STRtree(tg)
R={}
for r in csv.DictReader(open(D+'oa_runways.csv')):
    if r['airport_ident'] in ADI and r['closed']=='0' and r['le_latitude_deg'] and r['he_latitude_deg']: R.setdefault(r['airport_ident'],[]).append(r)
def seg(b,P0,P1,w,z,col,layer,step=20.0,u0=0):
    """iki nokta arası araziye oturan şerit"""
    P0,P1=np.array(P0,float),np.array(P1,float); L=np.linalg.norm(P1-P0); 
    if L<0.05: return
    d=(P1-P0)/L; n=np.array([-d[1],d[0]]); k=max(1,int(math.ceil(L/step))); nw=max(1,int(math.ceil(w/20))); s=np.linspace(0,L,k+1); t=np.linspace(-w/2,w/2,nw+1)
    G=np.array([[(*(P0+d*a+n*q),) for q in t] for a in s]); H=np.array([[gz(x,y) for x,y in row] for row in G])+z; V=np.stack([G[...,0],H,-G[...,1]],-1); U=np.stack(np.meshgrid(s+u0,t,indexing='ij'),-1)
    A=V[:-1,:-1];Bv=V[1:,:-1];C=V[1:,1:];Dv=V[:-1,1:]; tri=np.concatenate([np.stack([A,Dv,C],2).reshape(-1,3,3),np.stack([A,C,Bv],2).reshape(-1,3,3)]); ua=np.concatenate([np.stack([U[:-1,:-1],U[:-1,1:],U[1:,1:]],2).reshape(-1,3,2),np.stack([U[:-1,:-1],U[1:,1:],U[1:,:-1]],2).reshape(-1,3,2)])
    N=np.zeros_like(tri); N[...,1]=1; b.tri(tri,col,layer,N,ua)
class Isik:
    def __init__(s): s.v=[]
    def add(s,x,y,h,col,size=1.0,typ=0,dr=(0,0)): s.v.append((x,gz(x,y)+h,-y,*col,size,typ,dr[0],-dr[1]))
for ap,rows in R.items():
    b=B(); L_=Isik(); pist=[]; done=set()
    for r in rows:
        a=np.array(ll2xy(float(r['le_longitude_deg']),float(r['le_latitude_deg']))); e=np.array(ll2xy(float(r['he_longitude_deg']),float(r['he_latitude_deg']))); w=max(18.0,float(r['width_ft'] or 100)*ft); L=np.linalg.norm(e-a); d=(e-a)/L; n=np.array([-d[1],d[0]]); hd=math.degrees(math.atan2(d[0],d[1]))%360
        seg(b,a-d*(60 if L>1500 else 8),e+d*(60 if L>1500 else 8),w+(15 if L>1500 else 2),0.04,(88,88,90),1,25); seg(b,a,e,w,0.06,AS,2,25)
        big=L>1500; dl=float(r['le_displaced_threshold_ft'] or 0)*ft; dh=float(r['he_displaced_threshold_ft'] or 0)*ft
        for s in(-1,1): seg(b,a+n*s*(w/2-0.9),e+n*s*(w/2-0.9),0.9 if big else 0.4,0.07,W_,4,60)
        for (p,dd,nm,disp) in((a,d,r['le_ident'],dl),(e,-d,r['he_ident'],dh)):
            nn=np.array([-dd[1],dd[0]]); t0=p+dd*disp; nk=max(4,int(w/ (3.6 if big else 2.4))//2*2); ln=30 if big else 10
            for i in range(nk): q=(i-(nk-1)/2)*(w-3)/nk; q+=1.2*np.sign(q) if big else 0; seg(b,t0+dd*6+nn*q,t0+dd*(6+ln)+nn*q,(w-3)/nk*0.55,0.08,W_,5,40)
            y=6+ln+12; let=''.join(c for c in nm if c.isalpha()); num=''.join(c for c in nm if c.isdigit()); hh=9.0 if big else 5.0
            for txt in ([let] if let else [])+[num]:
                T=rakam(txt,hh*1.35 if big else hh); V=[]; 
                for tr3 in T:
                    q=[t0+dd*(y+v[1])-nn*(-v[0])*-1 for v in tr3]; V.append([(c[0],gz(*c)+0.08,-c[1]) for c in q])
                V=np.array(V); cr=np.cross(V[:,1]-V[:,0],V[:,2]-V[:,0])[:,1]; V[cr>0]=V[cr>0][:,::-1]; N=np.zeros_like(V); N[...,1]=1; b.tri(V,W_,5,N); y+=(hh*1.35 if big else hh)+(8 if big else 4)
            if big:
                for q in(-1,1): seg(b,t0+dd*400+nn*q*(w*0.20+3),t0+dd*450+nn*q*(w*0.20+3),7.5,0.08,W_,5,40)
                for k,(z,m) in enumerate(((150,3),(300,3),(600,2),(750,1),(900,1))):
                    if z<L/2-300:
                        for q in(-1,1):
                            for i in range(m): seg(b,t0+dd*z+nn*q*(w*0.16+4+i*3.2),t0+dd*(z+22.5)+nn*q*(w*0.16+4+i*3.2),1.8,0.08,W_,5,40)
                seg(b,t0+dd*160,t0+dd*820,w*0.34,0.065,(46,46,48),3,30)
                if disp>40:
                    for k in range(int(disp//60)): seg(b,p+dd*(k*60+8),p+dd*(k*60+38),0.9,0.08,W_,5,40)
            # ışıklar
            ni=int(L//(60 if big else 40))
            for i in range(0,int(w//3)+1): c=t0-dd*1.0+nn*(-w/2+i*w/int(w//3)); L_.add(*c,0.3,(60,255,110),1.0,1,dd); c2=p-dd*0.5+nn*(-w/2+i*w/int(w//3)); L_.add(*c2,0.3,(255,40,30),0.9,1,-dd)
            if big:
                for i in range(1,31): 
                    c=t0-dd*30*i; 
                    if gz(*c)<0.3 and i>20: break
                    for q in(-1.5,0,1.5) if i%5 else (-13,-10.4,-7.8,-5.2,-2.6,0,2.6,5.2,7.8,10.4,13): L_.add(*(c+nn*q),1.2+max(0,gz(*t0)-gz(*c))*0.9,(255,240,214),1.25,1,dd)
                c=t0+dd*400; 
                for i in range(4): L_.add(*(c+nn*(w/2+15+i*9)),0.8,(255,255,255),1.8,2+i,dd)
            pist.append(dict(ad=nm,x=round(float(t0[0]),2),z=round(float(-t0[1]),2),y=round(gz(*t0),2),bas=round(math.degrees(math.atan2(dd[0],dd[1]))%360,2),boy=round(L-disp),en=round(w,1),dx=round(float(dd[0]),6),dz=round(float(-dd[1]),6),ils=bool(big and ap in('LTFM','LTFJ','LTBA'))))
        k=int(L//50)
        for i in range(k): seg(b,a+d*(i*50+10+ (60 if big else 20)),a+d*(i*50+40+(60 if big else 20)),0.9 if big else 0.4,0.08,W_,5,40) if (60 if big else 20)+i*50+40<L-60 else None
        for i in range(ni+1):
            for s in(-1,1): c=a+d*(L*i/ni)+n*s*(w/2+1.5); L_.add(*c,0.4,(255,236,200) if 600<L*i/ni<L-600 or L<1500 else (255,214,120),1.05)
        if big:
            for i in range(int(L//30)): L_.add(*(a+d*(i*30+15)),0.05,(255,250,235),0.55)
    # taksi yolları
    ctr=np.mean([[p['x'],-p['z']] for p in pist],0); q=tr.query(shapely.box(ctr[0]-4500,ctr[1]-4500,ctr[0]+4500,ctr[1]+4500)); nt=0
    for i in q:
        g=tg[i]; c=shapely.get_coordinates(g); 
        if len(c)<2: continue
        on=False
        for p0,p1 in zip(c[:-1],c[1:]): seg(b,p0,p1,23.0 if ap in('LTFM','LTFJ','LTBA') else 12.0,0.02,CN,0,40); seg(b,p0,p1,0.32,0.09,Y_,6,40)
        nt+=1; Lg=g.length
        for s in np.arange(10,Lg,30.0): m=shapely.get_coordinates(shapely.line_interpolate_point(g,s))[0]; L_.add(*m,0.05,(70,255,130),0.5)
    objs[ap]=b
    # park yerleri: kapılar
    gp=shapely.get_coordinates(ggp); gp=gp[(np.abs(gp-ctr)<4500).all(1)] if len(gp) else gp
    park=[]
    tl=[tg[i] for i in q]; 
    for g in gp:
        if not tl: break
        dist=[t.distance(shapely.Point(g)) for t in tl]; t=tl[int(np.argmin(dist))]; c=shapely.get_coordinates(t); en=c[-1] if np.hypot(*(c[-1]-g))<np.hypot(*(c[0]-g)) else c[0]; pv=c[-2] if (en==c[-1]).all() else c[1]; dv=en-pv; h=math.degrees(math.atan2(dv[0],dv[1]))%360; park.append([round(float(en[0]),1),round(float(-en[1]),1),round(h,1)])
    J.append(dict(kod=ap,ad=ADI[ap],pist=pist,park=park,y=pist[0]['y'],x=round(float(ctr[0])),z=round(float(-ctr[1])))); LI[ap]=L_.v; print(ap,'pist',[(p['ad'],p['bas'],p['boy']) for p in pist],'taksi',nt,'ışık',len(L_.v),'park',len(park))
def sirala(b):
    p,n,c,u=b.out(); k=c[::3,3]; o=np.argsort(k,kind='stable'); f=lambda a:a.reshape(len(k),3,-1)[o].reshape(len(a),-1); b.p,b.n,b.c,b.u=[f(p)],[f(n)],[f(c).astype(np.uint8)],[f(u)]
for b in objs.values(): sirala(b)
yaz(OUT+'alan.bin',objs)
with open(OUT+'alan_isik.bin','wb') as o:
    o.write(struct.pack('<I',len(LI)))
    for k,v in LI.items(): a=np.array(v,np.float32); o.write(k.encode()+struct.pack('<I',len(a))+a.tobytes())
json.dump(J,open(OUT+'alan.json','w'),ensure_ascii=False)
