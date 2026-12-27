shader_type spatial;
// Otoyol trafiği: her araç, dokuya yazılmış gerçek yol çizgisi üzerinde GPU'da ilerler
render_mode unshaded, cull_disabled, skip_vertex_transform, fog_disabled, shadows_disabled;
#include "ortak.gdshaderinc"
uniform highp sampler2D yol : filter_nearest, repeat_disable; uniform highp sampler2D htex : filter_nearest, repeat_disable; uniform highp float satir=0.0; uniform highp float boy=1000.0; uniform float hiz=25.0; uniform highp float zaman=0.0; uniform float uz=2400.0;
varying vec3 col; varying vec3 fT; varying vec3 fL; varying float cam;
float H(highp vec2 w){ highp vec2 q=clamp((w+40960.0)/20.0,vec2(0.0),vec2(4094.9)); ivec2 i=ivec2(q); vec2 f=q-vec2(i); vec2 kk=vec2(652.80,2.55); float a=dot(texelFetch(htex,i,0).rg,kk),b=dot(texelFetch(htex,i+ivec2(1,0),0).rg,kk),c=dot(texelFetch(htex,i+ivec2(0,1),0).rg,kk),d=dot(texelFetch(htex,i+ivec2(1,1),0).rg,kk); return mix(mix(a,b,f.x),mix(c,d,f.x),f.y); }
void vertex(){
	highp float s=mod(INSTANCE_CUSTOM.x*boy+zaman*hiz*INSTANCE_CUSTOM.z,boy-22.0); highp float f=s/20.0; int i=int(f); float t=float(f-float(i)); highp vec4 a=texelFetch(yol,ivec2(i,int(satir)),0), b=texelFetch(yol,ivec2(i+1,int(satir)),0); vec2 d=normalize(vec2(b.xy-a.xy)+vec2(1e-4)); vec2 r=vec2(-d.y,d.x);
	highp vec2 p2=mix(a.xy,b.xy,t); float y0=max(H(p2),mix(a.z,b.z,t)); float y1=max(H(p2+d*4.0),mix(a.z,b.z,min(t+0.2,1.0))); vec3 dr=normalize(vec3(d.x,(y1-y0)/4.0,d.y)); vec3 rr=vec3(r.x,0.0,r.y); vec3 uu=cross(rr,dr);
	vec3 p=vec3(vec2(p2-g_origin.xz).x,y0+0.12,vec2(p2-g_origin.xz).y)+rr*INSTANCE_CUSTOM.y; vec3 rel=p-CAMERA_POSITION_WORLD; float dist=length(rel); float gor=step(dist,uz)*step(8.0,s)*step(s,boy-40.0);
	p+=rr*VERTEX.x+uu*VERTEX.y-dr*VERTEX.z; vec3 n=normalize(rr*NORMAL.x+uu*NORMAL.y-dr*NORMAL.z); if(dot(n,rel)>0.0) n=-n; p.y-=dot(rel.xz,rel.xz)/12742000.0; cam=step(COLOR.a*255.0,5.0);
	vec3 al=mix(pow(COLOR.rgb,vec3(2.2)),vec3(0.02,0.03,0.04),cam); vec3 li=g_suncol*max(dot(n,g_sun),0.0)*cloud_shadow(p+g_origin)+ambient_light(n); vec3 R=reflect(normalize(rel),n); col=al*li+sky_fast(vec3(R.x,abs(R.y),R.z))*mix(0.05,0.35,cam)+al*g_sky.w*vec3(0.10,0.08,0.055); vec3 T_,L_; air(p-CAMERA_POSITION_WORLD,CAMERA_POSITION_WORLD.y,T_,L_); fT=T_; fL=L_;
	VERTEX=(VIEW_MATRIX*vec4(p,1.0)).xyz; if(gor<0.5) VERTEX=vec3(0.0,0.0,1e6);
}
void fragment(){ ALBEDO=cikis(col*fT+fL); }
