# Her bina için yükseklik, çatı tipi, renk ve cephe stili üretir (OSM kat sayısı + WSF3D + uydu rengi)
from geo import *
from scipy.spatial import cKDTree
import pickle, time
t0=time.time()
g,a=load('building','height,min_height,num_floors,class,subtype,roof_shape,roof_height,names.primary as ad,facade_color,roof_color,is_underground,has_parts,sources[1].dataset as src')
n=len(g); print(n,round(time.time()-t0),'s')
F=lambda k,d=np.nan: np.array([d if v is None else v for v in a[k]],dtype=np.float32)
H=F('height'); FL=F('num_floors'); MH=F('min_height',0.0)
cls=np.array([v or '' for v in a['class']],dtype=object); sub=np.array([v or '' for v in a['subtype']],dtype=object)
ug=np.array([bool(v) for v in a['is_underground']])
ar=shapely.area(g); c=shapely.centroid(g); cx=shapely.get_x(c); cy=shapely.get_y(c)
per=shapely.length(g)
known=np.where(np.isfinite(H)&(H>2),H,np.where(np.isfinite(FL)&(FL>0),FL*3.05+1.0,np.nan))
wsf=np.load(D+'wsf3d_h80.npy')*0.1; wsf[wsf<0]=0
wsf=cv2.GaussianBlur(wsf,(0,0),0.7)
iy=np.clip(((HALF-cy)/80).astype(int),0,1023); ix=np.clip(((cx+HALF)/80).astype(int),0,1023); w=wsf[iy,ix]
k=np.isfinite(known)&(ar>60)&(ar<1500)&(known<60)
print('bilinen',k.sum())
for lo,hi in [(0.1,3),(3,6),(6,9),(9,12),(12,18),(18,30),(30,90)]:
    m=k&(w>=lo)&(w<hi); print(f'WSF {lo}-{hi}: n={m.sum()} bilinen medyan={np.median(known[m]) if m.any() else None}')
# komşu bilinenlerden mesafe ağırlıklı kestirim
T=cKDTree(np.stack([cx[k],cy[k]],1)); d,ii=T.query(np.stack([cx,cy],1),k=6,workers=2)
kv=known[k][ii]; ww=1/(d+25)**2; nb=(kv*ww).sum(1)/ww.sum(1); conf=np.clip(1-(d[:,0]-60)/300,0,1)
np.savez(D+'bld_base.npz',cx=cx,cy=cy,ar=ar,per=per,H=H,FL=FL,MH=MH,known=known,wsf=w,nb=nb,conf=conf,ug=ug)
pickle.dump(dict(cls=cls,sub=sub,ad=a['ad'],roof=a['roof_shape'],rh=a['roof_height'],fc=a['facade_color'],rc=a['roof_color'],hp=a['has_parts'],src=a['src']),open(D+'bld_attr.pkl','wb'))
with open(D+'bld_geom.pkl','wb') as f: pickle.dump(shapely.to_wkb(g),f)
print('alan yüzdelik',np.percentile(ar,[1,5,25,50,75,95,99]),'nokta sayısı ort',shapely.get_num_coordinates(g).mean(),round(time.time()-t0),'s')
