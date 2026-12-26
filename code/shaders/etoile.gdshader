shader_type spatial;
render_mode unshaded;
#include "bruit.gdshaderinc"
uniform sampler2D carte : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool a_carte=false;
uniform vec3 couleur : source_color;
uniform float temps=0.;
uniform float echelle=1.;
varying vec3 pl; varying vec3 nm; varying vec3 vm;
void vertex(){ pl=VERTEX; nm=normalize((MODEL_MATRIX*vec4(VERTEX,0.)).xyz); vm=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
void fragment(){
	vec3 p=normalize(pl); vec3 v=normalize((INV_VIEW_MATRIX*vec4(EYE_OFFSET,1.)).xyz-vm);
	float t=temps*.03; float w=fbm(p*5.*echelle+t,4);
	float g=fbm(p*26.*echelle+w*2.5+vec3(0,t*2.,0),4); float f=fbm(p*3.+w-t,3);
	float mu=max(dot(normalize(nm),v),0.);
	float l=.55+g*.95; l*=mix(.45,1.,smoothstep(.27,.40,f));
	if(a_carte) l*=.45+1.1*dot(texture(carte,UV).rgb,vec3(.5,.4,.1));
	vec3 c=couleur*l; c+=couleur*couleur*pow(g*1.45,5.)*.55;
	ALBEDO=c*(.45+.75*pow(mu,.55))*1.12;
}
