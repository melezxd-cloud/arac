shader_type spatial;
// Baş üstü gösterge: cama yansıyan yeşil simgeler
render_mode unshaded, cull_disabled, shadows_disabled, blend_mix, depth_draw_never;
#include "ortak.gdshaderinc"
uniform sampler2D ekran : filter_linear;
varying vec2 q;
void vertex(){ q=vec2(UV.x*2.0,UV.y*2.0-1.0); vec4 v=MODELVIEW_MATRIX*vec4(VERTEX,1.0); POSITION=PROJECTION_MATRIX*v; if(g_view.y>0.5){ float n=0.03,f=60.0; float b=0.10/(1.0/n-1.0/f), a=1.0-b/n; POSITION.z=a*POSITION.w+b; } }
void fragment(){ vec3 c=texture(ekran,UV).rgb; float g=max(c.r,max(c.g,c.b)); float k=smoothstep(0.0,0.03,min(min(q.x,1.0-q.x),min(q.y,1.0-q.y))); float n=clamp(g_sky.w*3.0,0.0,1.0); ALBEDO=mix(vec3(0.30,1.0,0.45),vec3(0.16,0.72,0.28),n); ALPHA=clamp(g*1.15,0.0,1.0)*k*0.96+0.035*k; }
