# Fiziksel atmosfer (Rayleigh+Mie+ozon, çoklu saçılma) → oyun için 3B arama tablosu
import numpy as np, json
Rg,Rt=6360e3,6460e3; bR=np.array([5.802,13.558,33.1])*1e-6; HR=8000.; bO=np.array([0.65,1.881,0.085])*1e-6
def dens(h): return np.exp(-h/HR)
def run(mie,HM):
    bMs=3.996e-6*mie; bMe=4.44e-6*mie
    def coef(h):
        h=np.maximum(h,0); r=np.exp(-h/HR)[...,None]*bR; m=np.exp(-h/HM); o=np.maximum(0,1-np.abs(h-25e3)/15e3)[...,None]*bO
        return r,m*bMs,r+(m*bMe)[...,None]+o
    def dist(r,mu,R): d=r*r*(mu*mu-1)+R*R; return -r*mu+np.sqrt(np.maximum(d,0))
    def hits(r,mu): return (mu<0)&(r*r*(mu*mu-1)+Rg*Rg>=0)
    # geçirgenlik tablosu
    NH,NM=64,256; hh=(np.linspace(0,1,NH)**2)*(Rt-Rg); 
    def mu_h(r): return -np.sqrt(np.maximum(1-(Rg/r)**2,0))
    T=np.zeros((NH,NM,3)); mm=np.linspace(-0.35,1,NM)
    for i,h in enumerate(hh):
        r=Rg+h+1; L=dist(r,mm,Rt); t=(np.arange(80)+.5)/80; s=L[:,None]*t; rr=np.sqrt(r*r+s*s+2*r*mm[:,None]*s); _,_,e=coef(rr-Rg); od=(e*(L[:,None,None]/80)).sum(1); v=np.exp(-od); v[hits(r,mm)]=0; T[i]=v
    def Tl(h,mu):
        a=np.sqrt(np.clip(h/(Rt-Rg),0,1))*(NH-1); b=np.clip((mu+0.35)/1.35,0,1)*(NM-1); i=np.minimum(a.astype(int),NH-2); j=np.minimum(b.astype(int),NM-2); fa=(a-i)[...,None]; fb=(b-j)[...,None]
        return T[i,j]*(1-fa)*(1-fb)+T[i+1,j]*fa*(1-fb)+T[i,j+1]*(1-fa)*fb+T[i+1,j+1]*fa*fb
    pR=lambda c:3/(16*np.pi)*(1+c*c)
    # çoklu saçılma (Hillaire 2020 yaklaşımı)
    MH,MS=16,32; mh=np.linspace(0,1,MH)*(Rt-Rg)*0.98; ms=np.linspace(-0.3,1,MS); MSL=np.zeros((MH,MS,3)); th=np.arccos(1-2*(np.arange(8)+.5)/8); ph=2*np.pi*(np.arange(8)+.5)/8; TH,PH=np.meshgrid(th,ph,indexing='ij'); D=np.stack([np.sin(TH)*np.cos(PH),np.cos(TH),np.sin(TH)*np.sin(PH)],-1).reshape(-1,3)
    for i,h in enumerate(mh):
        r=Rg+h+10; mu=D[:,1]; g=hits(r,mu); L=np.where(g,-r*mu-np.sqrt(np.maximum(r*r*(mu*mu-1)+Rg*Rg,0)),dist(r,mu,Rt)); n=24; t=(np.arange(n)+.5)/n; s=L[:,None]*t; P0=np.array([0,r,0]); P=P0+s[...,None]*D[:,None]; rr=np.linalg.norm(P,axis=-1); up=P/rr[...,None]; R_,M_,E_=coef(rr-Rg); dt=(L/n)[:,None,None]; tr=np.exp(-np.cumsum(E_*dt,1)+E_*dt/2); sc=R_+M_[...,None]
        fms=(tr*sc*dt).sum(1).mean(0)
        for j,c in enumerate(ms):
            sd=np.array([np.sqrt(1-c*c),c,0]); mus=(up*sd).sum(-1); Ts=Tl(rr-Rg,mus); L2=(tr*sc*Ts*dt/(4*np.pi)).sum(1); gr=(np.exp(-(E_*dt).sum(1))*Tl(np.zeros(len(mu)),np.maximum(mus[:,-1],0))*np.maximum(mus[:,-1],0)[:,None]*0.18/np.pi)*g[:,None]; MSL[i,j]=(L2+gr).mean(0)/(1-fms)
    def Ml(h,mu):
        a=np.clip(h/((Rt-Rg)*0.98),0,1)*(MH-1); b=np.clip((mu+0.3)/1.3,0,1)*(MS-1); i=np.minimum(a.astype(int),MH-2); j=np.minimum(b.astype(int),MS-2); fa=(a-i)[...,None]; fb=(b-j)[...,None]
        return MSL[i,j]*(1-fa)*(1-fb)+MSL[i+1,j]*fa*(1-fb)+MSL[i,j+1]*(1-fa)*fb+MSL[i+1,j+1]*fa*fb
    NA,NE,NS=24,64,32; alts=[60.,1333.,5333.,12000.]
    e=np.linspace(-1,1,NE); el=np.radians(np.sign(e)*e*e*90); z=np.linspace(0,1,NS); es=np.where(z<0.3,-20*(1-z/0.3)**2,90*np.clip((z-0.3)/0.7,0,1)**2); az=np.linspace(0,np.pi,NA)
    out=np.zeros((NS,NE,NA*4,4),np.float32); sunT=[]; amb=[]
    for k,s0 in enumerate(es):
        sr=np.radians(s0); sd=np.array([np.cos(sr),np.sin(sr),0.])
        for ai,h in enumerate(alts):
            r=Rg+h; EL,AZ=np.meshgrid(el,az,indexing='ij'); d=np.stack([np.cos(EL)*np.cos(AZ),np.sin(EL),np.cos(EL)*np.sin(AZ)],-1).reshape(-1,3); mu=d[:,1]; g=hits(r,mu); L=np.where(g,-r*mu-np.sqrt(np.maximum(r*r*(mu*mu-1)+Rg*Rg,0)),dist(r,mu,Rt)); n=40; t=((np.arange(n)+.5)/n)**1.7; edge=(np.arange(n+1)/n)**1.7; w=np.diff(edge); s=L[:,None]*t
            P=np.array([0,r,0])+s[...,None]*d[:,None]; rr=np.linalg.norm(P,axis=-1); up=P/rr[...,None]; R_,M_,E_=coef(rr-Rg); dt=(L[:,None]*w)[...,None]; tr=np.exp(-np.cumsum(E_*dt,1)+E_*dt/2); mus=(up*sd).sum(-1); Ts=Tl(rr-Rg,mus); c=(d*sd).sum(-1); ms_=Ml(rr-Rg,mus)*(R_+M_[...,None])
            ray=(tr*(R_*Ts*pR(c)[:,None,None]+ms_)*dt).sum(1); mie=(tr*M_[...,None]*Ts*dt).sum(1); 
            nrm=np.where(g,1/np.maximum(1-np.exp(-(E_*dt).sum(1)).mean(-1),0.02),1.0)[:,None]; ray*=nrm; mie*=nrm
            out[k,:,ai*NA:(ai+1)*NA,:3]=(ray*np.pi).reshape(NE,NA,3); out[k,:,ai*NA:(ai+1)*NA,3]=(mie.mean(-1)*np.pi).reshape(NE,NA)
        sunT.append([Tl(np.array([h]),np.array([np.sin(sr)]))[0].tolist() for h in alts])
        m=el>0; w=np.cos(el[m])*np.sin(el[m])*np.gradient(el)[m]; q=out[k][m][:, :NA]; amb.append(((q[...,:3].mean(1)+q[...,3:].mean(1)*0.08*np.array(sunT[-1][0]))*w[:,None]).sum(0).__mul__(2).tolist())
    return out,sunT,amb,es
res={}
for name,mie,HM in [('acik',2.2,1200.),('puslu',9.0,900.)]:
    o,sT,am,es=run(mie,HM); o.astype(np.float16).tofile(f'/home/claude/ucus/data/sky_{name}.bin'); res[name]=dict(sun=np.round(sT,5).tolist(),amb=np.round(am,5).tolist()); print(name,o.shape,'max',o.max(),'öğle ufuk',o[-4,33,6,:3].round(3),'zenit',o[-4,-1,6,:3].round(3),'ortam',np.round(am[-4],3),'güneş',np.round(sT[-4][0],3))
res['es']=es.tolist(); json.dump(res,open('/home/claude/ucus/data/sky.json','w'))
