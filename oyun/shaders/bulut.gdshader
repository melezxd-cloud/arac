shader_type canvas_item;
// Hacimsel bulut: kaba adımla ara, bulut yüzeyini bulunca geri dönüp ince adımla yürü
render_mode unshaded, blend_disabled;
#include "ortak.gdshaderinc"
uniform highp sampler3D gur : filter_linear, repeat_enable; uniform highp vec3 kp; uniform vec3 kx; uniform vec3 ky; uniform vec3 kz; uniform int adim=22; uniform int isik=2;
float kap(highp vec2 q, float l){ q.x+=g_cloud.w; float n=textureLod(g_cmap,q/16000.0,l+3.2).r*0.80+textureLod(g_cmap,q/3900.0+0.37,l+5.2).r*0.20; return clamp((n-(1.0-g_cloud.x))/0.34,-0.5,1.0); }
float yog(highp vec3 p, float h, float c, float ayr){ // kubbe biçimi: kaplama yükseldikçe daralır, gürültüyle kabarır
	float s=c*1.15-h*h*0.62-h*0.40; if(s<-0.42) return 0.0; highp vec3 q=p; q.x+=g_cloud.w; q.y*=1.25;
	s+=(textureLod(gur,q/2900.0,0.0).r-0.557)*1.55; if(ayr>0.01) s+=(textureLod(gur,q/760.0+0.21,0.0).g-0.5)*0.72*ayr;
	return smoothstep(0.06,0.46,s)*smoothstep(0.0,0.07,h)*smoothstep(1.0,0.9,h);
}
void fragment(){
	vec2 s=UV*2.0-1.0; vec3 rd=normalize(kz+kx*s.x-ky*s.y); float B=g_cloud.y, K=g_cloud.z; float t0=1.0,t1=0.0; COLOR=vec4(0.0);
	if(g_cloud.x>0.03){
		if(kp.y<B){ if(rd.y>0.006){ t0=(B-kp.y)/rd.y; t1=(B+K-kp.y)/rd.y; } }
		else if(kp.y>B+K){ if(rd.y<-0.006){ t0=(kp.y-B-K)/-rd.y; t1=(kp.y-B)/-rd.y; } }
		else { t0=0.0; t1=rd.y>0.0?(B+K-kp.y)/max(rd.y,1e-3):(kp.y-B)/max(-rd.y,1e-3); }
		t1=min(t1,50000.0); if(t1>t0&&t0<44000.0){
			t1=min(t1,t0+max(11000.0,t0)); float gr=fract(52.9829189*fract(dot(floor(FRAGCOORD.xy),vec2(0.06711056,0.00583715)))); float N=float(adim); float cs=dot(rd,g_sun); float ph=mix(hg(cs,0.74),hg(cs,-0.2),0.30)*12.566;
			float tr=1.0; vec3 L=vec3(0.0); float ds=0.0, ws=0.0; vec3 gnd=(g_suncol*max(g_sun.y,0.0)+g_amb)*0.16+g_sky.w*vec3(0.060,0.043,0.026); float dt=max((t1-t0)/N,t0<1.0?18.0:40.0); if(t0<1.0) dt=min(dt,110.0); float t=t0+dt*(0.15+0.6*gr); bool ic=false; int bos=0;
			for(int i=0;i<adim*3;i++){
				if(t>t1||tr<0.02) break; highp vec3 p=kp+rd*t; float h=(p.y-B)/K; float l=clamp(log2(max(t,1.0)/5000.0),0.0,4.0); float c=kap(p.xz,l); float d=c>-0.35?yog(p,h,c,smoothstep(16000.0,3000.0,t)):0.0; float ad=ic?dt*0.28:dt;
				if(!ic){ if(d>0.0){ ic=true; bos=0; t-=dt*0.80; continue; } }
				else if(d<=0.004){ bos++; if(bos>4) ic=false; }
				else {
					bos=0; float od=d*24.0; float ls=70.0; highp vec3 lp=p; for(int j=0;j<isik;j++){ lp+=g_sun*ls; float hh=(lp.y-B)/K; if(hh<1.0&&hh>0.0) od+=yog(lp,hh,kap(lp.xz,l),0.0)*ls*1.2; ls*=2.4; }
					od*=0.017; float ts=exp(-od), tm=exp(-od*0.17); vec3 li=g_suncol*(ts*(ph*0.30+0.34)+tm*0.52)*mix(0.70,1.0,1.0-exp(-d*3.0))+g_amb*(0.34+0.78*h)+gnd*(1.0-h)*0.8;
					float a=1.0-exp(-d*0.016*ad); L+=tr*a*li; ds+=tr*a*t; ws+=tr*a; tr*=1.0-a;
				}
				t+=ad; if(!ic&&t0<1.0) dt*=1.10;
			}
			float al=1.0-tr; if(al>0.004){ float dm=ds/max(ws,1e-4); vec3 T_,A_; air(rd*dm,kp.y,T_,A_); L=L*T_+A_*al; float so=1.0-smoothstep(30000.0,47000.0,dm); so*=g_wet.w>0.0?smoothstep(0.06,0.45,T_.g):smoothstep(0.02,0.22,T_.g); COLOR=vec4(sqrt(clamp(L/max(al,1e-3)/(g_air.z*6.0),0.0,1.0)),min(al*1.02,1.0)*so); }
		}
	}
}
