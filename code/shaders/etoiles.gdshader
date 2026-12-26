shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never;
uniform vec3 obs; // observateur, en parsecs
uniform vec3 cam;
uniform float taille=1.;
uniform float gain=1.;
varying vec3 c;
void vertex(){
	vec3 r=VERTEX-obs; float d=max(length(r),1e-6); float m=UV.x+5.*log(d/10.)/log(10.); // UV.x magnitude absolue
	float f=pow(10.,-.4*(m-2.6))*gain; float s=clamp(1.5+pow(f,.36)*2.6,1.5,20.);
	c=pow(COLOR.rgb,vec3(1.9))*clamp(pow(f,.62),0.,1.5); if(m>9.5||d<.0004) c=vec3(0.);
	POINT_SIZE=s*taille; POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(cam+r/d*20000.,1.);
}
void fragment(){ vec2 q=POINT_COORD*2.-1.; float r=dot(q,q); float a=exp(-r*4.5)*smoothstep(1.,.6,r); ALBEDO=(c+vec3(.55)*dot(c,vec3(.33))*exp(-r*22.))*a; }
