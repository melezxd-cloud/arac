shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
#include "ortak.gdshaderinc"
uniform sampler2D ekran : filter_linear_mipmap;
void vertex(){ vec4 v=MODELVIEW_MATRIX*vec4(VERTEX,1.0); POSITION=PROJECTION_MATRIX*v; if(g_view.y>0.5){ float n=0.03,f=60.0; float b=0.10/(1.0/n-1.0/f), a=1.0-b/n; POSITION.z=a*POSITION.w+b; } }
void fragment(){ vec3 c=pow(texture(ekran,UV).rgb,vec3(2.2)); float b=mix(1.05,0.42,clamp(g_sky.w*3.0,0.0,1.0)); ALBEDO=cikis(c*b*g_air.z*1.25+(g_suncol*0.012+g_amb*0.03)); }
