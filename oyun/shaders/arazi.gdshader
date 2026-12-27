shader_type spatial;
render_mode unshaded, cull_back, depth_draw_opaque, skip_vertex_transform, fog_disabled;
#include "ortak.gdshaderinc"
uniform highp sampler2D htex : filter_nearest, repeat_disable;     // RG8 yükseklik, 20 m
uniform sampler2D ntex : filter_linear_mipmap, repeat_disable;    // eğim
uniform sampler2D tex : filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D texp : filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D aux : filter_linear_mipmap, repeat_disable;
uniform sampler2D waves : filter_linear_mipmap, repeat_enable;     // xy: eğim, z: köpük, w: ince ayrıntı
uniform sampler2D detay : filter_linear_mipmap, repeat_enable;    // r: çim, g: beton/asfalt, b: toprak
uniform highp vec4 tile;       // x0,z0 (dünya sol üst), S, dış dünya mı
uniform vec4 uvt; uniform vec4 uvp; uniform vec4 uva; uniform float fade = 1.0; uniform float hscale = 0.01; uniform float hcell = 20.0; uniform float hsize = 4096.0;
varying highp vec3 rel; varying vec2 tuv; varying vec3 fT; varying vec3 fL; varying highp vec3 wpos;
float H(vec2 q){ q=clamp(q,vec2(0.0),vec2(hsize-1.001)); ivec2 i=ivec2(q); vec2 f=q-vec2(i); vec2 k=vec2(65280.0,255.0)*hscale;
	float a=dot(texelFetch(htex,i,0).rg,k),b=dot(texelFetch(htex,i+ivec2(1,0),0).rg,k),c=dot(texelFetch(htex,i+ivec2(0,1),0).rg,k),d=dot(texelFetch(htex,i+ivec2(1,1),0).rg,k);
	return mix(mix(a,b,f.x),mix(c,d,f.x),f.y); }
