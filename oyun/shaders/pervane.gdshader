shader_type spatial;
render_mode cull_disabled, blend_mix, depth_draw_never, shadows_disabled, unshaded;
#include "ortak.gdshaderinc"
uniform float hiz=0.0; uniform float faz=0.0; uniform float pala=3.0;
void vertex(){ vec4 v=MODELVIEW_MATRIX*vec4(VERTEX,1.0); POSITION=PROJECTION_MATRIX*v; if(g_view.y>0.5){ float n=0.03,f=60.0; float b=0.10/(1.0/n-1.0/f), a=1.0-b/n; POSITION.z=a*POSITION.w+b; } }
void fragment(){
	float r=UV.y; float a=fract(UV.x*pala+faz); float w=mix(0.10,0.5,hiz)/max(r,0.18)*0.45; float b=smoothstep(w,0.0,abs(a-0.5))*mix(0.55,0.28,hiz)+0.10*hiz; float uc=smoothstep(0.93,0.945,r)*smoothstep(1.0,0.99,r);
	vec3 li=g_suncol*max(g_sun.y,0.1)+g_amb; ALBEDO=cikis(mix(vec3(0.05),vec3(0.75,0.50,0.06),uc)*li); ALPHA=b*smoothstep(0.12,0.2,r)*smoothstep(1.0,0.985,r)*mix(1.0,1.6,uc);
}
