class_name Univers extends Node3D
## Construit et met a jour tous les astres. La camera reste a l'origine du monde
## (origine flottante) ; les distances au-dela de 1000 unites sont comprimees
## de facon logarithmique sans changer l'angle apparent.
const UA := 149597870.7
const AL := 9.4607304725808e12
const PC := 3.0856775814913673e13
const OBL := deg_to_rad(23.4392911)
const ELEMENTS := {
	"mercure":[0.38709927,0.20563593,7.00497902,252.2503235,77.45779628,48.33076593,149472.67411175],
	"venus":[0.72333566,0.00677672,3.39467605,181.9790995,131.60246718,76.67984255,58517.81538729],
	"terre":[1.00000261,0.01671123,-0.00001531,100.46457166,102.93768193,0.0,35999.37244981],
	"mars":[1.52371034,0.0933941,1.84969142,-4.55343205,-23.94362959,49.55953891,19140.30268499],
	"jupiter":[5.202887,0.04838624,1.30439695,34.39644051,14.72847983,100.47390909,3034.74612775],
	"saturne":[9.53667594,0.05386179,2.48599187,49.95424423,92.59887831,113.66242448,1222.49362201],
	"uranus":[19.18916464,0.04725744,0.77263783,313.23810451,170.9542763,74.01692503,428.48202785],
	"neptune":[30.06992276,0.00859048,1.77004347,-55.12002969,44.96476227,131.78422574,218.45945325],
	"pluton":[39.48211675,0.2488273,17.14001206,238.92903833,224.06891629,110.30393684,145.20780515]}
# a, e, i, noeud, argument du perihelie, anomalie moyenne, epoque JD
const PETITS := {
	"ceres":[2.766,0.0785,10.587,80.27,73.64,291.38,2459600.5],
	"vesta":[2.3615,0.0882,7.1418,103.81,151.02,7.0,2459600.5],
	"eris":[67.86,0.436,44.04,35.95,151.64,205.99,2459000.5],
	"haumea":[43.18,0.195,28.21,122.16,239.04,218.2,2459000.5],
	"makemake":[45.43,0.161,28.98,79.62,294.83,165.5,2459000.5],
	"sedna":[506.0,0.8496,11.93,144.25,311.35,358.12,2459000.5],
	"halley":[17.834,0.96714,162.26,58.42,111.33,0.0,2446470.5],
	"pallas":[2.77,0.231,34.9,173.0,311.0,254.0,2461200.5],
	"hygie":[3.15,0.107,3.83,283.0,312.0,252.0,2461200.5],
	"eros":[1.458,0.223,10.8,304.0,179.0,62.5,2461200.5],
	"bennu":[1.1264,0.204,6.03,2.06,66.2,102.0,2455562.5],
	"ryugu":[1.19,0.191,5.87,251.0,212.0,62.3,2461200.5],
	"tchouri":[3.463,0.641,7.04,50.1,12.8,8.86,2457305.5],
	"quaoar":[43.2,0.0352,7.99,189.0,163.0,293.0,2461200.5],
	"orcus":[39.4,0.221,20.6,268.0,73.6,189.0,2461200.5],
	"gonggong":[66.9,0.504,30.9,337.0,207.0,112.0,2461200.5],
	"arrokoth":[44.1,0.0356,2.45,159.0,189.0,311.0,2461200.5],
	"psyche":[2.9257205,0.1349325,3.0987491,149.9753859,230.0326783,79.7693951,2461200.5],
	"ida":[2.863348,0.0461096,1.1303631,323.5366609,113.2571827,49.6476909,2461200.5],
	"mathilde":[2.6469012,0.2643479,6.7404676,179.494208,157.5640226,273.5338756,2461200.5],
	"didymos":[1.6427096,0.3831233,3.4138765,72.9858236,319.5807001,260.8612886,2461200.5],
	"apophis":[0.9223592,0.1911492,3.3409969,203.8936514,126.6795707,175.3304027,2461200.5],
	"chariklo":[15.7343733,0.1708196,23.4319043,300.476891,241.2066068,130.0890828,2461200.5],
	"halebopp":[177.4333839,0.994981,89.2875942,282.7334214,130.4146671,3.8783863,2459837.5]}
# ascension droite, declinaison, distance au Soleil (UA) au 1er janvier 2025, UA par an
const SONDES := {"voyager1":[258.0,12.2,166.0,3.57],"voyager2":[303.0,-59.0,138.6,3.2]}
const POLES := {"soleil":[286.13,63.87,84.176,14.1844],"mercure":[281.01,61.41,329.55,6.1385025],"venus":[272.76,67.16,160.2,-1.4813688],
	"terre":[0.0,90.0,190.147,360.9856235],"mars":[317.68,52.89,176.63,350.89198226],"jupiter":[268.06,64.5,284.95,870.536],
	"saturne":[40.59,83.54,38.9,810.7939024],"uranus":[257.31,-15.18,203.81,-501.1600928],"neptune":[299.36,43.46,253.18,536.3128492],"pluton":[132.99,-6.16,302.695,56.3625225]}
const ATMO := {"terre":Color(.30,.55,1.0),"venus":Color(1.0,.80,.45),"mars":Color(.85,.52,.35),"titan":Color(.95,.62,.25),"neptune":Color(.30,.50,1.0),"uranus":Color(.55,.85,.95),"jupiter":Color(.65,.55,.45),"saturne":Color(.7,.6,.42),"trappist1e":Color(.4,.65,.9),"kepler186f":Color(.5,.6,.8),"hd189733b":Color(.3,.5,1.0),"peg51b":Color(1.0,.55,.3)}

const A_L_OEIL := ["soleil","lune","mercure","venus","mars","jupiter","saturne"]

var astres: Array[Astre] = []
var par_id := {}
var jd := 2461401.0
var temps := 0.0
var ech := 1.0
var voir_orbites := true
var voir_noms := true
var leger := false
var foyer: Astre
var lieux := {}      # id -> {id, nom, astre, loc, dist, infos, texte, label}
var au_sol := false
var vitre := false      # mode GPS : on voit a travers la Terre
var jour := false
var monde := false # pose ailleurs que sur la Terre
var eclipse_sol := false # le ciel dessine lui-meme le Soleil et la Lune
const OMBRES := {"terre":["lune"],"lune":["terre"],"jupiter":["io","europe","ganymede","callisto"]}
var zenith := Vector3.UP
var anneaux_pts: Array = []
var appoint := 0.0   # eclairage pedagogique des lieux situes du cote nuit
var sphere: ArrayMesh
var sphere_fine: ArrayMesh

static func ecl(ra: float, de: float) -> Vector3:
	var r := deg_to_rad(ra); var d := deg_to_rad(de)
	var x := cos(d)*cos(r); var y := cos(d)*sin(r); var z := sin(d)
	return Vector3(x, -y*sin(OBL)+z*cos(OBL), -(y*cos(OBL)+z*sin(OBL)))

static func comprime(d: float) -> float:
	return d if d < 1000.0 else 1000.0*(1.0+log(d/1000.0))

static func tex(n: String, lite: bool) -> Texture2D:
	for dos in (["lite","hd"] if lite or OS.has_feature("vr") else ["hd"]):
		for ext in ["jpg","png","webp"]:
			var p := "res://textures/%s/%s.%s" % [dos, n, ext]
			if ResourceLoader.exists(p): return load(p)
	return null

