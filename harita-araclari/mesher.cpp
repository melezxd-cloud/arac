// Bina örücü: taban izinden LOD0/LOD1/LOD2 ağları; Godot sıkıştırılmış köşe biçimi (u16 konum, RGBA8 renk, u16 UV)
#include "earcut.hpp"
#include <vector>
#include <array>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <algorithm>
using namespace std;
typedef array<float,2> P2;
struct V{float x,y,z; uint8_t c[4]; float u,v;};
struct Surf{vector<V> v; vector<uint32_t> i;};
struct B{ vector<vector<P2>> r; float area; P2 oc; float ux,uy,hw,hl; float obba; };
static const float US=2048.f,VS=1024.f;
static float sarea(const vector<P2>&p){double a=0;for(size_t i=0,n=p.size();i<n;i++){auto&q=p[(i+1)%n];a+=(double)p[i][0]*q[1]-(double)q[0]*p[i][1];}return (float)(a*0.5);}
static vector<P2> clean(const vector<P2>&in,float tol){ // eşdoğrusal ve çok kısa kenarları at
  vector<P2> p; for(auto&q:in) if(p.empty()||hypotf(q[0]-p.back()[0],q[1]-p.back()[1])>0.25f) p.push_back(q);
  while(p.size()>3&&hypotf(p[0][0]-p.back()[0],p[0][1]-p.back()[1])<0.25f) p.pop_back();
  bool ch=true; while(ch&&p.size()>4){ch=false; size_t n=p.size(); float best=tol; int bi=-1;
    for(size_t i=0;i<n;i++){auto&a=p[(i+n-1)%n];auto&b=p[i];auto&c=p[(i+1)%n]; float dx=c[0]-a[0],dy=c[1]-a[1],L=hypotf(dx,dy)+1e-6f; float d=fabsf((b[0]-a[0])*dy-(b[1]-a[1])*dx)/L; if(d<best){best=d;bi=(int)i;}}
    if(bi>=0){p.erase(p.begin()+bi);ch=true;}}
  return p; }
static void obb(B&b){ auto&p=b.r[0]; size_t n=p.size(); float best=1e30f;
  for(size_t i=0;i<n;i++){auto&q=p[(i+1)%n]; float dx=q[0]-p[i][0],dy=q[1]-p[i][1],L=hypotf(dx,dy); if(L<0.8f)continue; dx/=L;dy/=L; float a0=1e30f,a1=-1e30f,b0=1e30f,b1=-1e30f;
    for(auto&r:p){float s=r[0]*dx+r[1]*dy,t=-r[0]*dy+r[1]*dx;a0=min(a0,s);a1=max(a1,s);b0=min(b0,t);b1=max(b1,t);} float A=(a1-a0)*(b1-b0);
    if(A<best){best=A;b.ux=dx;b.uy=dy;b.hl=(a1-a0)/2;b.hw=(b1-b0)/2;float cs=(a0+a1)/2,ct=(b0+b1)/2;b.oc={cs*dx-ct*dy,cs*dy+ct*dx};}}
  if(best>1e29f){b.hl=b.hw=1;b.ux=1;b.uy=0;b.oc=p[0];best=4;}
  b.obba=best; if(b.hw>b.hl){swap(b.hw,b.hl);float t=b.ux;b.ux=-b.uy;b.uy=t;} }
static vector<P2> obbpoly(const B&b,float g){ float a=b.hl+g,w=b.hw+g,vx=-b.uy,vy=b.ux; auto P=[&](float s,float t)->P2{return {b.oc[0]+b.ux*s+vx*t,b.oc[1]+b.uy*s+vy*t};}; return {P(-a,-w),P(a,-w),P(a,w),P(-a,w)}; }
// ---- yayıcılar (yerel: x doğu, y kuzey → Godot z=-y)
struct Em{ Surf&s; uint8_t c[4]; void col(const uint8_t*rgb,int code,int seed){c[0]=rgb[0];c[1]=rgb[1];c[2]=rgb[2];c[3]=(uint8_t)((code&31)|(seed<<5));}
  uint32_t v(float x,float y,float h,float u,float vv){V q;q.x=x;q.y=h;q.z=-y;memcpy(q.c,c,4);q.u=u;q.v=vv;s.v.push_back(q);return (uint32_t)s.v.size()-1;}
  void t(uint32_t a,uint32_t b,uint32_t d){s.i.push_back(a);s.i.push_back(b);s.i.push_back(d);} };
