shader_type spatial;
// Gece araç farları ve stopları
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, skip_vertex_transform, fog_disabled, shadows_disabled;
#include "ortak.gdshaderinc"
uniform highp sampler2D yol : filter_nearest, repeat_disable; uniform highp sampler2D htex : filter_nearest, repeat_disable; uniform highp float satir=0.0; uniform highp float boy=1000.0; uniform float hiz=25.0; uniform highp float zaman=0.0; uniform float uz=7000.0;
varying vec3 col; varying vec2 q;
float H(highp vec2 w){ highp vec2 u=clamp((w+40960.0)/20.0,vec2(0.0),vec2(4094.9)); ivec2 i=ivec2(u); vec2 kk=vec2(652.80,2.55); vec2 f=u-vec2(i); return mix(dot(texelFetch(htex,i,0).rg,kk),dot(texelFetch(htex,i+ivec2(1,1),0).rg,kk),(f.x+f.y)*0.5); }
void vertex(){
	highp float s=mod(INSTANCE_CUSTOM.x*boy+zaman*hiz*INSTANCE_CUSTOM.z,boy-22.0); highp float f=s/20.0; int i=int(f); float t=float(f-float(i)); highp vec4 a=texelFetch(yol,ivec2(i,int(satir)),0), b=texelFetch(yol,ivec2(i+1,int(satir)),0); vec2 d=normalize(vec2(b.xy-a.xy)+vec2(1e-4)); vec2 r=vec2(-d.y,d.x);
	highp vec2 p2=mix(a.xy,b.xy,t); float y0=max(H(p2),mix(a.z,b.z,t)); vec3 dr=vec3(d.x,0.0,d.y); vec3 p=vec3(vec2(p2-g_origin.xz).x,y0+0.9,vec2(p2-g_origin.xz).y)+vec3(r.x,0.0,r.y)*INSTANCE_CUSTOM.y-dr*VERTEX.z; vec3 rel=p-CAMERA_POSITION_WORLD; float dist=length(rel); p.y-=dot(rel.xz,rel.xz)/12742000.0; vec3 T=air_t(rel,CAMERA_POSITION_WORLD.y);
	float on=step(VERTEX.z,0.0); float ba=dot(-rel/dist,on>0.5?dr:-dr); float kuv=on>0.5?(0.10+1.2*smoothstep(0.05,0.95,ba)):0.42*smoothstep(-0.05,0.5,ba)+0.05; vec3 v=(VIEW_MATRIX*vec4(p,1.0)).xyz; q=UV*2.0-1.0; float px=dist*g_view.x; float bo=max(on>0.5?1.1:0.8,px*1.35); float e=clamp(2.2/(bo*bo),0.0,1.0); e=max(e,0.26*exp(-dist/6000.0)); v.xy+=q*bo; v.z+=1.0;
	col=(on>0.5?vec3(1.0,0.93,0.78):vec3(1.0,0.07,0.03))*T*kuv*e*g_sky.w*2.6; if(g_sky.w<0.03||dist>uz||s<8.0||s>boy-40.0) v=vec3(0.0,0.0,1e6); VERTEX=v;
}
void fragment(){ float r=dot(q,q); float a=exp(-r*3.4)-0.034; if(a<=0.0) discard; ALBEDO=cikis(col*a); }