func faire_sphere(nu: int, nv: int) -> ArrayMesh:
	var v := PackedVector3Array(); var u := PackedVector2Array(); var ix := PackedInt32Array()
	for j in nv+1:
		var la := PI*.5-PI*j/nv
		for i in nu+1:
			var lo := TAU*(float(i)/nu-.5)
			v.append(Vector3(cos(la)*cos(lo), sin(la), -cos(la)*sin(lo))); u.append(Vector2(float(i)/nu, float(j)/nv))
	for j in nv:
		for i in nu:
			var p := j*(nu+1)+i
			ix.append_array([p,p+1,p+nu+1,p+1,p+nu+2,p+nu+1])
	return maille(v, u, ix, Mesh.PRIMITIVE_TRIANGLES)

static func maille(v: PackedVector3Array, u: PackedVector2Array, ix: PackedInt32Array, prim: int, c := PackedColorArray()) -> ArrayMesh:
	var t := []; t.resize(Mesh.ARRAY_MAX); t[Mesh.ARRAY_VERTEX] = v; t[Mesh.ARRAY_TEX_UV] = u
	if ix.size() > 0: t[Mesh.ARRAY_INDEX] = ix
	if c.size() > 0: t[Mesh.ARRAY_COLOR] = c
	var m := ArrayMesh.new(); m.add_surface_from_arrays(prim, t); return m

static func mat(n: String, p := {}) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/%s.gdshader" % n)
	for k in p: m.set_shader_parameter(k, p[k])
	return m

static func couleur_temp(t: float) -> Color:
	var k: float = clamp(t, 1500.0, 30000.0)/100.0; var r: float; var g: float; var b: float
	r = 1.0 if k <= 66 else clamp(1.293*pow(k-60, -.1332), 0.0, 1.0)
	g = clamp(.39*log(k)-.632, 0.0, 1.0) if k <= 66 else clamp(1.13*pow(k-60, -.0755), 0.0, 1.0)
	b = 1.0 if k >= 66 else (0.0 if k <= 19 else clamp(.543*log(k-10)-1.196, 0.0, 1.0))
	return Color(r, g, b)

func construire() -> void:
	sphere = faire_sphere(64, 32) if leger else faire_sphere(128, 64)
	sphere_fine = faire_sphere(128, 64) if leger else faire_sphere(384, 192)
	for l in lignes("corps"):
		var x := Astre.new()
		x.id=l[0]; x.nom=l[1]; x.cat=l[2]; x.parent=par_id.get(l[3]); x.rayon=float(l[4]); x.a=float(l[5]); x.periode=float(l[6]); x.incl=float(l[7])
		x.c1=Color(l[8]); x.c2=Color(l[9]); x.style=l[10]; x.infos=l[11]; x.texte=l[12]; x.solaire=true
		x.phase = float(hash(x.id) % 3600)/10.0
		if x.id == "soleil": x.temperature = 5772.0
		if PETITS.has(x.id):
			var e: Array = PETITS[x.id]; var n := 36525.0*.9856076686/pow(e[0], 1.5)
			x.elem = [e[0], e[1], e[2], e[5]+e[3]+e[4]-n*(e[6]-2451545.0)/36525.0, e[3]+e[4], e[3], n]
		elif ELEMENTS.has(x.id): x.elem = ELEMENTS[x.id]
		ajouter(x)
	for l in lignes("etoiles"):
		var t := float(l[6]); ajouter(etoile(l[0], l[1], ecl(float(l[2]), float(l[3])), float(l[4]), float(l[5]), t,
			"Constellation: %s;Distance: %s années-lumière;Rayon: %s fois le Soleil;Surface: environ %d °C" % [l[7], l[4].replace(".", ","), l[5].replace(".", ","), int(round((t-273.0)/100.0))*100], l[8]))
	for l in lignes("exoplanetes"):
		var h: Astre
		if l[2].contains(";"):
			var q: PackedStringArray = l[2].split(";")
			h = etoile("h_"+l[0], q[5], ecl(float(q[0]), float(q[1])), float(q[2]), float(q[3]), float(q[4]), "Distance: %s années-lumière" % q[2].replace(".", ","), "L'étoile autour de laquelle tourne %s." % l[1])
			h.cat = "Exoplanètes"; ajouter(h)
		else: h = par_id[l[2]]
		var x := Astre.new(); x.id=l[0]; x.nom=l[1]; x.cat="Exoplanètes"; x.parent=h; x.rayon=float(l[3]); x.a=float(l[4]); x.periode=float(l[5])
		x.c1=Color(l[6]); x.c2=Color(l[7]); x.style=l[8]; x.infos=l[9]; x.texte=l[10]; x.sx=h.sx; x.sy=h.sy; x.sz=h.sz; x.phase=float(hash(x.id)%360)
		ajouter(x)
	for l in lignes("profond"):
		var x := Astre.new(); x.id=l[0]; x.nom=l[1]; x.cat=l[2]; x.style=l[7]; x.c1=Color(l[8]); x.c2=Color(l[9]); x.infos=l[10]; x.texte=l[11]
		x.dir_ciel = ecl(float(l[3]), float(l[4])); x.rayon=float(l[6])*AL; placer(x, float(l[5])*AL); ajouter(x)
	for x in astres: creer(x)
	for l in lignes("lieux"): creer_lieu(l)
	ceinture(2.1, 3.3, 3000 if leger else 14000, 8.0, Color(.75,.62,.48), [2.5,2.82,2.95]); ceinture(39.0, 48.5, 3000 if leger else 14000, 9.0, Color(.50,.62,.85), [])
	foyer = par_id["terre"]
	actualiser_positions()

func lignes(f: String) -> Array:
	var r := []
	for l in FileAccess.get_file_as_string("res://data/%s.txt" % f).split("\n"):
		l = l.strip_edges()
		if l != "" and not l.begins_with("#"): r.append(l.split("|"))
	return r

func placer(x: Astre, d: float) -> void:
	x.sx = float(x.dir_ciel.x)*d; x.sy = float(x.dir_ciel.y)*d; x.sz = float(x.dir_ciel.z)*d

func etoile(id: String, nom: String, dir: Vector3, al: float, r: float, t: float, infos: String, txt: String) -> Astre:
	var x := Astre.new(); x.id=id; x.nom=nom; x.cat="Étoiles"; x.style="etoile"; x.rayon=r*695700.0; x.temperature=t; x.infos=infos; x.texte=txt; x.dir_ciel=dir
	placer(x, al*AL); return x

func ajouter(x: Astre) -> void:
	astres.append(x); par_id[x.id] = x

func mi(m: Mesh, mt: Material, p: Node3D) -> MeshInstance3D:
	var n := MeshInstance3D.new(); n.mesh = m; n.material_override = mt; n.extra_cull_margin = 16384.0
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; p.add_child(n); return n