// Godot ön yüz: saat yönü. Dış halka CCW (x doğu,y kuzey) → duvar dışa baksın
static void walls(Em&e,const vector<P2>&p,float zb,float z1,float vb,float vt,bool fit){ size_t n=p.size(); float u=0; vector<uint32_t> id;
  for(size_t i=0;i<=n;i++){auto&a=p[i%n]; id.push_back(e.v(a[0],a[1],zb,u,vb)); id.push_back(e.v(a[0],a[1],z1,u,vt)); if(i<n){auto&b=p[(i+1)%n]; float L=hypotf(b[0]-a[0],b[1]-a[1]); u+= fit? (L<1.7f?0.f:max(1.f,roundf(L/3.f))*3.f) : L;}}
  for(size_t i=0;i<n;i++){uint32_t a=id[2*i],b=id[2*i+1],c=id[2*i+2],d=id[2*i+3]; e.t(a,b,d); e.t(a,d,c);} }
static void cap(Em&e,const vector<vector<P2>>&r,float z){ auto idx=mapbox::earcut<uint32_t>(r); uint32_t b0=(uint32_t)e.s.v.size(); for(auto&q:r)for(auto&p:q)e.v(p[0],p[1],z,p[0],-p[1]);
  for(size_t i=0;i+2<idx.size();i+=3){ // yukarı bakan yüz saat yönü (üstten)
    auto&A=e.s.v[b0+idx[i]];auto&B_=e.s.v[b0+idx[i+1]];auto&C=e.s.v[b0+idx[i+2]]; float cr=(B_.x-A.x)*(C.z-A.z)-(B_.z-A.z)*(C.x-A.x); if(cr>0)e.t(b0+idx[i],b0+idx[i+1],b0+idx[i+2]);else e.t(b0+idx[i],b0+idx[i+2],b0+idx[i+1]);} }
static void face(Em&e,uint32_t a,uint32_t b,uint32_t c){ auto&A=e.s.v[a];auto&B_=e.s.v[b];auto&C=e.s.v[c]; float cr=(B_.x-A.x)*(C.z-A.z)-(B_.z-A.z)*(C.x-A.x); if(cr>0)e.t(a,b,c);else e.t(a,c,b);}
static void hip(Em&e,const B&b,float z,float over,float slope,float mx){ auto p=obbpoly(b,over); float w=b.hw+over,l=b.hl+over; float rh=min(w*slope,mx); float in=min(w,l*0.98f); float vx=b.ux,vy=b.uy; float r=l-in;
  uint32_t q[4]; for(int i=0;i<4;i++)q[i]=e.v(p[i][0],p[i][1],z-over*slope*0.6f,p[i][0],-p[i][1]);
  uint32_t r0=e.v(b.oc[0]-vx*r,b.oc[1]-vy*r,z+rh,0,0),r1=e.v(b.oc[0]+vx*r,b.oc[1]+vy*r,z+rh,0,0);
  face(e,q[0],q[1],r1);face(e,q[0],r1,r0);face(e,q[1],q[2],r1);face(e,q[2],q[3],r0);face(e,q[2],r0,r1);face(e,q[3],q[0],r0); }
static bool inset(const vector<P2>&p,float d,vector<P2>&o){ size_t n=p.size(); o.resize(n); for(size_t i=0;i<n;i++){auto&a=p[(i+n-1)%n];auto&b=p[i];auto&c=p[(i+1)%n]; float x1=b[0]-a[0],y1=b[1]-a[1],x2=c[0]-b[0],y2=c[1]-b[1]; float l1=hypotf(x1,y1)+1e-6f,l2=hypotf(x2,y2)+1e-6f; x1/=l1;y1/=l1;x2/=l2;y2/=l2; float n1x=-y1,n1y=x1,n2x=-y2,n2y=x2; float mx=n1x+n2x,my=n1y+n2y; float k=mx*n1x+my*n1y; if(k<0.35f)return false; o[i]={b[0]+mx/k*d,b[1]+my/k*d};}
  for(size_t i=0;i<n;i++){auto&a=p[i];auto&b=p[(i+1)%n];auto&c=o[i];auto&f=o[(i+1)%n]; if((b[0]-a[0])*(f[0]-c[0])+(b[1]-a[1])*(f[1]-c[1])<=0)return false;}
  return sarea(o)>0.04f*sarea(p); }
