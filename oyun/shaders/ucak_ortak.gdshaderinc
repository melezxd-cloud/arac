// Uçak malzemesi: ucak.gdshader (iç) ve ucakdis.gdshader (dış) ortak kullanır. Işığı kendi hesaplar; motorun ışık/gölge geçişini kullanmaz.
#include "ortak.gdshaderinc"
uniform sampler2D doku : filter_linear_mipmap, repeat_disable; uniform sampler2D detay : filter_linear_mipmap, repeat_enable; uniform float ic=0.0; uniform float isik=1.0;
uniform vec4 pen=vec4(0.55,0.46,0.92,-0.80);   // iç: yarı genişlik, pencere alt/üst, ön cam z
varying vec3 lp; varying highp vec3 rel; varying vec3 wn; varying float cs; varying vec3 gd;
void vertex(){
	lp=VERTEX; highp vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; rel=p-CAMERA_POSITION_WORLD; wn=normalize(mat3(MODEL_MATRIX)*NORMAL); cs=cloud_shadow(p+g_origin); gd=transpose(mat3(MODEL_MATRIX))*g_sun;
	vec4 v=VIEW_MATRIX*vec4(p,1.0); VERTEX=v.xyz; POSITION=PROJECTION_MATRIX*v;
	if(g_view.y>0.5){ float n=0.03,f=60.0; float b=0.10/(1.0/n-1.0/f), a=1.0-b/n; POSITION.z=a*POSITION.w+b; }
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
	if(k>240.0&&ic<0.5){ float pw=smoothstep(0.66,0.72,t.a)*smoothstep(0.86,0.80,t.a); if(pw>0.01){ r=mix(r,0.06,pw); e=vec3(1.0,0.80,0.52)*pw*g_sky.w*0.55*(0.75+0.5*texture(detay,UV*vec2(31.0,3.0)).r); } }
	if(ic>0.5&&k>120.0&&g_sky.w>0.02){ float lu=max(c.r,max(c.g,c.b)); e+=(c*0.05+t.rgb*COLOR.rgb*0.55*smoothstep(0.30,0.75,lu)*step(160.0,k)*step(k,180.0))*vec3(1.0,0.80,0.58)*g_sky.w*mix(1.0,2.0,g_air.z); }
	vec3 V=-normalize(rel), N=normalize(wn); vec3 gn=cross(dFdx(rel),dFdy(rel)); if(dot(gn,V)<0.0) gn=-gn; if(dot(N,gn)<0.0) N=-N;   // yüzey her zaman bakana dönük
	vec3 R=reflect(-V,N); float gl=pow(1.0-r,1.6); float ndl=max(dot(N,g_sun),0.0); vec3 col;
	float pr=mix(500.0,8.0,clamp(r*1.6,0.0,1.0)); float sp=pow(max(dot(R,g_sun),0.0),pr)*gl*s*mix(0.6,5.0,gl);
	if(ic<0.5){
		c*=0.86; vec3 cl=pow(max(c,vec3(0.0)),vec3(2.2)); float F=(0.04+0.80*pow(1.0-clamp(dot(N,V),0.0,1.0),5.0))*gl*(s*2.0);
		vec3 yer=(g_suncol*max(g_sun.y,0.0)+g_amb)*vec3(0.10,0.12,0.14); vec3 go=mix(yer,sky_fast(normalize(vec3(R.x,max(R.y,0.02),R.z))),smoothstep(-0.10,0.06,R.y)); if(g_wet.w>0.0) go=mix(go,sis_renk(R),clamp(g_wet.w*90.0*exp(-g_sky.z/SIS_H),0.0,1.0));
		col=(ambient_light(N)*1.25+g_sky.w*vec3(0.050,0.040,0.030)*(0.65-0.35*N.y)+g_suncol*0.80*ndl*cs)*cl*(1.0-m)+go*mix(vec3(F),cl*gl,m)+g_suncol*cs*sp*mix(vec3(1.0),cl,m)+pow(max(e,vec3(0.0)),vec3(2.2));
		if(g_wet.w>0.0){ vec3 T,L; air(rel,g_sky.z,T,L); col=col*T+L; }
	} else {
		// güneş ancak pencerelerden girer: ışının kabinden çıktığı yere bak
		float tx=(pen.x-lp.x*sign(gd.x))/max(abs(gd.x),0.02), tz=gd.z<-0.02?max(lp.z-pen.w,0.0)/-gd.z:1e3; float ty=min(tx,tz); float cy=lp.y+gd.y*ty; float acik=smoothstep(pen.y-0.03,pen.y+0.03,cy)*(1.0-smoothstep(pen.z-0.03,pen.z+0.03,cy));
		vec3 cl=pow(max(c,vec3(0.0)),vec3(2.2)); vec3 aw=ambient_light(N)*0.55+g_amb*0.75+g_suncol*max(g_sun.y,0.0)*0.12;
		col=vec3(0.010)*aw+cl*(1.0-0.5*m)*(aw+g_suncol*0.75*ndl*cs*acik)+g_suncol*sp*acik*0.4+cl*m*g_amb*0.6+pow(cl,vec3(0.6))*g_sky.w*vec3(0.075,0.060,0.044)+pow(max(e,vec3(0.0)),vec3(2.2));
	}
	ALBEDO=cikis(col);
}
