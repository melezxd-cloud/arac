from geo import *
import ctypes, pickle, time, sys
from multiprocessing import Pool
from pak import *
OUT='/home/claude/work/out/'
g20=np.load(D+'h20.npy')
hv=np.zeros((4097,4097),np.float32); p=np.pad(g20,1,mode='edge'); hv=(p[:-1,:-1]+p[1:,:-1]+p[:-1,1:]+p[1:,1:])/4
sea=np.load(D+'sea20.npy'); sp=np.pad(sea,1,mode='edge'); allsea=sp[:-1,:-1]&sp[1:,:-1]&sp[:-1,1:]&sp[1:,1:]; hv[allsea]=0
np.save(D+'hv20.npy',hv)
def ground(x,y):
    u=(x+HALF)/20; v=(HALF-y)/20; i=np.clip(u.astype(int),0,4095); j=np.clip(v.astype(int),0,4095); fu=np.clip(u-i,0,1); fv=np.clip(v-j,0,1)
    return hv[j,i]*(1-fu)*(1-fv)+hv[j,i+1]*fu*(1-fv)+hv[j+1,i]*(1-fu)*fv+hv[j+1,i+1]*fu*fv
F=np.load(D+'bld_final.npz'); g=shapely.from_wkb(pickle.load(open(D+'bld_geom.pkl','rb')))
n0=len(g)
# has_parts olan binaların parçalarını ekle, ana izi çıkar
pg,pa=load('building_part','building_id,height,min_height,num_floors')
c=duckdb.connect(); c.execute('LOAD spatial'); ids=[r[0] for r in c.execute(f"select id from '{D}ov/building.parquet'").fetchall()]; idx={i:k for k,i in enumerate(ids)}
par=np.array([idx.get(b,-1) for b in pa['building_id']]); okp=(par>=0)&~F['drop'][np.maximum(par,0)]
print('parça',len(pg),okp.sum())
drop=F['drop'].copy(); drop[np.unique(par[okp])]=True
f={k:F[k] for k in ('H','floors','rk','rc','st','wc','seed')}; sel=par[okp]
ph=np.array([np.nan if v is None else v for v in pa['height']],np.float32)[okp]; pf=np.array([np.nan if v is None else v for v in pa['num_floors']],np.float32)[okp]; pm=np.array([0 if v is None else v for v in pa['min_height']],np.float32)[okp]
ph=np.where(np.isfinite(ph),ph,np.where(np.isfinite(pf),pf*3.2+1,f['H'][sel])); pm=np.minimum(pm,ph-1)
H=np.concatenate([f['H'],ph]); rk=np.concatenate([f['rk'],np.where(ph>30,1,f['rk'][sel])]).astype(np.uint8); rc=np.concatenate([f['rc'],f['rc'][sel]]); wc=np.concatenate([f['wc'],f['wc'][sel]]); st=np.concatenate([f['st'],np.where((ph>70)&(f['st'][sel]<8),10,f['st'][sel])]).astype(np.uint8); seed=np.concatenate([f['seed'],f['seed'][sel]])
G=np.concatenate([g,pg[okp]]); mh=np.concatenate([np.zeros(n0,np.float32),pm]).astype(np.float32); drop=np.concatenate([drop,np.zeros(okp.sum(),bool)])
# çoklu poligonları en büyük parçaya indir
mp=shapely.get_type_id(G)==6
for i in np.where(mp)[0]:
    q=shapely.get_parts(G[i]); G[i]=q[np.argmax(shapely.area(q))]
