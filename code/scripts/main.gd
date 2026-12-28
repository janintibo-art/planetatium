extends Node3D
## Navigation : orbite autour d'un astre, voyage, telescope vers les constellations.
var u := Univers.new()
var ciel := Ciel.new()
var rig := Node3D.new()
var cam: Camera3D
var ui: Interface
var vr: Node
var lampe := DirectionalLight3D.new()
var lacet := 0.6
var tangage := 0.25
var dist := 3.0        # en rayons de l'astre
var dist_v := 3.0
var quiet := 0.0
var constel := ""      # constellation observee
var ciel_mode := false
var sol := {}          # observateur pose sur Terre
var sols := {}
var mondes := {}
var carnet := {}       # ce que le joueur a deja vu
var bravos := 0        # bonnes reponses au quiz
var eclipses := {}
var eclipse := {}      # eclipse en cours
var vues := {}
var visites := {}
var tailles := {}
var az := 180.0
var haut := 25.0
var jd_retour := 0.0   # avance donnee a l'horloge pour attendre la nuit
var n_sol := Node3D.new()
var m_sol: ShaderMaterial
var m_dome: ShaderMaterial
var compar := {}       # comparaison des tailles en cours
var n_comp := Node3D.new()
var tang_but := NAN
var a_lire := false
var son := true
var musique := AudioStreamPlayer.new()
var souffle := AudioStreamPlayer.new()
var lieu := {}         # lieu remarquable suivi a la surface
var glisse := Vector2.ZERO # ecart qui se resorbe en arrivant
var ecart_u := Vector2.ZERO # ecart choisi par le joueur
var rot := Basis.IDENTITY
var fov := 50.0
var fov_v := 50.0
var vitesses := [0.0, 1.0, 600.0, 3600.0, 21600.0, 86400.0, 864000.0, 8640000.0]
var vit := 1
var voyage := {}
var visite: Array = []
var visite_t := 0.0
var touches := {}
var pince := 0.0
var captures: Array = []
var bouge := false
var gps := false        # le ciel suit le telephone
var bous := Boussole.new()
var cherche_ciel := "" # astre ou constellation vers lequel guider
var vise := Vector3.ZERO # sa direction vue depuis l'ecran
var qualite := 1.0

func _ready() -> void:
	var mobile := OS.has_feature("mobile") or "--leger" in OS.get_cmdline_user_args(); u.leger = mobile
	u.jd = Time.get_unix_time_from_system()/86400.0+2440587.5
	add_child(rig); add_child(u); u.construire(); add_child(ciel); ciel.construire(u)
	for l in u.lignes("sols"): var la := deg_to_rad(float(l[2])); var lo := deg_to_rad(float(l[3])); sols[l[0]] = {"id":l[0],"nom":l[1],"lat":la,"loc":Vector3(cos(la)*cos(lo),sin(la),-cos(la)*sin(lo)),"infos":l[4],"texte":l[5]}
	for l in u.lignes("mondes"):
		var la := deg_to_rad(float(l[3])); var lo := deg_to_rad(float(l[4]))
		mondes[l[0]] = {"id":l[0],"nom":l[1],"astre":l[2],"lat":la,"loc":Vector3(cos(la)*cos(lo),sin(la),-cos(la)*sin(lo)),"jour":float(l[5]),"soleil":float(l[6]),"soir":l[6].ends_with("s"),"matin":l[6].ends_with("m"),"cible":l[7],"c1":Color(l[8]),"c2":Color(l[9]),"haut":Color(l[10]),"bas":Color(l[11]),"halo":Color(l[12]),"air":float(l[13]),"relief":float(l[14]),"crat":float(l[15]),"infos":l[16],"texte":l[17]}
	for l in u.lignes("eclipses"): var la := atan(.993306*tan(deg_to_rad(float(l[5])))); var lo := deg_to_rad(float(l[6])); eclipses[l[0]] = {"id":l[0],"nom":l[1],"solaire":l[2] == "S","jd":Time.get_unix_time_from_datetime_string(l[3])/86400.0+2440587.5,"sol":{"id":l[0],"nom":l[4],"lat":la,"loc":Vector3(cos(la)*cos(lo),sin(la),-cos(la)*sin(lo)),"infos":"","texte":""},"infos":l[7],"texte":l[8]}
	for l in u.lignes("vues"): vues[l[0]] = {"nom":l[1],"astre":l[2],"dist":float(l[3]),"tang":deg_to_rad(float(l[4])),"infos":l[5],"texte":l[6]}
	for l in u.lignes("visites"): visites[l[0]] = {"nom":l[1],"etapes":l[2].split(",")}
	for l in u.lignes("tailles"): tailles[l[0]] = {"id":l[0],"nom":l[1],"astres":l[2].split(","),"texte":l[3]}
	lire_carnet(); preparer_sol(); preparer_son(); add_child(n_comp)
	lampe.light_energy = 1.5; lampe.shadow_enabled = false; add_child(lampe)
	ui = Interface.new(); ui.main = self
	var xr := XRServer.find_interface("OpenXR") if OS.has_feature("vr") else null
	if xr and xr.is_initialized() or "--vr-essai" in OS.get_cmdline_user_args():
		vr = load("res://scripts/vr.gd").new(); vr.main = self; add_child(vr); cam = vr.camera
	else:
		cam = Camera3D.new(); rig.add_child(cam); cam.current = true
		get_viewport().msaa_3d = Viewport.MSAA_2X if mobile else Viewport.MSAA_4X
		var cl := CanvasLayer.new(); add_child(cl); cl.add_child(ui)
	if vr: ciel.env.glow_enabled = false
	if mobile:
		get_viewport().scaling_3d_scale = 1.0 if vr else .8
		if not vr: var ec := DisplayServer.screen_get_size(); get_window().content_scale_factor = 1.55 if float(maxi(ec.x,ec.y))/mini(ec.x,ec.y) > 1.95 else 1.3; ui.menu.visible = false
	cam.near = .05; cam.far = 60000.0; cam.fov = fov
	u.foyer = u.par_id["terre"]; arriver(u.foyer); ui.montrer_astre(u.foyer)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--captures="): faire_captures(a.trim_prefix("--captures="))
		if a == "--cuisson": cuisson()
		if a == "--banc": banc()
		if a == "--telephone": get_window().content_scale_factor = 1.55
		if a == "--essais": essais()
		if a == "--fiches": essais_fiches()
		if a == "--tete" and vr: vr.essai_tete()

func preparer_sol() -> void:
	m_sol = Univers.mat("sol"); m_dome = Univers.mat("dome"); m_dome.render_priority = -5; add_child(n_sol); n_sol.visible = false
	u.mi(u.sphere, m_sol, n_sol).scale = Vector3.ONE*28.0; u.mi(u.sphere, m_dome, n_sol).scale = Vector3.ONE*29.0
	for k in 8:
		var t := Label3D.new(); t.text = ["Nord","NE","Est","SE","Sud","SO","Ouest","NO"][k]; t.billboard = BaseMaterial3D.BILLBOARD_ENABLED; t.fixed_size = true; t.no_depth_test = true; t.font_size = 44 if k%2 == 0 else 30; t.pixel_size = .00055; t.outline_size = 12
		t.modulate = Color(1.0,.82,.45); t.outline_modulate = Color(0,0,0,.8); t.render_priority = 6; t.position = Vector3(sin(k*PI/4),-.035,-cos(k*PI/4))*25.0; n_sol.add_child(t)

func preparer_son() -> void:
	var a: AudioStreamWAV = load("res://sons/ambiance.wav"); a.loop_mode = AudioStreamWAV.LOOP_FORWARD; a.loop_begin = 0; a.loop_end = int(a.get_length()*a.mix_rate)
	musique.stream = a; musique.volume_db = -15.0; add_child(musique); souffle.stream = load("res://sons/voyage.wav"); souffle.volume_db = -17.0; add_child(souffle)
	if DisplayServer.get_name() != "headless": musique.play()

func regler_son(v: bool) -> void:
	son = v; musique.stream_paused = not v
	if not v: souffle.stop(); ui.taire()

## Repere local de l'observateur : est, zenith, sud.
func repere_sol() -> Basis:
	var b := u.orienter(u.par_id[sol.get("astre", "terre")]); var z: Vector3 = (b*sol.loc).normalized(); var n := (b.y-z*b.y.dot(z)).normalized(); return Basis(n.cross(z), z, -n)

