shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never;
uniform vec3 decal; // centre de l'orbite relatif a la camera, unites monde
uniform vec3 couleur : source_color;
uniform float ech=1.;
uniform float force=.5;
uniform vec3 cam;
varying float k;
void vertex(){ vec3 r=VERTEX*ech+decal; float d=length(r); if(d>1000.) r*=1000.*(1.+log(d/1000.))/d;
	k=.18+.82*UV.x; POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(r+cam,1.); }
void fragment(){ ALBEDO=couleur*k*force; }
