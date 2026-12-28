# temel.pak'ın dış kenarındaki karoları h29.pak'a taşır (APK gönderme sınırı için). h01–h28 değişmez.
import sys,io,contextlib,shutil,json
sys.argv=['paketle2.py']; buf=io.StringIO()
with contextlib.redirect_stdout(buf): exec(open('/home/claude/work/bake/paketle2.py').read())
yaz_=True
def ic(e):
    s,fi,k,b,o,d,l=e; p=KAY[fi][0]; c=CARP
    return {'zemin6':True,'zemin7':d<3.0*c,'zemin8':d<1.25*c,'bina0':d<3.0*c,'bina1':d<5.2*c,'bina2':True,'bina2y':True,'isik0':d<5.2*c,'isik1':True,'yardimci':d<5.2*c,'carpisma':True}[p]
for CARP in (.95,.92,.90,.88,.86,.84,.82,.80,.78):
    M=[e for e in T if not ic(e)]; print(CARP,'taşınan MB',round(sum(e[3] for e in M)/1e6,1),{KAY[f][0]:round(sum(e[3] for e in M if e[1]==f)/1e6,1) for f in range(len(KAY)) if any(e[1]==f for e in M)})
print('h29 şimdiki',round(sum(e[3] for e in G[28])/1e6,1),'paket sayısı',len(G),'temel',round(sum(e[3] for e in T)/1e6,1))
CARP=.78; M=[e for e in T if not ic(e)]; T2=[e for e in T if ic(e)]
eski={}
def anahtar(y):
    f=open(y,'rb'); m,v,n,b=struct.unpack('<4sIII',f.read(16)); a=np.frombuffer(f.read(16*n),D); return {int(k):int(s) for k,s in zip(a['k'],a['s'])}
for a in ['temel.pak']+[f'h{i:02d}.pak' for i in range(1,30)]: 
    q=anahtar(Y+a); assert not (eski.keys()&q.keys()),a; eski.update(q)
fs=[open(O+p+'.pak','rb') for p,_ in KAY]
def yaz(ad,L):
    L=sorted(L,key=lambda e:e[2]); n=len(L); bas=(16+16*n+15)//16*16; H=np.zeros(n,D); o=bas
    for i,e in enumerate(L): H[i]=(e[2],e[3],o); o=(o+e[3]+15)//16*16
    with open(Y+ad+'.yeni','wb') as f:
        f.write(struct.pack('<4sIII',b'ISTK',1,n,bas)+H.tobytes())
        for i,e in enumerate(L): f.write(b'\0'*(int(H[i]['o'])-f.tell())); fs[e[1]].seek(e[4]); f.write(fs[e[1]].read(e[3]))
    os.replace(Y+ad+'.yeni',Y+ad); h=hashlib.md5()
    with open(Y+ad,'rb') as f:
        while (b:=f.read(1<<22)): h.update(b)
    return {'ad':ad,'boy':os.path.getsize(Y+ad),'md5':h.hexdigest()}
print(yaz('temel.pak',T2)); r=yaz('h29.pak',G[28]+M); print(r)
yeni={}
for a in ['temel.pak']+[f'h{i:02d}.pak' for i in range(1,30)]:
    q=anahtar(Y+a); assert not (yeni.keys()&q.keys()),a; yeni.update(q)
print('karo sayısı',len(eski),len(yeni),'aynı mı',eski==yeni)
J='/home/claude/ucus/data/ekpaket.json'; R=json.load(open(J)); R=[r]+[x for x in R if x['ad']!='h29.pak']; json.dump(R,open(J,'w')); print('liste',len(R),R[0]['ad'],R[1]['ad'],'toplam',round(sum(x['boy'] for x in R)/1e9,3),'GB')
