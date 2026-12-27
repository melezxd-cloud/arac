# Özgün cephe dokuları: 17 katman, her biri 12 m x 12.2 m (4 akslık x 4 kat), RGBA (A=cam)
import cairocffi as cairo, numpy as np, cv2, sys
sys.path.insert(0,'/home/claude/work/bake')
S=2048; W=12.0; HH=12.2; K=S/W; FH=3.05
rng=np.random.default_rng(42)
class L:
    def __init__(s,base):
        s.c=cairo.ImageSurface(cairo.FORMAT_ARGB32,S,S); s.x=cairo.Context(s.c); s.a=cairo.ImageSurface(cairo.FORMAT_ARGB32,S,S); s.y=cairo.Context(s.a)
        for q in(s.x,s.y): q.scale(K,S/HH)
        s.x.set_source_rgb(*[v/255 for v in base]); s.x.paint(); s.y.set_source_rgb(0,0,0); s.y.paint()
    def r(s,x,y,w,h,c,g=0,alpha=1):
        for ox in (0,-W,W):
            if x+ox+w<0 or x+ox>W: continue
            s.x.rectangle(x+ox,y,w,h); s.x.set_source_rgba(*[v/255 for v in c],alpha); s.x.fill(); s.y.rectangle(x+ox,y,w,h); s.y.set_source_rgba(g,g,g,alpha); s.y.fill()
    def arch(s,x,y,w,h,c,g=0):
        for q,k in((s.x,[v/255 for v in c]),(s.y,(g,g,g))): q.new_path(); q.move_to(x,y+h); q.line_to(x,y+w/2); q.arc(x+w/2,y+w/2,w/2,np.pi,2*np.pi); q.line_to(x+w,y+h); q.close_path(); q.set_source_rgb(*k); q.fill()
    def out(s,noise=5,streak=0.05):
        a=np.frombuffer(s.c.get_data(),np.uint8).reshape(S,S,4)[...,2::-1].astype(np.float32); g=np.frombuffer(s.a.get_data(),np.uint8).reshape(S,S,4)[...,0].astype(np.float32)
        n=np.fft.irfft2(np.fft.rfft2(rng.normal(size=(S,S)))*np.minimum(1,(np.hypot(np.fft.fftfreq(S)[:,None],np.fft.rfftfreq(S)[None])*S+1)**-1.1*18),s=(S,S)); n/=n.std(); v=np.fft.irfft2(np.fft.rfft2(rng.normal(size=(S,S)))*np.exp(-(np.fft.fftfreq(S)[:,None]*S/3)**2)*np.exp(-(np.fft.rfftfreq(S)[None]*S/160)**2),s=(S,S)); v/=v.std(); m=1-g/255; streak*=0.5
        a=a*(1+streak*v*m)[...,None]+(n*noise*m)[...,None]; o=np.dstack([a,g]); return np.clip(cv2.resize(o,(1024,1024),interpolation=cv2.INTER_AREA),0,255).astype(np.uint8)
P=(202,200,196); FR=(228,228,226)
def glasscol(): 
    k=rng.random(); return tuple(int(v) for v in (np.array([38,46,56])*(0.75+0.7*rng.random())))
def win(l,x,y,w,h,fr=FR,t=0.07,mull=1,cur=0.55,sill=True,trans=0):
    if sill: l.r(x-0.08,y+h,w+0.16,0.07,(176,174,170)); l.r(x-0.02,y+h+0.07,w+0.04,0.10,(150,148,145),0,0.35)
    l.r(x-0.05,y-0.05,w+0.1,h+0.1,(150,148,146)); l.r(x,y,w,h,fr); gc=glasscol(); l.r(x+t,y+t,w-2*t,h-2*t,gc,1)
    if rng.random()<cur:
        cc=[(196,190,178),(210,206,200),(170,150,130),(184,188,196)][rng.integers(4)]; f=0.25+0.55*rng.random(); a=0.55
        if rng.random()<0.5: l.r(x+t,y+t,w-2*t,(h-2*t)*f,cc,0.62,a)
        else: l.r(x+t,y+t,(w-2*t)*0.28,h-2*t,cc,0.62,a); l.r(x+w-t-(w-2*t)*0.28,y+t,(w-2*t)*0.28,h-2*t,cc,0.62,a)
    l.r(x+t,y+t,w-2*t,(h-2*t)*0.16,(20,24,30),0.9,0.45)
    for i in range(mull): l.r(x+w*(i+1)/(mull+1)-t*0.4,y+t,t*0.8,h-2*t,fr)
    if trans: l.r(x+t,y+h*trans,w-2*t,t*0.7,fr)
