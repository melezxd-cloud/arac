# Tek dosyalık karo paketi: 'ISTP', sürüm, adet, 0 | (key u32, size u32, off u64)*adet | veri (16 bayt hizalı)
import struct, os
def key(L,tx,ty): return (L<<20)|(ty<<10)|tx
class Writer:
    def __init__(s,path): s.p=path; s.f=open(path+'.dat','wb'); s.e=[]; s.o=0
    def add(s,k,b):
        s.e.append((k,len(b),s.o)); s.f.write(b); pad=(-len(b))%16; s.f.write(b'\0'*pad); s.o+=len(b)+pad
    def close(s,ver=1):
        s.f.close(); s.e.sort(); n=len(s.e); base=16+16*n; pad=(-base)%4096; base+=pad
        with open(s.p,'wb') as o:
            o.write(struct.pack('<4sIII',b'ISTP',ver,n,base))
            for k,z,off in s.e: o.write(struct.pack('<IIQ',k,z,off+base))
            o.write(b'\0'*pad)
            with open(s.p+'.dat','rb') as f:
                while True:
                    b=f.read(1<<24)
                    if not b: break
                    o.write(b)
        os.remove(s.p+'.dat'); return n,os.path.getsize(s.p)
class Reader:
    def __init__(s,path):
        s.f=open(path,'rb'); m,v,n,b=struct.unpack('<4sIII',s.f.read(16)); d=s.f.read(16*n); s.e={k:(o,z) for k,z,o in struct.iter_unpack('<IIQ',d)}
    def get(s,k): o,z=s.e[k]; s.f.seek(o); return s.f.read(z)