func creer(x: Astre) -> void:
	x.noeud = Node3D.new(); add_child(x.noeud); var g := float(hash(x.id) % 97)
	x.pole = Vector3.UP
	if POLES.has(x.id): x.pole = ecl(POLES[x.id][0], POLES[x.id][1])
	elif x.parent and x.a > 0.0:
		var p0: Vector3 = Vector3.UP if x.id in ["lune","jwst"] else x.parent.pole
		var ax := p0.cross(Vector3(1,.1,.2)).normalized().rotated(p0, deg_to_rad(x.phase*2.3))
		x.pole = p0.rotated(ax, deg_to_rad(x.incl))
	match x.style:
		"etoile":
			var c := couleur_temp(x.temperature) if x.id != "soleil" else Color(1.0,.70,.34)
			if x.temperature < 5200.0: c = c*c.lerp(Color.WHITE, .25)
			var m := mat("etoile", {"couleur":c, "echelle":clampf(1.6-x.rayon/6e8, .45, 1.6)}); mi(sphere, m, x.noeud); x.mats.append(m)
			var t := tex("soleil", leger)
			if t: m.set_shader_parameter("carte", t); m.set_shader_parameter("a_carte", true)
			var k := mat("couronne", {"couleur":c, "rs":1.0/6.0}); var q := QuadMesh.new(); q.size = Vector2(2,2); mi(q, k, x.noeud).scale = Vector3.ONE*6.0; x.mats.append(k)
		"nebuleuse", "anneau":
			var m := mat("nebuleuse", {"c1":x.c1, "c2":x.c2, "graine":g*.37, "anneau":x.style=="anneau", "pas":(8 if OS.has_feature("vr") else 12) if leger else 30}); mi(sphere, m, x.noeud); x.mats.append(m)
			mi(nuee(x, 500), mat("galaxie", {"gain":.9}), x.noeud)
		"amas", "globulaire", "spirale", "irreguliere": mi(nuee(x, 0), mat("galaxie", {"gain":{"spirale":1.1 if leger else .34,"irreguliere":2.5 if leger else 1.3,"globulaire":1.0,"amas":1.0}[x.style]}), x.noeud)
		"trounoir":
			var m := mat("trounoir", {"c1":x.c1, "c2":x.c2, "pas":60 if leger else 180}); mi(sphere, m, x.noeud).scale = Vector3.ONE*14.0; x.mats.append(m)
		"iss", "hubble", "jwst", "voyager": engin(x)
		_: planete(x, g)
	if x.style in ["spirale","irreguliere","anneau","nebuleuse","trounoir"]:
		x.base = Basis.from_euler(Vector3(g*.7, g*1.9, g*.4))
		if x.id == "sombrero": x.base = Basis.from_euler(Vector3(.12,.4,.15))
		if x.id == "voielactee":
			var y := ecl(192.8595, 27.1283); var c := -ecl(266.405, -28.936); c = (c-y*c.dot(y)).normalized(); x.base = Basis(c, y, c.cross(y))
	if (x.a > 0.0 or x.elem.size() > 0) and x.style != "jwst": faire_orbite(x)
	x.label = Label3D.new(); x.label.text = x.nom; x.label.billboard = BaseMaterial3D.BILLBOARD_ENABLED; x.label.fixed_size = true; x.label.no_depth_test = true
	x.label.font_size = 40; x.label.pixel_size = .00055; x.label.outline_size = 10; x.label.modulate = Color(.80,.90,1.0,.92); x.label.outline_modulate = Color(0,0,0,.75)
	x.label.offset = Vector2(0, 34); x.label.render_priority = 5; add_child(x.label)

func planete(x: Astre, g: float) -> void:
	var st: int = {"roche":0,"glace":1,"gaz":2,"terre":3,"lave":4,"deux":5,"comete":0}[x.style]
	var m := mat("astre", {"style":st, "c1":x.c1, "c2":x.c2, "graine":g, "atmo":ATMO.get(x.id, Color.BLACK)*.55})
	if x.id == "io": m.set_shader_parameter("relief", .4)
	var corps := mi(sphere_fine if x.rayon > 200.0 else sphere, m, x.noeud); x.mats.append(m)
	var t := tex(x.id, leger)
	if t: m.set_shader_parameter("carte", t); m.set_shader_parameter("a_carte", true)
	if x.id == "terre":
		var n := tex("terre_nuit", leger); var c := tex("terre_nuages", leger)
		if n: m.set_shader_parameter("nuit", n); m.set_shader_parameter("a_nuit", true)
		if c: m.set_shader_parameter("nuages", c); m.set_shader_parameter("a_nuages", true)
	var forme: Vector3 = {"haumea":Vector3(1.35,.66,.98),"phobos":Vector3(1.17,.82,1.0),"deimos":Vector3(1.2,.83,.98),"vesta":Vector3(1.09,.85,1.06),"hyperion":Vector3(1.33,.76,.99),"amalthee":Vector3(1.5,.77,.88),"halley":Vector3(1.4,.75,.75),"tchouri":Vector3(1.3,.85,.8),"eros":Vector3(2.0,.67,.67),"bennu":Vector3(1.03,.93,1.0),"ryugu":Vector3(1.06,.95,1.05),"arrokoth":Vector3(1.9,.55,1.0),"pallas":Vector3(1.1,.87,1.03),"pan":Vector3(1.22,.75,1.12),"promethee":Vector3(1.58,.69,.93),"janus":Vector3(1.13,.85,1.04),"nix":Vector3(1.25,.83,.83),"hydra":Vector3(1.38,.85,.8),"thebe":Vector3(1.18,.85,1.0),"jupiter":Vector3(1,.935,1),"saturne":Vector3(1,.902,1)}.get(x.id, Vector3.ONE); corps.scale = forme; x.forme = forme
	if ATMO.has(x.id):
		var ep: float = {"terre":1.028,"titan":1.05,"venus":1.03,"mars":1.014}.get(x.id, 1.018)
		var a := mat("atmosphere", {"couleur":ATMO[x.id], "rint":1.0/ep*.998}); mi(sphere_fine, a, x.noeud).scale = forme*ep; x.mats.append(a)
	var an: Array = {"saturne":[1.239,2.27,1.0,Color(.82,.74,.60)],"uranus":[1.64,2.02,.03,Color(.6,.65,.7)],"neptune":[1.7,2.55,.008,Color(.6,.6,.7)],"jupiter":[1.4,1.81,.004,Color(.7,.55,.45)],"haumea":[2.7,2.85,.1,Color(.7,.7,.7)]}.get(x.id, [])
	if an.size() > 0:
		var ta := tex("saturne_anneaux", leger) if x.id == "saturne" else null
		var ma := mat("anneau", {"densite":an[2], "couleur":an[3]})
		if ta:
			for q in [ma, m]: q.set_shader_parameter("carte" if q == ma else "anneaux", ta)
			ma.set_shader_parameter("a_carte", true); m.set_shader_parameter("a_anneaux", true); m.set_shader_parameter("anneau_r", Vector2(an[0], an[1]))
		mi(disque(an[0], an[1]), ma, x.noeud); x.mats.append(ma)
	if x.id == "terre": var au := mat("aurore"); mi(sphere_fine, au, x.noeud).scale = Vector3.ONE*1.018; x.mats.append(au)
	if x.id == "encelade": panache(x, Vector3(0,-1,0), .9, .5, 1500 if leger else 5000, Color(.75,.88,1.0), false)
	if x.id == "io":
		panache(x, Vector3(cos(-.326)*cos(1.827), sin(-.326), -cos(-.326)*sin(1.827)), .165, .30, 1200 if leger else 4000, Color(.75,.62,.9), true)
		panache(x, Vector3(cos(.227)*cos(.894), sin(.227), -cos(.227)*sin(.894)), .11, .14, 800 if leger else 2500, Color(1.0,.75,.45), true)
	if x.style == "comete": mi(queue(), mat("galaxie", {"gain":.10}), x.noeud).name = "queue"

