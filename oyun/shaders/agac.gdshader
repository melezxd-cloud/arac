shader_type spatial;
// GPU'da yerleştirilen ağaçlar: yoğunluk haritasından okunur
render_mode unshaded, cull_disabled, skip_vertex_transform, fog_disabled;
#include "ortak.gdshaderinc"
uniform highp sampler2D htex : filter_nearest, repeat_disable; uniform sampler2D aux : filter_linear, repeat_disable; uniform sampler2D atlas : filter_linear_mipmap, repeat_disable;
uniform vec4 karo; uniform float boy=160.0; uniform float far_=900.0; uniform float near_=0.0; uniform float sz=1.0;
varying vec3 fT; varying vec3 fL; varying vec2 uvq; varying vec3 tn; varying float br; varying float hgt; varying float fadeo;
float H(vec2 w){ vec2 q=clamp((w+40960.0)/20.0,vec2(0.0),vec2(4094.9)); ivec2 i=ivec2(q); vec2 f=q-vec2(i); vec2 kk=vec2(652.80,2.55); float a=dot(texelFetch(htex,i,0).rg,kk),b=dot(texelFetch(htex,i+ivec2(1,0),0).rg,kk),c=dot(texelFetch(htex,i+ivec2(0,1),0).rg,kk),d=dot(texelFetch(htex,i+ivec2(1,1),0).rg,kk); return mix(mix(a,b,f.x),mix(c,d,f.x),f.y); }
void vertex(){
	// VERTEX.xy: köşe (-0.5..0.5, 0..1), VERTEX.z: çapraz; UV: hücre merkezi 0..1; UV2: rastgele
	vec2 c=UV; highp vec2 w=MODEL_MATRIX[3].xz+g_origin.xz+c*boy; vec2 cell=floor(w/3.0); float r=h21(cell+0.5), r2=UV2.x, r3=UV2.y;
	float dn=textureLod(aux,(w-karo.xy)/karo.z,0.0).a; highp vec3 b=vec3(w.x-g_origin.x,0.0,w.y-g_origin.z); vec2 dc=b.xz-CAMERA_POSITION_WORLD.xz; float d2=length(dc);
	float keep=step(r3*0.96+0.02,dn)*step(d2,far_*(0.86+0.14*r2))*step(near_*(0.9+0.1*r2),d2); 
	float tp=r2<0.52?0.0:(r2<0.74?1.0:(r2<0.90?2.0:3.0)); float ht=(tp==2.0?13.5:(tp==3.0?12.5:9.5))*(0.68+0.62*r3)*sz; float wd=ht*(tp==2.0?0.36:(tp==3.0?0.62:1.0));
	b.y=H(w)-0.35; vec3 rg=normalize(cross(vec3(0,1,0),normalize(vec3(CAMERA_POSITION_WORLD.x-b.x,0.0,CAMERA_POSITION_WORLD.z-b.z)))); vec3 rt=VERTEX.z<0.5?rg:normalize(rg+0.9*cross(rg,vec3(0,1,0)));
	float sway=sin(g_air.w*1.7+w.x*0.13+w.y*0.09)*0.035*VERTEX.y*VERTEX.y*(0.4+g_wet.y); highp vec3 p=b+rt*(VERTEX.x*wd+sway*ht*0.4)+vec3(0.0,VERTEX.y*ht,0.0); p.y-=d2*d2/12742000.0;
	vec3 rel=p-CAMERA_POSITION_WORLD; { vec3 T_,L_; air(rel,CAMERA_POSITION_WORLD.y,T_,L_); fT=T_; fL=L_; } uvq=vec2((tp+VERTEX.x*0.96+0.5)*0.25,1.0-VERTEX.y*0.985-0.008); tn=normalize(rt*VERTEX.x*1.7+vec3(0.0,VERTEX.y*1.1-0.15,0.0)+0.55*normalize(vec3(-dc.x,0.0,-dc.y)+1e-4)); br=0.78+0.44*h21(cell+7.7); hgt=VERTEX.y; fadeo=smoothstep(far_,far_*0.8,d2)*cloud_shadow(b+g_origin);
	VERTEX=keep>0.5?(VIEW_MATRIX*vec4(p,1.0)).xyz:vec3(0.0,0.0,1e6);
}
void fragment(){
	vec4 t=texture(atlas,uvq); if(t.a<0.42) discard; vec3 a=pow(t.rgb,vec3(2.2))*br; float nl=dot(tn,g_sun)*0.5+0.5; nl*=nl; float sh=mix(0.45,1.0,hgt);
	float tr=pow(max(dot(normalize(-vec3(VIEW_MATRIX[0][2],VIEW_MATRIX[1][2],VIEW_MATRIX[2][2])),g_sun),0.0),3.0)*0.5;
	vec3 col=a*(g_suncol*(nl*1.05+tr)*sh*(0.3+0.7*fadeo)+ambient_light(tn)*mix(0.55,1.1,hgt)); ALBEDO=cikis(col*fT+fL);
}
