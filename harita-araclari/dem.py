from geo import *
import rasterio, glob
from rasterio.warp import reproject, Resampling
from rasterio.transform import from_origin
import scipy.ndimage as ndi, csv
N=4096; R=20.0
T=from_origin(-HALF,HALF,R,R)
h=np.full((N,N),0,np.float32)
for f in glob.glob('/home/claude/work/dl/Copernicus*N4[01]_00_E02[89]*.tif'):
    with rasterio.open(f) as ds:
        d=np.full((N,N),-9999,np.float32); reproject(rasterio.band(ds,1),d,dst_transform=T,dst_crs=CRS_LOCAL,resampling=Resampling.cubic,dst_nodata=-9999); h=np.where(d>-9000,d,h)
print('ham DEM',h.min(),h.max())
# --- su maskesi (5 m), karo dokularıyla aynı kaynaktan
wg,wa=load('water','subtype,class,names.primary as ad',"ST_GeometryType(geometry) in ('POLYGON','MULTIPOLYGON') and subtype not in ('human_made','physical') and coalesce(class,'')<>'wastewater'")
sub=np.array(wa['subtype'],dtype=object)
W5=np.zeros((16384,16384),np.uint8)
fill(W5,wg[sub=='ocean'],255,5.0)
print('deniz oranı',(W5>0).mean())
L5=np.zeros_like(W5); fill(L5,wg[sub!='ocean'],255,5.0)
np.save(D+'water5.npy',np.where(W5>0,1,np.where(L5>0,2,0)).astype(np.uint8))
sea=cv2.resize(W5,(N,N),interpolation=cv2.INTER_AREA)>127
lake=cv2.resize(L5,(N,N),interpolation=cv2.INTER_AREA)>127
# --- bina örtüsü: DSM'den bina kabarıklığını temizle
bg,_=load('building')
cen=shapely.centroid(bg); area=shapely.area(bg); cx=shapely.get_x(cen); cy=shapely.get_y(cen)
cov=np.zeros((N,N),np.float32); ix=((cx+HALF)/R).astype(int); iy=((HALF-cy)/R).astype(int); ok=(ix>=0)&(ix<N)&(iy>=0)&(iy<N)
np.add.at(cov,(iy[ok],ix[ok]),np.minimum(area[ok],1600)); cov=cv2.GaussianBlur(cov/(R*R),(0,0),2.5)
ker=cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(9,9))
op=cv2.morphologyEx(h,cv2.MORPH_OPEN,ker); op=cv2.GaussianBlur(op,(0,0),2.2)
wb=np.clip((cov-0.03)/0.10,0,1); wb=cv2.GaussianBlur(wb,(0,0),2)
g=h*(1-wb)+op*wb
g=cv2.GaussianBlur(g,(0,0),0.8)
# --- deniz ve göller
g[sea]=0
lab,n=ndi.label(lake)
for i,s in enumerate(ndi.find_objects(lab),1):
    m=lab[s]==i; z=float(np.median(h[s][m])); 
    if z<1.5: z=0.0
    g[s][m]=z
# kıyıda kara en az 1.2 m
land=~sea; dist=cv2.distanceTransform(land.astype(np.uint8),cv2.DIST_L2,5)
g=np.where(land&~lake,np.maximum(g,np.minimum(1.4+0.05*dist,2.5)),g)
# --- havalimanı düzleme: gerçek pist eşik kotları (OurAirports)
ft=0.3048; rw=[]
yy,xx=np.mgrid[0:N,0:N]; X=(xx+0.5)*R-HALF; Y=HALF-(yy+0.5)*R
el={}
for r in csv.DictReader(open(D+'oa_runways.csv')):
    if r['airport_ident'] in('LTFM','LTBA','LTFJ','LTBW','LTBX','LTBP') and r['le_latitude_deg'] and r['he_latitude_deg']:
        a=ll2xy(float(r['le_longitude_deg']),float(r['le_latitude_deg'])); b=ll2xy(float(r['he_longitude_deg']),float(r['he_latitude_deg']))
        def e(p,v):
            if v: return float(v)*ft
            i,j=int((p[0]+HALF)/R),int((HALF-p[1])/R); return float(np.median(g[j-3:j+4,i-3:i+4]))
        rw.append((r['airport_ident'],r['le_ident'],a,b,e(a,r['le_elevation_ft']),e(b,r['he_elevation_ft']),r['closed']))
for q in rw: print(q[0],q[1],[round(v) for v in q[2]+q[3]],round(q[4],1),round(q[5],1))
apg,apa=load('infrastructure','class,names.primary as ad',"class in ('international_airport','military_airport','airport') and ST_GeometryType(geometry) in ('POLYGON','MULTIPOLYGON')")
def flatten(ids,pad,blend,poly=None):
    """pist kotlarından ağırlıklı düzlem (IDW) kur, çevresini yumuşat"""
    global g
    num=np.zeros((N,N),np.float64); den=np.zeros((N,N),np.float64); dmin=np.full((N,N),1e9,np.float32)
    for (ap,le,a,b,ea,eb,cl) in rw:
        if ap not in ids: continue
        dx,dy=b[0]-a[0],b[1]-a[1]; L2=dx*dx+dy*dy; t=((X-a[0])*dx+(Y-a[1])*dy)/L2; tc=np.clip(t,-0.02,1.02)
        d=np.hypot(X-(a[0]+tc*dx),Y-(a[1]+tc*dy)); w=1/(d+15)**3; num+=w*(ea+(eb-ea)*np.clip(t,-0.05,1.05)); den+=w; dmin=np.minimum(dmin,d)
    z=(num/den).astype(np.float32)
    if poly is not None:
        m=np.zeros((N,N),np.uint8); fill(m,poly,255,R); dmin=np.minimum(dmin,cv2.distanceTransform((m==0).astype(np.uint8),cv2.DIST_L2,5)*R+0)
    w=np.clip(1-(dmin-pad)/blend,0,1); w=w*w*(3-2*w); w[sea]=0; g=g*(1-w)+z*w
ad=np.array([str(a) for a in apa['ad']],dtype=object)
print('havalimanı poligonları',ad.tolist())
flatten(['LTFM'],250,900,apg[np.array(['stanbul Hava' in a for a in ad])])
flatten(['LTFJ'],220,450); flatten(['LTBA'],180,350); flatten(['LTBW'],70,160); flatten(['LTBX'],120,250); flatten(['LTBP'],100,200)
g=np.clip(g,0,650); print('son',g.min(),g.max())
np.save(D+'h20.npy',g.astype(np.float32)); np.save(D+'sea20.npy',sea); np.save(D+'cov20.npy',cov)
gy,gx=np.gradient(g,R); sh=np.clip(0.72+(-gx*0.7+gy*0.7)*2.2,0,1.3)
im=np.clip(np.dstack([sh*210,sh*215,sh*200]),0,255); im[sea]=(130,80,40); im[lake]=(170,120,50)
cv2.imwrite('/tmp/dem.jpg',cv2.resize(im.astype(np.uint8),(1024,1024),interpolation=cv2.INTER_AREA))
