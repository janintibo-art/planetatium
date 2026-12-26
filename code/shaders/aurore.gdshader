shader_type spatial;
render_mode unshaded, blend_add, cull_back, depth_draw_never;
#include "bruit.gdshaderinc"
uniform vec3 soleil_loc=vec3(1,0,0); uniform float temps=0.;
varying vec3 pl;
void vertex(){ pl=VERTEX; }
void fragment(){ vec3 p=normalize(pl); vec3 m=vec3(.048,.987,.154); float s=dot(p,m); float l=acos(clamp(abs(s),0.,1.));
	float w=fbm(p*5.+vec3(temps*.03,0.,0.),3)-.45; float x=(l-.39-w*.16)/.045; float n=fbm(p*vec3(38.,9.,38.)+vec3(0.,temps*.12,temps*.05),3);
	float a=exp(-x*x)*smoothstep(.25,.7,n)*smoothstep(.12,-.25,dot(p,soleil_loc)); ALBEDO=mix(vec3(.10,1.,.42),vec3(.75,.18,.5),smoothstep(.0,-1.6,x)*.6)*a*.75; }
