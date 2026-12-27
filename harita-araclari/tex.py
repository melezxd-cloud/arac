# Çatı/ayrıntı dizileri, dalga eğimi, bulut haritası, yıldızlar → .bin (ETC2) dosyaları
import sys; sys.path.insert(0,'/home/claude/work/bake')
import numpy as np, cv2
from etc import etc
C='/home/claude/work/cc0/'; T='/home/claude/ucus/tex/'
a=np.load('/home/claude/work/data/facade.npy'); open(T+'cephe.bin','wb').write(b''.join(etc(x) for x in a)); print('cephe',len(a))
def rd(n,k='Color',s=512): return cv2.resize(cv2.imread(f'{C}{n}/{n}_1K-JPG_{k}.jpg'),(s,s),interpolation=cv2.INTER_AREA)[...,::-1].astype(np.float32)
def norm(im,contrast=1.0,gray=False):
    if gray: im=im.mean(-1,keepdims=True).repeat(3,-1)
    lo=cv2.GaussianBlur(np.tile(im,(3,3,1)),(0,0),60)[512:1024,512:1024]; im=im/np.maximum(lo,1); im=(im/im.mean((0,1)))**contrast; return np.clip(im*127.5,0,255).astype(np.uint8)
ro=[]
t=rd('RoofingTiles013A'); ao=rd('RoofingTiles013A','AmbientOcclusion')/255; ro.append(norm(t*ao**1.6,1.0,True))
ro.append(norm(rd('Concrete034'),1.3,True)); m=rd('CorrugatedSteel005')*(rd('CorrugatedSteel005','AmbientOcclusion')/255)**1.5; ro.append(norm(m,0.8,True)); ro.append(norm(rd('Asphalt025C'),0.9,True))
open(T+'cati.bin','wb').write(b''.join(etc(x) for x in ro))
g=norm(rd('Grass004')*(rd('Grass004','AmbientOcclusion')/255),1.1,True)[...,0]; b=norm(rd('Asphalt031'),1.2,True)[...,0]; s=norm(rd('Ground048')*(rd('Ground048','AmbientOcclusion')/255),1.1,True)[...,0]
open(T+'detay.bin','wb').write(etc(np.dstack([g,b,s])))
# okyanus: FFT tayfından döşenebilir eğim + köpük
N=1024; r=np.random.default_rng(9); k=np.hypot(np.fft.fftfreq(N)[:,None],np.fft.fftfreq(N)[None])*N; kx=np.fft.fftfreq(N)[None]*N; ky=np.fft.fftfreq(N)[:,None]*N
d=(kx*0.8+ky*0.6)/np.maximum(k,1e-6); A=np.where(k>2.5,np.exp(-(9.0/np.maximum(k,1e-6))**2)*k**-3.6*(0.25+0.75*d*d),0)**0.5
F=(r.normal(size=(N,N))+1j*r.normal(size=(N,N)))*A; h=np.fft.ifft2(F).real; sx=np.fft.ifft2(F*1j*kx).real; sy=np.fft.ifft2(F*1j*ky).real; jac=-(np.fft.ifft2(F*(-k*k)).real)
sx/=sx.std();sy/=sy.std(); q=lambda z,g:np.clip(127.5+z*g,0,255)
def fbm(n,beta,seed,hp=1):
    rr=np.random.default_rng(seed); f=np.fft.rfft2(rr.normal(size=(n,n))); kk=np.hypot(np.fft.fftfreq(n)[:,None],np.fft.rfftfreq(n)[None])*n; kk[0,0]=1; aa=kk**(-beta/2); aa[kk<hp]=0; z=np.fft.irfft2(f*aa,s=(n,n)); return (z-z.mean())/z.std()
