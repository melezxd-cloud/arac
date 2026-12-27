// N sahnenin piksel bazında sıralanıp alt-medyanı (0=boş)
#include <stdint.h>
#include <stddef.h>
void lowmed(const uint16_t **s,int n,size_t cnt,uint16_t*o){
  for(size_t i=0;i<cnt;i++){ uint16_t v[16]; int k=0;
    for(int j=0;j<n;j++){ uint16_t x=s[j][i]; if(!x) continue; int p=k++; while(p>0&&v[p-1]>x){v[p]=v[p-1];p--;} v[p]=x; }
    if(!k){o[i]=0;continue;} int a=(k-1)/2; int b=a>0?a-1:0; o[i]=(uint16_t)((v[a]*2+v[b])/3); }
}
