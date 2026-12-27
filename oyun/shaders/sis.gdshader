shader_type canvas_item;
render_mode unshaded, blend_disabled;
#include "ortak.gdshaderinc"
void fragment(){ // x: güneşe göre açı, y: yükseklik açısı
	vec2 q=floor(UV*64.0)/63.0; float ph=q.x*PI_; float w=(q.y-0.5)*2.0; float e=sign(w)*w*w*PI_*0.5; vec2 s=g_sun.xz/max(length(g_sun.xz),1e-4); vec2 h=vec2(s.x*cos(ph)-s.y*sin(ph),s.x*sin(ph)+s.y*cos(ph));
	vec3 c=sky_col(vec3(h.x*cos(e),sin(e),h.y*cos(e)),g_sky.z); COLOR=vec4(sqrt(clamp(c/(g_air.z*6.0),0.0,1.0)),1.0);
}