## Lieu remarquable pose sur un astre : latitude, longitude est.
func creer_lieu(l: Array) -> void:
	var x: Astre = par_id[l[2]]; var la := deg_to_rad(float(l[3])); var lo := deg_to_rad(float(l[4]))
	var t := Label3D.new(); t.text = "•\n"+l[1]; t.billboard = BaseMaterial3D.BILLBOARD_ENABLED; t.fixed_size = true; t.no_depth_test = true; t.font_size = 40; t.pixel_size = .00055; t.outline_size = 16
	t.line_spacing = -12.0; t.modulate = Color(1.0,.88,.55); t.outline_modulate = Color(0,0,0,.8); t.render_priority = 6; t.visible = false; add_child(t)
	lieux[l[0]] = {"id":l[0],"nom":l[1],"astre":x,"loc":Vector3(cos(la)*cos(lo), sin(la), -cos(la)*sin(lo)),"dist":float(l[5]),"infos":l[6],"texte":l[7],"label":t}

## Direction (monde) d'un lieu depuis le centre de son astre.
func dir_lieu(l: Dictionary) -> Vector3:
	return (orienter(l.astre)*(l.loc*l.astre.forme)).normalized()

## Ceinture illustrative de petits astres, avec les lacunes creusees par Jupiter.
func ceinture(a0: float, a1: float, n: int, inc: float, c: Color, lacunes: Array) -> void:
	var v := PackedVector3Array(); var uv := PackedVector2Array(); var cl := PackedColorArray(); var r := RandomNumberGenerator.new(); r.seed = int(a0*10); var d := (a0+a1)*.5
	while v.size() < n:
		var a := r.randf_range(a0,a1); var ok := true
		for l in lacunes:
			if absf(a-l) < .022: ok = false
		if not ok: continue
		var q := kepler_e([a, absf(r.randfn())*.08, r.randfn()*inc, 0.0, r.randf()*360.0, r.randf()*360.0, 0.0], r.randf()*TAU)
		v.append(Vector3(q[0],q[1],q[2])/(d*UA)); uv.append(Vector2(r.randf_range(1.3,2.6),0)); cl.append(c*r.randf_range(.25,1.0))
	var m := mat("ceinture"); mi(maille(v,uv,PackedInt32Array(),Mesh.PRIMITIVE_POINTS,cl), m, self); anneaux_pts.append([get_child(get_child_count()-1), m, d*UA])

## Panache : jets de glace d'Encelade ou volcans d'Io.
func panache(x: Astre, p: Vector3, h: float, ouv: float, n: int, c: Color, retombe: bool) -> void:
	var v := PackedVector3Array(); var uv := PackedVector2Array(); var cl := PackedColorArray(); var r := RandomNumberGenerator.new(); r.seed = 11
	var t1 := p.cross(Vector3(.3,.5,.8)).normalized(); var t2 := p.cross(t1)
	for i in n:
		var an := r.randf()*TAU; var o := (t1*cos(an)+t2*sin(an)); var k := r.randf()
		if retombe:
			var s := r.randf(); var e := r.randf_range(.55,1.0); v.append((p+o*s*ouv*e).normalized()*(1.0+h*e*4.0*s*(1.0-s)*.95+.002)); k = s
		else: v.append((p+o*r.randf()*.16).normalized()+(p+o*absf(r.randfn())*ouv*.5).normalized()*h*k*k)
		uv.append(Vector2((.05+k*.05) if retombe else (.03+k*.16),0)); cl.append(c*(1.0-k*.8)*r.randf_range(.5,1.0))
	mi(maille(v,uv,PackedInt32Array(),Mesh.PRIMITIVE_POINTS,cl), mat("galaxie", {"gain":(.012 if retombe else .035)*(3.0 if leger else 1.0)}), x.noeud)

func disque(r0: float, r1: float) -> ArrayMesh:
	var v := PackedVector3Array(); var u := PackedVector2Array(); var ix := PackedInt32Array(); var n := 256
	for i in n+1:
		var t := TAU*i/n; var d := Vector3(cos(t),0,sin(t)); v.append(d*r0); v.append(d*r1); u.append(Vector2(0,0)); u.append(Vector2(1,0))
		if i < n: ix.append_array([i*2,i*2+1,i*2+2,i*2+1,i*2+3,i*2+2])
	return maille(v,u,ix,Mesh.PRIMITIVE_TRIANGLES)

func queue() -> ArrayMesh:
	var v := PackedVector3Array(); var u := PackedVector2Array(); var c := PackedColorArray(); var r := RandomNumberGenerator.new(); r.seed = 5
	for i in 9000:
		var t := pow(r.randf(), 2.2)*60.0; var w := .5+t*.13; var bleu := r.randf() < .4
		v.append(Vector3(t, r.randfn()*w*.35, r.randfn()*w*(.2 if bleu else .4)+(0.0 if bleu else t*t*.004))); u.append(Vector2(.35+t*.10,0)); c.append((Color(.35,.55,1) if bleu else Color(1,.88,.68))*(.16/(1.0+t*.12)))
	return maille(v,u,PackedInt32Array(),Mesh.PRIMITIVE_POINTS,c)

