shader_type spatial;
render_mode unshaded, blend_add, cull_front, depth_draw_never;
#include "bruit.gdshaderinc"
uniform vec3 c1 : source_color; uniform vec3 c2 : source_color; uniform float graine=0.; uniform int pas=40; uniform bool anneau=false; uniform float force=1.;
varying vec3 vm; varying vec3 cen; varying float ray;
void vertex(){ vm=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; cen=MODEL_MATRIX[3].xyz; ray=length(MODEL_MATRIX[1].xyz); }
void fragment(){
	vec3 o=((INV_VIEW_MATRIX*vec4(EYE_OFFSET,1.)).xyz-cen)/ray; vec3 d=normalize(vm-(INV_VIEW_MATRIX*vec4(EYE_OFFSET,1.)).xyz);
	float b=dot(o,d); float h=b*b-dot(o,o)+1.; if(h<0.) discard; h=sqrt(h); float t0=max(-b-h,0.),t1=-b+h; float dt=(t1-t0)/float(pas);
	float t=t0+dt*h31(vec3(floor(FRAGCOORD.xy),1.)); vec3 s=vec3(0.); float tr=1.;
	for(int i=0;i<pas;i++){ vec3 p=o+d*t; float r=length(p); vec3 q=p*2.3+graine*5.1; float w=fbm(q,2); float n=fbm(q*1.7+w*2.4,4);
		float e; if(anneau){ float rr=length(vec2(length(p.xy)-.6,p.z*.75)); e=smoothstep(.34,.0,rr)*(.35+n)*1.2; } else e=smoothstep(.36,.72,n+(.55-r)*.42)*smoothstep(1.,.55,r);
		vec3 c=anneau?mix(c2,c1,smoothstep(.35,.85,r)):mix(c1,c2,smoothstep(.3,.65,w+r*.15)); float po=anneau?0.:smoothstep(.55,.75,fbm(q*1.2+9.,2))*e*3.;
		s+=c*e*tr*dt*2.6; s+=vec3(1.,.9,.85)*pow(e,4.)*tr*dt*1.2; tr*=exp(-(e*.8+po)*dt*2.); t+=dt; }
	ALBEDO=s*force; }
