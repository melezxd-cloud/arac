import sys; sys.path.insert(0,'/home/claude/work/bake')
from common import *
import glob, ctypes
lib=ctypes.CDLL('/home/claude/work/bake/med.so')
sc=sorted({f.rsplit('_',1)[0] for f in glob.glob(D+'s2/*_B04.npy')}); N=8192; out=[]
for b in ('B04','B03','B02','B08'):
    ms=[np.load(f'{s}_{b}.npy') for s in sc]
    P=(ctypes.POINTER(ctypes.c_uint16)*len(ms))(*[m.ctypes.data_as(ctypes.POINTER(ctypes.c_uint16)) for m in ms])
    o=np.zeros((N,N),np.uint16)
    lib.lowmed(P,len(ms),ctypes.c_size_t(N*N),o.ctypes.data_as(ctypes.POINTER(ctypes.c_uint16)))
    out.append(o); print(b,np.percentile(o[::16,::16],[1,25,50,75,99]),flush=True); del ms
np.save(D+'s2_med.npy',np.stack(out,-1))