def ac(l,x,y): l.r(x,y,0.82,0.56,(214,214,210)); l.r(x+0.08,y+0.06,0.44,0.44,(120,122,124)); l.r(x,y+0.56,0.82,0.12,(110,108,106),0,0.4)
def slab(l,y,c=(168,166,162),h=0.16): l.r(0,y,W,h,c); l.r(0,y+h,W,0.12,(90,88,86),0,0.35)
def balcony(l,x,y0,w,kind):
    """y0: kat üstü; balkon: kapı + korkuluk + gölge"""
    l.r(x,y0+0.12,w,2.93,(120,116,112)); l.r(x,y0+0.12,w,0.5,(70,68,66),0,0.55)
    win(l,x+0.25,y0+0.62,w*0.42,2.3,mull=0,sill=False); win(l,x+w*0.56,y0+0.75,w*0.34,1.4,mull=0,sill=False)
    if kind==0:
        l.r(x-0.05,y0+2.0,w+0.1,0.06,(70,72,76)); 
        for i in np.arange(x,x+w,0.13): l.r(i,y0+2.0,0.03,1.0,(80,82,86))
    elif kind==1: l.r(x-0.05,y0+1.95,w+0.1,1.05,(196,194,190)); l.r(x-0.05,y0+1.95,w+0.1,0.07,(150,148,145))
    else: l.r(x-0.05,y0+1.95,w+0.1,1.05,(104,128,138),0.75,0.75); l.r(x-0.05,y0+1.93,w+0.1,0.05,(206,208,210))
    l.r(x-0.08,y0+2.98,w+0.16,0.14,(164,162,158)); l.r(x-0.05,y0+3.10,w+0.1,0.3,(60,58,56),0,0.35)
    if rng.random()<0.35:
        for i in range(rng.integers(2,5)): l.r(x+0.2+i*0.42,y0+1.55,0.34,0.55+0.3*rng.random(),tuple(int(v) for v in rng.integers(90,230,3)))
out=[]
# 0 apartman A
l=L(P)
for f in range(4):
    y=f*FH; slab(l,y,(186,184,180),0.10); win(l,0.75,y+0.95,1.5,1.35); balcony(l,3.1,y,2.8,0 if rng.random()<.6 else 1); win(l,6.75,y+0.95,1.5,1.35); win(l,9.65,y+1.05,1.7,1.25)
    if rng.random()<0.7: ac(l,[2.35,8.4,5.95][rng.integers(3)],y+1.9)
out.append(l.out())
# 1 apartman B: kapalı balkon
l=L(P)
for f in range(4):
    y=f*FH; slab(l,y,(190,188,184),0.12)
    for x in (0.2,6.2):
        l.r(x,y+0.12,2.6,2.93,(176,174,170)); k=rng.random()<0.7
        if k: 
            l.r(x+0.05,y+0.7,2.5,1.35,(222,222,220)); 
            for i in range(4): l.r(x+0.11+i*0.62,y+0.77,0.54,1.2,glasscol(),1); 
            l.r(x+0.05,y+2.1,2.5,0.85,(198,196,192))
        else: balcony(l,x+0.05,y,2.5,1)
    win(l,3.65,y+0.95,1.6,1.4); win(l,9.7,y+0.95,1.6,1.4)
    if rng.random()<0.6: ac(l,5.35,y+1.85)
    if rng.random()<0.5: ac(l,11.1,y+0.3)
