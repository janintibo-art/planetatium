shader_type spatial;
render_mode unshaded, blend_add, cull_front, depth_draw_never;
uniform vec3 couleur : source_color;
uniform vec3 soleil=vec3(1,0,0);
uniform float rint=.975; // rayon de l'astre / rayon de la coque
varying vec3 vm; varying vec3 cen; varying float ray;
void vertex(){ vm=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; cen=MODEL_MATRIX[3].xyz; ray=length(MODEL_MATRIX[1].xyz); }
void fragment(){
	vec3 o=(INV_VIEW_MATRIX*vec4(EYE_OFFSET,1.)).xyz; vec3 d=normalize(vm-o); vec3 oc=(cen-o)/ray; float t=dot(oc,d);
	float b=length(oc-d*t); float a=1.-smoothstep(rint,1.,b); a=a*a; if(b<rint) a=0.;
	vec3 pt=normalize(d*t-oc); float s=dot(pt,soleil);
	vec3 c=mix(vec3(1.,.42,.18),couleur,smoothstep(-.1,.3,s));
	ALBEDO=c*a*smoothstep(-.28,.35,s)*1.5;
}
