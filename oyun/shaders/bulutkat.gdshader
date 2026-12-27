shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled, blend_mix;
#include "ortak.gdshaderinc"
uniform sampler2D bul : filter_linear, repeat_disable; uniform float uz=100.0; uniform vec2 tk=vec2(0.003);
varying vec2 q;
void vertex(){ vec4 P=PROJECTION_MATRIX*vec4(0.0,0.0,-uz,1.0); q=UV; POSITION=vec4(VERTEX.x*2.0*P.w,VERTEX.y*2.0*P.w*sign(PROJECTION_MATRIX[1][1]),P.z,P.w); }
void fragment(){
	vec4 s=vec4(0.0); float w=0.0; for(int j=-1;j<=1;j++) for(int i=-1;i<=1;i++){ vec4 c=textureLod(bul,q+vec2(float(i),float(j))*tk,0.0); float k=(i==0?2.0:1.0)*(j==0?2.0:1.0); s.rgb+=c.rgb*c.a*k; s.a+=c.a*k; w+=k; }
	float a=s.a/w; if(a<0.004) discard; vec3 c=s.rgb/max(s.a,1e-4); ALBEDO=cikis(c*c*g_air.z*6.0); ALPHA=a;
}
