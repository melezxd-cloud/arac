from geo import *
import pickle
rng=np.random.default_rng(7)
A=pickle.load(open(D+'bld_attr.pkl','rb')); B=np.load(D+'bld_base.npz')
g=shapely.from_wkb(pickle.load(open(D+'bld_geom.pkl','rb'))); n=len(g)
cx,cy,ar=B['cx'],B['cy'],B['ar']; known=B['known']; cls=A['cls']; sub=A['sub']; ad=np.array([x or '' for x in A['ad']],dtype=object)
s2=np.load(D+'s2_med.npy',mmap_mode='r')
def samp(x,y):
    u=(x+HALF)/10-0.5; v=(HALF-y)/10-0.5; i=np.clip(np.floor(u).astype(int),0,8190); j=np.clip(np.floor(v).astype(int),0,8190); fu=(u-i)[:,None]; fv=(v-j)[:,None]
    return (s2[j,i]*(1-fu)*(1-fv)+s2[j,i+1]*fu*(1-fv)+s2[j+1,i]*(1-fu)*fv+s2[j+1,i+1]*fu*fv)/10000.
c=samp(cx,cy).astype(np.float32); r,gr,b,nir=c.T
red=(r-gr)/(r+gr+1e-4); lum=(r+gr+b)/3; ndvi=(nir-r)/(nir+r+1e-4)
print('kızıllık',np.percentile(red,[5,25,50,75,95]),'parlaklık',np.percentile(lum,[5,25,50,75,95]))
# ---------- yükseklik
w=B['wsf']; cal=np.interp(w,[0,1.5,4.5,7.5,10.5,15,24,45,90],[5.5,6.3,8.2,10.0,12.6,14.6,18,30,55]); cal[w<=0.05]=5.0
est=B['conf']*B['nb'].clip(3,26)+(1-B['conf'])*cal
est=np.where(ar<35,np.minimum(est,3.4),np.where(ar<70,np.minimum(est,7.2),est))
fl=np.maximum(1,np.round((est-1)/3.05+rng.normal(0,0.75,n)))
big=ar>1400; fl=np.where(big&(w<14),np.clip(np.round(fl*0.6),1,4),fl)
H=np.where(np.isfinite(known),known,fl*3.05+rng.uniform(0.6,1.4,n)); H=np.clip(H,2.6,400)
ind=np.isin(cls,['industrial','warehouse','hangar','manufacture'])|(big&(lum>0.17)&(H<16)&~np.isin(cls,['apartments','residential','school','hospital','university','mosque','hotel']))
H=np.where(ind&~np.isfinite(known),np.clip(6.5+ar/2200+rng.uniform(0,2,n),6,14),H)
H=np.where(np.isin(cls,['shed','garage','garages','roof','greenhouse','hut','bunker','guardhouse','shelter','barn','stable','outbuilding'])&~np.isfinite(known),rng.uniform(2.6,4.0,n),H)
floors=np.maximum(1,np.round(H/3.05))
# ---------- çatı: 0 kiremit kırma, 1 düz beton, 2 açık metal, 3 koyu düz
d=np.clip(np.stack([r,gr,b],1)/0.28,0,1)**(1/1.9)
rk=np.full(n,1,np.uint8)
ptile=np.clip((red-0.035)/0.07,0,1)*np.clip((12.5-floors)/4,0,1)*np.clip((1500-ar)/500,0,1)
rk[(rng.random(n)<ptile)]=0
met=(lum>0.155)&(red<0.09)&(ar>380); rk[met]=2
rk[ind&(rk!=2)&(red<0.07)]=np.where(rng.random((ind&(rk!=2)&(red<0.07)).sum())<0.5,2,3)
rk[(rk==1)&(lum<0.085)&(rng.random(n)<0.6)]=3
rk[np.isin(cls,['house','detached','bungalow','terrace'])&(rng.random(n)<0.8)]=0
sm=ar<35; rk[sm]=np.where(rng.random(sm.sum())<0.45,0,1)
print('çatı dağılımı',np.bincount(rk)/n)
def jit(base,amt): return np.clip(np.asarray(base,np.float32)+rng.normal(0,amt,(n,1))+rng.normal(0,amt*0.35,(n,3)),0,255)
tiles=np.array([[160,102,82],[150,90,71],[168,112,90],[138,86,70],[158,108,90],[146,98,82],[172,122,101],[128,80,66]],np.float32)
gray=np.array([[158,152,144],[142,138,132],[172,166,156],[126,123,119],[182,174,160],[150,142,130]],np.float32)
metal=np.array([[206,208,208],[190,196,200],[214,212,204],[176,184,190],[198,190,178]],np.float32)
dark=np.array([[92,90,88],[78,78,80],[104,98,92],[112,108,104]],np.float32)
pick=lambda P: P[rng.integers(0,len(P),n)]
rc=np.where((rk==0)[:,None],jit(pick(tiles),9),np.where((rk==1)[:,None],jit(pick(gray),10),np.where((rk==2)[:,None],jit(pick(metal),8),jit(pick(dark),7))))
# uydu rengine çek (mahalle tonu gerçek kalsın)
sat=np.clip(d*255*np.array([1.03,1.0,0.98],np.float32),0,255); mix=np.clip((ar-60)/500,0.18,0.62)[:,None]; mix=np.where((rk==0)[:,None],np.minimum(mix,0.32),mix)
rc=(rc*(1-mix)+sat*mix).clip(20,245).astype(np.uint8)
# ---------- cephe stili
old=(((cx+2900)/2300)**2+((cy+2600)/1900)**2<1)|(((cx+1500)/1500)**2+((cy+700)/1500)**2<1)|(((cx-1500)/900)**2+((cy+1700)/1200)**2<1)|(((cx+4300)/1500)**2+((cy+900)/1100)**2<1)
sea5=np.load(D+'water5.npy',mmap_mode='r'); 
ds=cv2.distanceTransform((np.asarray(sea5[::4,::4])==0).astype(np.uint8),cv2.DIST_L2,3)*20
shore=ds[np.clip(((HALF-cy)/20).astype(int),0,4095),np.clip(((cx+HALF)/20).astype(int),0,4095)]
bos=(cx>0)&(cx<9500)&(cy>-500)&(cy<17500)&(shore<220)
st=rng.choice([0,1,2,3],size=n,p=[.34,.27,.24,.15]).astype(np.uint8)
st[old&(floors<=8)]=np.where(rng.random((old&(floors<=8)).sum())<0.55,4,st[old&(floors<=8)])
yali=bos&(floors<=4)&(ar<900); st[yali]=np.where(rng.random(yali.sum())<0.7,5,4); rk[yali&(rng.random(n)<0.8)]=0
low=(floors<=3)&(ar<260)&~yali&~old; st[low]=np.where(rng.random(low.sum())<0.75,6,st[low])
unf=(floors<=6)&(ar<400)&(rng.random(n)<0.05)&~old&~yali&(shore>2500); st[unf]=7
tower=floors>=14; st[tower]=rng.choice([8,9,3],size=tower.sum(),p=[.5,.3,.2])
sky=(floors>=24); st[sky]=rng.choice([9,10,11,8],size=sky.sum(),p=[.25,.35,.2,.2])
off=np.isin(cls,['office','commercial','retail'])&(floors>=5); st[off]=rng.choice([10,11,12],size=off.sum())
pub=np.isin(cls,['school','university','hospital','government','public','civic','dormitory','library','college']); st[pub]=13
st[ind]=14; rel=np.isin(cls,['mosque','church','religious','monastery','synagogue','cathedral','chapel']); st[rel]=15
st[np.isin(cls,['shed','garage','garages','roof','greenhouse','hut','bunker','shelter','barn','stable'])|(ar<30)]=14
walls=np.array([[232,222,202],[240,236,226],[224,208,182],[236,214,178],[214,202,186],[228,190,164],[206,206,204],[222,226,226],[238,226,190],[204,178,150],[212,196,200],[196,206,212],[226,176,146],[240,240,238],[188,180,168]],np.float32)
wc=jit(walls[rng.choice(len(walls),n,p=np.array([12,12,10,8,8,6,7,6,7,4,3,3,4,7,3])/100.)],7)
yw=np.array([[244,242,236],[238,230,214],[214,150,130],[232,214,176],[196,206,204],[170,86,70]],np.float32); wc[yali]=jit(yw[rng.integers(0,6,n)],6)[yali]
wc[unf]=jit(np.array([[186,112,84]],np.float32).repeat(n,0),10)[unf]
gl=np.isin(st,[9,10,11]); wc[gl]=jit(np.array([[214,220,226],[200,212,222],[222,222,220]],np.float32)[rng.integers(0,3,n)],8)[gl]
wc[ind]=jit(np.array([[206,208,206],[188,198,206],[214,206,188],[170,176,180]],np.float32)[rng.integers(0,4,n)],8)[ind]
wc[rel]=jit(np.array([[208,198,178],[222,214,198],[196,188,172]],np.float32)[rng.integers(0,3,n)],5)[rel]
wc=wc.clip(30,252).astype(np.uint8)
seed=rng.integers(0,8,n).astype(np.uint8)
# ---------- özel modeller (oyunda ayrı yapılacak): taban izini çıkar
special=['Ayasofya','Sultanahmet Camii','Süleymaniye Camii','Galata Kulesi','Büyük Çamlıca Camii','Büyük Mecidiye Camii','Beyazıt Kulesi Anıt Müzesi','Çamlıca Televizyon Kulesi','Endem TV Kulesi']
drop=B['ug'].copy()
for s in special:
    m=ad==s
    if m.any(): i=np.where(m)[0]; i=i[np.argmax(ar[i])]; drop[i]=True; print('özel',s,round(cx[i]),round(cy[i]),round(ar[i]))
