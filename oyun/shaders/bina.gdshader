shader_type spatial;
render_mode unshaded, cull_disabled, skip_vertex_transform, fog_disabled;
#include "ortak.gdshaderinc"
uniform sampler2DArray cephe : filter_linear_mipmap_anisotropic, repeat_enable; // rgb: cephe, a: cam
uniform sampler2DArray catilar : filter_linear_mipmap, repeat_enable;           // 0 kiremit 1 beton 2 metal 3 bitüm
varying highp vec3 rel; varying vec3 fT; varying vec3 fL; varying highp vec3 lp; varying float cs;
void vertex(){
	lp=VERTEX; highp vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; vec2 cd=p.xz-CAMERA_POSITION_WORLD.xz; p.y-=dot(cd,cd)/12742000.0;
	rel=p-CAMERA_POSITION_WORLD; { vec3 T_,L_; air(rel,CAMERA_POSITION_WORLD.y,T_,L_); fT=T_; fL=L_; } cs=cloud_shadow(p+g_origin); VERTEX=(VIEW_MATRIX*vec4(p,1.0)).xyz;
}
void fragment(){
	int cd=int(COLOR.a*255.0+0.5); int code=cd&31; float seed=float(cd>>5);
	vec3 N=normalize(cross(dFdx(rel),dFdy(rel))); float dist=length(rel); vec3 V=-rel/dist; if(dot(N,V)<0.0) N=-N; if(!FRONT_FACING&&code<16&&abs(N.y)<0.3) {}
	vec3 tint=pow(COLOR.rgb,vec3(2.2)); vec3 alb=tint; float glass=0.0; float ao=1.0; vec3 emi=vec3(0.0); float up=max(N.y,0.0);
	if(code<16&&abs(N.y)<0.6){
		vec2 u=vec2(UV.x/12.0,-UV.y/12.2); float ly=float(code); float fl=UV.y/3.05;
		if(seed<2.5&&code<5&&UV.y<3.25&&UV.y>0.0) ly=16.0;            // zemin kat dükkân
		vec4 f=texture(cephe,vec3(u,ly)); glass=f.a; vec3 fc=pow(f.rgb,vec3(2.2)); alb=ly>15.5?fc:mix(fc*tint*1.75,fc,clamp(glass*1.3,0.0,1.0)); if(code>=9&&code<=11) alb=fc*mix(vec3(1.0),tint*1.5,0.5);
		ao=mix(0.52,1.0,smoothstep(-1.0,9.0,UV.y)); alb*=0.86+0.14*h21(floor(vec2(UV.x/12.0,seed*7.0+COLOR.r*31.0)));
		// gece pencereleri
		if(g_sky.w>0.02&&glass>0.05){ vec2 cell=floor(vec2(UV.x/3.0,fl)); float r=h21(cell+vec2(seed*13.0+COLOR.r*97.0,COLOR.g*53.0)); float lit=step(r,(code>=9&&code<=12)?0.34:0.40)*step(0.0,UV.y); float w=h21(cell*1.7+3.1); vec3 wc=mix(vec3(1.0,0.62,0.28),vec3(0.86,0.92,1.0),step(0.72,w)); if(ly>15.5){lit=step(r,0.8); wc=mix(vec3(1.0,0.85,0.6),vec3(0.7,0.9,1.0),w);} float far_=smoothstep(900.0,3500.0,dist); emi=wc*g_sky.w*mix(lit*glass*(0.35+0.65*w),0.115,far_)*0.62; }
	} else if(code>=16&&code<20){
		vec2 q=lp.xz; vec2 sl=N.xz; float ls=length(sl); if(code==16&&ls>0.08){ sl/=ls; q=vec2(dot(lp.xz,vec2(-sl.y,sl.x)),dot(lp.xz,sl)*1.07); }
		float f=smoothstep(900.0,60.0,dist); vec3 t=texture(catilar,vec3(q/(code==16?2.6:7.0),float(code-16))).rgb; alb=tint*mix(vec3(1.0),t*2.0,f*0.85); if(code==18) glass=0.12; if(code==16) alb*=vec3(1.0,0.93,0.80);
	} else if(code==20){ alb=tint; if(tint.b>tint.r*1.6) glass=0.6; ao=0.9; }
	float nl=max(dot(N,g_sun),0.0); vec3 li=g_suncol*nl*cs+(ambient_light(N)*1.08+g_suncol*max(g_sun.y,0.0)*(1.0-up)*vec3(0.085,0.070,0.055))*ao; alb*=mix(1.0,0.76,g_wet.x*0.8);
	vec3 col=alb*li*(1.0-glass*0.55);
	if(glass>0.03){ vec3 R=reflect(-V,N); float F=0.05+0.95*pow(1.0-max(dot(N,V),0.0),5.0); if(code>=9&&code<=11) F=max(F,0.24); vec3 rc=R.y>0.0?sky_fast(R):(g_suncol*0.10+g_amb*0.18); float sp=pow(max(dot(R,g_sun),0.0),420.0)*14.0; col+=glass*(F*rc+g_suncol*cs*sp*F*3.0); }
	col+=emi+alb*g_sky.w*vec3(0.050,0.034,0.018)*smoothstep(34.0,0.0,UV.y)*step(float(code),15.5);
	ALBEDO=cikis(col*fT+fL);
}
