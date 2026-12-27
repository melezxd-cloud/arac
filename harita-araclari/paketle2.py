# tek karışık temel paket (APK içi) + öncelik sırasına dizilmiş ≤96 MB'lık indirme paketleri. Anahtar üst baytı: katman türü
import numpy as np, struct, json, os, sys, hashlib, glob
O='/home/claude/work/out/'; Y='/home/claude/work/dag2/'; os.makedirs(Y,exist_ok=True); D=np.dtype([('k','<u4'),('s','<u4'),('o','<u8')])
def idx(p): f=open(O+p+'.pak','rb'); m,v,n,b=struct.unpack('<4sIII',f.read(16)); return np.frombuffer(f.read(16*n),D)
KAY=[('zemin6',0),('zemin7',0),('zemin8',0),('bina0',1),('bina1',2),('bina2',3),('bina2y',3),('isik0',4),('isik1',4),('yardimci',5),('carpisma',6)]
bs={int(k):int(s) for k,s in zip(idx('bina1')['k'],idx('bina1')['s'])}; ALAN=[(-22223,-26208,5200,3.0),(26573,16035,3800,3.0),(-14831,7531,3000,1.0),(-38020,-7140,1800,6.0),(18219,5197,1800,7.0),(31964,39193,1800,14.0)]; ESIK=21000
E=[]
for fi,(p,tur) in enumerate(KAY):
    a=idx(p); l=(a['k']>>20).astype(int); s=81920.0/(1<<l).astype(float); x=-40960+((a['k']&1023)+.5)*s; z=-40960+(((a['k']>>10)&1023)+.5)*s; tut=np.ones(len(a),bool); al=lambda k=1.0: np.any([np.hypot(x-u,z-v)<r*k for u,v,r,_ in ALAN],0)
    if p=='zemin7': yog=np.array([bs.get(int(k),0) for k in a['k']]); bog=(np.abs(x-(1500-z*.42))<3600)&(z>-21000)&(z<9000); tut=(yog>ESIK)|al()|(bog&(yog>400))
    if p=='zemin8': y8=np.array([bs.get((7<<20)|((((int(k)>>10)&1023)//2)<<10)|((int(k)&1023)//2),0) for k in a['k']]); tut=(y8>52000)|al(.72)
    dk=np.maximum(np.hypot(x-300,z-300)-s*.4,0)/1000; dh=np.min([np.maximum(np.hypot(x-u,z-v)-r*.5-s*.4,0)/1000*1.3+e for u,v,r,e in ALAN],0); d=np.minimum(dk,dh)
    ek={('zemin6'):np.where(l<=4,-2000,np.where(l==5,-1000,0)),'zemin7':6.,'zemin8':9.5,'bina0':6.,'bina1':1.,'bina2':-900,'bina2y':-880,'isik0':2.,'isik1':-900,'yardimci':1.,'carpisma':-1500}[p]
    sk=d+ek
    for i in np.where(tut)[0]: E.append((sk[i] if np.ndim(sk) else sk,fi,int(a['k'][i])|(tur<<24),int(a['s'][i]),int(a['o'][i]),d[i],l[i]))
E.sort(key=lambda e:e[0]); top=sum(e[3] for e in E); print('karo',len(E),'toplam MB',round(top/1e6))
def temelde(e):
    s,fi,k,b,o,d,l=e; p=KAY[fi][0]
    return {'zemin6':l<=4 or (l==5 and d<14) or (l==6 and d<6.6),'zemin7':d<3.0,'zemin8':d<1.25,'bina0':d<3.0,'bina1':d<5.2,'bina2':d<18,'bina2y':d<7,'isik0':d<5.2,'isik1':d<20,'yardimci':d<5.2,'carpisma':True}[p]
KUCUK='-kucuk' in sys.argv
def kucukte(e):
    s,fi,k,b,o,d,l=e; p=KAY[fi][0]; return {'zemin6':l<=2 or (l in(3,4,5,6) and d<{3:6,4:2.9,5:1.5,6:1.2}[l]),'zemin7':d<1.0,'zemin8':d<.3,'bina0':d<.7,'bina1':d<1.4,'bina2':d<3,'bina2y':d<1.5,'isik0':d<1,'isik1':d<3,'yardimci':d<1.2,'carpisma':d<3}[p]
if KUCUK: temelde=kucukte
T=[e for e in E if temelde(e)]; K=[e for e in E if not temelde(e)]; print('temel MB',round(sum(e[3] for e in T)/1e6),{KAY[f][0]:round(sum(e[3] for e in T if e[1]==f)/1e6) for f in range(len(KAY))}); 
G=[]; c=[]; t=0
for e in K:
    if t+e[3]+32>95.5e6: G.append(c); c=[]; t=0
    c.append(e); t+=e[3]+32
G.append(c); print('indirme paketi',len(G),'toplam MB',round(sum(e[3] for e in K)/1e6)); [print(i+1,round(sum(e[3] for e in g)/1e6),'MB',{KAY[f][0]:sum(1 for e in g if e[1]==f) for f in range(len(KAY)) if any(e[1]==f for e in g)}) for i,g in enumerate(G)] if '-ayr' in sys.argv else None
if '-yaz' in sys.argv:
    fs=[open(O+p+'.pak','rb') for p,_ in KAY]; [os.remove(f) for f in glob.glob(Y+'*') if not KUCUK]
    def yaz(ad,L):
        L=sorted(L,key=lambda e:e[2]); n=len(L); bas=(16+16*n+15)//16*16; H=np.zeros(n,D); o=bas
        for i,e in enumerate(L): H[i]=(e[2],e[3],o); o=(o+e[3]+15)//16*16
        with open(Y+ad,'wb') as f:
            f.write(struct.pack('<4sIII',b'ISTK',1,n,bas)+H.tobytes())
            for i,e in enumerate(L): f.write(b'\0'*(int(H[i]['o'])-f.tell())); fs[e[1]].seek(e[4]); f.write(fs[e[1]].read(e[3]))
        h=hashlib.md5()
        with open(Y+ad,'rb') as f:
            while (b:=f.read(1<<22)): h.update(b)
        return {'ad':ad,'boy':os.path.getsize(Y+ad),'md5':h.hexdigest()}
    if KUCUK: Y='/home/claude/work/kucuk/'; os.makedirs(Y,exist_ok=True); print(yaz('temel_kucuk.pak',T)); sys.exit()
    print(yaz('temel.pak',T)); R=[yaz(f'h{i+1:02d}.pak',g) for i,g in enumerate(G)]; json.dump(R,open('/home/claude/ucus/data/ekpaket.json','w')); print('yazıldı',len(R),'en büyük',max(r['boy'] for r in R))
