shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix;
#include "bruit.gdshaderinc"
uniform sampler2D carte : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform bool a_carte=false;
uniform vec3 soleil_loc=vec3(1,0,0);
uniform vec3 couleur : source_color = vec3(.8,.72,.6);
uniform float densite=1.;
varying vec3 p;
void vertex(){ p=VERTEX; }
void fragment(){
	vec4 c;
	if(a_carte) c=texture(carte,vec2(UV.x,.5));
	else { float x=UV.x; float k=vn(vec3(x*60.,1.,1.))*.5+vn(vec3(x*240.,5.,1.))*.5; float a=smoothstep(0.,.05,x)*smoothstep(1.,.97,x)*(1.-smoothstep(.012,.0,abs(x-.72)-.02)); c=vec4(couleur*(.6+k*.6),a*(.25+.9*k)); }
	float g=vn(p*220.)*.25+.87; c.rgb*=mix(1.,g,smoothstep(.01,.001,length(fwidth(p))));
	// ombre de la planete
	float t=dot(p,soleil_loc); float d=length(p-soleil_loc*t); float o=t<0.?smoothstep(.985,1.01,d):1.;
	ALBEDO=c.rgb*(.04+1.05*o); ALPHA=c.a*densite;
}
