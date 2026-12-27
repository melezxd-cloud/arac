import ctypes,numpy as np
_l=ctypes.CDLL('/home/claude/work/bake/etcw.so'); _l.etc_mips.restype=ctypes.c_long
_b=np.empty(8<<20,np.uint8)
def etc(a,mips=True):
    a=np.ascontiguousarray(a); n=a.shape[0]; ch=1 if a.ndim==2 else a.shape[2]
    global _b
    if _b.size<n*n*2: _b=np.empty(n*n*2,np.uint8)
    r=_l.etc_mips(a.ctypes.data_as(ctypes.c_void_p),n,ch,int(mips),_b.ctypes.data_as(ctypes.c_void_p)); return _b[:r].tobytes()
