shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;
uniform float ouv=1.; uniform float gain=1.;
varying vec3 c;
void vertex(){ vec4 w=VIEW_MATRIX*MODEL_MATRIX*vec4(VERTEX,1.); float s=length(MODEL_MATRIX[1].xyz); float px=UV.x*s*abs(PROJECTION_MATRIX[1][1])*VIEWPORT_SIZE.y*.5/max(-w.z,.01);
	float k=clamp(px,1.4,90.); c=COLOR.rgb*gain*min(1.,(px*px)/(k*k)+.03)*clamp(90./max(px,1.),0.,1.); POINT_SIZE=k; POSITION=PROJECTION_MATRIX*w; }
void fragment(){ vec2 q=POINT_COORD*2.-1.; float r=dot(q,q); ALBEDO=c*exp(-r*3.5)*smoothstep(1.,.5,r); }
