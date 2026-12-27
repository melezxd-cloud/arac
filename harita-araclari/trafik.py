# otoyol akışı + gemi rotaları → data/trafik.bin
import sys; sys.path.insert(0,'/home/claude/work/bake')
from geo import *
import struct, collections, heapq, json
D_='/home/claude/work/data/'; OUTD='/home/claude/ucus/data/'
# ---------- yollar: yönlü zincirler
g,a=load('segment',"class,list_transform(connectors,x->x.connector_id) as cn, len(list_filter(coalesce(access_restrictions,[]),x->x.access_type='denied' and x.when.heading='backward'))>0 as tek, list_contains(flatten(list_transform(coalesce(road_flags,[]),x->x.values)),'is_tunnel') as tun, list_contains(flatten(list_transform(coalesce(road_flags,[]),x->x.values)),'is_link') as lnk","subtype='road' and class in ('motorway','trunk','primary')")
n=len(g); print('bölüt',n)
E=[]; baslar=collections.defaultdict(list)
def ekle(i,ters):
    c=shapely.get_coordinates(g[i]); cn=a['cn'][i]
    if len(c)<2 or not cn: return
    if ters: c=c[::-1]; cn=cn[::-1]
    d0=c[1]-c[0]; d1=c[-1]-c[-2]; L=np.hypot(*(np.diff(c,axis=0).T)).sum()
    if L<1: return
    E.append((c,cn[0],cn[-1],d0/max(np.hypot(*d0),1e-6),d1/max(np.hypot(*d1),1e-6),L,{'motorway':0,'trunk':1,'primary':2}[a['class'][i]],i)); baslar[cn[0]].append(len(E)-1)
for i in range(n):
    if a['lnk'][i] or a['tun'][i]: continue
    ekle(i,False)
    if not a['tek'][i]: ekle(i,True)
kul=set(); Z=[]; sonlar=collections.defaultdict(list)
for k,e in enumerate(E): sonlar[e[2]].append(k)
sira=sorted(range(len(E)),key=lambda k:(E[k][6],-E[k][5]))
for k in sira:
    if k in kul: continue
    zin=[k]; kul.add(k); L=E[k][5]
    while L<10100:
        e=E[zin[-1]]; en=None; eb=.55
        for q in baslar[e[2]]:
            if q in kul or E[q][7]==e[7]: continue
            s=float(e[4]@E[q][3])-(.15 if E[q][6]!=e[6] else 0)
            if s>eb: eb=s; en=q
        if en is None: break
        zin.append(en); kul.add(en); L+=E[en][5]
    while L<10100:
        e=E[zin[0]]; en=None; eb=.55
        for q in sonlar[e[1]]:
            if q in kul or E[q][7]==e[7]: continue
            s=float(e[3]@E[q][4])-(.15 if E[q][6]!=e[6] else 0)
            if s>eb: eb=s; en=q
        if en is None: break
        zin.insert(0,en); kul.add(en); L+=E[en][5]
    c=np.concatenate([E[zin[0]][0]]+[E[q][0][1:] for q in zin[1:]]); Z.append((c,L,min(E[q][6] for q in zin)))
print('zincir',len(Z),'toplam km',round(sum(z[1] for z in Z)/1000))
Z=[z for z in Z if z[1]>1100 and np.abs(z[0]).max()<HALF-60]; Z.sort(key=lambda z:(z[2]>1,-z[1])); tk=0; S=[]
for z in Z:
    if len(S)>=384: break
    S.append(z); tk+=z[1]
print('seçilen',len(S),'km',round(tk/1000),collections.Counter(z[2] for z in S))
# köprü tabliyesi yükseklikleri: simge yapı ağlarından
f=open('/home/claude/ucus/data/yapilar.bin','rb'); f.read(4); nn=struct.unpack('<I',f.read(4))[0]; ag={}
for i in range(nn):
    l=f.read(1)[0]; ad=f.read(l).decode(); nv,ni=struct.unpack('<II',f.read(8)); p=np.frombuffer(f.read(nv*12),'<f4').reshape(-1,3); no=np.frombuffer(f.read(nv*12),'<f4').reshape(-1,3); f.read(nv*12); ix=np.frombuffer(f.read(ni*4),'<u4').reshape(-1,3); ag[ad]=(p,no,ix)
