shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled, blend_mix, skip_vertex_transform;
#include "ortak.gdshaderinc"
uniform vec3 kay=vec3(0.0); uniform vec3 bagil=vec3(0.0,-9.0,0.0); uniform float gucu=0.0; const float L=26.0; varying float al; varying vec2 u;
void vertex(){
	vec3 p=mod(VERTEX*L+kay,vec3(L))-L*0.5; vec3 d=bagil*0.022; float dl=length(d); d*=min(1.0,2.6/max(dl,1e-3)); vec3 s=normalize(cross(d,p)+vec3(1e-4)); float r=length(p); p+=d*(UV.y-0.5)+s*(UV.x-0.5)*(0.006+0.0016*r); u=UV; al=smoothstep(1.2,3.0,r)*smoothstep(L*0.5,L*0.34,r)*step(COLOR.r,gucu); VERTEX=mat3(VIEW_MATRIX)*p; if(al<=0.001) VERTEX=vec3(0.0,0.0,1e5);
}
void fragment(){ float a=(1.0-abs(u.x*2.0-1.0))*smoothstep(0.0,0.3,u.y)*smoothstep(1.0,0.7,u.y); ALBEDO=cikis((g_amb*1.3+g_suncol*0.15+g_sky.w*0.03)); ALPHA=a*al*0.34; }
