import duckdb, time, sys, os
REL='2026-12-16.0'
OUT='/home/claude/work/data/ov/'
# lon/lat bbox of the 82 km world, with small margin
W,S,E,N=28.49,40.65,29.51,41.43
c=duckdb.connect()
c.execute("LOAD httpfs; LOAD spatial; SET s3_region='us-west-2'; SET threads=8; SET memory_limit='4GB'; SET preserve_insertion_order=false;")
try: c.execute("SET http_proxy='http://127.0.0.1:45121'")
except Exception as e: print(e)
jobs={
 'infrastructure':('base','infrastructure'),
 'water':('base','water'),
 'land_use':('base','land_use'),
 'land':('base','land'),
 'land_cover':('base','land_cover'),
 'segment':('transportation','segment'),
 'building':('buildings','building'),
 'building_part':('buildings','building_part'),
 'place':('places','place'),
 'division':('divisions','division'),
}
for k in (sys.argv[1:] or jobs):
    th,ty=jobs[k]; t=time.time(); out=OUT+k+'.parquet'
    if os.path.exists(out): print('var',k); continue
    q=f"""COPY (SELECT * FROM read_parquet('s3://overturemaps-us-west-2/release/{REL}/theme={th}/type={ty}/*', hive_partitioning=0)
     WHERE bbox.xmax>{W} AND bbox.xmin<{E} AND bbox.ymax>{S} AND bbox.ymin<{N}) TO '{out}.tmp' (FORMAT PARQUET, COMPRESSION ZSTD)"""
    try:
        c.execute(q); os.rename(out+'.tmp',out)
        n=c.execute(f"select count(*) from '{out}'").fetchone()[0]
        print(k,n,'rows',os.path.getsize(out)//1000000,'MB',round(time.time()-t),'s',flush=True)
    except Exception as e: print(k,'FAIL',str(e)[:400],flush=True)
