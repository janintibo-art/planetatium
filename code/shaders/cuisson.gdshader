shader_type canvas_item;
// Precalcule en carte plane l'aspect des astres sans carte, pour les versions legeres.
#include "bruit.gdshaderinc"
uniform int style=0; uniform vec3 c1 : source_color; uniform vec3 c2 : source_color; uniform float graine=0.;
void fragment(){
	float la=PI*(.5-UV.y), lo=TAU*(UV.x-.5); vec3 p=vec3(cos(la)*cos(lo),sin(la),-cos(la)*sin(lo)); vec3 q=p+vec3(graine*3.17,graine*1.31,graine*7.7); vec3 col;
	if(style==2){ float t=fbm(q*vec3(2.,9.,2.),4); float w=fbm(q*vec3(5.,16.,5.)+t*2.5,4); float b=sin(p.y*22.+t*5.)*.5+.5; col=mix(c1,c2,clamp(b*.65+w*.6-.15,0.,1.)); }
	else { float cr=crateres(q*4.)*.22+crateres(q*11.)*.12; float h=style==1?fbm(q*3.,4)*.7-abs(vn(q*9.)-.5)*.35+crateres(q*7.)*.12:fbm(q*2.5,5)+cr;
		col=mix(c1,c2,smoothstep(.2,.75,h))*(.72+.55*h);
		if(style==3){ float m=smoothstep(.49,.51,fbm(q*1.6,6)); col=mix(c1*.7,mix(c2,vec3(.55,.45,.3),fbm(q*5.,3)),m); col=mix(col,vec3(.93),smoothstep(.78,.86,abs(p.y)+.1*fbm(q*6.,3))); }
		if(style==4){ float f=1.-smoothstep(.0,.09,abs(fbm(q*4.,5)-.48)); col=mix(col,vec3(1.,.32,.05),f); }
		if(style==5) col=mix(c1,c2,smoothstep(-.15,.15,p.z+.25*(fbm(q*4.,4)-.5)))*(.75+.4*h); }
	COLOR=vec4(clamp(col,0.,1.),1.);
}
