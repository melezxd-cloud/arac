shader_type sky;
render_mode use_quarter_res_pass;
#include "ortak.gdshaderinc"
uniform sampler2D yildiz : filter_linear_mipmap, repeat_enable; uniform vec3 g_moon=vec3(0.0,1.0,0.0); uniform vec3 sun_real=vec3(0.0,1.0,0.0); uniform vec3 sun_t=vec3(1.0); uniform float cirrus=0.35;
void sky(){
	vec3 d=EYEDIR; float alt=g_sky.z; vec3 e=d; if(e.y<0.004) e=normalize(vec3(e.x,0.004,e.z)); vec3 c=sky_col(e,alt);
	if(AT_CUBEMAP_PASS&&d.y<0.0) c=mix(c,(g_suncol*max(g_sun.y,0.0)+g_amb)*vec3(0.17,0.155,0.13)+g_sky.w*vec3(0.030,0.022,0.013),smoothstep(0.0,-0.12,d.y));
	if(!AT_CUBEMAP_PASS){
		float s=dot(d,sun_real); float disc=smoothstep(0.999962,0.999976,s); c+=sun_t*disc*42.0*step(-0.01,d.y);
		if(g_sky.w>0.01){ vec2 u=vec2(atan(d.z,d.x)/6.2831853,asin(clamp(d.y,-1.0,1.0))/3.14159); float st=texture(yildiz,u*vec2(4.0,2.0)).r; c+=st*st*0.9*g_sky.w*smoothstep(0.02,0.35,d.y)*vec3(0.9,0.95,1.0);
			float m=dot(d,g_moon); float md=smoothstep(0.99995,0.99997,m); c+=md*vec3(1.5,1.45,1.3)*(0.75+0.25*texture(yildiz,d.xz*9.0).g); c+=vec3(0.10,0.12,0.16)*pow(max(m,0.0),900.0)*g_sky.w; }
		if(cirrus>0.01&&d.y>0.02){ vec2 p=d.xz/(d.y+0.14)*0.62+vec2(g_air.w*0.0004,0.0); float n=textureLod(g_cmap,p*vec2(0.070,0.13),2.0).g*0.66+textureLod(g_cmap,p*vec2(0.21,0.44)+0.3,2.5).g*0.34; float a=smoothstep(0.40,0.95,n)*cirrus*smoothstep(0.02,0.35,d.y); vec3 cc=sun_t*(0.36+0.8*hg(s,0.60))*0.85+g_amb*0.9; c=mix(c,cc,clamp(a,0.0,0.55)); }
	}
	if(g_wet.w>0.0){ float t=g_wet.w*SIS_H*exp(-max(alt,0.0)/SIS_H)/max(d.y+0.006,0.006); c=mix(sis_renk(d),c,exp(-t)); }
	COLOR=cikis(c);
}
