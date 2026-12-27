# Tüm kara karolarını üretir: L8 (0.6 m, seçili), L7 (1.25 m, tüm kara), L6 taban raster + ağaç rasteri
from ground import *
from etc import etc
from pak import Writer
from multiprocessing import Pool
import csv, sys
OUT='/home/claude/work/out/'
def hdset(K):
    cnt=np.diff(G['b_off']).reshape(128,128).astype(np.float32); cx=(np.arange(128)+.5)*T7-HALF; X,Y=np.meshgrid(cx,-cx); sc=np.minimum(cnt,900)/900.
    def boost(x,y,r,v): sc[np.hypot(X-x,Y-y)<r]+=v
    boost(-800,-900,7500,3); boost(1000,7000,3800,2); boost(9300,-4200,2600,2); boost(3500,-6500,3800,2); boost(6500,-9500,2600,1.2); boost(-11500,-6500,3200,1.2); boost(13500,-19500,4200,1.0); boost(9500,-20500,2600,1.0); boost(-31900,-1400,1500,1)
    w=np.load(D+'water5.npy',mmap_mode='r'); 
    for y in range(-1000,18500,320):  # Boğaz kıyıları
        xx=np.interp(y,[-1000,1500,3500,5000,7500,9500,12000,14500,17500],[600,3200,4700,5100,5400,6600,5600,8200,10800]); sc[(np.abs(X-xx)<1700)&(np.abs(Y-y)<330)]+=1.6
    for r in csv.DictReader(open(D+'oa_runways.csv')):
        if r['airport_ident'] in('LTFM','LTBA','LTFJ','LTBW') and r['closed']=='0' and r['le_latitude_deg']:
            a=np.array(ll2xy(float(r['le_longitude_deg']),float(r['le_latitude_deg']))); b=np.array(ll2xy(float(r['he_longitude_deg']),float(r['he_latitude_deg']))); v=b-a; L=np.hypot(*v); t=np.clip(((X-a[0])*v[0]+(Y-a[1])*v[1])/L,-500,L+500); sc[np.hypot(X-a[0]-v[0]/L*t,Y-a[1]-v[1]/L*t)<750]+=4
    return sc
def job(a):
    tx,ty,hd=a; im,land,tr=tile(tx,ty)
    if land<0.0015: return tx,ty,None,None,None,None
    l7=cv2.resize(im,(512,512),interpolation=cv2.INTER_AREA); l6=cv2.resize(l7,(256,256),interpolation=cv2.INTER_AREA)
    h=[etc(im[j*512:j*512+512,i*512:i*512+512]) for j in(0,1) for i in(0,1)] if hd else None
    return tx,ty,etc(l7),h,l6,tr
if __name__=='__main__':
    K=int(sys.argv[1]) if len(sys.argv)>1 else 1150
    w=np.load(D+'water5.npy',mmap_mode='r'); lf=(cv2.resize((np.asarray(w)!=1).astype(np.uint8)*255,(1024,1024),interpolation=cv2.INTER_AREA)>0).reshape(128,8,128,8).any((1,3))
    lf|=np.diff(G['b_off']).reshape(128,128)>0
    # iskele/dalgakıran taşan komşular
    lf=cv2.dilate(lf.astype(np.uint8),np.ones((3,3),np.uint8))>0
    sc=hdset(K); sc[~lf]=-1; th=np.sort(sc.ravel())[::-1][K]; hd=sc>th
    jobs=[(x,y,bool(hd[y,x])) for y in range(128) for x in range(128) if lf[y,x]]; print('karo',len(jobs),'HD',hd.sum(),flush=True)
    R6=np.lib.format.open_memmap(D+'l6.npy',mode='w+',dtype=np.uint8,shape=(32768,32768,3)); TR=np.zeros((16384,16384),np.uint8); have=np.zeros((128,128),np.uint8)
    # deniz tabanı: yalnız su kodu
    wc=G['wcode']; 
    for y in range(0,32768,2048): b=cv2.resize(wc[y//4:y//4+512],(32768,2048),interpolation=cv2.INTER_LINEAR); R6[y:y+2048,:,0]=0; R6[y:y+2048,:,1]=b; R6[y:y+2048,:,2]=255
    W7=Writer(OUT+'zemin7.pak'); W8=Writer(OUT+'zemin8.pak'); t=time.time(); n=0
    with Pool(2) as p:
        for tx,ty,a,h,l6,tr in p.imap_unordered(job,jobs,chunksize=16):
            n+=1
            if a is None: continue
            W7.add(key(7,tx,ty),a); have[ty,tx]=1
            if h:
                for j in(0,1):
                    for i in(0,1): W8.add(key(8,2*tx+i,2*ty+j),h[2*j+i])
                have[ty,tx]=2
            R6[ty*256:ty*256+256,tx*256:tx*256+256]=l6; TR[ty*128:ty*128+128,tx*128:tx*128+128]=tr
            if n%1000==0: print(n,round(time.time()-t),'s',flush=True)
    R6.flush(); np.save(D+'tree5.npy',TR); np.save(D+'have7.npy',have); print('L7',W7.close(),'L8',W8.close(),round(time.time()-t),'s')
