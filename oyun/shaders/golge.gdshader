shader_type spatial;
// Yapıların güneş gölgesi: ağ, güneş yönünde araziye yatırılır
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, skip_vertex_transform, fog_disabled, shadows_disabled;
stencil_mode read, compare_not_equal, write, 7;
#include "ortak.gdshaderinc"
uniform highp sampler2D htex : filter_nearest, repeat_disable; uniform float maxd=2200.0;
varying float k;
float H(vec2 w){ vec2 q=clamp((w+40960.0)/20.0,vec2(0.0),vec2(4094.9)); ivec2 i=ivec2(q); vec2 f=q-vec2(i); vec2 kk=vec2(652.80,2.55); float a=dot(texelFetch(htex,i,0).rg,kk),b=dot(texelFetch(htex,i+ivec2(1,0),0).rg,kk),c=dot(texelFetch(htex,i+ivec2(0,1),0).rg,kk),d=dot(texelFetch(htex,i+ivec2(1,1),0).rg,kk); return mix(mix(a,b,f.x),mix(c,d,f.x),f.y); }
void vertex(){
	highp vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; highp vec2 o=g_origin.xz; float g0=H(p.xz+o); float h=max(p.y-g0,0.0); vec2 d=-g_sun.xz/max(g_sun.y,0.16); p.xz+=d*h; float g1=H(p.xz+o); p.xz-=d*clamp(g1-g0,-30.0,30.0)*0.0; p.y=g1+0.35;
	vec3 r=p-CAMERA_POSITION_WORLD; float dist=length(r); p-=r*0.0022; p.y-=dot(r.xz,r.xz)/12742000.0; vec3 T=air_t(r,CAMERA_POSITION_WORLD.y);
	k=(1.0-smoothstep(maxd*0.55,maxd,dist))*dot(T,vec3(0.333))*smoothstep(0.02,0.10,g_sun.y)*(1.0-0.85*g_cloud.x*g_cloud.x)*(1.0-g_sky.w)*(1.0-0.92*step(0.0001,g_wet.w))*mix(0.30,1.0,smoothstep(0.3,2.0,g1));
	VERTEX=(VIEW_MATRIX*vec4(p,1.0)).xyz;
}
void fragment(){ vec3 a=g_amb*1.05; vec3 s=g_suncol*max(g_sun.y,0.0)+a; vec3 r=pow(a/max(s,vec3(1e-4)),vec3(0.42)); ALBEDO=vec3(0.0); ALPHA=(1.0-dot(r,vec3(0.3334)))*k*0.92; }
