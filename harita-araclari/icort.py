# kokpit içi ortak çizim yardımcıları
from ucaklib import *
from PIL import Image, ImageDraw, ImageFont
from marti import poly_sdf,cizgi,bas
F='/usr/share/fonts/truetype/dejavu/'; K_BOYA,K_LASTIK,K_METAL,K_PLASTIK,K_DERI,K_KUMAS,K_EKRAN=255,210,190,170,150,130,100
class Panel:
    """metre ölçekli panel tuvali (x sağa, y yukarı)"""
    def __init__(s,w,h,px,zem=(50,53,59)): s.w,s.h,s.k=w,h,px/w; s.W,s.H=px,int(h*px/w); s.im=Image.new('RGB',(s.W,s.H),zem); s.d=ImageDraw.Draw(s.im)
    def X(s,x): return (x+s.w/2)*s.k
    def Y(s,y): return (s.h-y)*s.k
    def f(s,m,b=True): return ImageFont.truetype(F+('DejaVuSans-Bold.ttf' if b else 'DejaVuSans.ttf'),max(6,int(m*s.k)))
    def rr(s,x0,y0,x1,y1,r,f,o=None,w=1): s.d.rounded_rectangle([s.X(x0),s.Y(y1),s.X(x1),s.Y(y0)],r*s.k,fill=f,outline=o,width=w)
    def cc(s,x,y,r,f,o=None,w=1): s.d.ellipse([s.X(x)-r*s.k,s.Y(y)-r*s.k,s.X(x)+r*s.k,s.Y(y)+r*s.k],fill=f,outline=o,width=w)
    def tx(s,x,y,t,m=.008,c=(222,225,230),b=True,a='mm'): s.d.text((s.X(x),s.Y(y)),t,font=s.f(m,b),fill=c,anchor=a)
    def vida(s,x,y): s.cc(x,y,.0032,(118,122,128),(20,20,22),1)
    def ekran(s,cx,cy,w,h,ad=None,dg=0):
        s.rr(cx-w/2-.020,cy-h/2-.022,cx+w/2+.020,cy+h/2+.020,.007,(22,23,26),(10,10,12),3); s.rr(cx-w/2-.003,cy-h/2-.003,cx+w/2+.003,cy+h/2+.003,.002,(4,4,6))
        for i in range(dg): x=cx-w/2+.010+i*(w-.02)/max(dg-1,1); s.rr(x-.007,cy-h/2-.017,x+.007,cy-h/2-.007,.0012,(62,65,72),(12,12,14),1)
        if dg:
            for q in np.linspace(-h/2+.015,h/2-.015,5): 
                for sx in(-1,1): s.rr(cx+sx*(w/2+.0115)-.005,cy+q-.006,cx+sx*(w/2+.0115)+.005,cy+q+.006,.001,(62,65,72),(12,12,14),1)
        if ad: s.tx(cx,cy+h/2+.012,ad,.0075,(150,156,166))
    def dugme(s,x,y,t,w=.020,h=.014,c=(38,40,45),y2=(226,228,232),yan=None): s.rr(x-w/2,y-h/2,x+w/2,y+h/2,.002,c,(12,12,14),2); s.tx(x,y,t,min(h*.48,w*1.45/max(len(t),1)),y2 if yan is None else yan)
    def salter(s,x,y,t,ac=True,m=.006): s.cc(x,y,.0052,(150,154,160),(20,20,22),1); s.d.line([s.X(x),s.Y(y),s.X(x),s.Y(y+(.011 if ac else -.011))],fill=(212,215,220),width=max(2,int(.0036*s.k))); s.cc(x,y+(.011 if ac else -.011),.0030,(232,234,238)); s.tx(x,y-.019,t,m,(196,200,206))
    def dugme_yuv(s,x,y,r=.010,t='',m=.006): s.cc(x,y,r,(20,21,24),(8,8,10),2); s.cc(x,y,r*.70,(74,78,86),(18,18,20),1); s.d.line([s.X(x),s.Y(y),s.X(x),s.Y(y+r*.65)],fill=(230,232,236),width=2); s.tx(x,y-r-.006,t,m,(180,185,192)) if t else None
    def cam(s,x,y,w,h,t,c=(255,176,60)): s.rr(x-w/2,y-h/2,x+w/2,y+h/2,.0015,(8,8,9),(60,63,70),1); s.tx(x,y,t,h*.62,c)
    def np(s,gur=3.0): a=np.array(s.im,np.float32); return np.clip(a+np.random.default_rng(3).normal(size=a.shape[:2])[...,None]*gur,0,255)
def yuz(m,a,b,c,d,uv,n=1,col=(255,255,255,K_PLASTIK)): m.quad(a,b,c,d,col,uv)
def ekr(m,o,ex,ey,w,h,uv):
    """merkez o, birim sağ ex, birim yukarı ey olan ekran dikdörtgeni"""
    o,ex,ey=[np.array(v,float) for v in(o,ex,ey)]; a=o-ex*w/2-ey*h/2; b=o+ex*w/2-ey*h/2; c=o+ex*w/2+ey*h/2; d=o-ex*w/2+ey*h/2; m.tris([[a,d,c],[a,c,b]],[[(uv[0],uv[3]),(uv[0],uv[1]),(uv[2],uv[1])],[(uv[0],uv[3]),(uv[2],uv[1]),(uv[2],uv[3])]],(255,255,255,K_EKRAN))