func dir_regard() -> Vector3:
	var a := deg_to_rad(az); var h := deg_to_rad(haut); return repere_sol()*Vector3(cos(h)*sin(a), sin(h), -cos(h)*cos(a))

func dir_vers(a: Array) -> Vector3: return Vector3(a[0],a[1],a[2])

var eclairage := 0.0 # 0 si l'astre regarde est eclaire de face, 2 s'il est a contre-jour
func hauteur_soleil(jd: float) -> float:
	var t := u.jd; u.jd = jd; u.actualiser_positions(); var d := dir_sol(u.par_id[sol.get("astre", "terre")]); var r := rad_to_deg(asin(clampf(d.dot(repere_sol().y),-1.0,1.0)))
	if u.monde and sol.has("cible") and sol.cible != "soleil": var x: Astre = u.par_id[sol.cible]; var f: Astre = u.par_id[sol.astre]; eclairage = 1.0+d.dot(Vector3(x.lx-f.lx,x.ly-f.ly,x.lz-f.lz).normalized())
	else: eclairage = 0.0
	u.jd = t; u.actualiser_positions(); return r

## Se poser au sol et attendre la nuit si le Soleil est leve.
func observer(id: String) -> void:
	var but: Dictionary = sols[id] if sols.has(id) else mondes[id]; var chez: String = but.get("astre", "terre")
	if not sol.is_empty() and sol.get("astre", "terre") != chez: quitter_sol()
	if sol.is_empty(): aller(chez, true)
	lieu = {}; regler_monde(but if mondes.has(id) else {})
	if mondes.has(id): se_poser(but); return
	sol = sols[id]; u.jd -= jd_retour; jd_retour = 0.0
	if hauteur_soleil(u.jd) > -12.0:
		for k in 288:
			if hauteur_soleil(u.jd+k/288.0) < -14.0: jd_retour = k/288.0; break
		u.jd += jd_retour
	u.actualiser_positions(); az = 180.0 if sol.lat > 0.0 else 0.0; haut = 24.0; fov_v = 62.0; constel = ""; n_sol.visible = true; u.au_sol = true; ciel.au_sol = true
	ui.montrer_sol(sol, jd_retour > 0.0); ui.fondu()
	if vr: vr.fondu()

## Couleurs du sol et du ciel de l'astre ou l'on se pose ; vide pour la Terre.
func regler_monde(m: Dictionary) -> void:
	u.monde = not m.is_empty()
	for x in [m_sol, m_dome]: x.set_shader_parameter("monde", u.monde); x.set_shader_parameter("air", m.get("air", 0.0))
	if m.is_empty(): return
	for k in [["c1","c1"],["c2","c2"],["brume","bas"],["relief","relief"],["crat","crat"]]: m_sol.set_shader_parameter(k[0], m[k[1]])
	m_sol.set_shader_parameter("graine", float(hash(m.id)%53)); m_sol.set_shader_parameter("simple", u.leger)
	m_dome.set_shader_parameter("c_haut", m.haut); m_dome.set_shader_parameter("c_bas", m.bas); m_dome.set_shader_parameter("c_halo", m.halo)

## Se poser sur un autre astre, a l'heure ou le Soleil eclaire bien le paysage.
func se_poser(m: Dictionary) -> void:
	sol = m; u.jd -= jd_retour; jd_retour = 0.0; var mieux := 1e9; var pas: float = m.jour*1.05/240.0; var av := hauteur_soleil(u.jd-pas)
	for k in 240:
		var h := hauteur_soleil(u.jd+k*pas); var e := absf(h-m.soleil)+30.0*eclairage+(200.0 if m.soir and h > av or m.matin and h < av else 0.0); av = h
		if e < mieux: mieux = e; jd_retour = k*pas
	u.jd += jd_retour; u.actualiser_positions(); constel = ""; n_sol.visible = true; u.au_sol = true; ciel.au_sol = true; fov_v = 76.0
	var x: Astre = u.par_id[m.cible]; var f: Astre = u.par_id[m.astre]; var d := (Vector3(x.lx-f.lx, x.ly-f.ly, x.lz-f.lz).normalized())*repere_sol(); az = fposmod(rad_to_deg(atan2(d.x,-d.z)), 360.0); haut = clampf(rad_to_deg(asin(d.y))-24.0, 5.0, 25.0)
	ui.montrer_monde(m); ui.fondu()
	if vr: vr.fondu()

func monde_de(id: String) -> String:
	for k in mondes: if mondes[k].astre == id: return k
	return ""

func lire_carnet() -> void:
	if not carnet_actif() or not FileAccess.file_exists(f_carnet): return
	var q = JSON.parse_string(FileAccess.get_file_as_string(f_carnet))
	if q is Dictionary and q.get("vus") is Array:
		for k in q.vus: carnet[str(k)] = true
		bravos = int(q.get("bravos", 0))

var f_carnet := "user://carnet.json"
var carnet_force := false
func carnet_actif() -> bool:
	return carnet_force or DisplayServer.get_name() != "headless" and OS.get_cmdline_user_args().is_empty()

func noter(id: String, reponse := false) -> void:
	if carnet.has(id) and not reponse: return
	var av := medailles()
	if reponse: bravos += 1
	else: carnet[id] = true
	var ap := medailles()
	for k in ap.size(): if ap[k][2] and not av[k][2]: ui.annoncer("Médaille gagnée : "+ap[k][0])
	if carnet_actif():
		var f := FileAccess.open(f_carnet, FileAccess.WRITE)
		if f: f.store_string(JSON.stringify({"vus":carnet.keys(),"bravos":bravos}))

func destinations() -> Array:
	return u.par_id.keys()+ciel.noms.keys()+u.lieux.keys()+sols.keys()+mondes.keys()+eclipses.keys()+vues.keys()+tailles.keys()

func vus(l: Array) -> int:
	var n := 0
	for k in l: if carnet.has(k): n += 1
	return n

## Nom, consigne, obtenue, avancement.
func medailles() -> Array:
	var r := []; var pl := ["soleil","mercure","venus","terre","mars","jupiter","saturne","uranus","neptune"]
	for q in [["Premiers pas","visite 5 destinations",vus(destinations()),5],["Système solaire","visite le Soleil et les huit planètes",vus(pl),9],["Bottes d'astronaute","pose-toi sur 3 autres mondes",vus(mondes.keys()),3],["Grand explorateur","pose-toi sur les 12 mondes",vus(mondes.keys()),mondes.size()],["Chasseur d'ombres","regarde 3 éclipses",vus(eclipses.keys()),3],["Berger des étoiles","trouve 20 constellations",vus(ciel.noms.keys()),20],["Incollable","donne 10 bonnes réponses au quiz",bravos,10],["Grand voyageur","visite 100 destinations",vus(destinations()),100],["Tout l'Univers","visite toutes les destinations",vus(destinations()),destinations().size()]]:
		r.append([q[0], q[1], q[2] >= q[3], "%d sur %d" % [mini(q[2],q[3]), q[3]]])
	return r

## Direction (repere du monde) et rayon apparent d'un astre, vus depuis le lieu d'observation.
func vu_du_sol(id: String) -> Array:
	var t: Astre = u.par_id["terre"]; var x: Astre = u.par_id[id]; var z := repere_sol().y*t.rayon
	var a: float = x.lx-t.lx-z.x; var b: float = x.ly-t.ly-z.y; var c: float = x.lz-t.lz-z.z; var l := sqrt(a*a+b*b+c*c); return [a/l, b/l, c/l, asin(x.rayon/l), l]

