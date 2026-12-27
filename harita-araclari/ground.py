from geo import *
import ctypes, pickle, time, os, etcpak
from pak import key
lib=ctypes.CDLL('/home/claude/work/bake/ground_lib.so'); P=lambda a:a.ctypes.data_as(ctypes.c_void_p)
RES=0.625; T7=640.0; NC=1024; M=64; N=NC+2*M
rng=np.random.default_rng(11)
def fbm(n,beta,seed,lo=0.0):
    r=np.random.default_rng(seed); f=np.fft.rfft2(r.normal(size=(n,n))); ky=np.fft.fftfreq(n)[:,None]; kx=np.fft.rfftfreq(n)[None]; k=np.hypot(ky,kx); k[0,0]=1; a=k**(-beta/2); a[k<lo]=0; a[0,0]=0
    z=np.fft.irfft2(f*a,s=(n,n)); z=(z-z.mean())/z.std(); return np.clip(127.5+z*50,0,255).astype(np.uint8)
def prep():
    """tüm katmanları hazırla (bir kez), disk önbelleği"""
    G={}
    s2=np.load(D+'s2_med.npy',mmap_mode='r'); o=np.load(D+'outer_rgb.npy',mmap_mode='r'); R=60.0; s0=int(round((122880-HALF)/R)); K=8192
    dU=np.zeros((K,K,3),np.uint8); ndU=np.zeros((K,K),np.uint8); br=np.zeros((K,K),np.float32)
    for y in range(0,K,512):
        q=np.asarray(s2[y:y+512]).astype(np.float32); bad=q[...,:3].min(-1)<1
        if bad.any():
            yy,xx=np.where(bad); u=np.asarray(o[np.clip(s0+((y+yy)*10/R).astype(int),0,4095),np.clip(s0+(xx*10/R).astype(int),0,4095)]).astype(np.float32); q[yy,xx,:3]=u; q[yy,xx,3]=u[:,1]*2
        r=q[...,:3]/10000.; br[y:y+512]=r[...,1]-0.035; d_=np.clip(r/0.285,0,1)**(1/1.9); g=d_.mean(-1,keepdims=True); d_=np.clip(g+(d_-g)*1.16,0,1)*np.array([1.02,1.0,0.985],np.float32); dU[y:y+512]=np.clip(d_*255,0,255)
        ndU[y:y+512]=np.clip((q[...,3]-q[...,0])/(q[...,3]+q[...,0]+1)*255,0,255)
    del s2,o; G['ndvi']=ndU
    w5=np.load(D+'water5.npy'); water10=cv2.resize((w5>0).astype(np.uint8)*255,(K,K),interpolation=cv2.INTER_AREA); del w5
    landw=1-(water10/255.).astype(np.float32); den=cv2.GaussianBlur(landw,(0,0),3.2); lpU=np.zeros((K,K,3),np.uint8)
    for c in range(3):
        num=cv2.GaussianBlur(dU[...,c].astype(np.float32)*landw,(0,0),3.2); lpU[...,c]=np.clip(np.where(den>0.02,num/np.maximum(den,0.02),128),0,255)
    del num,den; G['lp']=lpU; m=landw<=0.72; dU[m]=lpU[m]; G['s2']=dU; del landw,m
    wc=np.load(D+'worldcover10.npy'); ss=lambda a,b,x:(lambda t:t*t*(3-2*t))(np.clip((x-a)/(b-a),0,1)); td=np.zeros((K,K),np.float32)
    for y in range(0,K,1024):
        nd=ndU[y:y+1024].astype(np.float32)/255; w_=wc[y:y+1024]
        td[y:y+1024]=np.where(w_==10,ss(0.30,0.60,nd),np.where(w_==20,0.25+0.3*ss(0.4,0.7,nd),np.where(w_==50,0.75*ss(0.36,0.62,nd),ss(0.58,0.82,nd)*0.35)))
    G['wc']=wc
    # su kodu: sığlık (yeşil kanal) — uydu parlaklığı + kıyı mesafesi
    d=cv2.distanceTransform((water10>127).astype(np.uint8),cv2.DIST_L2,5)*10; br=cv2.GaussianBlur(br,(0,0),1.5)
    sh=np.clip(np.exp(-d/55,dtype=np.float32)*0.45+np.clip(br/0.075,0,1)*0.55*np.exp(-d/900,dtype=np.float32),0,1); G['wcode']=(sh*88).astype(np.uint8); del sh,d,br
    lu,la=load('land_use','subtype,class',"ST_GeometryType(geometry) in ('POLYGON','MULTIPOLYGON')"); ln,lb=load('land','subtype,class',"ST_GeometryType(geometry) in ('POLYGON','MULTIPOLYGON')")
    CM={'grass':1,'park':1,'garden':1,'meadow':1,'recreation_ground':1,'village_green':1,'golf_course':1,'green':1,'fairway':1,'flowerbed':1,'nature_reserve':None,'national_park':None,'farmland':4,'orchard':3,'vineyard':3,'allotments':3,'plant_nursery':3,
        'construction':5,'brownfield':5,'greenfield':5,'quarry':15,'landfill':5,'cemetery':10,'grave_yard':10,'pitch':11,'track':16,'plaza':9,'pedestrian':9,'religious':9,'school':9,'parking':8,'railway':5,'playground':5,'marina':None,'dog_park':1,'works':9,'industrial':9,'stadium':1,'zoo':1,'theme_park':9,'camp_site':1,'garages':8,'depot':8,'farmyard':5}
    PR={4:0,3:1,1:2,5:3,15:3,9:4,10:5,8:6,16:7,11:8,12:9}
    items=[]
    for g_,c_,s_ in zip(lu,la['class'],la['subtype']):
        k=CM.get(c_); 
        if k: items.append((PR[k],-g_.area,k,g_))
    LM={'forest':2,'wood':2,'scrub':3,'heath':3,'shrub':3,'shrubbery':3,'grassland':1,'grass':1,'fell':1,'beach':6,'sand':6,'bare_rock':7,'rock':7,'shingle':7,'scree':7,'wetland':14}
    pl={2:2.5,3:1.5,1:2,6:4.5,7:4.4,14:1}
    for g_,c_ in zip(ln,lb['class']):
        k=LM.get(c_)
        if k: items.append((pl[k],-g_.area,k,g_))
    ig,ia=load('infrastructure','subtype,class,surface',"ST_GeometryType(geometry) in ('POLYGON','MULTIPOLYGON')")
    air=[]; pier=[]; apron=[]
    for g_,c_,s_ in zip(ig,ia['class'],ia['subtype']):
        if c_=='parking': items.append((6,-g_.area,8,g_))
        elif c_ in('international_airport','airport','military_airport'): items.append((3.5,-g_.area,17,g_))
        elif c_=='apron' or c_=='helipad': apron.append(g_)
        elif c_ in('pier','breakwater','quay') or s_=='pier': pier.append(g_)
    items.sort(key=lambda t:(t[0],t[1])); G['pg']=np.array([t[3] for t in items],dtype=object); G['pk']=np.array([t[2] for t in items]); 
    # ağaç yoğunluğuna orman poligonları
    f=np.zeros((8192,8192),np.uint8); fill(f,G['pg'][G['pk']==2],255,10.0); f=cv2.GaussianBlur(f,(0,0),0.7)/255.; td=np.maximum(td,f*0.9*ss(0.25,0.45,ndU.astype(np.float32)/255)); G['td']=np.clip(td*255,0,255).astype(np.uint8); del f,td
    pools,_=load('water','class',"class='swimming_pool' and ST_GeometryType(geometry)='POLYGON'"); G['pool']=pools
    G['apron']=np.array(apron,dtype=object); G['pier']=np.array(pier,dtype=object)
    il,ib=load('infrastructure','subtype,class',"ST_GeometryType(geometry)='LINESTRING' and class in ('pier','breakwater','groyne','runway','taxiway','stopway')"); G['il']=il; G['ilc']=np.array(ib['class'],dtype=object)
    wg,wa=load('water','subtype,class',"ST_GeometryType(geometry) in ('POLYGON','MULTIPOLYGON') and subtype not in ('human_made','physical') and coalesce(class,'')<>'wastewater'"); G['wg']=wg; G['wo']=np.array([s=='ocean' for s in wa['subtype']])
    wl,wb=load('water','subtype,class',"ST_GeometryType(geometry)='LINESTRING' and class in ('river','stream','canal')"); G['wl']=wl; G['wlw']=np.array([{'river':9.,'canal':5.,'stream':1.6}[c] for c in wb['class']])
    sg,sa=load('segment','subtype,class,list_contains(flatten(list_transform(road_flags,x->x.values)),\'is_tunnel\') as tun,list_contains(flatten(list_transform(road_flags,x->x.values)),\'is_bridge\') as brg,list_contains(flatten(list_transform(rail_flags,x->x.values)),\'is_tunnel\') as rtun,list_min(list_transform(level_rules,x->x.value)) as lv',"subtype in ('road','rail')")
    W={'motorway':13.5,'trunk':11.5,'primary':10.,'secondary':9.,'tertiary':8.,'unclassified':6.5,'residential':6.2,'living_street':5.2,'service':4.4,'unknown':4.5,'pedestrian':6.,'footway':2.0,'steps':2.0,'path':1.5,'track':3.0,'cycleway':2.4,'bridleway':1.6,'standard_gauge':5.5,'subway':5.5,'tram':0,'light_rail':5,'funicular':4,'narrow_gauge':3,'monorail':0}
    TN={'motorway':1,'trunk':2,'primary':2,'secondary':3,'tertiary':3,'unclassified':4,'residential':4,'living_street':5,'service':5,'unknown':5,'pedestrian':6,'footway':6,'steps':6,'path':7,'track':7,'cycleway':3,'bridleway':7,'standard_gauge':8,'subway':8,'light_rail':8,'funicular':8,'narrow_gauge':8}
    OR={'path':0,'bridleway':0,'track':1,'footway':2,'steps':2,'cycleway':3,'pedestrian':4,'service':5,'unknown':5,'living_street':6,'residential':7,'unclassified':8,'standard_gauge':9,'subway':9,'light_rail':9,'funicular':9,'narrow_gauge':9,'tertiary':10,'secondary':11,'primary':12,'trunk':13,'motorway':14}
    cl=sa['class']; und=np.array([bool(a) or bool(b) or (l is not None and l<0) for a,b,l in zip(sa['tun'],sa['rtun'],sa['lv'])]); br=np.array([bool(b) for b in sa['brg']])
    kp=~und&np.array([W.get(c,0)>0 for c in cl]); o=np.array([OR.get(c,0) for c in cl]); ii=np.where(kp)[0]; ii=ii[np.argsort(o[ii],kind='stable')]
    G['sg']=sg[ii]; G['sw']=np.array([W[cl[i]] for i in ii]); G['st']=np.array([TN[cl[i]] for i in ii]); G['so']=o[ii]; G['sb']=br[ii]
    # binalar
    B=np.load(D+'bld_all.npz'); ok=np.where(~B['drop'])[0]
    for k in ('xy','ro','br','rk','rc','H','ar'): G['b_'+k]=B[k]
    q=np.clip(((B['cx'][ok]+HALF)/T7).astype(int),0,127)+128*np.clip(((HALF-B['cy'][ok])/T7).astype(int),0,127); s=np.argsort(q,kind='stable'); G['b_id']=ok[s]; G['b_off']=np.searchsorted(q[s],np.arange(128*128+1))
    pts=[]; 
    n=len(B['br'])-1; rs=B['br'][:-1]; a0=B['ro'][rs]; a1=B['ro'][rs+1]; G['b_a0']=a0; G['b_a1']=a1
    env=np.zeros((n,4,2),np.float32); tl=ok[(B['rk'][ok]==0)]
    cnt=(a1[tl]-a0[tl]).astype(int); idx=np.concatenate([np.arange(a,b) for a,b in zip(a0[tl],a1[tl])]); pol=shapely.polygons(shapely.linearrings(B['xy'][idx].astype(np.float64),indices=np.repeat(np.arange(len(tl)),cnt)))
    e=shapely.oriented_envelope(pol); good=shapely.get_type_id(e)==3; co=np.zeros((len(tl),5,2)); co[good]=shapely.get_coordinates(e[good]).reshape(-1,5,2); env[tl]=co[:,:4]
    ea=np.zeros(n); ea[tl]=shapely.area(e); G['b_env']=env; G['b_rect']=(ea>0)&(B['ar']/np.maximum(ea,1)>0.8)
    G['nz']=np.stack([fbm(1024,0.4,1),fbm(1024,1.5,2),fbm(1024,2.4,3)]); cr=np.zeros((2048,2048,3),np.uint8); lib.crowns(P(cr),2048,ctypes.c_float(11.5),77); G['cr']=cr
    return G
