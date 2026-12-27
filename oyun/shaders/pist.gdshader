shader_type spatial;
// Pist/taksi kaplaması ve boya işaretleri; katman numarası COLOR.a'da (z çakışmasını önler)
render_mode unshaded, cull_disabled, skip_vertex_transform, fog_disabled;
#include "ortak.gdshaderinc"
uniform sampler2D detay : filter_linear_mipmap_anisotropic, repeat_enable;
varying highp vec3 rel; varying vec3 fT; varying vec3 fL; varying highp vec2 wp; varying float cs;
void vertex(){
	highp vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; float lay=floor(COLOR.a*255.0+0.5); vec2 cd=p.xz-CAMERA_POSITION_WORLD.xz; p.y-=dot(cd,cd)/12742000.0; rel=p-CAMERA_POSITION_WORLD; wp=p.xz+g_origin.xz;
	{ vec3 T_,L_; air(rel,CAMERA_POSITION_WORLD.y,T_,L_); fT=T_; fL=L_; } cs=cloud_shadow(p+g_origin); p-=rel*(0.0010+lay*0.00055); VERTEX=(VIEW_MATRIX*vec4(p,1.0)).xyz;
}
void fragment(){
	float lay=floor(COLOR.a*255.0+0.5); vec3 a=pow(COLOR.rgb,vec3(2.2)); float dist=length(rel); vec3 V=-rel/dist;
	float d1=texture(detay,wp*0.45).g*2.0, d2=texture(detay,wp*0.061).g*2.0, d3=texture(detay,wp*0.0071).g*2.0; float f=smoothstep(260.0,8.0,dist);
	float worn=lay>=3.5?mix(1.0,smoothstep(0.35,0.85,d2*0.5+d1*0.35),0.35):1.0; a*=mix(1.0,d1,f*0.55)*mix(1.0,d2,0.28)*mix(1.0,d3,0.30);
	if(lay<2.5){ vec2 j=abs(fract(vec2(UV.x/7.5,UV.y/7.5))-0.5); float e=smoothstep(0.492,0.499,max(j.x,j.y)); a*=1.0-e*0.35*smoothstep(700.0,60.0,dist); }
	if(lay>2.5&&lay<3.5){ float k=exp(-UV.y*UV.y/60.0)*0.6+0.4; float s=smoothstep(0.0,120.0,UV.x)*smoothstep(660.0,240.0,UV.x); ALPHA=clamp(k*s*(0.35+0.5*d3),0.0,0.85)*0.8; } else if(lay>3.5) ALPHA=clamp(worn,0.0,1.0);
	else ALPHA=1.0;
	vec3 li=g_suncol*max(g_sun.y,0.0)*cs+ambient_light(vec3(0.0,1.0,0.0)); vec3 col=a*li; col+=a*g_sky.w*vec3(1.0,0.86,0.66)*0.30; if(dist<1400.0) col+=a*far_isik(rel+CAMERA_POSITION_WORLD)*1.4;
	if(g_wet.x>0.05){ vec3 R=reflect(-V,vec3(0.0,1.0,0.0)); float F=0.03+0.97*pow(1.0-max(V.y,0.0),5.0); col=mix(col*0.62,sky_fast(R),F*g_wet.x*0.8); }
	ALBEDO=cikis(col*fT+fL);
}
