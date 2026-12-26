shader_type spatial;
render_mode unshaded, cull_front, blend_premul_alpha, depth_draw_never;
#include "bruit.gdshaderinc"
uniform vec3 c1 : source_color; uniform vec3 c2 : source_color; uniform float temps=0.; uniform int pas=140;
varying vec3 vm; varying vec3 cen; varying float ray;
void vertex(){ vm=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; cen=MODEL_MATRIX[3].xyz; ray=length(MODEL_MATRIX[1].xyz); }
void fragment(){ // sphere de rayon 14 rs autour d'un horizon de rayon 1
	vec3 co=(INV_VIEW_MATRIX*vec4(EYE_OFFSET,1.)).xyz; vec3 o=(co-cen)/ray*14.; vec3 d=normalize(vm-co);
	float b=dot(o,d); float h=b*b-dot(o,o)+196.; if(h<0.) discard; o+=d*max(-b-sqrt(h),0.);
	vec3 L=cross(o,d); float h2=dot(L,L); vec3 p=o,v=d; vec3 s=vec3(0.); float tr=1.; bool noir=false;
	for(int i=0;i<pas;i++){ float r=length(p); if(r<1.){noir=true;break;} if(r>14.2) break;
		float dt=clamp(r*.09,.03,.7); v+=-1.5*h2*p/pow(r,5.)*dt; vec3 np=p+v*dt;
		if(p.y*np.y<0.){ vec3 x=mix(p,np,p.y/(p.y-np.y)); float R=length(x.xz); if(R>2.6&&R<11.){ float a=atan(x.z,x.x)+temps*.9/pow(R,1.5)*3.;
			float n=fbm(vec3(R*2.2,cos(a)*2.5,sin(a)*2.5),4); float e=smoothstep(2.6,3.3,R)*smoothstep(11.,5.,R)*(.35+1.3*n);
			vec3 tg=normalize(vec3(-x.z,0.,x.x)); float dop=pow(1.+dot(tg,-normalize(v))*.55,3.); vec3 c=mix(c2,c1,smoothstep(2.6,8.,R));
			s+=c*e*dop*tr*2.2; tr*=1.-clamp(e*.8,0.,.92); } }
		p=np; }
	vec3 n=normalize(v); if(!noir){ vec3 g=floor(n*190.); float k=h31(g); vec3 f=fract(n*190.)-.5; s+=vec3(.9,.95,1.)*step(.9965,k)*exp(-dot(f,f)*22.)*tr; }
	float vide=length(L)/max(length(d),1e-4); float al=noir?1.:max(1.-tr,smoothstep(13.5,7.,vide)); ALBEDO=s*(noir?1.:1.); ALPHA=clamp(al,0.,1.); if(!noir&&al<.01) ALPHA=0.; }