parent=np.array([bool(x) for x in A['hp']])
sea=(np.asarray(sea5)[np.clip(((HALF-cy)/5).astype(int),0,16383),np.clip(((cx+HALF)/5).astype(int),0,16383)]==1)
drop|=(ar<9); drop|=(np.abs(cx)>HALF)|(np.abs(cy)>HALF)
# pist üstündeki hatalı ML binaları at
import csv
for rr in csv.DictReader(open(D+'oa_runways.csv')):
    if rr['airport_ident'] in('LTFM','LTBA','LTFJ','LTBW','LTBX','LTBP') and rr['closed']=='0' and rr['le_latitude_deg']:
        a=np.array(ll2xy(float(rr['le_longitude_deg']),float(rr['le_latitude_deg']))); e=np.array(ll2xy(float(rr['he_longitude_deg']),float(rr['he_latitude_deg']))); v=e-a; L=np.hypot(*v)
        t=((cx-a[0])*v[0]+(cy-a[1])*v[1])/L; dd=np.abs((cx-a[0])*v[1]-(cy-a[1])*v[0])/L; drop|=(t>-250)&(t<L+250)&(dd<75)
mosque=(cls=='mosque')&~drop&(ar>70)
print('silinen',drop.sum(),'cami',mosque.sum(),'parçalı',parent.sum())
np.savez(D+'bld_final.npz',H=H.astype(np.float32),floors=floors,rk=rk,rc=rc,st=st,wc=wc,seed=seed,drop=drop,mosque=mosque,parent=parent,cx=cx,cy=cy,ar=ar,ndvi=ndvi)
print('stil',np.bincount(st)); print('yükseklik',np.percentile(H,[1,10,25,50,75,90,99]))