## Ecart au plein milieu de l'eclipse, et part cachee du Soleil ou de la Lune.
func mesurer(jd: float, solaire: bool) -> Dictionary:
	if jd > 0.0: u.jd = jd; u.actualiser_positions()
	var s := vu_du_sol("soleil"); var l := vu_du_sol("lune")
	if solaire:
		var d := 2.0*asin(minf(1.0, .5*sqrt(pow(s[0]-l[0],2)+pow(s[1]-l[1],2)+pow(s[2]-l[2],2)))); var a: float = s[3]; var b: float = l[3]; var c := 0.0
		if d <= absf(a-b): c = 1.0 if b >= a else (b*b)/(a*a)
		elif d < a+b:
			var x := acos(clampf((d*d+a*a-b*b)/(2.0*d*a),-1,1)); var y := acos(clampf((d*d+b*b-a*a)/(2.0*d*b),-1,1)); c = (a*a*(x-sin(x)*cos(x))+b*b*(y-sin(y)*cos(y)))/(PI*a*a)
		return {"ecart":d,"cache":c,"totale":d <= b-a,"anneau":d < a-b,"s":s,"l":l}
	var t: Astre = u.par_id["terre"]; var ds := sqrt(t.lx*t.lx+t.ly*t.ly+t.lz*t.lz); var m: Array = u.lune; var p: float = (m[0]*t.lx+m[1]*t.ly+m[2]*t.lz)/ds; var d := sqrt(maxf(0.0, m[0]*m[0]+m[1]*m[1]+m[2]*m[2]-p*p))
	var om := 6371.0*1.0115-p*(695700.0-6371.0)/ds; return {"ecart":d,"cache":clampf((om+1737.4-d)/3474.8,0.0,1.0) if p > 0.0 else 0.0,"totale":p > 0.0 and d < om-1737.4,"anneau":false,"s":s,"l":l}

## Instant du maximum vu du lieu : l'ecart n'a qu'un seul creux autour de la date donnee.
func maximum(e: Dictionary) -> float:
	var a: float = e.jd-.05; var b: float = e.jd+.05
	for k in 34:
		var c := a+(b-a)/3.0; var d := b-(b-a)/3.0
		if mesurer(c, e.solaire).ecart < mesurer(d, e.solaire).ecart: b = d
		else: a = c
	return (a+b)*.5

func voir_eclipse(id: String, espace := false) -> void:
	var e: Dictionary = eclipses[id]; var retour: float = eclipse.get("retour", u.jd-jd_retour)
	eclipse = {}; jd_retour = 0.0
	if sol.get("astre", "terre") != "terre": quitter_sol()
	if sol.is_empty(): aller("terre", true)
	regler_monde({}); lieu = {}; sol = e.sol
	if not e.has("jdm"): e.jdm = maximum(e)
	eclipse = {"id":id,"solaire":e.solaire,"jdm":e.jdm,"retour":retour,"auto":true,"libre":false,"espace":espace,"cache":0.0}
	vit = 1; voyage = {}; lieu = {}; constel = ""; visite = []; tang_but = NAN; u.jd = e.jdm; u.actualiser_positions()
	if espace:
		var d := repere_sol().y; sol = {}; n_sol.visible = false; u.au_sol = false; ciel.au_sol = false; u.eclipse_sol = false; u.foyer = u.par_id["terre" if e.solaire else "lune"]
		if e.solaire: d = (d+dir_sol(u.foyer)*.35).normalized()
		else: d = Vector3(-u.lune[0],-u.lune[1],-u.lune[2]).normalized(); d = (d+d.cross(Vector3.UP).normalized()*.35).normalized()
		lacet = atan2(d.x,d.z); tangage = asin(d.y); dist_v = 2.7 if e.solaire else 3.4; dist = dist_v; fov_v = 50.0; fov = 50.0
	else: n_sol.visible = true; u.au_sol = true; ciel.au_sol = true; u.eclipse_sol = e.solaire; fov = 45.0; fov_v = 5.5 if e.solaire else 3.5
	u.jd = e.jdm-duree_avant(); u.actualiser_positions(); ui.montrer_eclipse(e); ui.fondu()
	if vr: vr.fondu()

func duree_avant() -> float:
	return (80.0 if eclipse.espace else 40.0)/1440.0 if eclipse.solaire else 150.0/1440.0

## Vitesse automatique : rapide pendant l'approche, lente au moment fort.
func rythme() -> float:
	if eclipse.is_empty() or not eclipse.auto: return vitesses[vit]
	if vit != 1 or u.jd > eclipse.jdm+duree_avant()*1.1: eclipse.auto = false; return vitesses[vit]
	var m: float = absf(u.jd-eclipse.jdm)*1440.0
	if not eclipse.solaire: return lerpf(250.0, 700.0, smoothstep(30.0, 80.0, m))
	return 500.0 if eclipse.espace else lerpf(18.0, 110.0, smoothstep(3.0, 9.0, m))

func suivre_eclipse(dt: float) -> void:
	if eclipse.is_empty(): return
	if eclipse.espace: return
	var m := mesurer(-1.0, eclipse.solaire); eclipse.cache = m.cache; eclipse.totale = m.totale; eclipse.anneau = m.anneau; var b := repere_sol(); var s := Vector3(m.s[0],m.s[1],m.s[2])*b; var l := Vector3(m.l[0],m.l[1],m.l[2])*b
	if eclipse.solaire:
		m_dome.set_shader_parameter("ecl", true); m_dome.set_shader_parameter("sl", s); m_dome.set_shader_parameter("lu", l); m_dome.set_shader_parameter("rs", m.s[3]); m_dome.set_shader_parameter("rl", m.l[3]); m_dome.set_shader_parameter("lum", 1.0-m.cache); m_sol.set_shader_parameter("lum", 1.0-m.cache)
	if not eclipse.libre: var d := s if eclipse.solaire else l; az = fposmod(rad_to_deg(atan2(d.x,-d.z)), 360.0); haut = rad_to_deg(asin(d.y))

func quitter_eclipse() -> void:
	if eclipse.is_empty(): return
	var r: float = eclipse.retour; eclipse = {}; vit = 1; u.eclipse_sol = false; m_dome.set_shader_parameter("ecl", false); m_sol.set_shader_parameter("lum", 1.0); ui.finir_eclipse()
	quitter_sol(); u.jd = r; u.actualiser_positions(); arriver(u.foyer)

func quitter_sol() -> void:
	if sol.is_empty(): return
	if gps: gps = false; bous.arreter(); cherche_ciel = ""; cacher_terre(false); ui.montrer_gps(false)
	sol = {}; regler_monde({}); u.jd -= jd_retour; jd_retour = 0.0; n_sol.visible = false; u.au_sol = false; ciel.au_sol = false; constel = ""; fov_v = 50.0; u.actualiser_positions(); arriver(u.foyer); ui.fondu()

## Tourner la tete vers une direction du ciel ; faux si elle est sous l'horizon.
func pointer(d: Vector3) -> bool:
	var l := d.normalized()*repere_sol(); var h := rad_to_deg(asin(clampf(l.y,-1.0,1.0)))
	if h < 4.0: return false
	az = rad_to_deg(atan2(l.x,-l.z)); haut = h; return true

func comparer(id: String) -> void:
	quitter_sol(); fermer_compar(); voyage = {}; lieu = {}; ciel_mode = false; constel = ""; fov_v = 50.0; compar = {"id":id,"objets":[],"cx":0.0}; var l: PackedStringArray = tailles[id].astres; var g := 0.0
	for k in l: g = maxf(g, u.par_id[k].rayon)
	var px := 0.0; var pr := 0.0
	for i in l.size():
		var x: Astre = u.par_id[l[i]]; var r := x.rayon/g*1000.0; px += pr+r+.22*(pr+r)+4.0 if i > 0 else r; pr = r
		var n: Node3D = x.noeud.duplicate(); n.visible = true; var b := Basis(Vector3(1,0,0), .42 if x.id == "saturne" else .12)*Basis(Vector3.UP, 1.2+i); n.transform = Transform3D(b.scaled_local(Vector3.ONE*r), Vector3(px,0,0)); n_comp.add_child(n)
		var s := Vector3(-.45,.35,.82).normalized()
		for c in n.get_children():
			if c is MeshInstance3D and c.material_override is ShaderMaterial:
				var m: ShaderMaterial = c.material_override.duplicate(); c.material_override = m; m.set_shader_parameter("soleil", s); m.set_shader_parameter("soleil_loc", b.inverse()*s); m.set_shader_parameter("appoint", 0.0)
		var t := Label3D.new(); t.text = x.nom+"\n"+ui.nombre(x.rayon*2.0)+" km"; t.billboard = BaseMaterial3D.BILLBOARD_ENABLED; t.fixed_size = true; t.no_depth_test = true; t.font_size = 36; t.pixel_size = .00055; t.outline_size = 12; t.render_priority = 6; t.position = Vector3(px,-r*1.04,0); t.offset = Vector2(0,-56-(i%3)*92); n_comp.add_child(t)
		compar.objets.append([px, r, t])
	compar.larg = px+pr; compar.cx = compar.larg*.5; compar.z = compar.larg*.62/tan(deg_to_rad(25.0))/1.7; compar.zv = compar.z; u.visible = false; n_comp.visible = true; ui.montrer_taille(tailles[id]); ui.fondu()
	if vr: vr.fondu()

