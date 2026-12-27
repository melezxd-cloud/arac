shader_type spatial;
// Uçak camları: yansıma + hafif renk; iç görünümde neredeyse saydam
render_mode cull_disabled, blend_mix, depth_draw_never, shadows_disabled;
#include "ortak.gdshaderinc"
uniform sampler2D doku : source_color, filter_linear_mipmap, repeat_disable; uniform float ic=0.0; uniform float damla=0.0;
void vertex(){ vec4 v=MODELVIEW_MATRIX*vec4(VERTEX,1.0); POSITION=PROJECTION_MATRIX*v; if(g_view.y>0.5){ float n=0.03,f=60.0; float b=0.10/(1.0/n-1.0/f), a=1.0-b/n; POSITION.z=a*POSITION.w+b; } }
void fragment(){
	vec4 t=texture(doku,UV); if(t.a>0.5) discard; float f=pow(1.0-abs(dot(normalize(NORMAL),normalize(VIEW))),4.0); if(!FRONT_FACING) NORMAL=-NORMAL;
	ALBEDO=vec3(0.03,0.05,0.06); ROUGHNESS=0.03; SPECULAR=0.6; METALLIC=0.0; ALPHA=mix(0.58+0.38*f,0.05+0.22*f,ic);
}