n=len(G); fl=np.maximum(1,np.round(H/3.05)).astype(np.float32)
# halkalar
nr=shapely.get_num_interior_rings(G)+1; rings,ri=shapely.get_rings(G,return_index=True)
rc_=shapely.get_num_coordinates(rings); xy=shapely.get_coordinates(rings).astype(np.float32); ro=np.concatenate([[0],np.cumsum(rc_)]).astype(np.uint32); br=np.concatenate([[0],np.cumsum(nr)]).astype(np.uint32)
gz=ground(xy[:,0].astype(np.float64),xy[:,1].astype(np.float64)).astype(np.float32); own=np.repeat(ri,rc_)
z0=np.full(n,1e9,np.float32); np.minimum.at(z0,own,gz); zx=np.full(n,-1e9,np.float32); np.maximum.at(zx,own,gz)
zt=(z0+zx)/2+H; zt=np.maximum(zt,zx+2.2).astype(np.float32)
cen=shapely.centroid(G); cx=shapely.get_x(cen); cy=shapely.get_y(cen); ar=shapely.area(G)
xy=np.ascontiguousarray(xy)
# dükkân katı: işlek caddeye yakın apartmanlar
sg,_s=load('segment','class',"class in ('primary','secondary','tertiary','trunk','living_street','pedestrian')")
m=np.zeros((16384,16384),np.uint8); lines(m,sg,np.full(len(sg),8.0),255,5.0); d5=cv2.distanceTransform((m==0).astype(np.uint8),cv2.DIST_L2,3)*5
near=d5[np.clip(((HALF-cy)/5).astype(int),0,16383),np.clip(((cx+HALF)/5).astype(int),0,16383)]<24; del m,d5
shop=near&(fl>=3)&(st<=4); rng=np.random.default_rng(3); seed=np.where(shop,rng.integers(0,3,n),rng.integers(3,8,n)).astype(np.uint8)
np.savez(D+'bld_all.npz',cx=cx,cy=cy,ar=ar,H=H,fl=fl,z0=z0,zt=zt,rk=rk,rc=rc,st=st,wc=wc,seed=seed,drop=drop,mh=mh,xy=xy,ro=ro,br=br)
lib=ctypes.CDLL('/home/claude/work/bake/mesher.so'); lib.mesh_tile.restype=ctypes.c_long
P=lambda a: a.ctypes.data_as(ctypes.c_void_p)
rc=np.ascontiguousarray(rc);wc=np.ascontiguousarray(wc)
def job(a):
    L,tx,ty,lod,ids=a; S=81920/2**L; ox=-HALF+(tx+0.5)*S; oy=HALF-(ty+0.5)*S; buf=np.empty(48<<20,np.uint8)
    ids=np.ascontiguousarray(ids.astype(np.uint32))
    r=lib.mesh_tile(P(xy),P(ro),P(br),P(ids),len(ids),lod,ctypes.c_float(ox),ctypes.c_float(oy),P(z0),P(zt),P(fl),P(rk),P(rc),P(st),P(wc),P(seed),P(mh),P(buf),ctypes.c_long(buf.size))
    if r<0: print('taştı',L,tx,ty); return key(L,tx,ty),b''
    return key(L,tx,ty),buf[:r].tobytes()
if __name__=='__main__':
    ok=np.where(~drop)[0]
    for lod,L,name in [(0,7,'bina0'),(1,7,'bina1'),(2,7,'bina2y'),(2,5,'bina2')]:
        t=time.time(); S=81920/2**L; q=ok if lod<2 else ok[((H[ok]>=16.5)&(ar[ok]>90))|((ar[ok]>1500))]
        tx=np.clip(((cx[q]+HALF)/S).astype(int),0,2**L-1); ty=np.clip(((HALF-cy[q])/S).astype(int),0,2**L-1); k=ty*2**L+tx; o=np.argsort(k,kind='stable'); q=q[o]; k=k[o]; u,s=np.unique(k,return_index=True); s=np.append(s,len(q))
        jobs=[(L,int(a%2**L),int(a//2**L),lod,q[s[i]:s[i+1]]) for i,a in enumerate(u)]
        W=Writer(OUT+name+'.pak'); mxs=0
        with Pool(2) as pool:
            for kk,b in pool.imap(job,jobs,chunksize=8):
                if b: W.add(kk,b); mxs=max(mxs,len(b))
        print(name,'bina',len(q),W.close(),'en büyük karo',mxs//1024,'KB',round(time.time()-t),'s',flush=True)
