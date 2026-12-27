# harita paketlerini APK içi temel + oyunda indirilen HD olarak ikiye böler (toplam ≈ 3 GB)
import numpy as np, struct, json, os, sys
O='/home/claude/work/out/'; Y='/home/claude/work/dag/'; os.makedirs(Y,exist_ok=True)
D=np.dtype([('k','<u4'),('s','<u4'),('o','<u8')])
def idx(p): f=open(O+p+'.pak','rb'); m,v,n,b=struct.unpack('<4sIII',f.read(16)); return np.frombuffer(f.read(16*n),D)
def yaz(ad,kay):
    """kay: [(kaynak, seçili dizin)]"""
    n=sum(len(a) for _,a in kay); bas=(16+16*n+15)//16*16; H=np.zeros(n,D); i=0; o=bas; plan=[]
    for p,a in kay:
        a=a[np.argsort(a['k'],kind='stable')]
        for e in a: H[i]=(e['k'],e['s'],o); plan.append((p,int(e['o']),int(e['s']),o)); o=(o+int(e['s'])+15)//16*16; i+=1
    f=open(Y+ad,'wb'); f.write(struct.pack('<4sIII',b'ISTP',1,n,bas)+H.tobytes()); g={}
    for p,so,s,do in plan:
        if p not in g: g[p]=open(O+p+'.pak','rb')
        f.write(b'\0'*(do-f.tell())); g[p].seek(so); f.write(g[p].read(s))
    f.close(); print(ad,n,'karo',round(os.path.getsize(Y+ad)/1e6,1),'MB'); return os.path.getsize(Y+ad)
S7=640.0
def mer(a):
    l=a['k']>>20; s=81920.0/(1<<l).astype(float); return -40960+((a['k']&1023)+.5)*s,-40960+(((a['k']>>10)&1023)+.5)*s,l
z6,z7,z8,b0,b1=[idx(p) for p in('zemin6','zemin7','zemin8','bina0','bina1')]; bs={int(k):int(s) for k,s in zip(b1['k'],b1['s'])}
ALAN=[(-22223,-26208,5200),(26573,16035,3800),(-14831,7531,3000),(-38020,-7140,1800),(18219,5197,1800),(31964,39193,1800)]   # havalimanları çevresi
YK=[(-2300,2300,0),(-3400,2700,0),(344,2100,0)]
def al(x,z,k=1.0): return np.any([np.hypot(x-a,z-b)<r*k for a,b,r in ALAN],0)
# 1) kırsal L7 karoları at
x,z,_=mer(z7); yog=np.array([bs.get(int(k),0) for k in z7['k']]); bog=np.abs(x-(1500+(-z)*.42))<3600; bog&=(z>-21000)&(z<9000); tut=(yog>ESIK if (ESIK:=int(sys.argv[1]) if len(sys.argv)>1 else 15000) else 0)|al(x,z)|(bog&(yog>400)); z7s=z7[tut]; print('L7 kalan',len(z7s),round(z7s['s'].sum()/1e6))
# 2) L8: seyrek yerleri at
x8,z8_,_=mer(z8); y8=np.array([bs.get((7<<20)|((((int(k)>>10)&1023)//2)<<10)|((int(k)&1023)//2),0) for k in z8['k']]); t8=(y8>52000)|al(x8,z8_,.72); z8s=z8[t8]; print('L8 kalan',len(z8s),round(z8s['s'].sum()/1e6))
# 3) temel bölge: kalbin çevresi + pist kenarları
def temel(x,z,r): return (np.hypot(x-300,(z-300)*.92)<r)|(np.hypot(x+14831,z-7531)<2300)|(np.hypot(x-26573,z-16035)<2500)|(np.hypot(x+22223,z+26208)<3600)
def ayir(a,r): x,z,_=mer(a); m=temel(x,z,r); return a[m],a[~m]
z7a,z7b=ayir(z7s,7600); z8a,z8b=ayir(z8s,4700); b0a,b0b=ayir(b0,6500); print('temel L7',round(z7a['s'].sum()/1e6),'L8',round(z8a['s'].sum()/1e6),'bina0',round(b0a['s'].sum()/1e6),'| HD L7',round(z7b['s'].sum()/1e6),'L8',round(z8b['s'].sum()/1e6),'bina0',round(b0b['s'].sum()/1e6))
if '-yaz' in sys.argv:
    t=yaz('zemin_a.pak',[('zemin6',z6),('zemin7',z7a),('zemin8',z8a)]); t+=yaz('bina0_a.pak',[('bina0',b0a)])
    for p in('bina1','bina2','bina2y','isik0','isik1','yardimci','carpisma'): os.path.exists(Y+p+'.pak') or os.link(O+p+'.pak',Y+p+'.pak'); t+=os.path.getsize(Y+p+'.pak')
    e=[('istanbul_hd_zemin.pak',yaz('istanbul_hd_zemin.pak',[('zemin7',z7b),('zemin8',z8b)])),('istanbul_hd_bina.pak',yaz('istanbul_hd_bina.pak',[('bina0',b0b)]))]
    json.dump([{'ad':a,'boy':b} for a,b in e],open('/home/claude/ucus/data/ekpaket.json','w')); print('APK harita',round(t/1e6),'MB, HD',round(sum(b for _,b in e)/1e6),'MB, toplam',round((t+sum(b for _,b in e))/1e6))