func fermer_compar() -> void:
	if compar.is_empty(): return
	compar = {}; u.visible = true; n_comp.visible = false
	for c in n_comp.get_children(): c.queue_free()

func afficher_compar(dt: float) -> void:
	var m := 2.0
	for o in compar.objets:
		var d := absf(compar.cx-o[0]); o[2].visible = o[1]/compar.z > .022
		if d < o[1]*1.1: m = maxf(m, sqrt(maxf(o[1]*o[1]*1.21-d*d, 0.0))+o[1]*.12)
	compar.zv = clampf(compar.zv, m, compar.larg*2.0); compar.z = maxf(lerpf(compar.z, compar.zv, 1.0-exp(-dt*6.0)), m); compar.cx = clampf(compar.cx, 0.0, compar.larg)
	rot = Basis.IDENTITY; rig.basis = rot; fov = lerpf(fov, 50.0, 1.0-exp(-dt*5.0)); n_comp.position = Vector3(-compar.cx, 0, -compar.z)
	if not vr: cam.fov = fov
	ciel.afficher(u,0,0,0,"",false,false); if ciel.li: ciel.li.visible = false
	ui.actualiser()

## Vue d'ensemble : un astre, vu de tres loin.
func voir_ensemble(id: String, instant := false) -> void:
	var v: Dictionary = vues[id]; var meme: bool = u.foyer.id == v.astre and voyage.is_empty() and sol.is_empty() and compar.is_empty() and not ciel_mode
	aller(v.astre, instant); dist_v = v.dist; tang_but = v.tang
	if not meme or instant: dist = dist_v; tangage = v.tang; tang_but = NAN
	if voyage.has("o1"): var o := decal(lacet, tangage); var r := dist*u.foyer.rayon; voyage.o1 = [o.x*r, o.y*r, o.z*r]
	ui.remplir_fiche(v.nom, "Vue d'ensemble", v.infos, v.texte)

func dir_sol(x: Astre) -> Vector3:
	var h := u.soleil_de(x)
	return Vector3(h.lx-x.lx, h.ly-x.ly, h.lz-x.lz).normalized() if h != x and h.style == "etoile" else Vector3(.3,.2,1).normalized()

func arriver(x: Astre) -> void:
	var s := dir_sol(x); lacet = atan2(s.x, s.z)+deg_to_rad(38.0); tangage = deg_to_rad(20.0 if x.id == "saturne" else 10.0)
	if x.style in ["spirale","irreguliere"]:
		var n := x.base.y*(1.0 if x.base.y.y >= 0 else -1.0); var q := ((n*.12+x.base.x*.99) if x.id == "sombrero" else (n*.62+x.base.x*.78)).normalized(); lacet = atan2(q.x,q.z); tangage = asin(q.y)
	elif x.style == "trounoir":
		var q := (x.base.z*.985+x.base.y*.17).normalized(); lacet = atan2(q.x,q.z); tangage = asin(q.y)
	elif x.style == "anneau":
		var q := (x.base.z*.95+x.base.x*.3).normalized(); lacet = atan2(q.x,q.z); tangage = asin(q.y)
	dist_v = x.vue(); dist = dist_v

func decal(l: float, t: float) -> Vector3:
	return Vector3(sin(l)*cos(t), sin(t), cos(l)*cos(t))

func regard(d: Vector3) -> Basis:
	return Basis.looking_at(d, Vector3.UP)

## Le ciel en face du telephone : position par GPS, direction par la boussole et le gyroscope.
func mode_gps(v: bool) -> void:
	if v == gps: return
	if not v: quitter_sol(); ui.montrer_astre(u.foyer); return
	visite = []; aller("terre", true); voyage = {}; bous.demarrer(); gps = true; cherche_ciel = ""; vit = 1; placer_gps()
	n_sol.visible = true; u.au_sol = true; ciel.au_sol = true; u.voir_noms = true; ciel.voir_lignes = true; ciel.secret = false; fov_v = 58.0; ui.montrer_gps(true); ui.fondu()

## Cacher la Terre : les etoiles sous nos pieds deviennent visibles, un trait marque l'horizon.
func cacher_terre(v: bool) -> void:
	u.vitre = v; ciel.vitre = v; m_sol.set_shader_parameter("vitre", v); ui.montrer_vitre(v)

func placer_gps() -> void:
	var la := deg_to_rad(bous.lat); var lo := deg_to_rad(bous.lon); sol = {"id":"gps","nom":"ta position","lat":la,"loc":Vector3(cos(la)*cos(lo),sin(la),-cos(la)*sin(lo)),"infos":"","texte":""}

func suivre_gps(dt: float) -> void:
	bous.suivre(dt)
	if captures.is_empty(): u.jd = Time.get_unix_time_from_system()/86400.0+2440587.5; u.actualiser_positions()
	placer_gps()

## Direction d'un astre ou d'une constellation, vue depuis le sol.
func dir_ciel(id: String) -> Vector3:
	if ciel.noms.has(id): return ciel.noms[id].dir
	var e := Univers.ecart(u.foyer, u.par_id[id]); var c := pos_cam(); var a: float = -e[0]-c[0]; var b: float = -e[1]-c[1]; var d: float = -e[2]-c[2]; var l := sqrt(a*a+b*b+d*d); return Vector3(a/l, b/l, d/l)

## Constellation dont le centre est le plus proche du milieu de l'ecran.
func en_face() -> String:
	var r := ""; var m := .90; var f := -rot.z
	for k in ciel.noms: var d: float = ciel.noms[k].dir.dot(f); if d > m: m = d; r = k
	return r

func aller(id: String, instant := false) -> void:
	if gps and (ciel.noms.has(id) or u.par_id.has(id) and id != "terre"):
		cherche_ciel = id; noter(id)
		if ciel.noms.has(id): ui.montrer_constellation(ciel.noms[id])
		else: ui.montrer_astre(u.par_id[id])
		return
	if gps: quitter_sol()
	if visites.has(id): lancer_visite(id); return
	if u.par_id.has(id) or ciel.noms.has(id) or u.lieux.has(id) or sols.has(id) or mondes.has(id) or eclipses.has(id) or vues.has(id) or tailles.has(id): noter(id)
	quitter_eclipse()
	if tailles.has(id): comparer(id); return
	fermer_compar()
	if eclipses.has(id): voir_eclipse(id); return
	if sols.has(id) or mondes.has(id): observer(id); return
	if vues.has(id): voir_ensemble(id, instant); return
	tang_but = NAN
	if ciel.noms.has(id): viser(id, instant); return
	if u.lieux.has(id): survoler(id, instant); return
	lieu = {}
	var x: Astre = u.par_id.get(id)
	if x == null: return
	if not sol.is_empty(): quitter_sol()
	var etait_ciel := ciel_mode; ciel_mode = false; constel = ""; fov_v = 50.0; var p := u.foyer; ui.montrer_astre(x)
	if x == p and voyage.is_empty():
		if etait_ciel: arriver(x)
		dist_v = x.vue(); return
	var c := pos_cam(); var r0 := rot; var ech0 := u.ech
	var e := Univers.ecart(p, x); var o0 := [e[0]+c[0], e[1]+c[1], e[2]+c[2]]
	u.foyer = x; arriver(x)
	if instant: voyage = {}; return
	var b := decal(lacet, tangage); var b1 := dist*x.rayon
	var dd := sqrt(e[0]*e[0]+e[1]*e[1]+e[2]*e[2])
	voyage = {"de":p, "o0":c, "r0":r0, "e0":ech0, "t":0.0, "d":clampf(3.0+log(maxf(1.0,dd/(b1+1.0)))/log(10.0)*.55, 3.0, 9.0), "o1":[b.x*b1,b.y*b1,b.z*b1], "abs":o0}
	if son and souffle.is_inside_tree() and DisplayServer.get_name() != "headless": souffle.pitch_scale = clampf(4.6/voyage.d, .55, 1.3); souffle.play()
	if vr: vr.fondu()

