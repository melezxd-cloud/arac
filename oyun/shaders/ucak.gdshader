shader_type spatial;
// Uçak gövdesi: boya, metal, lastik, plastik (COLOR.a malzeme kodu)
render_mode cull_disabled;
#include "ortak.gdshaderinc"
uniform sampler2D doku : source_color, filter_linear_mipmap_anisotropic, repeat_disable; uniform sampler2D detay : filter_linear_mipmap, repeat_enable; uniform float ic=0.0; uniform float isik=1.0; uniform float buzlu=0.0;
varying vec3 lp;
void vertex(){
	lp=VERTEX; vec4 v=MODELVIEW_MATRIX*vec4(VERTEX,1.0); POSITION=PROJECTION_MATRIX*v;
	if(g_view.y>0.5&&!IN_SHADOW_PASS){ float n=0.03,f=60.0; float b=0.10/(1.0/n-1.0/f), a=1.0-b/n; POSITION.z=a*POSITION.w+b; }
}
void fragment(){
	vec4 t=texture(doku,UV); if(t.a<0.5) discard; float k=floor(COLOR.a*255.0+0.5); vec3 c=t.rgb*COLOR.rgb; float m=0.0, r=0.24, s=0.5; vec3 e=vec3(0.0);
	if(k>240.0){ r=0.20+0.10*texture(detay,UV*9.0).g; s=0.55; if(ic>0.5){r=0.62;s=0.3;} }
	else if(k>200.0){ r=0.92; s=0.2; c*=0.75+0.5*texture(detay,UV*20.0+lp.xy*3.0).g; }
	else if(k>180.0){ r=0.30; m=0.85; }
	else if(k>160.0){ r=0.58; s=0.35; }
	else if(k>140.0){ r=0.72; s=0.25; c*=0.80+0.4*texture(detay,lp.xz*3.1+lp.y).b; }
	else if(k>120.0){ r=0.95; s=0.1; c*=0.70+0.6*texture(detay,lp.xz*7.0+lp.yy*5.0).r; }
	else { float w=clamp(g_sky.w*3.0,0.25,1.0); e=c*isik*w*mix(1.0,3.0,g_air.z); r=0.3; }
	if(k>240.0){ float pw=smoothstep(0.66,0.72,t.a)*smoothstep(0.86,0.80,t.a); if(pw>0.01){ r=mix(r,0.06,pw); e=vec3(1.0,0.80,0.52)*pw*g_sky.w*0.55*(0.75+0.5*texture(detay,UV*vec2(31.0,3.0)).r); } }
	if(ic>0.5&&k>120.0&&g_sky.w>0.02){ float lu=max(c.r,max(c.g,c.b)); e+=(c*0.05+t.rgb*COLOR.rgb*0.55*smoothstep(0.30,0.75,lu)*step(160.0,k)*step(k,180.0))*vec3(1.0,0.80,0.58)*g_sky.w*mix(1.0,2.0,g_air.z); }
	if(ic>0.5){ if(dot(NORMAL,VIEW)<0.0) NORMAL=-NORMAL; } else if(!FRONT_FACING) NORMAL=-NORMAL;
	ALBEDO=c; METALLIC=m; ROUGHNESS=r; SPECULAR=s; EMISSION=e;
}