func nuee(x: Astre, nb: int) -> ArrayMesh:
	var v := PackedVector3Array(); var u := PackedVector2Array(); var c := PackedColorArray(); var r := RandomNumberGenerator.new(); r.seed = hash(x.id)
	var n := nb
	if n == 0: n = {"amas":900,"globulaire":(9000 if leger else 45000),"spirale":(24000 if leger else 150000),"irreguliere":(10000 if leger else 50000)}[x.style]
	var bras := 4 if x.id == "voielactee" else 2; var serre := 3.6 if x.id != "tourbillon" else 4.6
	for i in n:
		var p: Vector3; var k: Color; var s := .0022; var f := r.randf()
		match x.style:
			"spirale":
				var bulbe := .42 if x.id == "sombrero" else .17
				if f < bulbe:
					var d := absf(r.randfn())*(.16 if x.id == "sombrero" else .085); p = Vector3(r.randfn(),r.randfn()*.62,r.randfn()).normalized()*d
					if x.id == "voielactee": p.x *= 1.9
					k = x.c1*r.randf_range(.15,.45); s = .0045
				else:
					var d := minf(-log(1.0-r.randf()*.985)*.25+.03, .9+r.randf()*.15); var b := float(r.randi()%bras)*TAU/bras; var dis := r.randfn()*(.20+.22*r.randf())
					if f > .80 or x.id == "sombrero": dis = r.randf()*TAU
					var t := b+log(d/.05)*serre*.55+dis*(1.25-d*.5); p = Vector3(cos(t)*d, r.randfn()*.010*(1.3-d), sin(t)*d)
					var jeune := clampf(1.0-absf(dis)*4.0, 0, 1); k = x.c1.lerp(x.c2, clampf(d*1.5+jeune*.4,0,1))*r.randf_range(.3,1.1); s = .0042
					if f < .20 and jeune > .3: k = Color(1.0,.25,.42)*.8; s = .007
					elif f < .30: s = .045; k *= .035
			"irreguliere":
				var d := absf(r.randfn())*.33; p = Vector3(r.randfn(),r.randfn()*.4,r.randfn()).normalized()*d; if f < .3: p = Vector3(r.randfn()*.35,r.randfn()*.05,r.randfn()*.09)
				k = x.c1.lerp(x.c2,r.randf())*r.randf_range(.10,.4); if f > .97: k = Color(1,.35,.5)*.6; s = .007
				else: s = .006
			"globulaire":
				var d := .11*pow(1.0/maxf(1e-3,pow(r.randf_range(.02,1.0),.72))-1.0,.8); p = Vector3(r.randfn(),r.randfn(),r.randfn()).normalized()*minf(d,1.0); k = x.c1.lerp(x.c2,r.randf())*r.randf_range(.2,.9); s = .003
			_:
				p = Vector3(r.randfn(),r.randfn(),r.randfn())*.32; var am := x.style == "amas"; var e := pow(r.randf(),5.0 if am else 7.0); k = x.c1.lerp(Color.WHITE,.3 if am else .6)*((.9 if am else .25)+e*2.2); s = (.007 if am else .004)+e*(.035 if am else .03)
		v.append(p); u.append(Vector2(s,0)); k.a = 1; c.append(k)
	return maille(v,u,PackedInt32Array(),Mesh.PRIMITIVE_POINTS,c)

func engin(x: Astre) -> void:
	var eclaire := func(c: Color, met: float) -> StandardMaterial3D:
		var m := StandardMaterial3D.new(); m.albedo_color=c; m.metallic=met; m.roughness=.42; return m
	var blanc: Material = eclaire.call(Color(.82,.83,.85),.35); var gris: Material = eclaire.call(Color(.45,.46,.5),.6); var solaire: Material = eclaire.call(Color(.10,.13,.36),.55); var dore: Material = eclaire.call(Color(.9,.62,.18),.85)
	var boite := func(p: Vector3, t: Vector3, m: Material, rot := Vector3.ZERO) -> void:
		var b := BoxMesh.new(); b.size=t; var n := mi(b,m,x.noeud); n.position=p; n.rotation=rot
	var cyl := func(p: Vector3, r: float, h: float, m: Material, rot := Vector3.ZERO, cotes := 32) -> void:
		var b := CylinderMesh.new(); b.top_radius=r; b.bottom_radius=r; b.height=h; b.radial_segments=cotes; var n := mi(b,m,x.noeud); n.position=p; n.rotation=rot
	match x.id:
		"iss":
			boite.call(Vector3.ZERO, Vector3(1.9,.07,.07), gris)
			for s in [-1,1]:
				for k in [.58,.88]:
					for z in [-1,1]:
						for d in [-.055,.055]: boite.call(Vector3(s*k+d,0,z*.36),Vector3(.09,.006,.6),solaire)
						boite.call(Vector3(s*k,0,z*.36),Vector3(.012,.012,.62),dore)
				for z in [.16,.24]: boite.call(Vector3(s*.27,-.02,z),Vector3(.12,.006,.16),blanc)
			for i in 6: cyl.call(Vector3(0,-.07,-.42+i*.16),.04,.15,blanc,Vector3(PI/2,0,0))
			for s in [-1,1]: cyl.call(Vector3(s*.12,-.07,-.36),.042,.18,blanc,Vector3(0,0,PI/2))
			cyl.call(Vector3(0,-.13,-.1),.03,.08,gris)
		"hubble":
			cyl.call(Vector3(0,.35,0),.18,.9,blanc); cyl.call(Vector3(0,-.38,0),.25,.56,blanc); cyl.call(Vector3(0,.81,0),.165,.02,eclaire.call(Color(.02,.02,.03),0.0))
			boite.call(Vector3(.12,.92,0),Vector3(.3,.012,.32),blanc,Vector3(0,0,1.0))
			for s in [-1,1]: boite.call(Vector3(s*.52,0,0),Vector3(.32,.9,.01),solaire); boite.call(Vector3(s*.27,0,0),Vector3(.2,.02,.02),gris)
		"voyager1", "voyager2":
			cyl.call(Vector3(0,0,.02),.12,.09,gris,Vector3(PI/2,0,0),10)
			var ant := CylinderMesh.new(); ant.top_radius=.30; ant.bottom_radius=.06; ant.height=.12; ant.cap_top=false; var na := mi(ant,blanc,x.noeud); na.position=Vector3(0,0,.14); na.rotation=Vector3(PI/2,0,0)
			na.material_override = na.material_override.duplicate(); na.material_override.cull_mode = BaseMaterial3D.CULL_DISABLED
			cyl.call(Vector3(0,0,.27),.035,.03,gris,Vector3(PI/2,0,0)); cyl.call(Vector3(.121,0,.02),.035,.004,dore,Vector3(0,0,PI/2))
			for t in 3: boite.call(Vector3(cos(t*TAU/3)*.07,sin(t*TAU/3)*.07,.21),Vector3(.006,.006,.13),gris)
			boite.call(Vector3(.52,0,0),Vector3(.85,.012,.012),gris); boite.call(Vector3(-.32,.02,0),Vector3(.5,.02,.02),gris); boite.call(Vector3(-.56,.03,.02),Vector3(.10,.10,.09),blanc)
			for k in 3: cyl.call(Vector3(.0,-.22-k*.075,-.02),.028,.068,gris)
			boite.call(Vector3(0,-.14,0),Vector3(.012,.2,.012),gris)
		"jwst":
			for i in 5: boite.call(Vector3(0,-.18-i*.022,0),Vector3(1.0-i*.03,.004,1.75-i*.04),eclaire.call(Color(.75,.62,.72),.7))
			for q in range(-2,3):
				for r2 in range(-2,3):
					if absi(q+r2) > 2 or (q == 0 and r2 == 0): continue
					cyl.call(Vector3((q+r2*.5)*.138,.2+r2*.12,0),.077,.018,dore,Vector3(PI/2,0,0),6)
			for t in 3: boite.call(Vector3(cos(t*TAU/3+PI/2)*.13,.2+sin(t*TAU/3+PI/2)*.13,.25),Vector3(.008,.008,.52),gris,Vector3(sin(t*TAU/3+PI/2)*.45,-cos(t*TAU/3+PI/2)*.45,0))
			cyl.call(Vector3(0,.2,.5),.03,.012,dore,Vector3(PI/2,0,0)); boite.call(Vector3(0,-.34,0),Vector3(.2,.12,.2),gris)

func faire_orbite(x: Astre) -> void:
	var v := PackedVector3Array(); var u := PackedVector2Array(); var n := 720; var q: Array
	x.orbite_ech = x.elem[0]*UA if x.elem.size() > 0 else x.a
	for i in n+1:
		if x.elem.size() > 0: q = kepler_e(x.elem, TAU*i/n)
		else: q = lune_pos(x, TAU*i/n)
		v.append(Vector3(q[0]/x.orbite_ech, q[1]/x.orbite_ech, q[2]/x.orbite_ech)); u.append(Vector2(1,0))
	var c := x.c2.lerp(Color(.35,.55,1.0), .55); x.orbite = mi(maille(v,u,PackedInt32Array(),Mesh.PRIMITIVE_LINE_STRIP), mat("orbite", {"couleur":c}), self)