## Aller voir de pres un lieu et rester au-dessus pendant que l'astre tourne.
func survoler(id: String, instant := false) -> void:
	var l: Dictionary = u.lieux[id]; var x: Astre = l.astre; var sur_place := u.foyer == x and voyage.is_empty() and not ciel_mode
	if not sur_place: aller(x.id, instant)
	lieu = l; ecart_u = Vector2.ZERO; var c := cible_lieu(); glisse = Vector2(wrapf(lacet-c.x, -PI, PI), tangage-c.y) if sur_place and not instant else Vector2.ZERO
	dist_v = l.dist
	if not sur_place or instant: dist = dist_v
	suivre(0.0); ui.montrer_lieu(l)

func cible_lieu() -> Vector2:
	var d := u.dir_lieu(lieu); return Vector2(atan2(d.x, d.z), clampf(asin(clampf(d.y,-1.0,1.0)), -1.5, 1.5))

func suivre(dt: float) -> void:
	var c := cible_lieu(); glisse *= exp(-dt*1.8); lacet = c.x+glisse.x+ecart_u.x; tangage = clampf(c.y+glisse.y+ecart_u.y, -1.5, 1.5)
	if voyage.has("o1"): var o := decal(lacet, tangage); var r := dist*u.foyer.rayon; voyage.o1 = [o.x*r, o.y*r, o.z*r]

func viser(id: String, instant := false) -> void:
	if not sol.is_empty() and pointer(ciel.noms[id].dir):
		constel = id; ui.montrer_constellation(ciel.noms[id]); return
	aller("terre", instant or ciel_mode or u.foyer.id == "terre"); voyage = voyage if not voyage.is_empty() else {}
	constel = id; ciel_mode = true; var d: Vector3 = ciel.noms[id].dir; lacet = atan2(d.x, d.z); tangage = asin(d.y); fov_v = 42.0; dist_v = 3.0; dist = 3.0
	if voyage.has("o1"): var r := 3.0*u.foyer.rayon; voyage.o1 = [d.x*r,d.y*r,d.z*r]
	ui.montrer_constellation(ciel.noms[id]); if vr: vr.fondu()

func pos_cam() -> Array:
	if not sol.is_empty(): var z := repere_sol().y; var h := u.foyer.rayon; return [z.x*h, z.y*h, z.z*h]
	if voyage.is_empty():
		var o := decal(lacet, tangage); var r := dist*u.foyer.rayon; return [o.x*r, o.y*r, o.z*r]
	var w := voyage; var t: float = w.t/w.d; t = t*t*t*(t*(t*6.0-15.0)+10.0)
	var e := Univers.ecart(w.de, u.foyer); var a: Array = w.o0; var b: Array = w.o1
	var D := sqrt(e[0]*e[0]+e[1]*e[1]+e[2]*e[2]); var la := sqrt(a[0]*a[0]+a[1]*a[1]+a[2]*a[2]); var lb := sqrt(b[0]*b[0]+b[1]*b[1]+b[2]*b[2])
	if D < 4.0*(la+lb): return [lerpf(e[0]+a[0],b[0],t), lerpf(e[1]+a[1],b[1],t), lerpf(e[2]+a[2],b[2],t)]
	var v := Vector3(-e[0]/D, -e[1]/D, -e[2]/D) # du depart vers l'arrivee
	if t < .5:
		var q := t*2.0; var g := Vector3(a[0]/la,a[1]/la,a[2]/la); var h := g.slerp(v, smoothstep(0.0,.8,q)).normalized() if g.dot(v) > -.999 else g.lerp(v,q).normalized(); var l := la*pow(D*.5/la, q)
		return [e[0]+h.x*l, e[1]+h.y*l, e[2]+h.z*l]
	var q := (1.0-t)*2.0; var g := Vector3(b[0]/lb,b[1]/lb,b[2]/lb); var z := -v; var h := g.slerp(z, smoothstep(0.0,.8,q)).normalized() if g.dot(z) > -.999 else g.lerp(z,q).normalized(); var l := lb*pow(D*.5/lb, q)
	return [h.x*l, h.y*l, h.z*l]

func _process(dt: float) -> void:
	u.temps = fmod(u.temps+dt, 3600.0); u.jd += rythme()*dt/86400.0; u.actualiser_positions()
	if not compar.is_empty(): afficher_compar(dt); return
	if is_finite(tang_but):
		tangage = lerpf(tangage, tang_but, 1.0-exp(-dt*2.0))
		if absf(tangage-tang_but) < .002: tang_but = NAN
	dist_v = clampf(dist_v, u.foyer.vue_min(), (17000.0 if u.foyer.id == "soleil" else 400.0) if u.foyer.style != "spirale" else 12.0); dist = lerpf(dist, dist_v, 1.0-exp(-dt*(2.5 if not lieu.is_empty() or dist_v > 450.0 else 6.0))); fov = lerpf(fov, fov_v, 1.0-exp(-dt*5.0))
	if not lieu.is_empty(): suivre(dt)
	suivre_eclipse(dt)
	if gps: suivre_gps(dt)
	u.appoint = lerpf(u.appoint, 0.0 if lieu.is_empty() or lieu.id == "l_paris" else 1.0, 1.0-exp(-dt*2.0))
	if not visite.is_empty(): avancer_visite(dt)
	elif lieu.is_empty() and sol.is_empty() and quiet > 25.0 and voyage.is_empty() and not ciel_mode and captures.is_empty() and not vr: lacet += dt*.02
	quiet += dt
	var ref := 20.0/u.foyer.rayon
	if u.foyer.style in ["nebuleuse","anneau","amas","globulaire","spirale","irreguliere"]: ref = 60.0/u.foyer.rayon
	if not voyage.is_empty():
		voyage.t += dt
		if voyage.t >= voyage.d: voyage = {}
	var c := pos_cam(); var lc := maxf(sqrt(c[0]*c[0]+c[1]*c[1]+c[2]*c[2]), 1e-9); var but := Vector3(-c[0]/lc,-c[1]/lc,-c[2]/lc).normalized() # division en double : les galaxies depassent la simple precision
	if ciel_mode: but = decal(lacet, tangage)
	if not sol.is_empty():
		var b := repere_sol(); var z := b.y; u.zenith = z; ciel.zenith = z; n_sol.basis = b; u.ech = ref; rot = Basis.looking_at(dir_regard(), z)
		if gps:
			var q := bous.vue(); rot = b*q; az = fposmod(rad_to_deg(atan2(-q.z.x, q.z.z)), 360.0); haut = rad_to_deg(asin(clampf(-q.z.y,-1.0,1.0))); vise = Vector3.ZERO if cherche_ciel == "" else dir_ciel(cherche_ciel)*rot; constel = cherche_ciel if ciel.noms.has(cherche_ciel) else ""
		if vr: var a := deg_to_rad(az); rot = Basis.looking_at(b*Vector3(sin(a),0,-cos(a)), z)
		var s := dir_sol(u.foyer)*b if not gps else Vector3(0,-1,0); m_sol.set_shader_parameter("hs", s.y); m_sol.set_shader_parameter("sl", s); if u.monde: var hs2 := u.soleil_de(u.foyer); m_dome.set_shader_parameter("rs", hs2.rayon/maxf(1.0, sqrt(pow(hs2.lx-u.foyer.lx,2)+pow(hs2.ly-u.foyer.ly,2)+pow(hs2.lz-u.foyer.lz,2))));
		if not u.eclipse_sol: m_dome.set_shader_parameter("sl", s)
	elif voyage.is_empty(): u.ech = ref; rot = regard(but)
	else:
		var t: float = voyage.t/voyage.d; var s := smoothstep(0.0,1.0,t); u.ech = exp(lerpf(log(voyage.e0), log(ref), s))
		if ciel_mode: rot = Basis(Quaternion(voyage.r0).slerp(Quaternion(regard(but)), s))
		else: rot = regard(but) if vr else Basis(Quaternion(voyage.r0).slerp(Quaternion(regard(but)), smoothstep(0.0,.45,t)))
	rig.basis = rot
	if not vr: cam.fov = fov
	adapter_noms(); var pj := plein_jour(); u.jour = pj; var vn := u.voir_noms; if pj: u.voir_noms = false
	u.afficher(c[0],c[1],c[2],ciel_mode); u.voir_noms = vn; ciel.jour = pj; ciel.afficher(u,c[0],c[1],c[2],constel,ciel_mode or not sol.is_empty() and not u.monde,vn and not pj)
	var sd := dir_sol(u.foyer); lampe.basis = Basis.looking_at(-sd, Vector3(.01,1,.02).normalized()); ui.actualiser()