yer=[y for y in json.load(open('/home/claude/ucus/data/yapilar.json'))['yer'] if y['m'] in('k15t','kfsm','kyss','kgalata','kunkapani','khalic')]
KP=[]
for y in yer:
    p,no,ix=ag[y['m']]; T=p[ix].astype(float); nr=np.cross(T[:,1]-T[:,0],T[:,2]-T[:,0]); ar=np.linalg.norm(nr,axis=1); up=np.abs(nr[:,1])/np.maximum(ar,1e-9)>.95; big=ar>4.0; T=T[up&big&(T[...,1].max(1)<95)]; KP.append((y,T))
def tabliye(x,z):
    best=-100.0
    for y,T in KP:
        dx,dz=x-y['p'][0],z-y['p'][2]; r=y['r']; c,s=np.cos(-r),np.sin(-r); lx=dx*c+dz*s; lz=-dx*s+dz*c     # Basis(UP,r) tersi
        if abs(lx)>1150 or abs(lz)>45: continue
        A,B,C=T[:,0][:,[0,2]],T[:,1][:,[0,2]],T[:,2][:,[0,2]]; P=np.array([lx,lz]); d1=(B[:,0]-A[:,0])*(P[1]-A[:,1])-(B[:,1]-A[:,1])*(P[0]-A[:,0]); d2=(C[:,0]-B[:,0])*(P[1]-B[:,1])-(C[:,1]-B[:,1])*(P[0]-B[:,0]); d3=(A[:,0]-C[:,0])*(P[1]-C[:,1])-(A[:,1]-C[:,1])*(P[0]-C[:,0]); ic=((d1>=-1e-3)&(d2>=-1e-3)&(d3>=-1e-3))|((d1<=1e-3)&(d2<=1e-3)&(d3<=1e-3))
        if ic.any():
            q=T[ic]; h=q[...,1].max(1); h=h[h>3]
            if len(h): best=max(best,float(h.max())+y['p'][1])
    return best
