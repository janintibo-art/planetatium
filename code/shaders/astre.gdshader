shader_type spatial;
render_mode unshaded, cull_back;
#include "bruit.gdshaderinc"
uniform sampler2D carte : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nuit : source_color, filter_linear_mipmap_anisotropic, repeat_enable, hint_default_black;
uniform sampler2D nuages : source_color, filter_linear_mipmap_anisotropic, repeat_enable, hint_default_black;
uniform sampler2D anneaux : source_color, filter_linear_mipmap, repeat_disable, hint_default_transparent;
uniform bool a_carte=false;
uniform bool a_nuit=false;
uniform bool a_nuages=false;
uniform bool a_anneaux=false;
uniform int style=0; // 0 roche 1 glace 2 gaz 3 terre 4 lave 5 deux faces
uniform vec3 c1 : source_color;
uniform vec3 c2 : source_color;
uniform vec3 atmo : source_color = vec3(0.);
uniform vec3 soleil=vec3(1,0,0); // repere monde
uniform vec3 soleil_loc=vec3(1,0,0); // repere de l'astre
uniform float graine=0.;
uniform float temps=0.;
uniform float relief=1.;
uniform float detail=1.;
uniform vec2 anneau_r=vec2(1.2,2.3);
uniform float eclat=1.;
uniform float appoint=0.; // lumiere ajoutee du cote nuit pour voir un lieu
uniform vec4 omb[4]; // astres qui font de l'ombre : position et rayon, en rayons de cet astre
uniform float soleil_d=23500.; // distance du Soleil, en rayons de cet astre
uniform float soleil_a=.00465; // rayon apparent du Soleil
uniform float cuivre=0.;       // la Lune rougit dans l'ombre de la Terre
varying vec3 pl;
varying vec3 nm;
varying vec3 vm;
void vertex(){ pl=VERTEX; nm=normalize((MODEL_MATRIX*vec4(VERTEX,0.)).xyz); vm=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
// Part du Soleil visible ; prof mesure la profondeur dans l'ombre
float ombre(vec3 p, out float prof){ float m=1.; prof=0.; vec3 L=normalize(soleil_loc*soleil_d-p);
	for(int i=0;i<4;i++){ if(omb[i].w<=0.) continue; vec3 r=omb[i].xyz-p; float t=dot(r,L); if(t<=0.) continue;
		float d=length(r-L*t)/t, a=omb[i].w/t; float c=1.-smoothstep(abs(a-soleil_a),a+soleil_a,d); if(a<soleil_a) c*=(a*a)/(soleil_a*soleil_a);
		m*=1.-c; prof=max(prof,clamp(1.-d/max(a-soleil_a,1e-6),0.,1.)); }
	return m; }
float haut(vec3 p){
	if(style==1) return fbm(p*3.,4)*.7-abs(vn(p*9.)-.5)*.35+crateres(p*7.)*.12;
	return fbm(p*2.5,5)+crateres(p*4.)*.22+crateres(p*11.)*.12;
}
void fragment(){
	vec3 p=normalize(pl); vec3 q=p+vec3(graine*3.17,graine*1.31,graine*7.7);
	vec3 n=normalize(nm); vec3 v=normalize((INV_VIEW_MATRIX*vec4(EYE_OFFSET,1.)).xyz-vm);
	vec3 col; vec3 emi=vec3(0.); float spec=0.; float nl=dot(n,soleil);
	float lod=length(fwidth(p));
	if(a_carte){
		col=texture(carte,UV).rgb;
		if(style!=2){
			float e=max(1./4096.,fwidth(UV.y));
			float l0=dot(col,vec3(.333)); float lx=dot(texture(carte,UV+vec2(e,0)).rgb,vec3(.333)); float ly=dot(texture(carte,UV+vec2(0,e)).rgb,vec3(.333));
			// l'est et le sud dans le repere de l'astre
			vec3 est=normalize(vec3(p.z,0.,-p.x)+vec3(1e-5)); vec3 sud=normalize(cross(p,est))*-1.;
			vec3 g=(est*(lx-l0)+sud*(ly-l0))*relief*2.2;
			nl=dot(normalize(p-g),soleil_loc);
			float f=smoothstep(.0035,.0004,lod)*detail; // grain fin en gros plan
			if(f>0.01&&style!=3){ float d=fbm(q*160.,4)-.47; col*=1.+d*.55*f; nl+=d*.18*f*step(0.,dot(n,soleil)); }
		}
		if(style==4&&relief>.5) emi=vec3(1.,.32,.05)*smoothstep(.25,.6,col.r-col.b)*2.; 
	} else if(style==2){
		float t=fbm(q*vec3(2.,9.,2.),4); float w=fbm(q*vec3(5.,16.,5.)+t*2.5,4);
		float b=sin(p.y*22.+t*5.)*.5+.5; col=mix(c1,c2,clamp(b*.65+w*.6-.15,0.,1.));
	} else {
		float h=haut(q); float e=.0025;
		vec3 t1=normalize(cross(p,abs(p.y)>.9?vec3(1,0,0):vec3(0,1,0))); vec3 t2=cross(p,t1);
		vec3 g=t1*(haut(q+t1*e)-h)/e+t2*(haut(q+t2*e)-h)/e;
		vec3 nn=normalize(p-g*.10*relief); nl=dot(nn,soleil_loc);
		col=mix(c1,c2,smoothstep(.2,.75,h));
		if(style==3){ float m=smoothstep(.49,.51,fbm(q*1.6,6)); col=mix(c1*.7,mix(c2,vec3(.55,.45,.3),fbm(q*5.,3)),m); col=mix(col,vec3(.93),smoothstep(.78,.86,abs(p.y)+.1*fbm(q*6.,3))); if(m<.5){nl=dot(n,soleil);spec=1.;} }
		if(style==4){ float f=1.-smoothstep(.0,.09,abs(fbm(q*4.,5)-.48)); emi=vec3(1.,.32,.05)*f*2.2; if(relief<.5) emi*=.0; }
		if(style==5){ col=mix(c1,c2,smoothstep(-.15,.15,p.z+.25*(fbm(q*4.,4)-.5)))*(.75+.4*h); }
	}
	float geo=dot(n,soleil);
	float jour=clamp(nl,0.,1.)*smoothstep(-.06,.10,geo);
	if(style==3||style==2) jour=smoothstep(-.10,1.,geo)*1.02;
	float prof=0.; float vis=ombre(p,prof); jour*=vis; spec*=vis;
	if(appoint>0.){ float f=clamp(dot(n,v),0.,1.)*.62*(1.+(nl-geo)*.8); jour=max(jour,mix(jour,f,appoint)); }
	if(a_nuages){ float c=texture(nuages,UV+vec2(temps*.0004,0.)).r; float o=texture(nuages,UV+vec2(temps*.0004,0.)+vec2(.0012,.0012)).r; col=mix(col*(1.-o*.35),vec3(1.),c*.92); spec*=1.-c; }
	if(a_carte&&style==3){ vec3 k=texture(carte,UV).rgb; spec=vis*smoothstep(.02,.14,k.b-k.r)*(1.-texture(nuages,UV+vec2(temps*.0004,0.)).r); }
	if(a_anneaux&&abs(soleil_loc.y)>1e-4){ float t=-p.y/soleil_loc.y; if(t>0.){ float r=length((p+soleil_loc*t).xz); float x=(r-anneau_r.x)/(anneau_r.y-anneau_r.x); if(x>0.&&x<1.) jour*=1.-.85*texture(anneaux,vec2(x,.5)).a; } }
	vec3 lum=col*(jour*1.25+.006)*eclat;
	if(cuivre>0.&&vis<.9) lum+=col*mix(vec3(.62,.20,.07),vec3(.26,.045,.015),smoothstep(0.,.7,prof))*(1.-vis)*smoothstep(-.05,.6,geo)*cuivre;
	if(spec>0.){ vec3 hv=normalize(v+soleil); lum+=vec3(1.,.93,.8)*pow(max(dot(n,hv),0.),700.)*spec*.4+vec3(1.,.93,.8)*pow(max(dot(n,hv),0.),60.)*spec*.06*smoothstep(0.,.1,geo); }
	if(a_nuit) lum+=texture(nuit,UV).rgb*vec3(1.,.85,.6)*1.5*smoothstep(.08,-.12,geo)*(1.-.92*appoint);
	float bord=pow(1.-max(dot(n,v),0.),3.); lum+=atmo*bord*smoothstep(-.25,.45,geo)*1.1*vis;
	ALBEDO=lum+emi;
}
