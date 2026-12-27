// ETC2 + mip zinciri sarmalayıcı (etcpak)
#include <cstddef>
#include <cstdint>
using std::size_t;
#include "../tools/etcpak/ProcessRGB.hpp"
#include <cstring>
#include <vector>
#include <cstdint>
#include <cstddef>
using namespace std;
static void half(const vector<uint8_t>&a,int n,int ch,vector<uint8_t>&b){int m=n/2;b.resize((size_t)m*m*ch);for(int y=0;y<m;y++)for(int x=0;x<m;x++)for(int c=0;c<ch;c++){int s=a[((size_t)(2*y)*n+2*x)*ch+c]+a[((size_t)(2*y)*n+2*x+1)*ch+c]+a[((size_t)(2*y+1)*n+2*x)*ch+c]+a[((size_t)(2*y+1)*n+2*x+1)*ch+c];b[((size_t)y*m+x)*ch+c]=(uint8_t)((s+2)>>2);}}
// ch=3: RGB → ETC2_RGB8 (4bpp) ; ch=4: RGBA → ETC2_RGBA8 (8bpp); ch=1: R → EAC R11 (4bpp); ch=2: RG → EAC RG11
extern "C" long etc_mips(const uint8_t*src,int n,int ch,int mips,uint8_t*out){
  vector<uint8_t> cur(src,src+(size_t)n*n*ch),nx; uint8_t*o=out; vector<uint32_t> px; vector<uint64_t> blk;
  while(true){ int w=n<4?4:n; px.assign((size_t)w*w,0);
    for(int y=0;y<w;y++)for(int x=0;x<w;x++){int yy=y<n?y:n-1,xx=x<n?x:n-1;const uint8_t*p=&cur[((size_t)yy*n+xx)*ch];uint32_t v; if(ch>=3)v=(uint32_t)p[2]|((uint32_t)p[1]<<8)|((uint32_t)p[0]<<16)|((uint32_t)(ch==4?p[3]:255)<<24); else v=(uint32_t)0|((uint32_t)(ch==2?p[1]:0)<<8)|((uint32_t)p[0]<<16)|0xff000000u; px[(size_t)y*w+x]=v;}
    uint32_t nb=(uint32_t)(w/4)*(w/4); size_t bs=(ch==4||ch==2)?2:1; blk.assign(nb*bs,0);
    if(ch==3)CompressEtc2Rgb(px.data(),blk.data(),nb,w,true); else if(ch==4)CompressEtc2Rgba(px.data(),blk.data(),nb,w,true); else if(ch==1)CompressEacR(px.data(),blk.data(),nb,w); else CompressEacRg(px.data(),blk.data(),nb,w);
    memcpy(o,blk.data(),nb*bs*8); o+=nb*bs*8; if(!mips||n==1)break; half(cur,n,ch,nx); cur.swap(nx); n/=2; }
  return (long)(o-out); }