out.append(l.out())
# 2 apartman C: boydan balkon
l=L(P)
for f in range(4):
    y=f*FH; l.r(0,y,W,3.05,(188,186,182)); l.r(0,y+0.1,W,0.6,(80,78,76),0,0.5)
    for x in (0.4,3.4,6.4,9.4): win(l,x,y+0.6,1.35,2.35,mull=1,sill=False); win(l,x+1.55,y+0.95,0.8,1.2,mull=0,sill=False)
    l.r(0,y+1.98,W,1.02,(206,204,200)); l.r(0,y+1.96,W,0.07,(120,120,122)); l.r(0,y+2.95,W,0.16,(170,168,164))
    for x in (0,6): l.r(x-0.1,y,0.2,3.05,(170,168,164))
out.append(l.out())
# 3 modern konut
l=L((206,205,203))
for f in range(4):
    y=f*FH; l.r(0,y,W,0.25,(150,150,152)); 
    for i,x in enumerate((0.3,3.2,6.3,9.2)):
        if (i+f)%2==0: win(l,x,y+0.55,2.5,2.1,(70,72,76),0.06,2,0.6,False)
        else: balcony(l,x,y,2.5,2)
    l.r(5.85,y,0.35,3.05,(128,96,72)); l.r(11.75,y,0.25,3.05,(150,150,152))
out.append(l.out(4,0.03))
# 4 tarihi Beyoğlu
l=L((198,194,186))
for f in range(4):
    y=f*FH; l.r(0,y,W,0.22,(214,210,202)); l.r(0,y+0.22,W,0.10,(120,116,110),0,0.5)
    for x in (0.55,2.55,4.6,6.6,8.6,10.6):
        w=0.95; l.arch(x-0.16,y+0.42,w+0.32,2.22,(222,218,210)); l.arch(x,y+0.58,w,2.0,(110,84,64)); l.arch(x+0.07,y+0.66,w-0.14,1.86,glasscol(),1); l.r(x+w/2-0.03,y+0.6,0.06,1.95,(196,190,180)); l.r(x,y+1.25,w,0.06,(196,190,180)); l.r(x-0.2,y+2.58,w+0.4,0.10,(214,210,202)); l.r(x-0.15,y+2.68,w+0.3,0.12,(100,96,92),0,0.4)
    for x in (3.9,7.9): l.r(x,y+0.3,0.22,2.75,(212,208,200))
    if f%2==1:
        l.r(4.4,y+2.05,3.4,0.05,(40,40,42)); 
        for i in np.arange(4.4,7.8,0.14): l.r(i,y+2.05,0.035,0.6,(44,44,46))
        l.r(4.3,y+2.62,3.6,0.16,(206,202,194))
out.append(l.out(6,0.06))
# 5 ahşap yalı
l=L((206,204,200))
for y in np.arange(0,HH,0.19): l.r(0,y,W,0.035,(140,138,134),0,0.75)
for f in range(4):
    y=f*FH; l.r(0,y,W,0.26,(236,236,232)); l.r(0,y+0.26,W,0.07,(110,108,104),0,0.5)
    for x in (0.5,2.0,3.5,5.0,6.5,8.0,9.5,11.0)[:8]:
        w=0.82; l.r(x-0.13-0.02,y+0.62,w+0.3,1.95,(240,240,236)); l.r(x,y+0.75,w,1.7,(236,236,232)); l.r(x+0.05,y+0.80,w-0.1,0.78,glasscol(),1); l.r(x+0.05,y+1.63,w-0.1,0.78,glasscol(),1); l.r(x+w/2-0.02,y+0.8,0.04,1.6,(236,236,232))
    for x in (0.0,6.0): l.r(x-0.09,y,0.18,3.05,(238,238,234))