static void box(Em&e,float cx,float cy,float ux,float uy,float hl,float hw,float z0,float z1){ B b;b.oc={cx,cy};b.ux=ux;b.uy=uy;b.hl=hl;b.hw=hw; auto p=obbpoly(b,0); uint32_t lo[4],hi[4]; for(int i=0;i<4;i++){lo[i]=e.v(p[i][0],p[i][1],z0,0,0);hi[i]=e.v(p[i][0],p[i][1],z1,0,0);} for(int i=0;i<4;i++){int j=(i+1)&3;e.t(lo[i],hi[i],hi[j]);e.t(lo[i],hi[j],lo[j]);} face(e,hi[0],hi[1],hi[2]);face(e,hi[0],hi[2],hi[3]); }
static uint32_t rs; static float rnd(){rs=rs*1664525u+1013904223u;return (rs>>8)/16777216.f;}
extern "C" long mesh_tile(const float*xy,const uint32_t*ro,const uint32_t*br,const uint32_t*ids,int n,int lod,float ox,float oy,
   const float*z0,const float*zt,const float*floors,const uint8_t*rk,const uint8_t*rc,const uint8_t*st,const uint8_t*wc,const uint8_t*seed,const float*minh,uint8_t*out,long capb){
  vector<Surf> S(1);
  for(int k=0;k<n;k++){ uint32_t b=ids[k]; if(S.back().v.size()>62000)S.emplace_back(); Surf&s=S.back(); Em e{s}; rs=b*2654435761u+12345u;
    B g; for(uint32_t r=br[b];r<br[b+1];r++){vector<P2> p; for(uint32_t i=ro[r];i<ro[r+1];i++)p.push_back({xy[2*i]-ox,xy[2*i+1]-oy}); if(p.size()>1&&fabsf(p[0][0]-p.back()[0])<1e-3f&&fabsf(p[0][1]-p.back()[1])<1e-3f)p.pop_back();
      p=clean(p,lod==0?0.35f:(lod==1?1.6f:3.f)); if(p.size()<3)continue; float a=sarea(p); bool outer=g.r.empty(); if((a<0)==outer)reverse(p.begin(),p.end()); if(!outer&&lod>0)continue; if(!outer&&fabsf(a)<12)continue; g.r.push_back(p);} 
    if(g.r.empty()||g.r[0].size()>400)continue; g.area=sarea(g.r[0]); if(g.area<3)continue; obb(g); float fillr=g.area/max(g.obba,1.f);
    float zb=z0[b],H=zt[b]; float h=H-zb; int code=st[b]; float fl=floors[b]*3.05f; float mh=minh[b]; bool holes=g.r.size()>1;
    float zlow = mh>0.5f? zb+mh : zb-(lod==0?2.0f:(lod==1?4.f:9.f)); float vlow=(zlow-zb)*(fl/max(h,1.f)); int rkk=rk[b];
    if(lod>=1&&(fillr>0.62f||lod==2)){vector<P2> q=obbpoly(g,0); float sc=sqrtf(min(1.f,fillr+0.04f)); for(auto&p:q){p[0]=g.oc[0]+(p[0]-g.oc[0])*sc;p[1]=g.oc[1]+(p[1]-g.oc[1])*sc;} g.r.assign(1,q); g.hl*=sc;g.hw*=sc; holes=false; fillr=1;}
    bool smalls=(code==14)&&g.area<60;
    if(rkk==0&&!holes){ // kiremit çatı
      e.col(wc+3*b,code,seed[b]); for(auto&r:g.r)walls(e,r,zlow,H,vlow,fl,lod==0);
      e.col(rc+3*b,16,seed[b]); bool done=false; float sl=0.40f+0.02f*(seed[b]&3);
      if(fillr>0.84f&&g.r[0].size()<=8){hip(e,g,H,lod==0?0.35f:0.15f,sl,3.4f);done=true;}
      else if(lod<=1){ vector<P2> o; float d=min(4.5f,0.30f*sqrtf(g.area)); for(int t=0;t<4&&!done;t++,d*=0.6f){ if(inset(g.r[0],d,o)){ size_t m=o.size(); uint32_t b0=(uint32_t)s.v.size(); for(size_t i=0;i<m;i++){e.v(g.r[0][i][0],g.r[0][i][1],H-0.05f,0,0);} for(size_t i=0;i<m;i++)e.v(o[i][0],o[i][1],H+d*sl,0,0); for(uint32_t i=0;i<m;i++){uint32_t j=(i+1)%m; face(e,b0+i,b0+j,b0+m+j);face(e,b0+i,b0+m+j,b0+m+i);} cap(e,{o},H+d*sl); done=true;} } }
      if(!done)cap(e,g.r,H);
      if(lod==0&&g.area>70&&rnd()<0.75f){ // baca
        uint8_t cc[3]={150,120,105}; e.col(cc,20,seed[b]); float s1=(rnd()-0.5f)*g.hl,t1=(rnd()<0.5f?-1:1)*g.hw*0.35f; box(e,g.oc[0]+g.ux*s1-g.uy*t1,g.oc[1]+g.uy*s1+g.ux*t1,g.ux,g.uy,0.35f,0.3f,H,H+g.hw*sl+0.6f);} }
    else { float par=(lod==0&&code!=14&&code!=15&&g.area>45)?0.9f:0.f; e.col(wc+3*b,code,seed[b]);
      for(auto&r:g.r)walls(e,r,zlow,H+par,vlow,fl+par,lod==0);
      if(rkk==2&&fillr>0.9f&&g.area>250&&lod<=1){ e.col(rc+3*b,18,seed[b]); hip(e,g,H,0.1f,0.12f,2.5f); }
      else { e.col(rc+3*b,16+(rkk==0?1:rkk),seed[b]); cap(e,g.r,H); }
      if(lod==0&&!smalls&&code!=15&&g.area>90&&fillr>0.5f){ uint8_t cc[3]={(uint8_t)min(255,rc[3*b]+18),(uint8_t)min(255,rc[3*b+1]+18),(uint8_t)min(255,rc[3*b+2]+18)};
        if(floors[b]>=3&&code!=14){ e.col(cc,20,seed[b]); float s1=(rnd()-0.5f)*g.hl*0.7f; box(e,g.oc[0]+g.ux*s1,g.oc[1]+g.uy*s1,g.ux,g.uy,min(2.4f,g.hl*0.4f),min(1.7f,g.hw*0.4f),H,H+2.7f); }
        int m=(int)min(5.f,g.area/140.f); for(int q=0;q<m;q++){ float s1=(rnd()-0.5f)*g.hl*1.35f,t1=(rnd()-0.5f)*g.hw*1.35f; uint8_t c2[3]; if(rnd()<0.35f){c2[0]=52;c2[1]=62;c2[2]=92;}else{uint8_t w=(uint8_t)(150+rnd()*80);c2[0]=w;c2[1]=w;c2[2]=w;} e.col(c2,20,seed[b]); box(e,g.oc[0]+g.ux*s1-g.uy*t1,g.oc[1]+g.uy*s1+g.ux*t1,g.ux,g.uy,0.5f+rnd()*0.7f,0.4f+rnd()*0.4f,H,H+0.5f+rnd()*0.9f);} } }
  }
  while(!S.empty()&&S.back().i.empty())S.pop_back(); uint8_t*o=out; auto put=[&](const void*p,size_t m){ if(o-out+(long)m>capb)return false; memcpy(o,p,m); o+=m; return true;};
  uint32_t ns=(uint32_t)S.size(); if(!ns)return 0; put(&ns,4);
  for(auto&s:S){ float mn[3]={1e9f,1e9f,1e9f},mx[3]={-1e9f,-1e9f,-1e9f}; for(auto&v:s.v){float c[3]={v.x,v.y,v.z};for(int j=0;j<3;j++){mn[j]=min(mn[j],c[j]);mx[j]=max(mx[j],c[j]);}}
    float sz[3];for(int j=0;j<3;j++)sz[j]=max(mx[j]-mn[j],0.01f); uint32_t nv=(uint32_t)s.v.size(),ni=(uint32_t)s.i.size(); bool big=nv>65535; put(&nv,4);put(&ni,4);put(mn,12);put(sz,12);
    if(o-out+(long)(16*nv+4*ni+8)>capb)return -1; uint16_t*p=(uint16_t*)o; for(auto&v:s.v){float c[3]={v.x,v.y,v.z};for(int j=0;j<3;j++)*p++=(uint16_t)max(0.f,min(65535.f,(c[j]-mn[j])/sz[j]*65535.f+0.5f));*p++=0;} o=(uint8_t*)p;
    for(auto&v:s.v){memcpy(o,v.c,4);o+=4;uint16_t q[2]={(uint16_t)max(0.f,min(65535.f,(v.u/US+0.5f)*65535.f+0.5f)),(uint16_t)max(0.f,min(65535.f,(v.v/VS+0.5f)*65535.f+0.5f))};memcpy(o,q,4);o+=4;}
    if(big){memcpy(o,s.i.data(),4*ni);o+=4*ni;}else{uint16_t*q=(uint16_t*)o;for(auto i:s.i)*q++=(uint16_t)i; o+=2*ni; if(ni&1){o[0]=o[1]=0;o+=2;}} }
  return (long)(o-out); }
