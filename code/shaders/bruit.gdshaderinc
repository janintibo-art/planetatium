uint hi(ivec3 p){ uint h=uint(p.x)*73856093u^uint(p.y)*19349663u^uint(p.z)*83492791u; h=(h^(h>>16u))*0x7feb352du; h=(h^(h>>15u))*0x846ca68bu; return h^(h>>16u); }
float h31i(ivec3 p){ return float(hi(p)&0xffffffu)/16777216.0; }
float h31(vec3 p){ return h31i(ivec3(floor(p))); }
float vn(vec3 p){ ivec3 i=ivec3(floor(p)); vec3 f=fract(p); f=f*f*f*(f*(f*6.0-15.0)+10.0);
	return mix(mix(mix(h31i(i),h31i(i+ivec3(1,0,0)),f.x),mix(h31i(i+ivec3(0,1,0)),h31i(i+ivec3(1,1,0)),f.x),f.y),
		mix(mix(h31i(i+ivec3(0,0,1)),h31i(i+ivec3(1,0,1)),f.x),mix(h31i(i+ivec3(0,1,1)),h31i(i+ivec3(1,1,1)),f.x),f.y),f.z); }
float fbm(vec3 p,int o){ float a=.5,s=0.; for(int i=0;i<o;i++){ s+=a*vn(p); p=p*2.03+vec3(17.1,3.7,9.2); a*=.5; } return s; }
// profil d'un champ de crateres : creux et bourrelet
float crateres(vec3 p){ ivec3 i=ivec3(floor(p)); vec3 f=fract(p); float r=0.;
	for(int x=-1;x<=1;x++)for(int y=-1;y<=1;y++)for(int z=-1;z<=1;z++){ vec3 g=vec3(float(x),float(y),float(z)); ivec3 c=i+ivec3(x,y,z);
		float k=h31i(c+ivec3(7,71,13)); if(k<.45) continue;
		vec3 o=vec3(h31i(c),h31i(c+ivec3(131,5,3)),h31i(c+ivec3(9,293,41))); float d=length(g+o-f)/(.18+.42*fract(k*7.3));
		if(d<1.35) r+=(smoothstep(.0,.95,d)-1.0)*step(d,1.)*.8+ (1.-smoothstep(.0,.35,abs(d-1.)))*.45; }
	return r; }