out.append(l.out(3,0.03))
# 6 küçük ev
l=L(P)
for f in range(4):
    y=f*FH; l.r(0,y,W,0.07,(180,178,174)); win(l,1.0,y+0.95,1.2,1.25); win(l,7.1,y+0.95,1.35,1.25)
    if f%2==0: win(l,4.4,y+0.95,0.7,0.7,mull=0)
    if rng.random()<.5: ac(l,9.2,y+1.5)
out.append(l.out(8,0.08))
# 7 sıvasız tuğla
l=L((196,186,178))
for i,y in enumerate(np.arange(0,HH,0.2)):
    l.r(0,y,W,0.025,(150,142,136)); 
    for x in np.arange((i%2)*0.2,W,0.4): l.r(x,y,0.025,0.2,(150,142,136)); l.r(x+0.03,y+0.03,0.36,0.16,tuple(int(v) for v in np.array([200,188,178])*(0.88+0.2*rng.random())),0,0.7)
for f in range(4):
    y=f*FH; l.r(0,y,W,0.34,(190,190,190)); 
    for x in (0,3,6,9): l.r(x-0.17,y,0.34,3.05,(186,186,186))
    win(l,0.9,y+1.0,1.3,1.25,cur=0.2); win(l,6.95,y+1.0,1.3,1.25,cur=0.2)
out.append(l.out(8,0.10))
# 8 kule konut
l=L((206,206,206))
for f in range(4):
    y=f*FH; 
    for x in (0,6): l.r(x+0.1,y+0.2,3.6,2.85,(96,100,106)); win(l,x+0.2,y+0.45,1.65,2.5,(60,62,66),0.05,1,0.7,False); win(l,x+1.95,y+0.45,1.65,2.5,(60,62,66),0.05,1,0.7,False); l.r(x+0.05,y+1.98,3.7,1.02,(120,142,152),0.8,0.72); l.r(x+0.05,y+1.95,3.7,0.05,(220,222,224)); l.r(x-0.05,y+2.97,3.95,0.2,(216,216,216)); win(l,x+4.25,y+0.7,1.35,1.75,(70,72,76),0.05,0,0.5,False)
out.append(l.out(3,0.02))
# 9 mavi giydirme cephe
def curtain(base,glassf,mv,mh,fin=None):
    l=L(base); 
    for f in range(4):
        for i in range(8):
            g=glassf(); l.r(i*1.5+0.04,f*FH+0.04,1.42,2.15,g,1); l.r(i*1.5+0.04,f*FH+2.25,1.42,0.76,tuple(int(v*0.72) for v in g),0.85)
    for i in range(9): l.r(i*1.5-0.035,0,0.07,HH,mv)
    for f in range(5): l.r(0,f*FH-0.04,W,0.08,mh); l.r(0,f*FH+2.19,W,0.05,mh)
    if fin:
        for i in range(0,9,2): l.r(i*1.5-0.11,0,0.22,HH,fin)
    return l.out(1.5,0.01)
out.append(curtain((120,140,156),lambda:tuple(int(v) for v in np.array([74,104,128])*(0.86+0.26*rng.random())),(150,162,172),(140,152,162)))
out.append(curtain((60,64,70),lambda:tuple(int(v) for v in np.array([50,62,70])*(0.80+0.36*rng.random())),(70,74,80),(66,70,76),(150,152,154)))
# 11 bant pencere
l=L((208,208,206))
for f in range(4):
    y=f*FH; l.r(0,y+0.85,W,1.55,(60,64,70))
    for i in range(8): l.r(i*1.5+0.05,y+0.9,1.4,1.45,glasscol(),1)
    l.r(0,y+2.4,W,0.08,(150,150,150)); l.r(0,y+0.05,W,0.04,(160,160,160))
out.append(l.out(3,0.04))
# 12 ofis ızgara
l=L((200,198,194))
for f in range(4):
    y=f*FH
    for i in range(6): x=i*2; l.r(x+0.22,y+0.35,1.56,2.35,(86,84,82)); l.r(x+0.32,y+0.5,1.36,2.1,glasscol(),1); l.r(x+0.32,y+0.5,1.36,0.35,(20,22,26),0.9,0.5); l.r(x+0.97,y+0.5,0.06,2.1,(120,120,122))