foam=jac/jac.std()*0.55+fbm(N,1.3,4)*0.75; low=fbm(N,2.6,5)
w=np.dstack([q(sx,34),q(sy,34),q(foam,42),q(low,48)]).astype(np.uint8); mp=w; out=[]; 
while True:
    out.append(mp.tobytes()); 
    if mp.shape[0]==1: break
    mp=cv2.resize(mp,(mp.shape[1]//2,mp.shape[0]//2),interpolation=cv2.INTER_AREA).reshape(mp.shape[0]//2,mp.shape[1]//2,4)
open(T+'dalga.bin','wb').write(b''.join(out)); print('dalga',sum(map(len,out)))
# bulut haritası: R kümülüs örtüsü (Worley-fbm), G sirüs lifleri
def worley(n,c,seed):
    rr=np.random.default_rng(seed); p=rr.random((c,c,2)); y,x=np.mgrid[0:n,0:n]/n*c; best=np.full((n,n),9.); ix=x.astype(int);iy=y.astype(int)
    for j in(-1,0,1):
        for i in(-1,0,1): a=(ix+i)%c;b=(iy+j)%c; best=np.minimum(best,(ix+i+p[b,a,0]-x)**2+(iy+j+p[b,a,1]-y)**2)
    return 1-np.sqrt(best)
n=1024; wv=worley(n,9,1)*0.5+worley(n,18,2)*0.3+worley(n,40,3)*0.2; f1=fbm(n,2.4,11)*0.5+0.5; R=wv*0.62+f1*0.38; rk=np.argsort(np.argsort(R.ravel())).reshape(n,n)/(n*n); 
ci=fbm(n,2.0,21); G=np.argsort(np.argsort(ci.ravel())).reshape(n,n)/(n*n); cm=np.dstack([rk*255,G*255,np.clip(127+45*fbm(n,1.8,31),0,255)]).astype(np.uint8); cv2.imwrite(T+'bulut.png',cm[...,::-1])
st=np.zeros((1024,1024),np.float32); rr=np.random.default_rng(3)
for i in range(2600): x,y=rr.integers(3,1021,2); m=rr.random()**5; cv2.circle(st,(int(x),int(y)),0,float(70+185*m),-1); 
for i in range(70): x,y=rr.integers(3,1021,2); cv2.circle(st,(int(x),int(y)),1,255.,-1,cv2.LINE_AA)
st=np.maximum(st,cv2.GaussianBlur(st,(0,0),0.7)); cv2.imwrite(T+'yildiz.png',np.dstack([np.zeros_like(st),np.clip(127+50*fbm(1024,2.2,8),0,255),st]).astype(np.uint8))
# 3B bulut gürültüsü 64^3 (R: alçak frekans Perlin-Worley, G: aşındırma)
M=64
def w3(c,seed):
    rr=np.random.default_rng(seed); p=rr.random((c,c,c,3)); z,y,x=np.mgrid[0:M,0:M,0:M]/M*c; best=np.full((M,M,M),9.); ix,iy,iz=x.astype(int),y.astype(int),z.astype(int)
    for k_ in(-1,0,1):
        for j in(-1,0,1):
            for i in(-1,0,1): a,b,c_=(ix+i)%c,(iy+j)%c,(iz+k_)%c; q_=p[c_,b,a]; best=np.minimum(best,(ix+i+q_[...,0]-x)**2+(iy+j+q_[...,1]-y)**2+(iz+k_+q_[...,2]-z)**2)
    return np.clip(1-np.sqrt(best),0,1)
f=np.fft.fftn(np.random.default_rng(6).normal(size=(M,M,M))); kk=np.sqrt(sum(np.meshgrid(*[(np.fft.fftfreq(M)*M)**2]*3,indexing='ij'))); kk[0,0,0]=1; aa=kk**-1.75; aa[kk<1]=0; pr=np.fft.ifftn(f*aa).real; pr=(pr-pr.mean())/pr.std()*0.18+0.5
lo=np.clip(pr*0.55+(w3(4,1)*0.6+w3(8,2)*0.4)*0.6,0,1); lo=(lo-lo.min())/(lo.max()-lo.min()); hi=w3(8,5)*0.5+w3(16,6)*0.32+w3(28,7)*0.18; hi=(hi-hi.min())/(hi.max()-hi.min())
np.stack([lo*255,hi*255],-1).astype(np.uint8).tofile(T+'bulut3d.bin'); print('tamam')
g=[cv2.resize(x,(300,300)) for x in ro]+[cv2.resize(np.dstack([g,b,s]),(300,300)),cv2.resize(w[...,:3],(300,300)),cv2.resize(cm,(300,300)),cv2.resize(np.dstack([lo[20]*255]*3).astype(np.uint8),(300,300))]; cv2.imwrite('/tmp/tex.jpg',np.vstack([np.hstack(g[:4]),np.hstack(g[4:8])])[...,::-1])
