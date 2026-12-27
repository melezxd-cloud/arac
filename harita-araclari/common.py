# Ortak tanımlar: dünya 81.92 km kare, merkezi 41.04N 29.0E, yerel TM projeksiyonu
import os
for _k in ('CURL_CA_BUNDLE','GDAL_CURL_CA_BUNDLE','SSL_CERT_FILE'): os.environ.setdefault(_k,'/root/.ccr/ca-bundle.crt')
os.environ.setdefault('GDAL_DISABLE_READDIR_ON_OPEN','EMPTY_DIR')
import numpy as np, pyproj
LAT0,LON0=41.04,29.0
HALF=40960.0; SIZE=81920.0
CRS_LOCAL=f"+proj=tmerc +lat_0={LAT0} +lon_0={LON0} +k=1 +x_0=0 +y_0=0 +ellps=WGS84 +units=m +no_defs"
_fw=pyproj.Transformer.from_crs(4326,CRS_LOCAL,always_xy=True)
_bw=pyproj.Transformer.from_crs(CRS_LOCAL,4326,always_xy=True)
def ll2xy(lon,lat): return _fw.transform(lon,lat)   # x doğu, y kuzey (metre)
def xy2ll(x,y): return _bw.transform(x,y)
D='/home/claude/work/data/'