out.append(l.out(4,0.05))
# 13 okul/kamu
l=L((206,204,200))
for f in range(4):
    y=f*FH; l.r(0,y,W,0.3,(190,176,150)); l.r(0,y+2.45,W,0.6,(196,184,160))
    for x in (0.45,3.45,6.45,9.45): win(l,x,y+0.7,2.1,1.6,(232,232,230),0.06,2,0.4,True,0.62)
out.append(l.out(4,0.05))
# 14 sanayi sacı
l=L((204,206,208))
for x in np.arange(0,W,0.25): l.r(x,0,0.07,HH,(168,170,172)); l.r(x+0.13,0,0.05,HH,(222,224,226),0,0.6)
for f in (1,3): 
    y=f*FH; l.r(0,y+0.3,W,0.95,(120,124,128)); 
    for i in range(8): l.r(i*1.5+0.06,y+0.36,1.38,0.83,(70,84,92),0.8)
out.append(l.out(4,0.08))
# 15 taş: cami/kilise
l=L((204,200,190))
for i,y in enumerate(np.arange(0,HH,0.42)):
    for x in np.arange((i%2)*0.45,W,0.9): l.r(x+0.015,y+0.015,0.87,0.39,tuple(int(v) for v in np.array([206,201,190])*(0.93+0.12*rng.random())))
for f in range(4):
    y=f*FH
    for x in (0.9,3.9,6.9,9.9): l.arch(x-0.14,y+0.5,1.48,2.2,(222,218,208)); l.arch(x,y+0.65,1.2,1.95,(70,74,78),0.7); [l.r(x+0.2*j,y+1.1,0.03,1.45,(120,118,112)) for j in range(1,6)]
out.append(l.out(5,0.06))
# 16 dükkânlar (kurgusal tabelalar)
l=L((150,148,146)); 
sc=[(168,40,38),(30,74,130),(30,110,72),(214,150,40),(70,48,110),(36,38,44),(196,92,40),(228,226,220)]
for f in range(4):
    y=f*FH; x=0
    while x<W-0.1:
        w=float(rng.choice([2.0,3.0,4.0])); w=min(w,W-x); c=sc[rng.integers(8)]; l.r(x,y,w,3.05,(120,118,116)); l.r(x+0.05,y+0.25,w-0.1,0.72,c); 
        q=x+0.3
        while q<x+w-0.5: ww=0.12+0.3*rng.random(); l.r(q,y+0.48,ww,0.26,(244,242,236) if sum(c)<560 else (40,40,44)); q+=ww+0.07
        k=rng.random()
        if k<0.72: l.r(x+0.12,y+1.05,w-0.24,1.95,(52,56,60)); n=max(2,int(w/1.1)); [l.r(x+0.16+i*(w-0.32)/n,y+1.1,(w-0.32)/n-0.06,1.86,tuple(int(v) for v in np.array([92,88,78])*(0.6+0.7*rng.random())),0.9) for i in range(n)]
        else: [l.r(x+0.12,yy,w-0.24,0.075,(170,172,174) if j%2 else (142,144,146)) for j,yy in enumerate(np.arange(y+1.05,y+3.0,0.08))]
        if rng.random()<0.4: cc=sc[rng.integers(8)]; [l.r(x+0.05+i*0.25,y+0.98,0.125,0.34,cc) for i in range(int((w-0.1)/0.25))]
        x+=w
out.append(l.out(4,0.05))
a=np.stack(out); np.save('/home/claude/work/data/facade.npy',a); print(a.shape)
g=[cv2.resize(x[...,2::-1],(320,320),interpolation=cv2.INTER_AREA) for x in a]; g+= [np.zeros_like(g[0])]*(18-len(g)); cv2.imwrite('/tmp/fac.jpg',np.vstack([np.hstack(g[i:i+6]) for i in (0,6,12)]),[1,88])
