// Zemin dokusu birleştirici (piksel döngüleri)
#include <stdint.h>
#include <math.h>
#include <string.h>
typedef uint8_t u8;
static inline float cl(float x,float a,float b){return x<a?a:(x>b?b:x);}
static inline float sst(float a,float b,float x){x=cl((x-a)/(b-a),0,1);return x*x*(3-2*x);}
// kestane/çam taç dokusu: toroidal hücresel gürültü. out: [gölge, kimlik, yükseklik]
static uint32_t hsh(uint32_t x){x^=x>>16;x*=0x7feb352dU;x^=x>>15;x*=0x846ca68bU;x^=x>>16;return x;}
void crowns(u8*o,int N,float cell,int seed){ int C=(int)(N/cell); float cs=(float)N/C;
  for(int y=0;y<N;y++)for(int x=0;x<N;x++){ int cx=(int)(x/cs),cy=(int)(y/cs); float best=0,bs=0;int bid=0;
    for(int j=-1;j<=1;j++)for(int i=-1;i<=1;i++){ int gx=(cx+i+C)%C,gy=(cy+j+C)%C; uint32_t h=hsh(gx*73856093u^gy*19349663u^seed); float px=(cx+i+0.5f+((h&255)/255.f-0.5f)*0.85f)*cs,py=(cy+j+0.5f+(((h>>8)&255)/255.f-0.5f)*0.85f)*cs; float r=cs*(0.42f+0.32f*((h>>16)&255)/255.f);
      float dx=x+0.5f-px,dy=y+0.5f-py,d2=(dx*dx+dy*dy)/(r*r); if(d2<1){ float z=sqrtf(1-d2)*(0.7f+0.5f*((h>>16)&255)/255.f); if(z>best){best=z; float nx=dx/r,ny=dy/r,nz=sqrtf(1-d2); bs=0.55f*nz+0.42f*(nx*0.6f+ny*0.55f)+0.33f; bid=(h>>24)&255; if(bid==0)bid=1;} } }
    u8*q=o+3*((size_t)y*N+x); q[0]=(u8)cl(bs*170,0,255); q[1]=(u8)bid; q[2]=(u8)cl(best*210,0,255);} }
// yükseklik haritasından güneş gölgesi (GD yönünden, yarım çözünürlük)
void shade(const u8*h,u8*o,int N,float dx,float dy,float step_h,int steps){
  for(int y=0;y<N;y++)for(int x=0;x<N;x++){ int h0=h[y*N+x]; int s=0; float fx=x,fy=y,z=h0+1.5f; for(int k=1;k<=steps;k++){fx+=dx;fy+=dy;z+=step_h; int ix=(int)(fx+0.5f),iy=(int)(fy+0.5f); if(ix<0||iy<0||ix>=N||iy>=N)break; if(h[iy*N+ix]>z){s=1;break;} } o[y*N+x]=s?255:0;} }
