shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;
#include "bruit.gdshaderinc"
uniform vec3 couleur : source_color;
uniform float temps=0.;
uniform float rs=.2; // rayon du disque dans le quad (0..1)
uniform float force=1.;
void vertex(){
	vec3 c=MODEL_MATRIX[3].xyz; vec3 cam=INV_VIEW_MATRIX[3].xyz; vec3 z=normalize(cam-c); vec3 x=normalize(cross(vec3(.03,1.,.02),z)); vec3 y=cross(z,x); float s=length(MODEL_MATRIX[0].xyz);
	vec3 w=c+(x*VERTEX.x+y*VERTEX.y)*s; POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(w,1.);
}
void fragment(){ vec2 q=UV*2.-1.; float r=length(q); vec2 d=q/max(r,1e-4);
	float ray=fbm(vec3(d*3.5,temps*.04),4)*.7+fbm(vec3(d*11.,temps*.07),3)*.5;
	float x=max(r-rs,0.)/(1.-rs); float a=exp(-x*9.)*(.05+ray*.75)+exp(-x*28.)*.7; a*=smoothstep(1.,.55,r);
	ALBEDO=couleur*a*force; }
