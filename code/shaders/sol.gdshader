shader_type spatial;
render_mode unshaded, cull_disabled;
#include "bruit.gdshaderinc"
// Horizon et sol, autour de l'observateur. Repere local : x est, y zenith, z sud.
uniform float hs=-.3; // sinus de la hauteur du Soleil
uniform float lum=1.; // part du Soleil visible pendant une eclipse
uniform bool monde=false; // sol d'un autre astre
uniform bool simple=false;
uniform bool vitre=false; // Terre cachee : il ne reste qu'un trait a l'horizon
uniform vec3 sl=vec3(0,1,0);
uniform vec3 c1 : source_color; uniform vec3 c2 : source_color; uniform vec3 brume : source_color;
uniform float air=0.; uniform float relief=.05; uniform float crat=1.; uniform float graine=0.;
varying vec3 pl;
void vertex(){ pl=VERTEX; }
float bosses(vec2 p, float lod){ float h=fbm(vec3(p*.22,graine),4)*1.6+fbm(vec3(p*1.7,graine+4.),3)*.30*(1.-smoothstep(.15,.6,lod));
	if(crat>0.&&!simple) h+=(crateres(vec3(p*.16,graine+.5))*.85*(1.-smoothstep(1.2,4.,lod))+crateres(vec3(p*.9,graine+7.5))*.16*(1.-smoothstep(.2,.8,lod)))*crat; return h; }
void fragment(){ vec3 d=normalize(pl); vec2 a=normalize(d.xz+vec2(1e-5));
	if(vitre){ if(abs(d.y)>fwidth(d.y)*1.2) discard; ALBEDO=vec3(.30,.22,.09); } else
	if(!monde){
		float h=.004+.030*fbm(vec3(a*3.,1.),4)+.010*vn(vec3(a*42.,5.))*step(.45,vn(vec3(a*6.,9.)));
		if(d.y>h) discard;
		float j=smoothstep(-.12,.25,hs); float f=smoothstep(-.35,.0,d.y);
		vec3 t=mix(vec3(.020,.030,.022),vec3(.030,.040,.055),f)*.35; vec3 k=mix(vec3(.05,.085,.03),vec3(.16,.22,.20),f)*(.7+.6*fbm(vec3(d.xz/max(-d.y+.03,.02)*.6,2.),4));
		ALBEDO=mix(t,k,j)*mix(.07,1.,pow(lum,.45));
	} else {
		float r1=fbm(vec3(a*2.6,graine),5), r2=fbm(vec3(a*5.5,graine+9.),5);
		float h1=relief*(r1*2.6-.75), h2=relief*.55*(r2*2.4-.75)-.004; float haut=max(max(h1,h2),.002);
		if(d.y>haut) discard;
		float jour=smoothstep(-.10,.04,hs); vec3 col; float l; float loin=1.;
		if(d.y>-.012){ // montagnes au loin : la pente donne l'ombre
			bool pres=d.y<h2; float e=.012; vec2 t=vec2(-a.y,a.x); vec2 b=normalize(a+t*e);
			float fr=pres?7.:4., vz=graine+(pres?9.:0.)+d.y*22.; float g0=fbm(vec3(a*fr,vz),4); float g=(fbm(vec3(b*fr,vz),4)-g0)*1.3; float gz=(fbm(vec3(a*fr,vz+.25),4)-g0)*1.6; float tex=fbm(vec3(a*30.,d.y*90.),4);
			float n1=tex-fbm(vec3(b*30.,d.y*90.),4); vec3 n=normalize(vec3(-a.x,.6-gz,-a.y)-vec3(t.x,0.,t.y)*(g*min(relief,.08)/e*1.6+n1*1.6));
			l=max(dot(n,sl),0.); col=mix(c1,c2,.25+.6*tex); loin=pres?.55:1.;
		} else {
			vec2 p=d.xz/(-d.y)*1.7; float lod=length(fwidth(p)); float e=max(.03,lod*.7); float h=bosses(p,lod);
			vec3 n=normalize(vec3((h-bosses(p+vec2(e,0.),lod))/e,1.7,(h-bosses(p+vec2(0.,e),lod))/e));
			l=max(dot(n,sl),0.); col=mix(c1,c2,clamp(.15+.45*h+.35*fbm(vec3(p*6.,3.),3)*(1.-smoothstep(.1,.5,lod)),0.,1.)); loin=smoothstep(5.,140.,length(p))*.55;
		}
		vec3 clair=mix(vec3(1.),brume*1.5,air*.6); col*=(l*1.25*(1.-air*.75)+air*.62)*jour*clair+.012;
		ALBEDO=mix(col,brume*(.15+.85*smoothstep(-.15,.2,hs)),loin*air*.75);
	}
}
