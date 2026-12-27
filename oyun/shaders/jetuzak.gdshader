shader_type spatial;
// Park hâlindeki ve uzaktaki yolcu jetleri
render_mode unshaded, cull_disabled, skip_vertex_transform, fog_disabled, shadows_disabled;
#include "ortak.gdshaderinc"
uniform sampler2D doku : filter_linear_mipmap, repeat_disable; varying vec3 rel; varying vec3 wn; varying vec3 fT; varying vec3 fL; varying float cs;
void vertex(){ highp vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; vec2 cd=p.xz-CAMERA_POSITION_WORLD.xz; p.y-=dot(cd,cd)/12742000.0; rel=p-CAMERA_POSITION_WORLD; vec3 T_,L_; air(rel,CAMERA_POSITION_WORLD.y,T_,L_); fT=T_; fL=L_; cs=cloud_shadow(p+g_origin); wn=normalize(mat3(MODEL_MATRIX)*NORMAL); VERTEX=(VIEW_MATRIX*vec4(p,1.0)).xyz; }
void fragment(){
	vec4 t=texture(doku,UV); vec3 V=-normalize(rel), N=normalize(wn); if(dot(N,V)<0.0) N=-N; vec3 a=pow(t.rgb*COLOR.rgb,vec3(2.2)); float pw=smoothstep(0.60,0.72,t.a)*smoothstep(0.92,0.84,t.a); vec3 li=g_suncol*max(dot(N,g_sun),0.0)*cs+ambient_light(N); vec3 R=reflect(-V,N); float F=0.04+0.96*pow(1.0-max(dot(N,V),0.0),5.0);
	vec3 c=a*li+(R.y>0.0?sky_fast(R):vec3(0.10)*(g_suncol*max(g_sun.y,0.0)+g_amb))*F*0.8+g_suncol*cs*pow(max(dot(R,g_sun),0.0),180.0)*0.8+vec3(1.0,0.78,0.50)*pw*g_sky.w*0.5+a*g_sky.w*vec3(0.20,0.165,0.12); ALBEDO=cikis(c*fT+fL);
}