## Les noms gardent la meme taille a l'ecran quand on zoome avec le telescope.
var t_noms := 1.0
func adapter_noms() -> void:
	var t := 1.0 if vr else clampf(tan(deg_to_rad(fov*.5))/tan(deg_to_rad(25.0)), .01, 1.5)
	if absf(t/t_noms-1.0) < .01: return
	t_noms = t; var p := .00055*t
	for x in u.astres: x.label.pixel_size = p
	for k in ciel.noms: ciel.noms[k].label.pixel_size = p
	for c in n_sol.get_children(): if c is Label3D: c.pixel_size = p

## Vrai si la lumiere du jour efface les etoiles.
func plein_jour() -> bool:
	if gps: return false
	if u.monde and not sol.is_empty() and sol.air != .93 and sol.air != .96: return sol.air > .99
	return not sol.is_empty() and dir_sol(u.foyer).dot(repere_sol().y) > -.06 and (eclipse.is_empty() or not eclipse.solaire or eclipse.cache < .985)

func tourner(dx: float, dy: float) -> void:
	quiet = 0.0; tang_but = NAN
	if not compar.is_empty(): compar.cx -= dx*compar.z*.00095; return
	if not eclipse.is_empty(): eclipse.libre = true
	if gps: bous.recalage -= dx*.06*fov/50.0; return
	if not sol.is_empty(): var q := .085*fov/50.0; az = fposmod(az-dx*q, 360.0); haut = clampf(haut+dy*q, -25.0, 89.0); return
	var k := .005*(fov/50.0 if ciel_mode else clampf((dist-1.0)*.55,.03,1.0))
	if ciel_mode: lacet += dx*k; tangage += dy*k
	elif not lieu.is_empty(): ecart_u += Vector2(-dx*k, dy*k); ecart_u.y = clampf(ecart_u.y, -3.0, 3.0)
	else: lacet -= dx*k; tangage += dy*k
	tangage = clampf(tangage, -1.5, 1.5)

func zoomer(f: float) -> void:
	quiet = 0.0
	if not compar.is_empty(): compar.zv *= f; return
	if (ciel_mode or not sol.is_empty()) and not vr: fov_v = clampf(fov_v*f, 4.0 if eclipse.is_empty() else 1.0, 95.0)
	else:
		var m := u.foyer.vue_min(); var s := m*.97; dist_v = clampf(s+(dist_v-s)*f, m, 17000.0 if u.foyer.id == "soleil" else 400.0)

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		if e.pressed: touches[e.index] = e.position
		else: touches.erase(e.index)
		pince = 0.0
	elif e is InputEventScreenDrag:
		touches[e.index] = e.position
		if touches.size() == 1: tourner(e.relative.x, e.relative.y)
		elif touches.size() == 2:
			var v := touches.values(); var d: float = v[0].distance_to(v[1])
			if pince > 0.0 and d > 1.0: zoomer(pince/d)
			pince = d
	elif e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP: zoomer(.87)
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN: zoomer(1.15)
		elif e.button_index == MOUSE_BUTTON_LEFT and e.double_click: choisir(e.position)
	elif e is InputEventMouseMotion and touches.is_empty() and e.button_mask & (MOUSE_BUTTON_MASK_LEFT|MOUSE_BUTTON_MASK_RIGHT): tourner(e.relative.x, e.relative.y)
	elif e is InputEventMagnifyGesture: zoomer(1.0/e.factor)
	elif e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_F11: DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if DisplayServer.window_get_mode() >= DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)
			KEY_F12: photo("user://planetatium_%d.png" % int(Time.get_unix_time_from_system()))
			KEY_H: ui.basculer()
			KEY_O: u.voir_orbites = not u.voir_orbites
			KEY_N: u.voir_noms = not u.voir_noms
			KEY_C: ciel.voir_lignes = not ciel.voir_lignes
			KEY_SPACE: vit = 0 if vit > 0 else 1
			KEY_ESCAPE: ui.echap()

## Double-clic : partir vers l'astre le plus proche du curseur.
func choisir(p: Vector2) -> void:
	if not compar.is_empty(): return
	var mx: Astre = null; var md := 70.0*get_viewport().get_visible_rect().size.y/1080.0
	for x in u.astres:
		if x == u.foyer or not (x.noeud.visible or x.label.visible) or cam.is_position_behind(x.label.position): continue
		var d := cam.unproject_position(x.label.position).distance_to(p)
		if d < md: md = d; mx = x
	var ml := ""
	for k in u.lieux:
		var t: Label3D = u.lieux[k].label
		if not t.visible or cam.is_position_behind(t.position): continue
		var d := cam.unproject_position(t.position).distance_to(p)
		if d < md: md = d; ml = k
	if ml != "": aller(ml)
	elif mx: aller(mx.id)

func lancer_visite(id := "") -> void:
	if id == "" and not visite.is_empty(): visite = []; ui.taire(); return
	visite = Array(visites[id if id != "" else "v_decouverte"].etapes); visite_t = 0.0; ui.quiz.visible = false

func avancer_visite(dt: float) -> void:
	if voyage.is_empty(): visite_t -= dt
	if a_lire and voyage.is_empty(): a_lire = false; ui.lire()
	if voyage.is_empty() and not ciel_mode and lieu.is_empty(): lacet += dt*.05
	if visite_t <= 0.0 and not ui.parle_encore():
		aller(visite.pop_front()); visite_t = 15.0; a_lire = son and DisplayServer.get_name() != "headless"

func photo(f: String) -> void:
	get_viewport().get_texture().get_image().save_png(f)

## --captures=id:distance:fichier:ui(0/1)[:dlacet:dtangage];...
func faire_captures(s: String) -> void:
	captures = Array(s.split(";")); vit = 0
	for k in captures:
		var p: PackedStringArray = k.split(":")
		if p[0] == "carnet": ui.montrer_carnet()
		elif p[0] == "gps": # gps:zoom:fichier:ui:azimut:hauteur[:recherche[:1 pour cacher la Terre]] avec un telephone simule
			mode_gps(true); var q := Basis.from_euler(Vector3(deg_to_rad(float(p[5])), -deg_to_rad(float(p[4])-bous.declin), 0)); bous.B = q; bous.pret = true; bous.faux = true; bous.aimant = true; bous.force = 48.0; bous.trouvee = true; afficher_directions()
			if p.size() > 6 and p[6] != "": aller(p[6])
			cacher_terre(p.size() > 7 and p[7] == "1")
		else: aller(p[0], true)
		ui.visible = p[3] == "1"
		if float(p[1]) > 0:
			if ciel_mode or not sol.is_empty(): fov_v = float(p[1]); fov = fov_v
			elif not compar.is_empty(): compar.zv *= float(p[1]); compar.z = compar.zv
			else: dist_v = float(p[1]); dist = dist_v
		if not lieu.is_empty(): u.appoint = 0.0 if lieu.id == "l_paris" else 1.0
		if gps: pass
		elif p.size() > 5 and not sol.is_empty(): az += float(p[4]); haut += float(p[5]); fov = fov_v
		elif p.size() > 5: lacet += deg_to_rad(float(p[4])); tangage += deg_to_rad(float(p[5]))
		if p.size() > 7 and not eclipse.is_empty():
			if p[7] == "1": voir_eclipse(p[0], true)
			vit = 0; u.jd = eclipse.jdm+float(p[6])/1440.0
		for i in 40: await get_tree().process_frame
		await RenderingServer.frame_post_draw; DirAccess.make_dir_recursive_absolute("user://captures"); photo(("res://captures/%s.png" if OS.has_feature("editor") else "user://captures/%s.png") % p[2]); print("capture ", p[2], " fps ", Engine.get_frames_per_second())
	get_tree().quit()