func kepler_e(e: Array, ec: float) -> Array:
	var w := deg_to_rad(e[4]-e[5]); var o := deg_to_rad(e[5]); var i := deg_to_rad(e[2]); var a: float = e[0]*UA
	var px: float = a*(cos(ec)-e[1]); var py: float = a*sqrt(1.0-e[1]*e[1])*sin(ec)
	var x: float = (cos(w)*cos(o)-sin(w)*sin(o)*cos(i))*px+(-sin(w)*cos(o)-cos(w)*sin(o)*cos(i))*py
	var y: float = (cos(w)*sin(o)+sin(w)*cos(o)*cos(i))*px+(-sin(w)*sin(o)+cos(w)*cos(o)*cos(i))*py
	var z: float = sin(w)*sin(i)*px+cos(w)*sin(i)*py
	return [x, z, -y]

func kepler(e: Array) -> Array:
	var m := deg_to_rad(fposmod(e[3]+e[6]*(jd-2451545.0)/36525.0-e[4], 360.0)); var ec: float = m if e[1] < .8 else PI
	for k in 60:
		var d: float = (ec-e[1]*sin(ec)-m)/(1.0-e[1]*cos(ec)); ec -= d
		if absf(d) < 1e-11: break
	return kepler_e(e, ec)

## Principaux termes de la theorie de la Lune (Meeus, ELP) : D, M, M', F, longitude, distance ; puis latitude.
const LUNE_L := [[0,0,1,0,6288774,-20905355],[2,0,-1,0,1274027,-3699111],[2,0,0,0,658314,-2955968],[0,0,2,0,213618,-569925],[0,1,0,0,-185116,48888],[0,0,0,2,-114332,-3149],[2,0,-2,0,58793,246158],[2,-1,-1,0,57066,-152138],[2,0,1,0,53322,-170733],[2,-1,0,0,45758,-204586],[0,1,-1,0,-40923,-129620],[1,0,0,0,-34720,108743],[0,1,1,0,-30383,104755],[2,0,0,-2,15327,10321],[0,0,1,2,-12528,0],[0,0,1,-2,10980,79661],[4,0,-1,0,10675,-34782],[0,0,3,0,10034,-23210],[4,0,-2,0,8548,-21636],[2,1,-1,0,-7888,24208],[2,1,0,0,-6766,30824],[1,0,-1,0,-5163,-8379],[1,1,0,0,4987,-16675],[2,-1,1,0,4036,-12831],[2,0,2,0,3994,-10445],[4,0,0,0,3861,-11650],[2,0,-3,0,3665,14403],[0,1,-2,0,-2689,-7003],[2,0,-1,2,-2602,0],[2,-1,-2,0,2390,10056],[1,0,1,0,-2348,6322],[2,-2,0,0,2236,-9884],[0,1,2,0,-2120,5751],[0,2,0,0,-2069,0],[2,-2,-1,0,2048,-4950],[2,0,1,-2,-1773,4130],[2,0,0,2,-1595,0],[4,-1,-1,0,1215,-3958],[0,0,2,2,-1110,0],[3,0,-1,0,-892,3258],[2,1,1,0,-810,2616],[4,-1,-2,0,759,-1897],[0,2,-1,0,-713,-2117],[2,2,-1,0,-700,2354]]
const LUNE_B := [[0,0,0,1,5128122],[0,0,1,1,280602],[0,0,1,-1,277693],[2,0,0,-1,173237],[2,0,-1,1,55413],[2,0,-1,-1,46271],[2,0,0,1,32573],[0,0,2,1,17198],[2,0,1,-1,9266],[0,0,2,-1,8822],[2,-1,0,-1,8216],[2,0,-2,-1,4324],[2,0,1,1,4200],[2,1,0,-1,-3359],[2,-1,-1,1,2463],[2,-1,0,1,2211],[2,-1,-1,-1,2065],[0,1,-1,-1,-1870],[4,0,-1,-1,1828],[0,1,0,1,-1794],[0,0,0,3,-1749],[0,1,-1,1,-1565],[1,0,0,1,-1491],[0,1,1,1,-1475],[0,1,1,-1,-1410],[0,1,0,-1,-1344],[1,0,0,-1,-1335],[0,0,3,1,1107],[4,0,0,-1,1021]]

## Avance du temps des ephemerides sur l'heure universelle, en jours.
func delta_t() -> float:
	var y := 2000.0+(jd-2451545.0)/365.25; return (64.0+clampf((y-2000.0)*.21, -8.0, 5.0)+maxf(0.0, y-2026.0)*.4)/86400.0

## Position de la Lune par rapport a la Terre, en km, repere ecliptique J2000.
func lune_calcul(d: float) -> Array:
	var t := d/36525.0; var lp := deg_to_rad(fposmod(218.3164477+481267.88123421*t-.0015786*t*t, 360.0)); var dd := deg_to_rad(fposmod(297.8501921+445267.1114034*t-.0018819*t*t, 360.0)); var m := deg_to_rad(fposmod(357.5291092+35999.0502909*t-.0001536*t*t, 360.0)); var mp := deg_to_rad(fposmod(134.9633964+477198.8675055*t+.0087414*t*t, 360.0)); var ff := deg_to_rad(fposmod(93.2720950+483202.0175233*t-.0036539*t*t, 360.0))
	var a1 := deg_to_rad(119.75+131.849*t); var a2 := deg_to_rad(fposmod(53.09+479264.290*t, 360.0)); var a3 := deg_to_rad(fposmod(313.45+481266.484*t, 360.0)); var e := 1.0-.002516*t
	var l := 3958.0*sin(a1)+1962.0*sin(lp-ff)+318.0*sin(a2); var r := 385000560.0; var b := -2235.0*sin(lp)+382.0*sin(a3)+175.0*sin(a1-ff)+175.0*sin(a1+ff)+127.0*sin(lp-mp)-115.0*sin(lp+mp)
	for q in LUNE_L: var g: float = q[0]*dd+q[1]*m+q[2]*mp+q[3]*ff; var k := pow(e, absi(q[1])); l += q[4]*k*sin(g); r += q[5]*k*cos(g)
	for q in LUNE_B: b += q[4]*pow(e, absi(q[1]))*sin(q[0]*dd+q[1]*m+q[2]*mp+q[3]*ff)
	var lo := lp+deg_to_rad(l*1e-6-1.3969713*t-.0003086*t*t); var la := deg_to_rad(b*1e-6-.01294668*t*sin(lo)); r *= .001
	return [r*cos(la)*cos(lo), r*sin(la), -r*cos(la)*sin(lo), lp+deg_to_rad(l*1e-6), la, r]
var lune := [0.0,0.0,0.0]

