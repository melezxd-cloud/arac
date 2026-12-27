shader_type spatial;
// Gemi dümen suyu
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, skip_vertex_transform, fog_disabled, shadows_disabled;
#include "ortak.gdshaderinc"
uniform sampler2D detay : filter_linear_mipmap, repeat_enable; varying vec2 u; varying highp vec2 wp; varying vec3 fT; varying vec3 fL;
void vertex(){ highp vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; wp=p.xz+g_origin.xz; u=UV; vec3 r=p-CAMERA_POSITION_WORLD; p.y-=dot(r.xz,r.xz)/12742000.0; p.y+=0.10; vec3 T_,L_; air(r,CAMERA_POSITION_WORLD.y,T_,L_); fT=T_; fL=L_; p-=r*0.0012; VERTEX=(VIEW_MATRIX*vec4(p,1.0)).xyz; }
void fragment(){
	float x=abs(u.x*2.0-1.0); float n=texture(detay,wp*0.055+vec2(0.0,g_air.w*0.02)).g, n2=texture(detay,wp*0.017).r; float k=smoothstep(0.80,0.90,x)*smoothstep(1.0,0.95,x)*smoothstep(1.0,0.2,u.y); float o=smoothstep(0.34,0.04,x*(1.0-u.y*0.35)+u.y*0.12)*smoothstep(1.0,0.0,u.y); float a=(k*0.75+o*0.95)*smoothstep(0.30,0.72,n*0.7+n2*0.55+o*0.22);
	vec3 li=g_suncol*max(g_sun.y,0.0)*0.8+g_amb*1.1+g_sky.w*vec3(0.016,0.018,0.022); ALBEDO=cikis(vec3(0.80,0.86,0.88)*li*fT+fL); ALPHA=clamp(a,0.0,0.9)*smoothstep(0.0,0.02,u.y);
}
