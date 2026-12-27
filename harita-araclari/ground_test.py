import sys,time
from ground import *
pts={'sultanahmet':(-1850,-3600),'levent':(1000,5200),'galata':(-2100,-1500),'bagcilar':(-12000,500),'orman':(-1500,16500),'ist':(-22800,26000),'saw':(26000,-15800),'karadeniz':(-15000,27500),'sanayi':(33000,-15500),'bogaz':(4600,4900)}
for k in (sys.argv[1:] or pts):
    x,y=pts[k]; tx=int((x+HALF)//T7); ty=int((HALF-y)//T7); t=time.time(); im,land,tr=tile(tx,ty); dt=time.time()-t
    v=im.copy(); w=np.clip((im[...,2].astype(int)-im[...,:2].max(-1)-10)/200.,0,1)[...,None]; v=(im*(1-w)+np.array([38,74,92])*w).astype(np.uint8)
    cv2.imwrite(f'/tmp/g_{k}.jpg',v[...,::-1],[1,90]); print(k,tx,ty,'kara',round(land,2),round(dt,2),'s')