## Part du diametre de la Lune plongee dans l'ombre de la Terre (depasse 1 au coeur d'une eclipse totale).
func part_ombre() -> float:
	var t: Astre = par_id["terre"]; var ds := sqrt(t.lx*t.lx+t.ly*t.ly+t.lz*t.lz); var p: float = (lune[0]*t.lx+lune[1]*t.ly+lune[2]*t.lz)/ds
	if p <= 0.0: return 0.0
	return maxf(0.0, (6371.0*1.0115-p*(695700.0-6371.0)/ds+1737.4-sqrt(maxf(0.0, lune[0]*lune[0]+lune[1]*lune[1]+lune[2]*lune[2]-p*p)))/3474.8)

## Position de la Terre autour du Soleil, en km (Meeus, avec les perturbations de Venus, de Jupiter et de la Lune), J2000.
func terre_calcul(d: float) -> Array:
	var t := (d+36525.0)/36525.0; var tj := d/36525.0; var m := deg_to_rad(fposmod(358.47583+35999.04975*t-.00015*t*t, 360.0)); var e := .01675104-.0000418*t-.000000126*t*t
	var c := (1.919460-.004789*t-.000014*t*t)*sin(m)+(.020094-.0001*t)*sin(2.0*m)+.000293*sin(3.0*m); var l := 279.69668+36000.76892*t+.0003025*t*t+c
	l += .00134*cos(deg_to_rad(fposmod(153.23+22518.7541*t,360)))+.00154*cos(deg_to_rad(fposmod(216.57+45037.5082*t,360)))+.002*cos(deg_to_rad(fposmod(312.69+32964.3577*t,360)))+.00179*sin(deg_to_rad(fposmod(350.74+445267.1142*t-.00144*t*t,360)))+.00178*sin(deg_to_rad(231.19+20.2*t))
	var r := 1.0000002*(1.0-e*e)/(1.0+e*cos(m+deg_to_rad(c)))*UA; var lo := deg_to_rad(fposmod(l-1.3969713*tj-.0003086*tj*tj, 360.0)); var la := deg_to_rad(-.01294668*tj)*sin(lo)
	return [-r*cos(la)*cos(lo), -r*sin(la), r*cos(la)*sin(lo)]

func lune_pos(x: Astre, t: float) -> Array:
	var p := x.pole; var i := p.cross(Vector3(0,0,1)); if i.length() < .1: i = p.cross(Vector3(1,0,0))
	i = i.normalized(); var j := p.cross(i); var c := cos(t)*x.a; var s := sin(t)*x.a
	return [i.x*c+j.x*s, i.y*c+j.y*s, i.z*c+j.z*s]

func actualiser_positions() -> void:
	var d := jd-2451545.0
	for x in astres:
		if x.elem.size() > 0:
			if x.id == "terre":
				lune = lune_calcul(d+delta_t()); var q := terre_calcul(d+delta_t()-.00577); x.lx=q[0]; x.ly=q[1]; x.lz=q[2]; continue
			var q := kepler(x.elem); x.lx=q[0]; x.ly=q[1]; x.lz=q[2]
		elif x.id == "lune":
			x.lx = x.parent.lx+lune[0]; x.ly = x.parent.ly+lune[1]; x.lz = x.parent.lz+lune[2]
		elif SONDES.has(x.id):
			var q: Array = SONDES[x.id]; var v := ecl(q[0], q[1]); var r: float = (q[2]+q[3]*(jd-2460676.5)/365.25)*UA
			x.lx = float(v.x)*r; x.ly = float(v.y)*r; x.lz = float(v.z)*r; x.base = Basis.looking_at(v, Vector3.UP)
		elif x.id == "jwst":
			var k := 1.0+1.5e6/sqrt(x.parent.lx*x.parent.lx+x.parent.ly*x.parent.ly+x.parent.lz*x.parent.lz); x.lx=x.parent.lx*k; x.ly=x.parent.ly*k+2.5e5; x.lz=x.parent.lz*k
		elif x.a > 0.0:
			var l0: float = {"io":106.077-203.488956*8545.0,"europe":175.732-101.374725*8545.0,"ganymede":120.559-50.317609*8545.0,"callisto":84.445-21.571071*8545.0}.get(x.id, x.phase)
			if l0 < 0.0: l0 = fposmod(l0+2.0*8545.0*360.0/x.periode, 360.0)
			var q := lune_pos(x, deg_to_rad(fposmod(l0+360.0*d/x.periode, 360.0))); x.lx=x.parent.lx+q[0]; x.ly=x.parent.ly+q[1]; x.lz=x.parent.lz+q[2]

## Vecteur (km) de l'astre b vers l'astre x.
static func ecart(x: Astre, b: Astre) -> Array:
	return [(x.sx-b.sx)+(x.lx-b.lx), (x.sy-b.sy)+(x.ly-b.ly), (x.sz-b.sz)+(x.lz-b.lz)]

## Vrai si le foyer (ou la planete du foyer) masque cette direction.
var ecrans: Array = []
func cache(p: Vector3, x: Astre) -> bool:
	var d := p.normalized()
	for q in ecrans:
		if q[2] != x and p.length() > q[3] and d.dot(q[0]) > q[1]: return true
	return false

func soleil_de(x: Astre) -> Astre:
	var p := x
	while p.parent: p = p.parent
	return p

func orienter(x: Astre) -> Basis:
	if x.id == "terre": # angle de rotation de la Terre et precession de son axe
		var t := (jd-2451545.0)/36525.0; var p := ecl(-.641*t, 90.0-.557*t); var ox := ecl(0,0); ox = (ox-p*ox.dot(p)).normalized().rotated(p, deg_to_rad(fposmod(280.46061838+360.98561229*(jd-2451545.0), 360.0))); return Basis(ox, p, ox.cross(p))
	if POLES.has(x.id):
		var w: Array = POLES[x.id]; var nd := ecl(w[0]+90.0, 0.0); var px := nd.rotated(x.pole, deg_to_rad(fposmod(w[2]+w[3]*(jd-2451545.0), 360.0))); return Basis(px, x.pole, px.cross(x.pole))
	if x.a > 0.0 and x.parent:
		var v := Vector3(x.parent.lx-x.lx, x.parent.ly-x.ly, x.parent.lz-x.lz).normalized(); var px := (v-x.pole*v.dot(x.pole)).normalized(); return Basis(px, x.pole, px.cross(x.pole))
	if x.style in ["roche","glace","gaz"]: return Basis(Vector3.UP, deg_to_rad(fposmod(jd*2.4*360.0, 360.0)))
	return x.base