vec3 refl_night(vec3 l, vec2 s){ return l*l*(0.05+0.25*abs(s.x)); }
void vertex(){
	vec2 g=VERTEX.xz; highp vec2 w=tile.xy+g*tile.z; float half_=hsize*hcell*0.5; float h=H((w+half_)/hcell);
	h-=VERTEX.y*tile.z*0.045; tuv=g; wpos=vec3(w.x,h,w.y);
	highp vec3 p=vec3(w.x-g_origin.x,h,w.y-g_origin.z);
	// yer eğriliği
	vec2 cd=p.xz-CAMERA_POSITION_WORLD.xz; p.y-=dot(cd,cd)/12742000.0;
	rel=p-CAMERA_POSITION_WORLD; { vec3 T_,L_; air(rel,CAMERA_POSITION_WORLD.y,T_,L_); fT=T_; fL=L_; }
	VERTEX=(VIEW_MATRIX*vec4(p,1.0)).xyz;
}
void fragment(){
	vec3 c=texture(tex,uvt.xy+tuv*uvt.zw).rgb; if(fade<0.999) c=mix(texture(texp,uvp.xy+tuv*uvp.zw).rgb,c,fade);
	float dist=length(rel); vec3 V=-rel/dist;
	float m=clamp((c.b-max(c.r,c.g)-0.06)/0.60,0.0,1.0); if(tile.w<0.5&&dist<6000.0) m=mix(m,smoothstep(0.30,0.70,m),0.8);
	vec3 col=vec3(0.0); vec4 ax=texture(aux,uva.xy+tuv*uva.zw); float cs=cloud_shadow(wpos);
	vec2 nn=tile.w<0.5?(texture(ntex,(wpos.xz+40960.0)/81920.0).rg*2.0-1.0):vec2(0.0); vec3 N=normalize(vec3(-nn.x*1.25,1.0,-nn.y*1.25));
	if(m<0.995){
		vec3 a=clamp((c-m*vec3(0.0,0.0,1.0))/max(1.0-m,0.08),0.0,1.0); a=pow(a,vec3(2.2));
		if(dist<1500.0){ // yakın ayrıntı
			vec3 d1=texture(detay,wpos.xz*0.31).rgb, d2=texture(detay,wpos.xz*0.043).rgb; float gr=clamp((a.g-max(a.r,a.b)*0.98)*14.0+0.25,0.0,1.0); float sat=max(a.r,max(a.g,a.b))-min(a.r,min(a.g,a.b)); float gray=clamp(1.0-sat*14.0,0.0,1.0);
			float k=mix(mix(d1.b,d1.r,gr),d1.g,gray), k2=mix(mix(d2.b,d2.r,gr),d2.g,gray); float f=smoothstep(420.0,40.0,dist), f2=smoothstep(1500.0,250.0,dist);
			a*=mix(1.0,0.35+1.30*k,f*0.85)*mix(1.0,0.55+0.90*k2,f2*0.65);
		}
		float nl=max(dot(N,g_sun),0.0); vec3 li=g_suncol*nl*cs+ambient_light(N); a*=mix(1.0,0.72,g_wet.x);
		col=a*li; vec3 lamp=ax.rgb*ax.rgb*g_sky.w; col+=a*lamp*1.25+lamp*0.010; if(dist<1400.0) col+=a*far_isik(rel+CAMERA_POSITION_WORLD);
	}
	if(m>0.005){ // deniz
		float t=g_air.w, sh=clamp(c.g*2.6*(m>0.4?1.0:0.0),0.0,1.0); float wd=0.55+0.9*g_wet.y; highp vec2 p=wpos.xz;
		vec2 s=vec2(0.0); float fA=smoothstep(2600.0,200.0,dist), fB=smoothstep(22000.0,1500.0,dist);
		s+=(texture(waves,p*0.0085+t*vec2(0.0042,0.0021)).xy-0.5)*1.15*mix(0.35,1.0,fB); s+=(texture(waves,p*0.0023-t*vec2(0.0009,0.0014)).xy-0.5)*0.95; s+=(texture(waves,p*0.047+t*vec2(-0.021,0.017)).xy-0.5)*0.85*fA;
		vec2 slick=texture(waves,p*0.00021+t*0.00012).zw; s*=wd*0.55*mix(0.55,1.15,slick.x); vec3 n=normalize(vec3(s.x,1.0,s.y)); vec3 nr=normalize(vec3(s.x*0.42,1.0,s.y*0.42));
		float nv=clamp(dot(n,V),0.02,1.0); float F=0.02+0.98*pow(1.0-nv,5.0); F=mix(F,min(F,0.62),smoothstep(500.0,9000.0,dist));
		vec3 R=reflect(-V,nr); R.y=abs(R.y)+0.035; R=normalize(R); vec3 refl=sky_fast(R); refl=mix(refl,refl*0.72+vec3(dot(g_suncol,vec3(0.333)))*0.10,g_cloud.x*0.5);
		vec3 deep=vec3(0.010,0.034,0.044), shal=vec3(0.035,0.125,0.125); vec3 body=mix(deep,shal,sh*sh*0.9+sh*0.1)*mix(0.9,1.15,slick.y); vec3 li=g_suncol*max(g_sun.y,0.0)*cs+g_amb; vec3 wc=body*li*1.35*(1.0-F)+refl*F;
		vec3 Hf=normalize(V+g_sun); float ndh=max(dot(n,Hf),0.0); float ro=mix(0.075,0.19,smoothstep(300.0,14000.0,dist))*(0.8+0.5*g_wet.y); float a2=ro*ro; float dd=ndh*ndh*(a2-1.0)+1.0; float D=a2/(PI_*dd*dd); float Fs=0.02+0.98*pow(1.0-max(dot(V,Hf),0.0),5.0); wc+=g_suncol*cs*min(D*Fs*0.25/max(nv,0.12),9.0)*max(g_sun.y,0.02)*2.2;
		float foam=smoothstep(0.62,0.86,texture(waves,p*0.021+t*vec2(0.006,-0.004)).z+0.28*(1.0-m)+0.20*sh*g_wet.y+(g_wet.y-0.75)*0.35)*fB; float edge=smoothstep(0.98,0.55,m)*0.55*texture(waves,p*0.06+t*0.02).z; wc=mix(wc,li*0.72,clamp(foam*0.5+edge,0.0,0.8)*smoothstep(9000.0,800.0,dist));
		wc+=refl_night(ax.rgb,s)*g_sky.w; col=mix(col,wc,m);
	}
	ALBEDO=cikis(col*fT+fL);
}
