import sys; sys.path.insert(0,'/home/claude/work/bake')
from common import *
import rasterio, os, time
from rasterio.warp import reproject, Resampling
from rasterio.transform import from_origin
from concurrent.futures import ThreadPoolExecutor
os.environ.update(GDAL_DISABLE_READDIR_ON_OPEN='EMPTY_DIR',CPL_VSIL_CURL_ALLOWED_EXTENSIONS='.tif',GDAL_HTTP_MULTIRANGE='YES',GDAL_HTTP_MERGE_CONSECUTIVE_RANGES='YES',GDAL_CACHEMAX='256',VSI_CACHE='TRUE')
scenes=['S2A_35TPF_20260727_1_L2A','S2A_35TPF_20250722_0_L2A','S2B_35TPF_20250705_0_L2A','S2A_35TPF_20250503_1_L2A','S2C_35TPF_20260516_0_L2A','S2A_35TPF_20250821_1_L2A','S2A_35TPF_20240506_0_L2A']
def url(s,b):
    d=s.split('_')[2]; return f"/vsicurl/https://sentinel-cogs.s3.us-west-2.amazonaws.com/sentinel-s2-l2a-cogs/35/T/PF/{d[:4]}/{int(d[4:6])}/{s}/{b}.tif"
N=8192; T=from_origin(-HALF,HALF,10,10)
def one(a):
    s,b=a; out=f"{D}s2/{s}_{b}.npy"
    if os.path.exists(out): return
    t=time.time()
    with rasterio.open(url(s,b)) as ds:
        dst=np.zeros((N,N),np.uint16)
        reproject(rasterio.band(ds,1),dst,dst_transform=T,dst_crs=CRS_LOCAL,resampling=Resampling.cubic,num_threads=1,warp_mem_limit=256)
    np.save(out,dst); print(s,b,dst.shape,int(np.median(dst)),round(time.time()-t),'s',flush=True)
os.makedirs(D+'s2',exist_ok=True)
with ThreadPoolExecutor(3) as ex: list(ex.map(one,[(s,b) for s in scenes for b in ('B04','B03','B02','B08')]))