static const float RT[16][3]={{0,0,0},{99,99,101},{105,105,106},{113,112,111},{121,119,116},{130,127,122},{170,163,151},{156,137,109},{126,116,106},{178,175,167},{84,85,88},{168,164,155},{150,132,104},{150,140,124},{112,112,112},{140,140,140}};
/* N: tuval; X0,Y0: dünya pikseli (gürültü sürekliliği) */
void compose(int N,long X0,long Y0,const float*s2,const float*lp,const u8*ndvi,const u8*td,const u8*cls,const u8*sw,const u8*rd,const u8*rt,const u8*mk,const u8*rf,const u8*rfc,const u8*shd,const u8*car,const u8*carm,const u8*wt,
   const u8*nz,int NN,const u8*cr,int CN,float*out){
  #define NZ(a,b,c) (nz[(size_t)(c)*NN*NN+(size_t)((b)&(NN-1))*NN+((a)&(NN-1))]/255.f-0.5f)
  for(int y=0;y<N;y++)for(int x=0;x<N;x++){ size_t i=(size_t)y*N+x; long wx=X0+x,wy=Y0+y; const float*s=s2+3*i,*l=lp+3*i; float c[3];
    float n0=NZ(wx,wy,0),n1=NZ(wx+311,wy+97,1),n2=NZ((wx>>2)+57,(wy>>2)+211,1),n3=NZ((wx>>4)+13,(wy>>4)+77,2); float nd=ndvi[i]/255.f; int k=cls[i]; float m=1; float t;
    float tdv=td[i]/255.f; int crown=1;
    switch(k){
      case 0: { // kent zemini: avlu, kaldırım, toprak, yeşil karışımı
        float g=(l[0]+l[1]+l[2])/3; for(int j=0;j<3;j++)c[j]=0.45f*l[j]+0.25f*g+0.30f*(j==0?150:j==1?144:133); m=1.0f+0.22f*n1+0.20f*n2+0.10f*n0; for(int j=0;j<3;j++)c[j]*=m;
        float so=sst(0.10f,0.30f,n2+n3*0.6f)*0.55f; c[0]+=so*(156-c[0]);c[1]+=so*(138-c[1]);c[2]+=so*(112-c[2]);
        float gr=sst(0.20f,0.42f,nd+0.22f*n2+0.12f*n1); float G[3]={92+30*n1,106+34*n1,66+22*n1}; for(int j=0;j<3;j++)c[j]+=gr*(G[j]-c[j]); break;}
      case 1: case 14: m=1+0.30f*n0+0.26f*n1+0.16f*n2; for(int j=0;j<3;j++)c[j]=s[j]*m; c[1]*=1.03f; break;                 // çim
      case 2: m=0.86f+0.12f*n1; for(int j=0;j<3;j++)c[j]=s[j]*m; if(tdv<0.75f)tdv=0.75f+0.25f*tdv; break;                                // orman
      case 3: m=0.96f+0.34f*n1+0.18f*n0; for(int j=0;j<3;j++)c[j]=s[j]*m; if(tdv<0.32f)tdv=0.32f; break;                              // çalılık
      case 4: t=sinf((wx*0.8f+wy*0.6f)*1.35f)*0.035f; m=1+t*1.3f+0.20f*n0+0.12f*n1+0.10f*n2; for(int j=0;j<3;j++)c[j]=s[j]*m; break;       // tarla
      case 5: case 15: m=1+0.26f*n0+0.28f*n1+0.18f*n2; for(int j=0;j<3;j++)c[j]=s[j]*m; tdv*=0.3f; break;                                  // çıplak toprak
      case 6: m=1.02f+0.06f*n0+0.06f*n2; c[0]=0.5f*s[0]+0.5f*214;c[1]=0.5f*s[1]+0.5f*198;c[2]=0.5f*s[2]+0.5f*164; for(int j=0;j<3;j++)c[j]*=m; crown=0; break; // kumsal
      case 7: m=1+0.40f*n1+0.25f*n0; for(int j=0;j<3;j++)c[j]=(0.6f*s[j]+0.4f*140)*m; break;                                     // kaya
      case 8: m=1+0.10f*n0+0.08f*n2; for(int j=0;j<3;j++)c[j]=(0.25f*l[j]+0.75f*(118-j*2))*m; tdv*=0.35f; break;                        // otopark
      case 9: m=1+0.07f*n0+0.08f*n2+0.05f*n1; for(int j=0;j<3;j++)c[j]=(0.45f*l[j]+0.55f*(j==0?178:j==1?172:160))*m; tdv*=0.4f; break; // meydan/beton
      case 10: { m=0.95f+0.2f*n1; for(int j=0;j<3;j++)c[j]=s[j]*m; if(((wx+(int)(n2*6))%5<2)&&((wy)%4<2)){c[0]+=34;c[1]+=32;c[2]+=30;} if(tdv<0.45f)tdv=0.45f; break;}   // mezarlık
      case 11: { int st=((wx+wy)/12)&1; m=1+0.05f*n0+(st?0.04f:-0.04f); c[0]=72*m;c[1]=122*m;c[2]=58*m; crown=0; break;}           // futbol sahası
      case 12: m=1+0.03f*n0; c[0]=64*m;c[1]=104*m;c[2]=138*m; crown=0; break;                                                   // tenis/basket
      case 13: m=1+0.08f*n1; c[0]=74*m;c[1]=176*m;c[2]=190*m; crown=0; break;                                                   // havuz
      case 16: m=1+0.05f*n0; c[0]=168*m;c[1]=92*m;c[2]=72*m; crown=0; break;                                                    // koşu pisti
      case 17: { float L=(s[0]+s[1]+s[2])/3; float q=L>112?(112+(L-112)*0.12f)/L:1; m=(1+0.24f*n0+0.14f*n1+0.14f*n2)*q; float w=cl((L-112)/50,0,1)*0.7f; c[0]=(s[0]+w*(118-s[0]))*m;c[1]=(s[1]+w*(120-s[1]))*m;c[2]=(s[2]+w*(82-s[2]))*m; if(w>0.01f&&q<1){c[0]/=1-(1-q)*w;c[1]/=1-(1-q)*w;c[2]/=1-(1-q)*w;} tdv*=0.05f; break;}                                               // havalimanı çimi
      default: for(int j=0;j<3;j++)c[j]=s[j];
    }
    // kaldırım, yol
    if(sw[i]){float a=sw[i]/255.f*0.85f; float q=1+0.08f*n0; c[0]+=a*(164*q-c[0]);c[1]+=a*(158*q-c[1]);c[2]+=a*(148*q-c[2]);}
    if(rd[i]){float a=rd[i]/255.f; const float*q=RT[rt[i]&15]; float z=1+0.05f*n0+0.09f*n2+0.06f*n3; for(int j=0;j<3;j++)c[j]+=a*(q[j]*z-c[j]); }
    if(mk[i]){float a=mk[i]/255.f; for(int j=0;j<3;j++)c[j]+=a*(226-c[j]);}
    if(carm[i]){float a=carm[i]/255.f; for(int j=0;j<3;j++)c[j]+=a*(car[3*i+j]-c[j]);}
    // gölge (zemine)
    { float a=shd[i]/255.f*0.40f*(1-rf[i]/255.f*0.45f); for(int j=0;j<3;j++)c[j]*=1-a*(j==2?0.86f:1.f); }
    // ağaç taçları (yola taşabilir, çatıya değil)
    if(crown&&tdv>0.02f){ const u8*q=cr+3*((size_t)((wy)&(CN-1))*CN+((wx)&(CN-1))); float pr=tdv*(rd[i]>40?0.35f:1.f); if(rt[i]>=9&&rt[i]<=11&&rd[i])pr=0; if(q[1]&&q[1]/255.f<pr){ float sh=q[0]/170.f; float v=0.86f+0.28f*((q[1]*37&255)/255.f); float a=cl(q[2]/60.f,0,1)*0.92f;
          float f=k==2?0.80f:0.62f; float B0=(k==2||k==3)?s[0]:0.5f*l[0]+0.5f*70,B1=(k==2||k==3)?s[1]:0.5f*l[1]+0.5f*88,B2=(k==2||k==3)?s[2]:0.5f*l[2]+0.5f*56; if(k!=2&&k!=3){B0=0.35f*B0+0.65f*66;B1=0.35f*B1+0.65f*84;B2=0.35f*B2+0.65f*52;} else { float L=(B0+B1+B2)/3; float w=cl((L-78)/40.f,0,1); float q=L>98?98/L:1; B0*=q;B1*=q;B2*=q; B0+=w*(80-B0);B1+=w*(94-B1);B2+=w*(60-B2); }
          float T[3]={B0*sh*v*f*1.18f,B1*sh*v*f*1.20f,B2*sh*v*f*1.12f}; for(int j=0;j<3;j++)c[j]+=a*(T[j]-c[j]); }
        else if(k==2){ for(int j=0;j<3;j++)c[j]*=0.66f; } }
    // çatı
    if(rf[i]){float a=rf[i]/255.f; float z=1+0.10f*n0+0.10f*n1; float sg=1-shd[i]/255.f*0.22f; for(int j=0;j<3;j++)c[j]+=a*(rfc[3*i+j]*z*sg-c[j]);}
    for(int j=0;j<3;j++)out[3*i+j]=cl(c[j],0,255);
  } }
/* düşük frekans uydu eşleştirme sonrası su kodlaması ve u8 çıkış */
void finish(int N,const float*c,const float*ratio,const u8*wt,const u8*wc,u8*out){
  for(size_t i=0,n=(size_t)N*N;i<n;i++){ float v[3]; float rl=(ratio[3*i]+ratio[3*i+1]+ratio[3*i+2])/3; for(int j=0;j<3;j++){ float r=rl+(ratio[3*i+j]-rl)*0.55f; float z=c[3*i+j]*r; v[j]=z<200?cl(z,6,250):200+(z-200)*0.42f; if(v[j]>246)v[j]=246; } float mx=v[0]>v[1]?v[0]:v[1]; if(v[2]>mx+4)v[2]=mx+4; // karada mavi baskınlığı yok
    float a=wt[i]/255.f; float W[3]={0,(float)wc[i],255}; for(int j=0;j<3;j++)out[3*i+j]=(u8)(v[j]+(W[j]-v[j])*a+0.5f);} }
