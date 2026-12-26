shader_type sky;
#include "bruit.gdshaderinc"
uniform sampler2D carte : source_color, filter_linear_mipmap, repeat_enable;
uniform bool a_carte=false;
uniform mat3 gal; // monde vers galactique
uniform float force=1.;
void sky(){ vec3 g=gal*EYEDIR; float b=asin(clamp(g.z,-1.,1.)); float l=atan(g.y,g.x); vec3 c;
	{ float w=.10+.10*exp(-l*l*1.4); float n=fbm(g*7.,5); float a=exp(-b*b/(w*w))*(.4+.9*exp(-l*l*.7))*(.35+n); float p=smoothstep(.46,.66,fbm(g*vec3(5.,5.,16.)+3.,5))*exp(-b*b*90.); c=mix(vec3(.55,.6,.8),vec3(1.,.82,.6),exp(-l*l))*a*.17*(1.-.85*p); }
	if(a_carte){ vec3 t=textureLod(carte,vec2(.5-l/TAU,.5+b/PI),0.).rgb; c=c*.30+t*2.6; }
	COLOR=c*force; }
