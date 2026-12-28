shader_type spatial;
// Uçak camları: gök yansıması + hafif renk; iç görünümde neredeyse saydam
render_mode unshaded, cull_disabled, skip_vertex_transform, blend_mix, depth_draw_never, shadows_disabled, fog_disabled;
#include "ortak.gdshaderinc"
uniform sampler2D doku : filter_linear_mipmap, repeat_disable; uniform float ic=0.0;
varying highp vec3 rel; varying vec3 wn;
void vertex(){ highp vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; rel=p-CAMERA_POSITION_WORLD; wn=normalize(mat3(MODEL_MATRIX)*NORMAL); vec4 v=VIEW_MATRIX*vec4(p,1.0); VERTEX=v.xyz; POSITION=PROJECTION_MATRIX*v; if(g_view.y>0.5){ float n=0.03,f=60.0; float b=0.10/(1.0/n-1.0/f), a=1.0-b/n; POSITION.z=a*POSITION.w+b; } }
void fragment(){
	vec4 t=texture(doku,UV); if(t.a>0.5) discard; vec3 V=-normalize(rel), N=normalize(wn); if(dot(N,V)<0.0) N=-N; float f=pow(1.0-clamp(dot(N,V),0.0,1.0),4.0); vec3 R=reflect(-V,N);
	vec3 yer=(g_suncol*max(g_sun.y,0.0)+g_amb)*vec3(0.10,0.12,0.14); vec3 go=mix(yer,sky_fast(normalize(vec3(R.x,max(R.y,0.02),R.z))),smoothstep(-0.10,0.06,R.y)); float a=mix(0.58+0.38*f,0.05+0.22*f,ic); float F=0.06+0.80*f;
	vec3 c=vec3(0.004,0.008,0.011)*(g_amb+g_suncol*max(g_sun.y,0.0))+go*min(F/a,1.0)+g_suncol*pow(max(dot(R,g_sun),0.0),600.0)*6.0*(1.0-ic*0.8); ALBEDO=cikis(c); ALPHA=a;
}
