#!/usr/bin/env python3
"""yon_duzelt.py model.bin ... — köşe normallerini dışa çevirir, üçgen sarımını Godot'un ön yüz yönüne (saat yönü) getirir."""
import struct,numpy as np,sys
for y in sys.argv[1:]:
    b=bytearray(open(y,'rb').read()); n=struct.unpack_from('<I',b,4)[0]; o=8; dn=dt=tv=0
    for i in range(n):
        l=b[o]; o+=1+l; nv,ni=struct.unpack_from('<II',b,o); o+=8; op=o; on=op+nv*12; oc=on+nv*12; ou=oc+nv*4; oi=ou+nv*8; o=oi+ni*4
        p=np.frombuffer(b,np.float32,nv*3,op).reshape(-1,3); no=np.frombuffer(b,np.float32,nv*3,on).reshape(-1,3).copy(); ix=np.frombuffer(b,np.uint32,ni,oi).reshape(-1,3).copy()
        g=np.cross(p[ix[:,1]]-p[ix[:,0]],p[ix[:,2]]-p[ix[:,0]]).astype(np.float64); s=np.zeros(nv)
        for k in range(3): np.add.at(s,ix[:,k],(g*no[ix[:,k]]).sum(1))
        f=s<0; no[f]*=-1; dn+=int(f.sum()); tv+=nv; ix=ix[:,[0,2,1]]; dt+=len(ix)
        b[on:on+nv*12]=no.astype(np.float32).tobytes(); b[oi:oi+ni*4]=ix.astype(np.uint32).tobytes()
    open(y,'wb').write(b); print(y.split('/')[-1],'köşe',tv,'çevrilen normal',dn,'üçgen',dt)
