import sys; sys.path.insert(0,'/home/claude/work/bake')
from common import *
import duckdb, shapely, cv2
def load(kind,cols='',where='true'):
    """Overture katmanını yerel metreye çevrilmiş shapely geometrileri + sütunlarla döndürür"""
    c=duckdb.connect(); c.execute("LOAD spatial; SET lambda_syntax='ENABLE_SINGLE_ARROW'")
    q=f"select ST_AsWKB(geometry) g {(','+cols) if cols else ''} from '{D}ov/{kind}.parquet' where {where}"
    t=c.sql(q).to_arrow_table()
    g=shapely.from_wkb(np.array(t.column('g').to_pylist(),dtype=object))
    xy=shapely.get_coordinates(g); x,y=ll2xy(xy[:,0],xy[:,1]); g=shapely.set_coordinates(g,np.stack([x,y],1))
    return g,{n:t.column(n).to_pylist() for n in t.column_names if n!='g'}
def px(coords,res,ox=-HALF,oy=HALF,shift=4):
    """yerel metre -> piksel sabit nokta (satır aşağı=güney)"""
    s=1<<shift
    a=np.empty((len(coords),2),np.int32); a[:,0]=np.round(((coords[:,0]-ox)/res-0.5)*s); a[:,1]=np.round(((oy-coords[:,1])/res-0.5)*s); return a
def fill(img,geoms,val,res,ox=-HALF,oy=HALF,aa=False):
    lt=cv2.LINE_AA if aa else cv2.LINE_8
    for p in shapely.get_parts(geoms):
        if p.geom_type!='Polygon' or p.is_empty: continue
        rings=[px(shapely.get_coordinates(p.exterior),res,ox,oy)]+[px(shapely.get_coordinates(r),res,ox,oy) for r in p.interiors]
        cv2.fillPoly(img,rings,val,lt,4)
def lines(img,geoms,widths,val,res,ox=-HALF,oy=HALF,aa=False):
    lt=cv2.LINE_AA if aa else cv2.LINE_8
    for g,w in zip(geoms,widths):
        for p in shapely.get_parts(g):
            if p.geom_type=='LineString': cv2.polylines(img,[px(shapely.get_coordinates(p),res,ox,oy)],False,val,max(1,int(round(w/res))),lt,4)
