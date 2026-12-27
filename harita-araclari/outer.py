import sys; sys.path.insert(0,'/home/claude/work/bake')
from common import *
import requests, rasterio, cv2, time
from rasterio.warp import reproject, Resampling
from rasterio.transform import from_origin
from concurrent.futures import ThreadPoolExecutor
OH=122880.0; ON=4096; OT=from_origin(-OH,OH,2*OH/ON,2*OH/ON)
def best(grid):
    fs=[]
    for yr in (2025,2026):
        r=requests.post('https://earth-search.aws.element84.com/v1/search',json={"collections":["sentinel-2-l2a"],"datetime":f"{yr}-05-15T00:00:00Z/{yr}-09-15T00:00:00Z","limit":60,
          "query":{"grid:code":{"eq":"MGRS-"+grid},"eo:cloud_cover":{"lt":15}}},timeout=60).json()
        fs+=r.get('features',[])
    fs.sort(key=lambda f:f['properties']['eo:cloud_cover']+0.25*f['properties'].get('s2:nodata_pixel_percentage',0))
    return [f['assets'] for f in fs[:4]]
acc=np.zeros((ON,ON,3),np.float32); wt=np.zeros((ON,ON),np.float32)
def load(a):
    href,band=a
    with rasterio.open('/vsicurl/'+href,overview_level=2) as ds:   # 80 m
        d=np.zeros((ON,ON),np.uint16)
        reproject(rasterio.band(ds,1),d,dst_transform=OT,dst_crs=CRS_LOCAL,resampling=Resampling.bilinear); return d
tiles={}
for g in ['35TPF','35TQF','35TNF','35TPE','35TQE','35TNE','35TPG','35TNG','35TQG','36TTK','36TTL','36TUK']:
    try: b=best(g)
    except Exception as e: print(g,'err',e); continue
    if not b: print(g,'yok'); continue
    t=time.time(); lay=[]
    for assets in b[:3]:
        try:
            with ThreadPoolExecutor(3) as ex: rgb=np.stack(list(ex.map(load,[(assets[k]['href'],k) for k in ('red','green','blue')])),-1)
            lay.append(rgb.astype(np.float32))
        except Exception as e: print(g,'x',str(e)[:80])
    if not lay: continue
    L=np.stack(lay); L[L==0]=np.nan
    m=np.nan_to_num(np.nanmin(np.where(np.isnan(L),1e9,L),0)); m[m>=1e9]=0
    ok=(m.min(-1)>0).astype(np.uint8); d=cv2.distanceTransform(ok,cv2.DIST_L2,3); w=np.clip(d/60,0,1)
    acc+=m*w[...,None]; wt+=w; print(g,len(lay),round(ok.mean(),3),round(time.time()-t),'s',flush=True)
o=acc/np.maximum(wt,1e-4)[...,None]; o[wt<1e-4]=0
np.save(D+'outer_rgb.npy',o.astype(np.uint16))
# dış yükseklik
import glob
h=np.zeros((ON,ON),np.float32)
for f in glob.glob('/home/claude/work/dl/Copernicus*.tif'):
    with rasterio.open(f) as ds:
        d=np.full((ON,ON),-9999,np.float32); reproject(rasterio.band(ds,1),d,dst_transform=OT,dst_crs=CRS_LOCAL,resampling=Resampling.average,dst_nodata=-9999); h=np.where(d>-9000,d,h)
np.save(D+'outer_h.npy',h); print('dış yükseklik max',h.max())
s=np.clip(o/10000/0.28,0,1)**(1/1.9); cv2.imwrite('/tmp/outer.jpg',cv2.resize((s[...,::-1]*255).astype(np.uint8),(1024,1024),interpolation=cv2.INTER_AREA))
