shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never;
uniform vec3 obs; uniform vec3 cam; uniform vec3 couleur : source_color = vec3(.25,.45,.8); uniform float force=.5; uniform float choix=-1.;
varying float k;
void vertex(){ vec3 r=VERTEX-obs; k=(abs(UV.x-choix)<.5)?2.6:1.; POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(cam+normalize(r)*20000.,1.); }
void fragment(){ ALBEDO=couleur*k*force; }