cache=D+'ground_G.pkl'
if os.path.exists(cache): G=pickle.load(open(cache,'rb'))
else:
    t=time.time(); G=prep(); pickle.dump(G,open(cache,'wb'),protocol=5); print('hazırlık',round(time.time()-t),'s',flush=True)
for k in ('pg','pool','apron','pier','il','wg','wl','sg'): G['T_'+k]=shapely.STRtree(G[k])
CARC=np.array([[232,232,232],[214,214,216],[176,178,182],[120,122,126],[58,60,64],[36,37,40],[150,36,34],[44,66,112],[92,100,108],[198,186,160]],np.uint8); CARP=[.27,.12,.14,.10,.10,.09,.06,.05,.04,.03]
AFF=lambda x0,y1,res:np.float32([[res/10,0,(x0+HALF)/10-0.5+res/20],[0,res/10,(HALF-y1)/10-0.5+res/20]])
def up(a,x0,y1,interp): return cv2.warpAffine(a,AFF(x0,y1,RES),(N,N),flags=interp|cv2.WARP_INVERSE_MAP,borderMode=cv2.BORDER_REPLICATE)
def tile(tx,ty):
    x0=-HALF+tx*T7-M*RES; y1=HALF-ty*T7+M*RES; x1=x0+N*RES; y0=y1-N*RES; bx=shapely.box(x0-8,y0-8,x1+8,y1+8); Q=lambda k:np.sort(G['T_'+k].query(bx,predicate='intersects'))
    pp=lambda g: px(shapely.get_coordinates(g),RES,x0,y1)
    r=np.random.default_rng(tx*1009+ty)
    s2=up(G['s2'],x0,y1,cv2.INTER_CUBIC).astype(np.float32); lp=up(G['lp'],x0,y1,cv2.INTER_LINEAR).astype(np.float32); nd=up(G['ndvi'],x0,y1,cv2.INTER_LINEAR); td=up(G['td'],x0,y1,cv2.INTER_LINEAR)
    # sınıf: WorldCover, gürültüyle kıvrılmış sınırlar
    X0=int(round((x0+HALF)/RES)); Y0=int(round((HALF-y1)/RES)); nz=G['nz'][1]; yy=(np.arange(N)+Y0)//2%1024; xx=(np.arange(N)+X0)//2%1024; w1=nz[np.ix_(yy,xx)].astype(np.float32)/255-0.5; w2=nz[np.ix_((yy+400)%1024,(xx+177)%1024)].astype(np.float32)/255-0.5
    mx=((np.arange(N)+0.5)*RES+x0+HALF)[None]/10-0.5+w1*2.2; my=(HALF-y1+(np.arange(N)+0.5)*RES)[:,None]/10-0.5+w2*2.2; wc=cv2.remap(G['wc'],mx.astype(np.float32),my.astype(np.float32),cv2.INTER_NEAREST,borderMode=cv2.BORDER_REPLICATE)
    lut=np.zeros(256,np.uint8); lut[[10,20,30,40,60,90]]=[2,3,1,4,5,14]; cls=lut[wc]
    for i in Q('pg'): fill(cls,G['pg'][i],int(G['pk'][i]),RES,x0,y1)
    # yollar
    sw=np.zeros((N,N),np.uint8); rd=np.zeros((N,N),np.uint8); rt=np.zeros((N,N),np.uint8); mk=np.zeros((N,N),np.uint8); si=Q('sg'); brd=[]; cars=[]
    urban=lambda p: wc[min(max(int((y1-p[1])/RES),0),N-1),min(max(int((p[0]-x0)/RES),0),N-1)]==50
    segs=[(i,pp(G['sg'][i])) for i in si]
    th=lambda w:max(1,int(round(w/RES)))
    for i,q in segs:
        o=G['so'][i]
        if 5<=o<=12 and o!=9 and G['st'][i]<=5 and o!=5: cv2.polylines(sw,[q],False,255,th(G['sw'][i]+3.6),cv2.LINE_AA,4)
    for i,q in segs:
        w=G['sw'][i]; t=int(G['st'][i]); o=G['so'][i]; cv2.polylines(rt,[q],False,t,th(w+1.6),cv2.LINE_8,4); 
        if w<2.6: tmp=int(150 if t==7 else 185); cv2.polylines(rd,[q],False,tmp,th(w),cv2.LINE_AA,4)
        else: cv2.polylines(rd,[q],False,255,th(w),cv2.LINE_AA,4)
        if G['sb'][i]: brd.append((q,t,w))
        if o>=13: cv2.polylines(mk,[q],False,105,th(w-1.2),cv2.LINE_AA,4); cv2.polylines(mk,[q],False,0,th(w-2.6),cv2.LINE_AA,4)
    # kesik şerit çizgisi + park etmiş araçlar
    dash=[]; ca=[]
    for i,_ in segs:
        o=G['so'][i]; g=G['sg'][i]; L=g.length
        if o>=10 and L>14:
            s=np.arange(4,L-5,12.0); a=shapely.get_coordinates(shapely.line_interpolate_point(g,s)); b=shapely.get_coordinates(shapely.line_interpolate_point(g,s+4.2)); offs=[0.] if o<13 else [-G['sw'][i]/6,G['sw'][i]/6]
            if len(s): d=b-a; nn=np.stack([-d[:,1],d[:,0]],1)/np.maximum(np.hypot(*d.T),.1)[:,None]; dash+= [np.stack([a+nn*f,b+nn*f],1) for f in offs]
        if o in(6,7,8,10) and L>16:
            s=np.arange(7,L-7,5.9); 
            for side in(-1,1):
                ss=s[r.random(len(s))<0.52]
                if not len(ss): continue
                a=shapely.get_coordinates(shapely.line_interpolate_point(g,ss-2.0)); b=shapely.get_coordinates(shapely.line_interpolate_point(g,ss+2.0)); d=b-a; l=np.maximum(np.hypot(*d.T),.1)[:,None]; d=d/l; nn=np.stack([-d[:,1],d[:,0]],1); c=(a+b)/2+nn*side*(G['sw'][i]/2-1.0); ca.append(np.stack([c-d*2.1-nn*.85,c+d*2.1-nn*.85,c+d*2.1+nn*.85,c-d*2.1+nn*.85],1))
    if dash:
        q=np.concatenate(dash); q=px(q.reshape(-1,2),RES,x0,y1).reshape(-1,2,2); cv2.polylines(mk,list(q),False,150,1,cv2.LINE_AA,4)
    # demiryolu rayları
    # otopark araçları
    for i in Q('pg'):
        if G['pk'][i]==8 and G['pg'][i].area>250:
            g=G['pg'][i]; e=shapely.get_coordinates(shapely.oriented_envelope(g))
            if len(e)<5: continue
            u=e[1]-e[0]; v=e[2]-e[1]; lu=np.hypot(*u); lv=np.hypot(*v); 
            if min(lu,lv)<6 or lu*lv>4e5: continue
            u/=lu; v/=lv; sx=np.arange(2,lu-1.5,2.7); sy=np.concatenate([np.arange(3,lv-2,16.),np.arange(8.2,lv-2,16.)]); A,Bv=np.meshgrid(sx,sy); c=e[0]+A.reshape(-1,1)*u+Bv.reshape(-1,1)*v; c=c[r.random(len(c))<0.62]
            if len(c)==0: continue
            c=c[shapely.contains_xy(g,c[:,0],c[:,1])]; ca.append(np.stack([c-v*2.1-u*.88,c+v*2.1-u*.88,c+v*2.1+u*.88,c-v*2.1+u*.88],1))
    car=np.zeros((N,N,3),np.uint8); cm=np.zeros((N,N),np.uint8)
    if ca:
        q=np.concatenate(ca); q=px(q.reshape(-1,2),RES,x0,y1).reshape(-1,4,2); inn=(q.max((1,2))>0)&(q[:,:,0].min(1)<N*16)&(q[:,:,1].min(1)<N*16); q=q[inn]; k=r.choice(10,len(q),p=CARP)
        for j in range(10):
            z=list(q[k==j]); 
            if z: cv2.fillPoly(car,z,CARC[j].tolist(),cv2.LINE_8,4)
        for z in q: cv2.fillConvexPoly(cm,z,235,cv2.LINE_AA,4)
    # havalimanı kaplaması, iskele
    ap=np.zeros((N,N),np.uint8)
    for i in Q('apron'): fill(ap,G['apron'][i],255,RES,x0,y1,True)
    for i in Q('il'):
        c=G['ilc'][i]; q=pp(G['il'][i])
        if c=='taxiway': cv2.polylines(ap,[q],False,255,th(24),cv2.LINE_AA,4)
    m=ap>0; rd[m]=np.maximum(rd[m],ap[m]); rt[m]=9
    for i in Q('il'):
        c=G['ilc'][i]
        if c in('runway','stopway'): q=pp(G['il'][i]); cv2.polylines(rt,[q],False,10,th(60),cv2.LINE_8,4); cv2.polylines(rd,[q],False,255,th(58),cv2.LINE_AA,4)
    # binalar
    rf=np.zeros((N,N),np.uint8); rfc=np.zeros((N,N,3),np.uint8); hm=np.zeros((N//2,N//2),np.uint8); bi=[]
    for dy in(-1,0,1):
        for dx in(-1,0,1):
            a,b=tx+dx,ty+dy
            if 0<=a<128 and 0<=b<128: k=b*128+a; bi.append(G['b_id'][G['b_off'][k]:G['b_off'][k+1]])
    bi=np.concatenate(bi); 
    if len(bi):
        a0=G['b_a0'][bi]; a1=G['b_a1'][bi]; f=G['b_xy'][a0]; vis=(f[:,0]>x0-60)&(f[:,0]<x1+60)&(f[:,1]>y0-60)&(f[:,1]<y1+60); bi=bi[vis]; a0=a0[vis]; a1=a1[vis]
        hq=np.clip(G['b_H'][bi]*2,0,250).astype(int)
        for b,s,e,h in zip(bi,a0,a1,hq):
            q=px(G['b_xy'][s:e],RES,x0,y1); col=G['b_rc'][b].tolist(); cv2.fillPoly(rfc,[q],col,cv2.LINE_8,4); cv2.fillPoly(rf,[q],255,cv2.LINE_AA,4); cv2.fillPoly(hm,[q>>1],int(h),cv2.LINE_8,4)
            if G['b_rk'][b]==0 and G['b_rect'][b]:
                e4=G['b_env'][b]; l1=np.hypot(*(e4[1]-e4[0])); l2=np.hypot(*(e4[2]-e4[1])); p4=e4 if l1>=l2 else e4[[1,2,3,0]]; lo,sh=max(l1,l2),min(l1,l2); u=(p4[1]-p4[0])/max(lo,.1); mA=(p4[0]+p4[3])/2+u*sh/2; mB=(p4[1]+p4[2])/2-u*sh/2; vn=(p4[3]-p4[0])/max(sh,.1)
                fc=[([p4[0],p4[1],mB,mA],-vn),([p4[2],p4[3],mA,mB],vn),([p4[1],p4[2],mB],u),([p4[3],p4[0],mA],-u)]; c0=np.array(col,np.float32)
                for poly,nv in fc: k=0.96+0.13*(nv[0]*0.62-nv[1]*0.78); cv2.fillConvexPoly(rfc,px(np.array(poly),RES,x0,y1),(c0*k).clip(0,255).tolist(),cv2.LINE_8,4)
            elif G['b_ar'][b]>300 and G['b_rk'][b]!=0: c0=np.array(col,np.float32); cv2.polylines(rfc,[q],True,(c0*0.84).tolist(),1,cv2.LINE_AA,4)
    sh=np.zeros((N//2,N//2),np.uint8); lib.shade(P(hm),P(sh),N//2,ctypes.c_float(0.62),ctypes.c_float(0.78),ctypes.c_float(1.25*1.35*2),26); sh=cv2.resize(cv2.GaussianBlur(sh,(0,0),0.8),(N,N),interpolation=cv2.INTER_LINEAR)
    ao=cv2.GaussianBlur(cv2.resize(hm,(N//4,N//4),interpolation=cv2.INTER_AREA),(0,0),2.0); ao=cv2.resize(ao,(N,N),interpolation=cv2.INTER_LINEAR); sh=cv2.addWeighted(sh,1.0,ao,0.9,0)
    # su
    wt=np.zeros((N,N),np.uint8); lakes=np.zeros((N,N),np.uint8)
    for i in [i for i in Q('wl') if G['wlw'][i]>6]: cv2.polylines(lakes,[pp(G['wl'][i])],False,255 if G['wlw'][i]>4 else 120,th(G['wlw'][i]),cv2.LINE_AA,4)
    for i in Q('wg'): fill(wt if G['wo'][i] else lakes,G['wg'][i],255,RES,x0,y1,True)
    for q,t,w in brd: cv2.polylines(lakes,[q],False,0,th(w+2.5),cv2.LINE_AA,4)
    wt=np.maximum(wt,lakes); pr=np.zeros((N,N),np.uint8)
    for i in Q('pier'): fill(pr,G['pier'][i],255,RES,x0,y1,True)
    for i in Q('il'):
        c=G['ilc'][i]
        if c in('pier','breakwater','groyne'): cv2.polylines(pr,[pp(G['il'][i])],False,255,th(9 if c!='pier' else 5),cv2.LINE_AA,4)
    m=pr>0; rd[m]=np.maximum(rd[m],pr[m]); rt[m]=11; wt=np.minimum(wt,255-pr); wt=np.minimum(wt,255-rf)
    for i in Q('pool'): fill(cls,G['pool'][i],13,RES,x0,y1); 
    land=float((wt<128).mean())
    out=np.empty((N,N,3),np.float32)
    lib.compose(N,ctypes.c_long(X0),ctypes.c_long(Y0),P(s2),P(lp),P(nd),P(td),P(cls),P(sw),P(rd),P(rt),P(mk),P(rf),P(rfc),P(sh),P(car),P(cm),P(wt),P(G['nz']),1024,P(G['cr']),2048,P(out))
    # düşük frekansı uydu görüntüsüne eşle
    q=N//16; lw=cv2.resize(1-wt.astype(np.float32)/255,(q,q),interpolation=cv2.INTER_AREA)[...,None]+1e-3; art=cv2.resize(((cls==11)|(cls==12)|(cls==13)|(cls==16)|(cls==17)).astype(np.float32),(q,q),interpolation=cv2.INTER_AREA)[...,None]
    a=cv2.GaussianBlur(cv2.resize(out,(q,q),interpolation=cv2.INTER_AREA)*lw,(0,0),1.6); b=cv2.GaussianBlur(cv2.resize(s2,(q,q),interpolation=cv2.INTER_AREA)*lw,(0,0),1.6); ra=np.clip((b+6)/(a+6),0.66,1.34); ra=1+(ra-1)*(0.86*(1-0.7*art)); ra=cv2.resize(ra.astype(np.float32),(N,N),interpolation=cv2.INTER_LINEAR)
    wcd=cv2.warpAffine(G['wcode'],AFF(x0,y1,RES),(N,N),flags=cv2.INTER_LINEAR|cv2.WARP_INVERSE_MAP,borderMode=cv2.BORDER_REPLICATE); img=np.empty((N,N,3),np.uint8); lib.finish(N,P(out),P(ra),P(wt),P(wcd),P(img))
    # 3B ağaç yoğunluğu (5 m)
    tdd=td.astype(np.float32)/255; tdd=np.where(cls==2,np.maximum(tdd,0.8),np.where(cls==10,np.maximum(tdd,0.45),np.where((cls==3)|(cls==1),np.maximum(tdd,0.12),tdd))); blk=(rd>70)|(rf>60)|(wt>60)|(cls==6)|(cls==11)|(cls==12)|(cls==13)|(cls==16)|(cls==8)|(cls==17)|(rt==9)|(rt==10); tdd[blk]=0
    s=slice(M,M+NC); tr=cv2.resize(tdd[s,s],(128,128),interpolation=cv2.INTER_AREA); return img[s,s],land,(tr*255).astype(np.uint8)
