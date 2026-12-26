shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never;
uniform vec3 decal; uniform float ech=1.; uniform float force=.5; uniform float taille=1.;
varying vec3 c;
void vertex(){ vec3 r=VERTEX*ech+decal; float d=length(r); if(d>1000.) r*=1000.*(1.+log(d/1000.))/d; c=COLOR.rgb*force; POINT_SIZE=UV.x*taille; POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(r,1.); }
void fragment(){ vec2 q=POINT_COORD*2.-1.; ALBEDO=c*smoothstep(1.,.2,dot(q,q)); }
