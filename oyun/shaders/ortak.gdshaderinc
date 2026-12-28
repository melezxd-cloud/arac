// İstanbul Semaları — ortak atmosfer, ışık ve gürültü işlevleri
global uniform vec3 g_sun;        // güneşe (gece aya) doğru birim yön
global uniform vec3 g_suncol;     // yüzeye ulaşan ışık
global uniform vec3 g_amb;        // gök ışıması
global uniform vec3 g_miecol;     // Mie rengi
global uniform vec4 g_sky;        // x: LUT güneş ekseni, y: pus 0..1, z: kamera yüksekliği (m), w: gece 0..1
global uniform vec4 g_air;        // x: mie yoğunluğu çarpanı, y: mie ölçek yüksekliği, z: pozlama gece katkısı, w: zaman (s)
global uniform vec3 g_origin;     // kayan başlangıç noktası (dünya)
global uniform vec4 g_cloud;      // x: kapalılık, y: taban (m), z: kalınlık (m), w: rüzgâr kayması
global uniform vec4 g_wet;        // x: ıslaklık, y: rüzgâr şiddeti, z: yağmur, w: sis tabakasının deniz düzeyindeki sönümü (1/m)
global uniform vec4 g_view;      // x: 1 m uzaklıktaki piksel boyu
global uniform vec4 g_far;       // iniş farı: xyz konum, w güç
global uniform vec3 g_fary;      // iniş farı yönü
global uniform highp sampler3D g_sky_a : filter_linear, repeat_disable;
global uniform highp sampler3D g_sky_b : filter_linear, repeat_disable;
global uniform sampler2D g_sis : filter_linear, repeat_disable;     // 2B gök/sis tablosu (kamera yüksekliği için)
global uniform sampler2D g_cmap : filter_linear_mipmap, repeat_enable;
const float PI_ = 3.14159265; const float SIS_H = 90.0;

// Uyumluluk çizicisi ALBEDO/COLOR'u sRGB bekler: doğrusal → sRGB
vec3 cikis(vec3 l){ l=max(l,vec3(0.0)); return max(1.055*pow(l,vec3(0.4166667))-0.055,3.2*l*step(l,vec3(0.01))); }
float hg(float c, float g){ float g2=g*g; return 0.0795775*(1.0-g2)/pow(max(1.0+g2-2.0*g*c,1e-4),1.5); }