func afficher_directions() -> void: # directions calculees, a comparer avec un autre calcul
	for k in ["sirius","polaris","vega","jupiter","lune","saturne"]:
		if u.par_id.has(k): var d := dir_ciel(k)*repere_sol(); print("ciel ", k, " jd ", "%.6f" % u.jd, " az %.3f haut %.3f" % [fposmod(rad_to_deg(atan2(d.x,-d.z)),360.0), rad_to_deg(asin(d.y))])

func banc() -> void:
	var vx := DisplayServer.tts_get_voices_for_language("fr"); print("voix francaises : ", vx.size())
	if vx.size() > 0:
		DisplayServer.tts_speak("Bonjour", vx[0], 0); var parle := false
		for i in 60:
			await get_tree().process_frame
			if DisplayServer.tts_is_speaking(): parle = true
		print("voix active : ", parle); DisplayServer.tts_stop()
	for id in ["terre","saturne","orion_n","sgra","andromede","s_paris","e_2027","e_l2029","m_lune","m_gale","m_encelade","c_asteroides","t_etoiles","encelade","titan"]:
		aller(id, true)
		for i in 60: await get_tree().process_frame
		var t0 := Time.get_ticks_usec()
		for i in 200: await get_tree().process_frame
		print("banc %s : %.2f ms/image, cpu script %.2f ms" % [id, (Time.get_ticks_usec()-t0)/200000.0, Performance.get_monitor(Performance.TIME_PROCESS)*1000.0])
	get_tree().quit()

## Verifie chaque destination, un voyage complet, la visite et le quiz (sans affichage).
func essais() -> void:
	var n := 0; var err := 0
	for suite in ["s_paris","m_mars" if mondes.has("m_mars") else mondes.keys()[1],eclipses.keys()[0],vues.keys()[0],tailles.keys()[0],"l_tycho","terre","v_decouverte",""]:
		mode_gps(true); bous.faux = true; await get_tree().process_frame
		for id in ["Ori","lune","jupiter","sirius"]:
			aller(id); await get_tree().process_frame
			if not gps or cherche_ciel != id or absf(vise.length()-1.0) > .001: err += 1; print("ERREUR gps cherche ", id, " ", vise)
		if u.foyer.id != "terre" or not n_sol.visible or ui.bas.visible: err += 1; print("ERREUR gps etat")
		cacher_terre(true); await get_tree().process_frame; await get_tree().process_frame; var bas_vus := 0; var caches := 0
		for k in ciel.noms:
			if ciel.noms[k].dir.dot(repere_sol().y) < -.06: bas_vus += int(ciel.noms[k].label.visible); caches += int(not ciel.noms[k].label.visible)
		if bas_vus < 20 or caches > 0 or not ui.bvitre.visible: err += 1; print("ERREUR terre cachee ", bas_vus, " ", caches)
		if suite == "s_paris":
			cacher_terre(false); await get_tree().process_frame; await get_tree().process_frame
			for k in ciel.noms:
				if ciel.noms[k].dir.dot(repere_sol().y) < -.06 and k != cherche_ciel and ciel.noms[k].label.visible: err += 1; print("ERREUR terre montree ", k)
			cacher_terre(true)
		if suite == "": mode_gps(false)
		else: aller(suite)
		await get_tree().process_frame
		if u.vitre or ciel.vitre or ui.bvitre.visible or m_sol.get_shader_parameter("vitre"): err += 1; print("ERREUR terre restee cachee ", suite)
		if gps or not ui.bas.visible or ui.viseur.visible or suite in ["", "terre", "l_tycho"] and not sol.is_empty(): err += 1; print("ERREUR sortie gps vers ", suite)
		visite = []; n += 1
	aller("terre", true)
	for id in u.par_id.keys()+ciel.noms.keys()+u.lieux.keys():
		aller(id, true); await get_tree().process_frame; n += 1; var c := pos_cam(); var l := sqrt(c[0]*c[0]+c[1]*c[1]+c[2]*c[2])/u.foyer.rayon
		if not is_finite(l) or absf(l-dist) > .01*dist: err += 1; print("ERREUR position ", id, " ", l)
		if u.lieux.has(id):
			var an := Vector3(c[0],c[1],c[2]).normalized().angle_to(u.dir_lieu(u.lieux[id]))
			if an > .08 or not u.lieux[id].label.visible: err += 1; print("ERREUR lieu ", id, " ecart ", an, " nom visible ", u.lieux[id].label.visible)
	for id in ["mars","l_tycho","l_apollo11","Ori","terre","lune","saturne","andromede","iss","proximab","sgra","soleil"]:
		aller(id); var saut := 0.0; var av: Array = []; var de: Astre = u.foyer
		if voyage.is_empty(): print("voyage ", id, " : deja sur place"); continue
		var d: float = voyage.get("d", 1.0)
		for k in 400:
			if voyage.is_empty(): break
			voyage.t = d*k/400.0; var c := pos_cam()
			if av.size() > 0:
				var dd := sqrt(pow(c[0]-av[0],2)+pow(c[1]-av[1],2)+pow(c[2]-av[2],2)); var e := Univers.ecart(voyage.de, de); var r1 := sqrt(c[0]*c[0]+c[1]*c[1]+c[2]*c[2]); var r2 := sqrt(pow(c[0]-e[0],2)+pow(c[1]-e[1],2)+pow(c[2]-e[2],2)); saut = maxf(saut, dd/minf(r1,r2))
			av = c
		if not is_finite(saut) or saut > 1.0: err += 1
		print("voyage ", id, " duree ", d, " saut relatif max ", snappedf(saut,.001)); voyage = {}; await get_tree().process_frame
	for id in sols:
		observer(id); await get_tree().process_frame; n += 1; var hs := hauteur_soleil(u.jd); var c := pos_cam(); var l := sqrt(c[0]*c[0]+c[1]*c[1]+c[2]*c[2])/u.foyer.rayon
		var pz := repere_sol().y; var pn := rad_to_deg(asin(u.orienter(u.foyer).y.dot(pz)))
		if absf(l-1.0) > 1e-4 or hs > -11.0 or absf(pn-rad_to_deg(sols[id].lat)) > .3: err += 1; print("ERREUR sol ", id, " soleil ", hs, " pole ", pn)
		if id == "s_paris": print("Paris : polaris a ", snappedf(rad_to_deg(asin(u.par_id["polaris"].dir_ciel.dot(pz))),.1), " deg, soleil ", snappedf(hs,.1), ", attente ", snappedf(jd_retour*24.0,.1), " h")
	u.jd = 2448724.5-59.0/86400.0; var ml := u.lune_calcul(2448724.5-2451545.0); print("Lune, exemple de Meeus (133.162655 -3.229126 368409.7) : ", snappedf(rad_to_deg(fposmod(ml[3],TAU)),.00001), " ", snappedf(rad_to_deg(ml[4]),.00001), " ", snappedf(ml[5],.1))
	var av := Time.get_unix_time_from_system()/86400.0+2440587.5; jd_retour = 0.0; u.jd = av # la derniere ville avait avance l'heure
	for id in eclipses:
		aller(id, true); await get_tree().process_frame; n += 1; var e: Dictionary = eclipses[id]; var jm: float = e.jdm; var mx := mesurer(jm, e.solaire); var hx := rad_to_deg(asin(dir_vers(mx.s if e.solaire else mx.l).dot(repere_sol().y))); var du := 0
		for k in range(-6000,6000): 
			if e.solaire and absi(k) < 260 or not e.solaire and k%10 == 0: var q := mesurer(jm+k*(1.0 if e.solaire else 1.0)/86400.0, e.solaire); du += (1 if e.solaire else 10) if (q.totale or q.anneau) else 0
		print("eclipse %s : maximum %s UTC, hauteur %.1f deg, cache %.4f, duree %d min %02d s" % [id, Time.get_datetime_string_from_unix_time(int(round((jm-2440587.5)*86400.0))), hx, mx.cache, du/60, du%60])
		if hx < 5.0 or du == 0: err += 1; print("ERREUR eclipse ", id)
		for esp in [false, true]: # deroulement complet, a 30 images par seconde
			voir_eclipse(id, esp); var sec := 0.0; var tot := 0.0
			while eclipse.auto and sec < 300.0:
				_process(1.0/30.0); sec += 1.0/30.0
				if eclipse.get("totale", false) or eclipse.get("anneau", false): tot += 1.0/30.0
			print("  deroulement %s : %d s, dont %.1f s de phase totale" % ["espace" if esp else "sol", sec, tot])
			if sec >= 300.0 or not esp and tot < 3.0: err += 1; print("ERREUR deroulement ", id)
		voir_eclipse(id, true); await get_tree().process_frame
		if u.au_sol or not is_finite(dist): err += 1; print("ERREUR eclipse espace ", id)
	aller("terre", true)
	if absf(u.jd-av) > .01 or not eclipse.is_empty(): err += 1; print("ERREUR retour a l'heure ", u.jd-av)
	for id in mondes:
		aller(id, true); await get_tree().process_frame; n += 1; var m: Dictionary = mondes[id]; var h := hauteur_soleil(u.jd); var x: Astre = u.par_id[m.cible]; var f: Astre = u.foyer
		var hc := rad_to_deg(asin(Vector3(x.lx-f.lx,x.ly-f.ly,x.lz-f.lz).normalized().dot(repere_sol().y))); print("%s : Soleil a %.1f deg, %s a %.1f deg, largeur %.1f deg, attente %.2f j" % [m.nom, h, x.nom, hc, rad_to_deg(2.0*asin(x.rayon/sqrt(pow(x.lx-f.lx,2)+pow(x.ly-f.ly,2)+pow(x.lz-f.lz,2)))), jd_retour])
		if f.id != m.astre or h < 1.0 or hc < 1.0 or not u.monde: err += 1; print("ERREUR monde ", id)
	aller("e_1999", true)
	if u.monde or u.foyer.id != "terre": err += 1; print("ERREUR monde vers eclipse")
	aller("s_paris", true); aller("m_io", true); aller("s_dakar", true)
	if u.monde or u.foyer.id != "terre": err += 1; print("ERREUR monde vers Terre")
	aller("terre", true)
	if absf(u.jd-av) > .01: err += 1; print("ERREUR heure apres les mondes ", u.jd-av)
	f_carnet = "user://carnet_essai.json"; carnet_force = true; noter("", true); var cv := carnet.duplicate(); var bv := bravos; carnet = {}; bravos = 0; lire_carnet()
	if carnet.size() != cv.size() or bravos != bv or not FileAccess.file_exists(f_carnet): err += 1; print("ERREUR carnet ", carnet.size(), " ", cv.size())
	else: print("carnet relu : ", carnet.size(), " destinations, ", bravos, " reponse")
	DirAccess.remove_absolute("user://carnet_essai.json"); carnet_force = false
	for id in vues.keys()+tailles.keys():
		aller(id, true); await get_tree().process_frame; n += 1
		if vues.has(id) and absf(dist-vues[id].dist) > .02*dist: err += 1; print("ERREUR vue ", id, " ", dist)
		if tailles.has(id) and (compar.is_empty() or u.visible): err += 1; print("ERREUR taille ", id)
	aller("mars", true)
	if not compar.is_empty() or not u.visible or not sol.is_empty() or u.au_sol: err += 1; print("ERREUR retour")
	for v in visites:
		for e in visites[v].etapes:
			if not (u.par_id.has(e) or ciel.noms.has(e) or u.lieux.has(e) or eclipses.has(e) or mondes.has(e)): err += 1; print("ERREUR etape ", v, " ", e)
	lancer_visite(); var att := 0
	while not visite.is_empty() and att < 60: visite_t = 0.0; voyage = {}; att += 1; await get_tree().process_frame
	print("visite terminee sur ", u.foyer.id)
	for k in 90:
		ui.poser()
		var ok := 0
		for b in ui.qr:
			if b.visible and b.text == ui.bonne: ok += 1
		if ok != 1:
			err += 1; print("ERREUR quiz ", ui.bonne)
	print("questions vues : ", ui.vus)
	ui.repondre(ui.qr[0]); ui.echap(); ui.cherche.text = "etoile"; ui.remplir("etoile"); await get_tree().process_frame
	print("ESSAIS destinations=", n, " erreurs=", err); get_tree().quit()

