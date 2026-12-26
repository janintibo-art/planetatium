shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;
#include "bruit.gdshaderinc"
// Lumiere du jour et du crepuscule, vue depuis le sol. Dessine aussi le Soleil et la Lune pendant une eclipse.
uniform vec3 sl=vec3(0,-1,0); // direction locale du Soleil
uniform vec3 lu=vec3(0,-1,0); // direction locale de la Lune
uniform float rs=.00465; uniform float rl=.0045; // rayons apparents, en radians
uniform float lum=1.; // part du Soleil encore visible
uniform bool ecl=false;
uniform bool monde=false; // ciel d'un autre astre
uniform float air=0.;
uniform vec3 c_haut : source_color; uniform vec3 c_bas : source_color; uniform vec3 c_halo : source_color;
varying vec3 pl;
void vertex(){ pl=VERTEX; }
void fragment(){ vec3 d=normalize(pl); float h=max(d.y,0.); float j=smoothstep(-.11,.16,sl.y); float c=smoothstep(-.29,-.03,sl.y)*(1.-smoothstep(.02,.32,sl.y));
	vec2 a=normalize(d.xz+vec2(1e-5)), b=normalize(sl.xz+vec2(1e-5)); float v=pow(clamp(.5+.5*dot(a,b),0.,1.),2.5);
	vec3 bleu=mix(vec3(.45,.62,.82),vec3(.07,.20,.50),pow(h,.45)); float o=c*exp(-h*7.)*(.15+.85*v);
	float s=max(dot(d,sl),0.); vec3 col=bleu*j+vec3(1.,.42,.13)*o+vec3(.05,.09,.2)*c*(1.-j); float al=clamp(max(j*.95,max(o*.85,c*.35)),0.,1.);
	if(monde){ float jm=smoothstep(-.16,.12,sl.y); float g=smoothstep(.0,.6,h); col=mix(c_bas,c_haut,pow(g,.6))*(.04+.96*jm);
		float bas=1.-smoothstep(.0,.45,sl.y); col=mix(col,c_halo,clamp(pow(s,14.)*(.25+.6*bas)+pow(s,90.)*.5,0.,1.)*jm*step(.001,c_halo.b)); al=air>.99?1.:air*jm;
		if(air>0.&&air<.99){ float ds=length(d-sl); float px=max(fwidth(ds),1e-6); float x=1.-smoothstep(rs-px,rs+px,ds); col=mix(col,vec3(1.8,1.75,1.65),x); al=max(al,x*step(-.03,sl.y)); }
		if(air>.99) col*=.9+.22*fbm(vec3(a*2.,h*5.),4)+.25*pow(s,5.); }
	else if(!ecl) col+=vec3(1.,.93,.8)*(smoothstep(.99994,.99997,s)*3.+pow(s,900.)*.8+pow(s,30.)*.18)*step(-.02,sl.y);
	if(ecl){
		float tot=1.-smoothstep(0.,.012,lum); float k=mix(.035,1.,pow(lum,.45)); col*=k;
		col+=vec3(1.,.45,.16)*exp(-h*8.)*.30*(1.-smoothstep(0.,.05,lum)); al=mix(al,.55,tot);
		float ds=length(d-sl), dl=length(d-lu); float px=max(fwidth(ds),1e-6);
		col+=vec3(1.,.9,.7)*(pow(s,30.)*.10+pow(s,900.)*.30)*lum;
		float x=ds/rs; vec3 t1=normalize(cross(sl,vec3(.13,.99,.05))), t2=cross(sl,t1); vec2 q=vec2(dot(d-sl,t1),dot(d-sl,t2)); vec2 e=q/max(length(q),1e-7);
		if(tot>0.&&x<14.){ float r1=fbm(vec3(e*2.2,3.),4), r2=fbm(vec3(e*13.,x*.12),3); float lo=.55+1.5*smoothstep(.35,.7,r1)*(.5+.5*abs(e.x));
			float f=max(x-.96,.02); float w=exp(-f*2.6/lo)*(.35+1.1*r2)+.55*exp(-f*9.); vec3 cw=vec3(.86,.92,1.)*w*1.25;
			cw+=vec3(1.,.22,.30)*smoothstep(.60,.75,fbm(vec3(e*9.,8.),3))*(1.-smoothstep(1.,1.09,x))*1.6; col+=cw*tot; al=max(al,clamp(w*2.,0.,1.)*tot); }
		float ds1=1.-smoothstep(rs-px,rs+px,ds); float mu=sqrt(max(1.-x*x,0.)); col=mix(col,vec3(1.,.86,.56)*(.95+.75*mu),ds1); al=max(al,ds1);
		float m=1.-smoothstep(rl-px,rl+px,dl); vec3 fond=mix(bleu*j*k*.55,vec3(.006,.007,.010),max(tot,.0)); float pres=smoothstep(rs*1.02,rs*.98,ds);
		float vu=max(pres,tot); col=mix(col,fond,m*vu); al=max(al,m*vu);
	}
	ALBEDO=col; ALPHA=al; }