W=512; tex=np.zeros((len(S),W,4),np.float32); bil=[]
for r,(c,L,k) in enumerate(S):
    d=np.concatenate([[0],np.cumsum(np.hypot(*(np.diff(c,axis=0).T)))]); m=min(int(L//20)+1,W); s=np.arange(m)*20.0; x=np.interp(s,d,c[:,0]); y=np.interp(s,d,c[:,1])
    for _ in range(2): x[1:-1]=(x[:-2]+2*x[1:-1]+x[2:])/4; y[1:-1]=(y[:-2]+2*y[1:-1]+y[2:])/4
    z=-y; h=np.array([tabliye(a_,b_) for a_,b_ in zip(x,z)]); tex[r,:m,0]=x; tex[r,:m,1]=z; tex[r,:m,2]=h; tex[r,m:]=tex[r,m-1]; bil.append(((m-1)*20.0,k,x.min(),x.max(),z.min(),z.max()))
print('köprü örnekleri',(tex[...,2]>0).sum(), 'yükseklik',tex[...,2].max())
# ---------- gemi rotaları: su maskesi üzerinde kıyıdan uzak en ucuz yol
R=80.0; w5=np.load(D_+'water5.npy',mmap_mode='r'); K=1024; w=cv2.resize((np.asarray(w5)>0).astype(np.uint8),(K,K),interpolation=cv2.INTER_AREA); print('su hücresi',w.mean()); dl=cv2.distanceTransform((w>0).astype(np.uint8),cv2.DIST_L2,5)*R
h2=lambda la,lo:(lambda t:(t[0],t[1]))(ll2xy(np.array([lo]),np.array([la])))
def H(la,lo): x,y=ll2xy(np.array([lo]),np.array([la])); return float(x[0]),float(-y[0])
def hc(x,z): return int(np.clip((z+HALF)/R,0,K-1)),int(np.clip((x+HALF)/R,0,K-1))
def yol(A,B,gen=420.0):
    a=hc(*A); b=hc(*B)
    def yk(p):
        if dl[p]>60: return p
        o=[(abs(i)+abs(j),(p[0]+i,p[1]+j)) for i in range(-8,9) for j in range(-8,9) if 0<=p[0]+i<K and 0<=p[1]+j<K and dl[p[0]+i,p[1]+j]>90]; return min(o)[1] if o else p
    a,b=yk(a),yk(b); G={a:0}; Q=[(0,a)]; ge={}; bt=set()
    while Q:
        _,p=heapq.heappop(Q)
        if p==b: break
        if p in bt: continue
        bt.add(p)
        for i in(-1,0,1):
            for j in(-1,0,1):
                if not(i or j): continue
                q=(p[0]+i,p[1]+j)
                if not(0<=q[0]<K and 0<=q[1]<K) or dl[q]<50: continue
                c=G[p]+np.hypot(i,j)*(1+4.0*max(0,1-dl[q]/gen)**2)
                if c<G.get(q,1e18): G[q]=c; ge[q]=p; heapq.heappush(Q,(c+np.hypot(q[0]-b[0],q[1]-b[1]),q))
    if b not in ge: return None
    y=[b]
    while y[-1]!=a: y.append(ge[y[-1]])
    P=np.array([[(q[1]+.5)*R-HALF,(q[0]+.5)*R-HALF] for q in y[::-1]])
    for _ in range(14): P[1:-1]=(P[:-2]+2*P[1:-1]+P[2:])/4
    return P
def ornek(P,ad): d=np.concatenate([[0],np.cumsum(np.hypot(*(np.diff(P,axis=0).T)))]); s=np.arange(0,d[-1],ad); return np.stack([np.interp(s,d,P[:,0]),np.interp(s,d,P[:,1])],1)
def halka(P,of,ad=30.0):
    """gidiş-dönüş kapalı tur: sağ şeritte of metre"""
    P=ornek(P,ad); t=np.gradient(P,axis=0); t/=np.maximum(np.hypot(*t.T)[:,None],1e-6); nr=np.stack([-t[:,1],t[:,0]],1)   # x doğu, z güney: sağ taraf
    ta=np.minimum(1,np.minimum(np.arange(len(P)),np.arange(len(P))[::-1])*ad/max(of*2.2,1))[:,None]; A=P+nr*of*np.sqrt(ta); B=(P-nr*of*np.sqrt(ta))[::-1]; Q=np.concatenate([A,B]); 
    for _ in range(6): Q=(np.roll(Q,1,0)+2*Q+np.roll(Q,-1,0))/4
    return ornek(np.concatenate([Q,Q[:1]]),ad)
bog=[(40.905,28.955),(40.985,28.992),(41.0135,28.9985),(41.045,29.030),(41.083,29.058),(41.105,29.066),(41.138,29.068),(41.165,29.055),(41.185,29.080),(41.212,29.112),(41.265,29.150),(41.330,29.200)]
P=[]; pts=[H(*q) for q in bog]
for i in range(len(pts)-1): y=yol(pts[i],pts[i+1],520.); P.append(y if i==0 else y[1:])
P=np.concatenate(P); 
for _ in range(10): P[1:-1]=(P[:-2]+2*P[1:-1]+P[2:])/4
ROT=[('gemi',halka(P,150.))]
isk={'eminonu':(41.0186,28.9738),'kadikoy':(40.9930,29.0205),'uskudar':(41.0277,29.0115),'besiktas':(41.0402,29.0075),'karakoy':(41.0215,28.9785),'kabatas':(41.0322,28.9955),'buyukada':(40.8760,29.1250),'heybeli':(40.8775,29.1005),'bostanci':(40.9495,29.0930),'yenikapi':(40.9995,28.9560),'bakirkoy':(40.9700,28.8700),'istinye':(41.1130,29.0620),'beykoz':(41.1320,29.0890),'sariyer':(41.1660,29.0580),'kavak':(41.1740,29.0920),'harem':(41.0110,29.0070),'kartal':(40.8850,29.1880),'avcilar':(40.9720,28.7180),'yalova':(40.7000,29.0800)}
for a_,b_,tur in(('eminonu','kadikoy','vapur'),('karakoy','kadikoy','vapur'),('eminonu','uskudar','vapur'),('besiktas','uskudar','vapur'),('besiktas','kadikoy','vapur'),('kabatas','buyukada','vapur'),('bostanci','buyukada','vapur'),('kadikoy','heybeli','vapur'),('istinye','beykoz','vapur'),('sariyer','kavak','vapur'),('yenikapi','kadikoy','deniz'),('bakirkoy','kadikoy','deniz'),('kartal','buyukada','deniz'),('yenikapi','avcilar','deniz'),('eminonu','istinye','vapur'),('harem','eminonu','vapur')):
    y=yol(H(*isk[a_]),H(*isk[b_]),160.)
    if y is None: print('yol yok',a_,b_); continue
    ROT.append((tur,halka(y,45.))); print(a_,b_,round(len(ROT[-1][1])*30/1000,1),'km')
print('boğaz',round(len(ROT[0][1])*30/1000,1),'km')
# demirli gemiler + küçük tekneler
rg=np.random.default_rng(5); dem=[]
while len(dem)<34:
    la,lo=rg.uniform(40.925,40.982),rg.uniform(28.855,28.985); x,z=H(la,lo)
    if dl[hc(x,z)]>900 and all(np.hypot(x-q[0],z-q[1])>650 for q in dem) and np.hypot(ROT[0][1][:,0]-x,ROT[0][1][:,1]-z).min()>420: dem.append((x,z))
tek=[]
while len(tek)<150:
    i=rg.integers(len(P)); x,z=P[i]+rg.normal(size=2)*[500,500]
    if rg.random()<.45: la,lo=rg.uniform(40.85,41.0),rg.uniform(28.70,29.20); x,z=H(la,lo)
    if abs(x)<HALF and abs(z)<HALF and dl[hc(x,z)]>70 and all(np.hypot(x-q[0],z-q[1])>60 for q in tek): tek.append((x,z))
with open(OUTD+'trafik.bin','wb') as o:
    o.write(struct.pack('<4sII',b'TRFK',len(S),W)); o.write(tex.astype('<f4').tobytes())
    for b in bil: o.write(struct.pack('<6f',*[float(v) for v in b]))
    o.write(struct.pack('<I',len(ROT)))
    for t,q in ROT: o.write(struct.pack('<II',{'gemi':0,'vapur':1,'deniz':2}[t],len(q))+q.astype('<f4').tobytes())
    for L in(dem,tek): o.write(struct.pack('<I',len(L))+np.array(L,'<f4').tobytes())
import os; print('trafik.bin',os.path.getsize(OUTD+'trafik.bin'))
np.save('/tmp/rot.npy',np.array([len(ROT)])); 
im=cv2.imread('/home/claude/ucus/tex/harita.png'); q=lambda x,z:(int((x+HALF)/BOY_ if False else (x+HALF)/81920*2048),int((z+HALF)/81920*2048))
for c,L,k in S: cv2.polylines(im,[np.array([q(a_,-b_) for a_,b_ in c],np.int32)],False,[(0,0,255),(0,128,255),(0,230,255)][k],1,cv2.LINE_AA)
for t,r in ROT: cv2.polylines(im,[np.array([q(a_,b_) for a_,b_ in r],np.int32)],True,(255,255,0),1,cv2.LINE_AA)
for x,z in dem: cv2.circle(im,q(x,z),3,(255,0,255),-1)
for x,z in tek: cv2.circle(im,q(x,z),1,(255,255,255),-1)
cv2.imwrite('/tmp/trf.jpg',im)