## Verifie que chaque fiche tient au-dessus de la barre et que son texte defile au doigt.
func essais_fiches() -> void:
	var n := 0; var err := 0; var longues := 0; var pire := ""; var mx := 0.0; ui.parle.visible = true; var l: Array = destinations(); l.append_array(["+carnet","+credits"])
	for mode in ["normal","gps"]:
		if mode == "gps": mode_gps(true); bous.faux = true; l = ciel.noms.keys()+["lune","jupiter","sirius"]; ui.fiche.visible = true
		for id in l:
			if id == "+carnet": ui.montrer_carnet()
			elif id == "+credits": ui.credits()
			else: aller(id, true)
			for i in 4: await get_tree().process_frame
			n += 1; var bout: float = ui.fiche.position.y+ui.fiche.size.y; var c: float = ui.contenu.get_combined_minimum_size().y; var s: float = ui.defil.size.y
			if bout > ui.limite_fiche()+1.0 or ui.parle.get_global_rect().end.y > ui.limite_fiche() or s < 80.0: err += 1; print("ERREUR fiche ", id, " bas ", bout, " limite ", ui.limite_fiche(), " texte ", s)
			if c > s+1.0:
				longues += 1; if c-s > mx: mx = c-s; pire = id
				ui.defil.scroll_vertical = 100000; await get_tree().process_frame
				if absf(ui.defil.scroll_vertical-(c-s)) > 2.0: err += 1; print("ERREUR defilement ", id, " ", ui.defil.scroll_vertical, " ", c-s)
			elif ui.fiche.size.y > ui.fiche.get_combined_minimum_size().y+1.0: err += 1; print("ERREUR fiche trop haute ", id)
	mode_gps(false); ui.credits(); for i in 4: await get_tree().process_frame
	Input.emulate_touch_from_mouse = true; var p: Vector2 = ui.defil.get_global_rect().get_center(); var ech := get_viewport().get_final_transform() # meme chemin qu'un vrai doigt
	var t := InputEventScreenTouch.new(); t.pressed = true; t.position = ech*p; Input.parse_input_event(t); await get_tree().process_frame
	for i in 10:
		var d := InputEventScreenDrag.new(); d.position = ech*(p+Vector2(0,-12*i-12)); d.relative = Vector2(0,-12)*ech.get_scale(); Input.parse_input_event(d); await get_tree().process_frame
	t = InputEventScreenTouch.new(); t.pressed = false; t.position = ech*(p+Vector2(0,-120)); Input.parse_input_event(t); await get_tree().process_frame
	print("glisse au doigt : ", ui.defil.scroll_vertical, " tactile ", DisplayServer.is_touchscreen_available()); if ui.defil.scroll_vertical < 60: err += 1; print("ERREUR glisse")
	print("FICHES vues=", n, " longues=", longues, " pire=", pire, " (", mx, ") ecran=", ui.size, " erreurs=", err); get_tree().quit()

## Outil : ecrit textures/lite/<id>.jpg pour tous les astres sans carte (a lancer sans --leger, avant import).
func cuisson() -> void:
	var v := SubViewport.new(); v.size = Vector2i(1024,512); v.disable_3d = true; v.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(v)
	var r := ColorRect.new(); r.size = Vector2(1024,512); r.material = Univers.mat("cuisson"); v.add_child(r)
	for x in u.astres:
		if x.style not in ["roche","glace","gaz","terre","lave","deux","comete"] or FileAccess.file_exists("res://textures/hd/%s.jpg" % x.id): continue
		var m: ShaderMaterial = r.material
		m.set_shader_parameter("style", {"roche":0,"glace":1,"gaz":2,"terre":3,"lave":4,"deux":5,"comete":0}[x.style]); m.set_shader_parameter("c1", x.c1); m.set_shader_parameter("c2", x.c2); m.set_shader_parameter("graine", float(hash(x.id)%97))
		for i in 3: await get_tree().process_frame
		await RenderingServer.frame_post_draw; v.get_texture().get_image().save_jpg("res://textures/lite/%s.jpg" % x.id, .92)
	print("cuisson finie"); get_tree().quit()
