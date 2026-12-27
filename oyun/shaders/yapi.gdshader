shader_type spatial;
render_mode unshaded, cull_disabled, skip_vertex_transform, fog_disabled;
#include "ortak.gdshaderinc"
uniform sampler2D detay : filter_linear_mipmap, repeat_enable; uniform float buyu=1.0;
varying highp vec3 rel; varying vec3 fT; varying vec3 fL; varying vec3 wn; varying float cs; varying highp float ly;
void vertex(){
	highp vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; ly=VERTEX.y; vec2 cd=p.xz-CAMERA_POSITION_WORLD.xz; p.y-=dot(cd,cd)/12742000.0; rel=p-CAMERA_POSITION_WORLD;
	{ vec3 T_,L_; air(rel,CAMERA_POSITION_WORLD.y,T_,L_); fT=T_; fL=L_; } cs=cloud_shadow(p+g_origin); wn=normalize(mat3(MODEL_MATRIX)*NORMAL); VERTEX=(VIEW_MATRIX*vec4(p,1.0)).xyz;
}
void fragment(){
	int code=int(COLOR.a*255.0+0.5); float dist=length(rel); vec3 V=-rel/dist; vec3 N=normalize(wn); if(dot(N,V)<0.0) N=-N; vec3 a=pow(COLOR.rgb,vec3(2.2)); float w=g_sky.w; vec3 emi=vec3(0.0); float f0=0.0, ro=0.5;
	float dt=texture(detay,UV*0.11).g*2.0; float d2=texture(detay,UV*0.9).g*2.0; float fd=smoothstep(900.0,30.0,dist);
	if(code<=1){ a*=mix(1.0,0.72*dt+0.28,0.35)*mix(1.0,0.6+0.4*d2,fd*0.5); vec2 q=vec2(UV.x+step(1.0,mod(UV.y,1.6))*0.6,UV.y); float j=min(abs(fract(UV.y/0.8)-0.5),abs(fract(q.x/1.2)-0.5)); a*=mix(1.0,smoothstep(0.0,0.05,0.5-max(abs(fract(UV.y/0.8)-0.5),abs(fract(q.x/1.2)-0.5)))*0.22+0.80,smoothstep(260.0,20.0,dist)); if(code==1) emi=a*w*vec3(1.0,0.70,0.40)*(0.34+0.36*exp(-max(ly,0.0)/26.0)); }
	else if(code==2){ f0=0.18; ro=0.35; a*=0.75+0.5*texture(detay,UV*0.05).g; emi=a*w*vec3(0.55,0.42,0.28)*0.20; }
	else if(code==3){ f0=0.10; ro=0.05; a*=0.35; emi=vec3(1.0,0.66,0.34)*w*0.22; }
	else if(code==4){ float t=g_air.w*0.12; vec3 c=mix(vec3(0.95,0.06,0.10),vec3(0.10,0.22,1.0),0.5+0.5*sin(t+UV.x*0.012)); emi=c*w*mix(1.6,0.9,smoothstep(500.0,6000.0,dist)); f0=0.05; }
	else if(code==5){ f0=0.75; ro=0.2; emi=a*w*0.30; }
	else if(code==6){ float b=smoothstep(0.55,0.95,sin(g_air.w*2.6)); emi=vec3(1.0,0.05,0.02)*(0.10+5.0*b*w); }
	else if(code==7){ emi=vec3(1.0,0.80,0.52)*w*3.2; }
	else if(code==8){ a*=mix(1.0,0.5+0.5*texture(detay,UV*0.35).g*2.0,fd); emi=a*w*vec3(1.0,0.78,0.52)*0.55; }
	else { f0=0.06; ro=0.3; emi=a*w*vec3(0.50,0.52,0.62)*0.20; }
	float nl=max(dot(N,g_sun),0.0); vec3 li=g_suncol*nl*cs+ambient_light(N); vec3 col=a*li*(1.0-f0);
	if(f0>0.0){ vec3 R=reflect(-V,N); float F=f0+(1.0-f0)*pow(1.0-max(dot(N,V),0.0),5.0); vec3 rc=R.y>0.0?sky_fast(R):(g_suncol*0.08+g_amb*0.16); float s=pow(max(dot(R,g_sun),0.0),mix(300.0,14.0,ro))*mix(6.0,0.5,ro); vec3 tn=code==5?a*1.6:vec3(1.0); col+=(rc*F*mix(1.0,0.55,ro)+g_suncol*cs*s*F)*tn; }
	ALBEDO=cikis((col+emi)*fT+fL);
}
