shader_type spatial;
// Sokak lambaları: ekrana bakan ışık noktaları
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, skip_vertex_transform, fog_disabled, shadows_disabled;
#include "ortak.gdshaderinc"
uniform float gain=1.0; varying vec3 col; varying vec2 q;
void vertex(){
	highp vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; vec3 r=p-CAMERA_POSITION_WORLD; float d=length(r); p.y-=dot(r.xz,r.xz)/12742000.0; vec3 T=air_t(r,CAMERA_POSITION_WORLD.y);
	vec3 v=(VIEW_MATRIX*vec4(p,1.0)).xyz; q=UV*2.0-1.0; float px=d*g_view.x; float s=max(0.9+0.9*COLOR.a,px*1.5); float e=clamp(3.0/(s*s),0.0,1.0); e=max(e,0.30*exp(-d/7000.0)); v.xy+=q*s; v.z+=0.6;
	col=pow(COLOR.rgb,vec3(1.8))*T*COLOR.a*e*gain*g_sky.w*3.0; if(g_sky.w<0.03) v=vec3(0.0,0.0,1e6); VERTEX=v;
}
void fragment(){ float r=dot(q,q); float a=exp(-r*3.2)-0.04; if(a<=0.0) discard; ALBEDO=cikis(col*a); }