// gök tablosu: yön → ışıma (güneş diski hariç)
vec4 sky_raw(vec3 d, float alt){
	vec2 dh = d.xz/max(length(d.xz),1e-4); vec2 sh = g_sun.xz/max(length(g_sun.xz),1e-4);
	float u = acos(clamp(dot(dh,sh),-1.0,1.0))/PI_;
	float e = asin(clamp(d.y,-1.0,1.0))/(PI_*0.5); float v = 0.5+0.5*sign(e)*sqrt(abs(e)); v = (v*63.0+0.5)/64.0;
	float a = clamp(sqrt(max(alt,0.0)/12000.0)*3.0,0.0,2.999); float i = floor(a), f = a-i;
	float x0 = (i*24.0+0.5+u*23.0)/96.0, x1 = x0+0.25; float w = (g_sky.x*31.0+0.5)/32.0;
	vec4 A = mix(texture(g_sky_a,vec3(x0,v,w)),texture(g_sky_a,vec3(x1,v,w)),f);
	vec4 B = mix(texture(g_sky_b,vec3(x0,v,w)),texture(g_sky_b,vec3(x1,v,w)),f);
	return mix(A,B,g_sky.y);
}
vec3 night_sky(vec3 d){ // gece: hafif mavi gök + ufukta şehir ışıması
	float h = exp(-max(d.y,0.0)*5.5); return g_sky.w*(vec3(0.0060,0.0092,0.0190)+vec3(0.060,0.046,0.034)*h*(0.45+0.55*exp(-max(d.y,0.0)*11.0)));
}
vec3 sky_col(vec3 d, float alt){
	vec4 s = sky_raw(d,alt); return s.rgb + s.a*g_miecol*hg(dot(d,g_sun),0.78) + night_sky(d);
}
// hızlı gök: SubViewport'ta hazırlanan 2B tablodan tek örnek
vec3 sky_fast(vec3 d){
	vec2 dh=d.xz/max(length(d.xz),1e-4); vec2 sh=g_sun.xz/max(length(g_sun.xz),1e-4); float u=acos(clamp(dot(dh,sh),-0.99999,0.99999))/PI_; float e=asin(clamp(d.y,-1.0,1.0))/(PI_*0.5); float v=0.5+0.5*sign(e)*sqrt(abs(e));
	vec3 c=textureLod(g_sis,vec2((u*63.0+0.5)/64.0,(v*63.0+0.5)/64.0),0.0).rgb; return c*c*g_air.z*6.0;
}
float seg_avg(float h0, float h1, float H){ float dh=h1-h0; float a=exp(-max(h0,0.0)/H), b=exp(-max(h1,0.0)/H); return abs(dh)<1.0 ? 0.5*(a+b) : clamp(H*(a-b)/dh,0.0,1.0); }
// hava perspektifi: rel = kameradan nokta (m), y0 = kamera yüksekliği
vec3 air_t(vec3 rel, float y0){
	float d=length(rel); float y1=y0+rel.y; float aR=seg_avg(y0,y1,8000.0), aM=4.4e-6*g_air.x*seg_avg(y0,y1,g_air.y); if(g_wet.w>0.0) aM+=g_wet.w*seg_avg(y0,y1,SIS_H); return exp(-d*(vec3(5.8,13.6,33.1)*1e-6*aR+vec3(aM)));
}
// parlak ışıklar siste daha uzaktan seçilir
vec3 air_isik(vec3 rel, float y0){
	float d=length(rel); float y1=y0+rel.y; float aR=seg_avg(y0,y1,8000.0), aM=4.4e-6*g_air.x*seg_avg(y0,y1,g_air.y); if(g_wet.w>0.0) aM+=0.42*g_wet.w*seg_avg(y0,y1,SIS_H); return exp(-d*(vec3(5.8,13.6,33.1)*1e-6*aR+vec3(aM)));
}
vec3 sis_renk(vec3 d){ return sky_fast(normalize(vec3(d.x,0.004,d.z)))*(1.0+0.25*max(d.y,0.0)); }
void air(vec3 rel, float y0, out vec3 T, out vec3 L){
	float d=length(rel); float y1=y0+rel.y; T=exp(-d*(vec3(5.8,13.6,33.1)*1e-6*seg_avg(y0,y1,8000.0)+vec3(4.4e-6*g_air.x*seg_avg(y0,y1,g_air.y))));
	vec3 dir=rel/max(d,0.01); vec3 e=dir; e.y=min(e.y,0.004); L=sky_fast(normalize(e))*(1.0-T);
	if(g_wet.w>0.0){ float k=exp(-d*g_wet.w*seg_avg(y0,y1,SIS_H)); L=L*k+sis_renk(dir)*(1.0-k); T*=k; }
}
float h21(vec2 p){ vec3 q=fract(vec3(p.xyx)*0.1031); q+=dot(q,q.yzx+33.33); return fract((q.x+q.y)*q.z); }
vec2 h22(vec2 p){ vec3 q=fract(vec3(p.xyx)*vec3(0.1031,0.1030,0.0973)); q+=dot(q,q.yzx+33.33); return fract((q.xx+q.yz)*q.zy); }
// bulut gölgesi (dünya xz)
float cloud_shadow(vec3 wp){
	if(g_cloud.x<0.02||g_sun.y<0.03) return 1.0;
	vec2 p = wp.xz + g_sun.xz/max(g_sun.y,0.12)*(g_cloud.y+g_cloud.z*0.3-wp.y);
	p.x += g_cloud.w; float n = textureLod(g_cmap,p/16000.0,2.0).r*0.78+textureLod(g_cmap,p/3900.0+0.37,3.0).r*0.22;
	float c = smoothstep(1.0-g_cloud.x-0.04, 1.0-g_cloud.x+0.34, n); return 1.0-0.62*c;
}
vec3 ambient_light(vec3 n){ // yarımküre ortam ışığı + yerden yansıma
	float up=n.y*0.5+0.5; vec3 gnd=(g_suncol*max(g_sun.y,0.0)+g_amb)*vec3(0.17,0.155,0.13); return mix(gnd,g_amb*1.15,up)+g_sky.w*vec3(0.017,0.019,0.027);
}

// iniş farının yerdeki ışık havuzu (p: çizim uzayı)
vec3 far_isik(vec3 p){ if(g_far.w<=0.001) return vec3(0.0); vec3 v=p-g_far.xyz; float d2=max(dot(v,v),1.0); float c=dot(v,g_fary)*inversesqrt(d2); return vec3(1.0,0.95,0.84)*(smoothstep(0.958,0.994,c)+0.10*smoothstep(0.78,0.96,c))*g_far.w/(1.0+d2*0.0009); }
