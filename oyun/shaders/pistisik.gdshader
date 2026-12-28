shader_type spatial;
// Pist ışıkları; CUSTOM0: yön.x, yön.z, tür, boy. Tür>=2: PAPI
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, skip_vertex_transform, fog_disabled, shadows_disabled;
#include "ortak.gdshaderinc"
varying vec3 col; varying vec2 q;
void vertex(){
	highp vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; vec3 r=p-CAMERA_POSITION_WORLD; float d=length(r); p.y-=dot(r.xz,r.xz)/12742000.0; vec3 T=air_isik(r,CAMERA_POSITION_WORLD.y); float sk=clamp(g_wet.w*150.0,0.0,1.0); q=UV*2.0-1.0; vec3 c=COLOR.rgb; float t=CUSTOM0.z; float dir=1.0; vec2 f=-r.xz/max(length(r.xz),0.1);
	if(t>0.5){ dir=smoothstep(-0.05,0.35,dot(f,-CUSTOM0.xy)); }
	if(t>1.5){ float el=degrees(asin(clamp(-r.y/d,-1.0,1.0))); float th=2.5+(t-2.0)*0.335; th=3.5-(t-2.0)*0.335; c=el>th?vec3(1.0,0.98,0.92):vec3(1.0,0.06,0.03); dir*=2.2; }
	float gun=mix(t>0.5?0.030:0.006,1.0,clamp(max(max(g_sky.w*3.0,sk),smoothstep(0.45,0.95,g_sky.y)*0.35),0.0,1.0)); if(t>1.5) gun=max(gun,0.75); float s=max(0.20*CUSTOM0.w,d*g_view.x*(t>1.5?2.3:1.35+0.9*sk)); float e=clamp(0.30/(s*s),0.0,1.0); e=max(e,0.55*exp(-d/6500.0));
	vec3 v=(VIEW_MATRIX*vec4(p,1.0)).xyz; v.xy+=q*s*2.0; v.z+=min(1.0+d*0.002,d*0.3); col=pow(c,vec3(1.6))*T*e*dir*gun*g_air.z*3.2; VERTEX=v;
}
void fragment(){ float r=dot(q,q); float a=exp(-r*7.0)+0.22*exp(-r*2.2)-0.026; if(a<=0.0) discard; ALBEDO=cikis(col*a); }