## cx, cy, cz : position de la camera relative au foyer, en km.
func afficher(cx: float, cy: float, cz: float, zoom_ciel: bool) -> void:
	ecrans.clear()
	for x in ([foyer, foyer.parent] if foyer.parent else [foyer]):
		if vitre and x == foyer: continue
		if x.style in ["iss","hubble","jwst","voyager","nebuleuse","anneau","amas","globulaire","spirale","irreguliere"]: continue
		var e := ecart(x, foyer); var vx: float = e[0]-cx; var vy: float = e[1]-cy; var vz: float = e[2]-cz; var l := maxf(sqrt(vx*vx+vy*vy+vz*vz), 1e-9); var s := minf(x.rayon/l, .9999); ecrans.append([Vector3(vx/l, vy/l, vz/l), sqrt(1.0-s*s), x, comprime(l*ech)])
	for x in astres:
		var e := ecart(x, foyer); var rx: float = e[0]-cx; var ry: float = e[1]-cy; var rz: float = e[2]-cz
		var dk := sqrt(rx*rx+ry*ry+rz*rz); x.dist = dk; x.angle = x.rayon/maxf(dk, x.rayon*.05)
		var dw := dk*ech; var k := comprime(dw)/maxf(dw, 1e-9)*ech
		var pos := Vector3(rx*k, ry*k, rz*k); var loin := dk > .3*AL
		var vis := x.angle > .00035
		if x.solaire and not loin and x.elem.size() > 0 and x.rayon > 200.0: vis = true
		if x.id == "voielactee": vis = dk > 45000.0*AL
		elif x.style in ["spirale","irreguliere","nebuleuse","anneau","globulaire","amas"]: vis = x.angle > .004
		if au_sol: vis = vis and x.id in A_L_OEIL or (vis and not x.solaire and x.style != "etoile")
		if monde: vis = x != foyer and (x.angle > .0002 or x.id in A_L_OEIL or x.id == "terre" or x.parent == foyer.parent) if x.solaire and x.style != "etoile" else x.id == "soleil" or not x.solaire and vis and x.style != "etoile"
		if jour and not x.solaire: vis = false
		if eclipse_sol and x.id in ["soleil","lune"]: vis = false
		x.noeud.visible = vis
		if vis and x.style in ["nebuleuse","anneau"]: x.mats[0].set_shader_parameter("force", smoothstep(-.1,.35,x.angle))
		if vis:
			var s := x.rayon*k
			if x.solaire and x.style != "etoile" and x.elem.size() > 0: s = maxf(s, pos.length()*.0009)
			var b := orienter(x); x.noeud.transform = Transform3D(b.scaled_local(Vector3.ONE*s), pos)
			if x.mats.size() > 0:
				var h := soleil_de(x); var sd := Vector3((h.lx-x.lx), (h.ly-x.ly), (h.lz-x.lz)).normalized() if h != x else Vector3.RIGHT
				for m in x.mats: m.set_shader_parameter("soleil", sd); m.set_shader_parameter("soleil_loc", b.inverse()*sd); m.set_shader_parameter("temps", temps); m.set_shader_parameter("eclat", .5 if au_sol and not monde else 1.0); m.set_shader_parameter("appoint", appoint if x == foyer else 0.0)
				if OMBRES.has(x.id):
					var o := PackedVector4Array(); var bi := b.inverse(); var ds := sqrt(pow(h.lx-x.lx,2)+pow(h.ly-x.ly,2)+pow(h.lz-x.lz,2))
					for k2 in 4:
						if k2 < OMBRES[x.id].size(): var y: Astre = par_id[OMBRES[x.id][k2]]; var g := bi*Vector3((y.lx-x.lx)/x.rayon, (y.ly-x.ly)/x.rayon, (y.lz-x.lz)/x.rayon); o.append(Vector4(g.x, g.y, g.z, y.rayon/x.rayon*(1.012 if y.id == "terre" else 1.0)))
						else: o.append(Vector4.ZERO)
					x.mats[0].set_shader_parameter("omb", o); x.mats[0].set_shader_parameter("soleil_d", ds/x.rayon); x.mats[0].set_shader_parameter("soleil_a", h.rayon/ds); x.mats[0].set_shader_parameter("cuivre", lerpf(.16, 1.0, smoothstep(.80, 1.02, part_ombre())) if x.id == "lune" else 0.0)
					if x.id == "lune" and au_sol and part_ombre() > .001: x.mats[0].set_shader_parameter("eclat", .9)
				if x.style == "comete": x.noeud.get_node("queue").global_transform = Transform3D(Basis(-sd, sd.cross(Vector3.UP).cross(sd).normalized()*-1.0, sd.cross(Vector3.UP).normalized()).scaled_local(Vector3.ONE*s*1.0), pos)
		if x.orbite:
			var pe := ecart(x.parent, foyer); var ds := sqrt(pow(pe[0]-cx,2)+pow(pe[1]-cy,2)+pow(pe[2]-cz,2)); var r := ds/x.orbite_ech
			x.orbite.visible = voir_orbites and r < 90.0 and r > .02 and not zoom_ciel and not au_sol and x.style != "iss" and x.style != "hubble"
			if x.orbite.visible:
				var mo: ShaderMaterial = x.orbite.material_override; mo.set_shader_parameter("decal", Vector3((pe[0]-cx)*ech, (pe[1]-cy)*ech, (pe[2]-cz)*ech)); mo.set_shader_parameter("ech", x.orbite_ech*ech); mo.set_shader_parameter("force", .30*smoothstep(90.0, 30.0, r)*(1.0 if x.a > 0.0 or r > 3.0 else (.35 if foyer.id != "soleil" else .7)))
		var nomme := voir_noms and x != foyer and not cache(pos, x)
		if nomme:
			if x.style == "etoile": nomme = dk < 700.0*AL and dk > .02*AL and not zoom_ciel if x.id != "soleil" else dk < 200.0*AL
			elif x.elem.size() > 0: nomme = not loin and (x.rayon > 2000.0 or dk < 2.0*UA or x.id == "pluton")
			elif x.a > 0.0: nomme = dk < x.a*14.0 and dk > x.rayon*3.0
			else: nomme = x.angle > .012 and x.angle < 1.0 and x.id != "voielactee"
		if au_sol and (x.solaire and x.id not in A_L_OEIL and not (monde and (x.id == "terre" or x.angle > .0012)) or x.cat == "Exoplanètes" or not vitre and pos.normalized().dot(zenith) < .01 or eclipse_sol and x.id in ["soleil","lune"] or x.id == "lune" and part_ombre() > .001): nomme = false
		x.label.visible = nomme; x.label.position = pos
	var sl: Astre = par_id["soleil"]; var es := ecart(sl, foyer); var ds0 := Vector3(es[0]-cx, es[1]-cy, es[2]-cz)
	for q in anneaux_pts:
		var r: float = ds0.length()/q[2]; q[0].visible = foyer.solaire and not au_sol and not zoom_ciel and r < 40.0
		if q[0].visible: q[1].set_shader_parameter("decal", ds0*ech); q[1].set_shader_parameter("ech", q[2]*ech); q[1].set_shader_parameter("force", .85*smoothstep(40.0, 9.0, r)*minf(1.0, 3.0/maxf(r,.1))*smoothstep(.0, 1.5, absf(ds0.y)/q[2]*4.0+maxf(0.0, r-1.1)*3.0)); q[1].set_shader_parameter("taille", clampf(get_viewport().get_visible_rect().size.y/1080.0, 1.0, 2.0))
	var cam := Vector3(cx, cy, cz)/foyer.rayon; var proche := cam.length()
	for k in lieux:
		var l: Dictionary = lieux[k]; var ok: bool = voir_noms and l.astre == foyer and not au_sol and not zoom_ciel and proche < 7.0
		if ok:
			var p: Vector3 = orienter(foyer)*(l.loc*foyer.forme); ok = p.normalized().dot((cam-p).normalized()) > .12
			l.label.position = (p*1.002-cam)*foyer.rayon*ech
		l.label.visible = ok
