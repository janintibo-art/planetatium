extends Node
## Casque VR (PC OpenXR ou Quest) : deux rayons, menu flottant, sticks pour tourner et zoomer.
var main: Node
var origine := XROrigin3D.new()
var camera := XRCamera3D.new()
var mains: Array[XRController3D] = []
var ecran := MeshInstance3D.new()
var couche: OpenXRCompositionLayerQuad = null # menu envoye tel quel au casque : bien plus net
var attente := 0.0
var vue := SubViewport.new()
var point := Panel.new()
var rayons: Array[MeshInstance3D] = []
var voile := MeshInstance3D.new()
var vm := StandardMaterial3D.new()
var noir := 0.0
var appui := [false, false]
var dernier := Vector2.ZERO
var actif := 1
var reel := false      # faux pendant les essais sans casque
var police: Font
var gardes := {}       # noms affiches, sans chevauchement
var largeurs := {}
var tri := 0.0
const T := Vector2(2.7, 1.51875)      # taille du menu en metres
const PIXELS := Vector2i(1920, 1080)  # finesse de l'image
const LOGIQUE := Vector2i(1440, 810)  # mise en page : plus petit = texte plus gros
const GROS := 1.25                    # agrandissement des noms dans le ciel
const PX := .00055

func _ready() -> void:
	var xr := XRServer.find_interface("OpenXR"); reel = xr != null and xr.is_initialized()
	get_viewport().msaa_3d = Viewport.MSAA_4X
	if reel:
		get_viewport().use_xr = true; DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		# Economie sur les bords de l'image pour le Quest seulement : sur PC elle abime les textes.
		if main.u.leger and RenderingServer.get_rendering_device(): get_viewport().vrs_mode = Viewport.VRS_XR
	main.rig.add_child(origine); origine.add_child(camera); camera.current = true
	for k in 2:
		var c := XRController3D.new(); c.tracker = ["left_hand","right_hand"][k]; c.pose = "aim"; origine.add_child(c); mains.append(c)
		c.button_pressed.connect(bouton.bind(k, true)); c.button_released.connect(bouton.bind(k, false))
		var r := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = Vector3(.004,.004,1); r.mesh = b; r.position.z = -.5
		var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = Color(.4,.7,1,.6); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; r.material_override = m; c.add_child(r); rayons.append(r)
	vue.size = PIXELS; vue.size_2d_override = LOGIQUE; vue.size_2d_override_stretch = true; vue.transparent_bg = true; vue.disable_3d = true; vue.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(vue); vue.add_child(main.ui)
	var ps := StyleBoxFlat.new(); ps.bg_color = Color(1,1,1,.95); ps.border_color = Color(.15,.45,1); ps.set_border_width_all(3); ps.set_corner_radius_all(9); point.add_theme_stylebox_override("panel", ps); point.size = Vector2(18,18); point.mouse_filter = Control.MOUSE_FILTER_IGNORE; point.visible = false; vue.add_child(point)
	var q := QuadMesh.new(); q.size = T; ecran.mesh = q; var em := StandardMaterial3D.new(); em.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; em.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; em.albedo_texture = vue.get_texture(); em.no_depth_test = true; em.render_priority = 20; em.cull_mode = BaseMaterial3D.CULL_DISABLED
	em.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR; ecran.material_override = em; origine.add_child(ecran); placer.call_deferred()
	var sm := SphereMesh.new(); sm.radius = .3; sm.height = .6; voile.mesh = sm; vm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; vm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; vm.cull_mode = BaseMaterial3D.CULL_DISABLED; vm.no_depth_test = true; vm.render_priority = 100; vm.albedo_color = Color(0,0,0,0); voile.material_override = vm; camera.add_child(voile)
	police = ThemeDB.fallback_font
	if police is FontFile: police = police.duplicate(); police.generate_mipmaps = true # sans cela les lettres scintillent
	for x in main.u.astres: fixer(x.label)
	for k in main.ciel.noms: fixer(main.ciel.noms[k].label)
	for k in main.u.lieux: fixer(main.u.lieux[k].label)
	if reel: xr.session_begun.connect(func(): recentrer.call_deferred()); xr.pose_recentered.connect(recentrer)
	get_tree().create_timer(1.0).timeout.connect(recentrer)

## Un nom qui ne suit plus les mouvements de la tete : c'est orienter_nom qui le tourne.
func fixer(t: Label3D) -> void:
	t.billboard = BaseMaterial3D.BILLBOARD_DISABLED; t.fixed_size = false; t.font = police; t.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC

## Toujours de face, droit par rapport a l'horizon du jeu et de meme grandeur apparente.
func orienter_nom(t: Label3D, o: Vector3, haut: Vector3) -> void:
	var d := t.global_position-o; var l := d.length()
	if l < 1e-4: return
	d /= l; t.global_basis = Basis.looking_at(d, haut if absf(d.dot(haut)) < .9995 else main.rig.global_basis.z).scaled_local(Vector3.ONE*l*GROS)

## Le menu passe par une couche du casque des que celui-ci l'accepte ; sinon il reste dans la scene.
func essayer_couche() -> void:
	var c := OpenXRCompositionLayerQuad.new(); c.quad_size = T; c.alpha_blend = true; c.sort_order = 1; c.visible = false; c.set("XR_FB_composition_layer_settings/auto/enable_auto_filter", true); c.set("XR_FB_composition_layer_settings/auto/options", 15); origine.add_child(c)
	if not c.is_natively_supported(): c.queue_free(); print("menu : couche refusee, affichage dans la scene"); return
	c.layer_viewport = vue; couche = c; ecran.visible = false; couche.transform = ecran.transform; print("menu : couche du casque")

func recentrer() -> void:
	if reel: XRServer.center_on_hmd(XRServer.RESET_BUT_KEEP_TILT, false)
	placer()

## Le menu se place devant le regard, legerement plus bas.
func placer() -> void:
	var f := -camera.transform.basis.z; f.y = 0; f = f.normalized() if f.length() > .1 else Vector3.FORWARD
	ecran.position = camera.position+f*1.9+Vector3(0,-.25,0); ecran.basis = Basis.looking_at(f, Vector3.UP)
	if couche: couche.transform = ecran.transform

func fondu() -> void: noir = 1.0

func visee(k: int) -> Variant:
	if not main.ui.visible: return null
	var t := ecran.transform.affine_inverse()*mains[k].transform; var d := -t.basis.z
	if absf(d.z) < 1e-4: return null
	var s := -t.origin.z/d.z
	if s < 0: return null
	var p := t.origin+d*s
	if absf(p.x) > T.x*.5 or absf(p.y) > T.y*.5: return null
	return Vector2((p.x/T.x+.5)*LOGIQUE.x, (.5-p.y/T.y)*LOGIQUE.y)

func souris(p: Vector2, b: int, on: bool) -> void:
	var e := InputEventMouseButton.new(); e.position = p; e.global_position = p; e.button_index = b; e.pressed = on; e.button_mask = MOUSE_BUTTON_MASK_LEFT if on and b == 1 else 0; vue.push_input(e, true)

func bouton(n: String, k: int, on: bool) -> void:
	match n:
		"trigger_click":
			var p: Variant = visee(k)
			if on: actif = k
			if p != null: souris(p, MOUSE_BUTTON_LEFT, on); appui[k] = on
			elif appui[k]: souris(dernier, MOUSE_BUTTON_LEFT, false); appui[k] = false
			elif on: designer(k)
		"ax_button", "menu_button":
			if on: main.ui.visible = not main.ui.visible; placer()
		"by_button":
			if on: main.lancer_visite()
		"primary_click":
			if on: recentrer()

## Gachette hors du menu : partir vers l'astre vise.
func designer(k: int) -> void:
	var o := mains[k].global_position; var d := -mains[k].global_basis.z; var mx: Astre = null; var ma := deg_to_rad(4.0)
	for x in main.u.astres:
		if x == main.u.foyer or not (x.label.visible or x.noeud.visible): continue
		var a: float = d.angle_to(x.label.global_position-o)
		if a < ma: ma = a; mx = x
	var ml := ""
	for n in main.u.lieux:
		var t: Label3D = main.u.lieux[n].label
		if not t.visible: continue
		var a: float = d.angle_to(t.global_position-o)
		if a < ma: ma = a; ml = n
	if ml != "": main.aller(ml)
	elif mx: main.aller(mx.id)

func largeur(t: Label3D) -> float:
	if not largeurs.has(t): largeurs[t] = police.get_multiline_string_size(t.text, HORIZONTAL_ALIGNMENT_LEFT, -1, t.font_size).x*PX*GROS
	return largeurs[t]

## Choisit les noms a montrer : le premier de la liste gagne, un nom deja affiche n'est pas chasse pour un rien.
func demeler(vus: Array, o: Vector3) -> void:
	var g := {}; var pris := []; var r: Vector3 = main.rig.global_basis.x; var h: Vector3 = main.rig.global_basis.y
	for t: Label3D in vus:
		var d := (t.global_position-o).normalized(); var l := largeur(t); var libre := true; var marge := .85 if gardes.has(t) else 1.15
		for q in pris:
			var e: Vector3 = d-q[0]
			if absf(e.dot(h)) > .06: continue
			var cote: Vector3 = q[0].cross(h)
			if e.length_squared() < .5 and absf(e.dot(cote.normalized() if cote.length_squared() > 1e-4 else r)) < (l+q[1])*.5*marge and absf(e.dot(h)) < .030*marge: libre = false; break
		if libre: pris.append([d, l]); g[t] = true
	gardes = g

func ranger_noms(dt: float) -> void:
	var o := camera.global_position; var haut: Vector3 = main.rig.global_basis.y
	if not main.compar.is_empty():
		for c in main.n_comp.get_children():
			if c is Label3D:
				if c.billboard != BaseMaterial3D.BILLBOARD_DISABLED: fixer(c)
				orienter_nom(c, o, haut)
		return
	var vus := []
	if main.constel != "": vus.append(main.ciel.noms[main.constel].label)
	for k in main.u.lieux: if main.u.lieux[k].label.visible: vus.append(main.u.lieux[k].label)
	for x in main.u.astres: if x.label.visible: vus.append(x.label)
	for k in main.ciel.noms: if main.ciel.noms[k].label.visible and k != main.constel: vus.append(main.ciel.noms[k].label)
	tri -= dt
	if tri <= 0.0: tri = .4; demeler(vus, o)
	for t: Label3D in vus:
		if gardes.has(t): orienter_nom(t, o, haut)
		else: t.visible = false
	if main.n_sol.visible:
		for c in main.n_sol.get_children():
			if c is Label3D:
				if c.billboard != BaseMaterial3D.BILLBOARD_DISABLED: fixer(c)
				orienter_nom(c, o, haut)

## Essais sans casque seulement : une XRCamera3D n'y transmet pas sa portee. Dans le casque, cet appel supprime la vue en relief (ecran noir).
func porter() -> void:
	if reel: return
	RenderingServer.camera_set_perspective(camera.get_camera_rid(), camera.fov, camera.near, camera.far)

func _process(dt: float) -> void:
	porter()
	noir = maxf(0.0, noir-dt*1.1); vm.albedo_color.a = smoothstep(0.0,1.0,noir); voile.visible = noir > 0.0
	ranger_noms(dt)
	if reel and couche == null and attente >= 0.0:
		attente += dt
		if attente > 1.5: attente = -1.0; essayer_couche()
	if couche: couche.visible = main.ui.visible
	else: ecran.visible = main.ui.visible
	vue.render_target_update_mode = SubViewport.UPDATE_ALWAYS if main.ui.visible else SubViewport.UPDATE_DISABLED
	point.visible = false
	for k in 2:
		var p: Variant = visee(k); rayons[k].visible = p != null or k == actif
		if p != null and k == actif:
			point.visible = true; point.position = p-point.size*.5
			var e := InputEventMouseMotion.new(); e.position = p; e.global_position = p; e.relative = p-dernier; e.button_mask = MOUSE_BUTTON_MASK_LEFT if appui[k] else 0; vue.push_input(e, true); dernier = p
		var s := mains[k].get_vector2("primary")
		if p != null and absf(s.y) > .5:
			if Engine.get_process_frames() % 6 == 0: souris(p, MOUSE_BUTTON_WHEEL_UP if s.y > 0 else MOUSE_BUTTON_WHEEL_DOWN, true)
		elif s.length() > .15:
			if absf(s.y) > .15: main.zoomer(pow(.35, s.y*dt))
			if absf(s.x) > .15: main.tourner(-s.x*dt*220.0, 0.0)

## Essai sans casque : la tete bouge, les noms doivent rester en place ; le rayon doit tomber sur les boutons.
func essai_tete() -> void:
	var err := 0; var max_vus := 0; main.vit = 0
	for id in ["terre","jupiter","sirius","Ori","pleiades","s_paris"]:
		main.aller(id, true)
		for i in 40: await get_tree().process_frame
		var ref := {}; var bascules := 0; var saut := 0.0; var avant := {}; var duree := 0
		for i in 240:
			camera.basis = Basis.from_euler(Vector3(sin(i*.11)*.5, sin(i*.07)*1.2, sin(i*.05)*.4)); camera.position = Vector3(sin(i*.09), cos(i*.08), sin(i*.06))*.03
			await get_tree().process_frame
			var ici := {}
			for x in main.u.astres: if x.label.visible: ici[x.label] = x.label.global_transform
			for k in main.ciel.noms: if main.ciel.noms[k].label.visible: ici[main.ciel.noms[k].label] = main.ciel.noms[k].label.global_transform
			for t in ici:
				if not ref.has(t): ref[t] = ici[t]
				var q: Transform3D = ici[t]; var w: Transform3D = ref[t]; saut = maxf(saut, q.basis.orthonormalized().z.angle_to(w.basis.orthonormalized().z)+absf(q.basis.get_scale().x/w.basis.get_scale().x-1.0))
			if i > 30:
				for t in ici: if not avant.has(t): bascules += 1
				for t in avant: if not ici.has(t): bascules += 1
			avant = ici
		var t0 := Time.get_ticks_usec(); tri = 0.0; ranger_noms(0.0); duree = Time.get_ticks_usec()-t0
		max_vus = maxi(max_vus, avant.size()); print("tete ", id, " noms ", avant.size(), " apparitions ", bascules, " ecart max ", snappedf(rad_to_deg(saut), .01), " deg, tri ", duree, " us")
		if bascules > 0 or saut > .02: err += 1; print("ERREUR noms instables ", id)
	camera.transform = Transform3D.IDENTITY; placer(); await get_tree().process_frame
	for b: Button in [main.ui.bmenu, main.ui.bvis]:
		var c: Vector2 = b.get_global_rect().get_center(); var m := Vector3((c.x/LOGIQUE.x-.5)*T.x, (.5-c.y/LOGIQUE.y)*T.y, 0); var cible: Vector3 = ecran.transform*m
		mains[1].transform = Transform3D(Basis.looking_at(cible-Vector3(.2,-.3,0)), Vector3(.2,-.3,0)); actif = 1
		var clics := [0]; var f := func(): clics[0] += 1
		b.pressed.connect(f); await get_tree().process_frame; await get_tree().process_frame
		bouton("trigger_click", 1, true); await get_tree().process_frame; bouton("trigger_click", 1, false); await get_tree().process_frame; b.pressed.disconnect(f)
		if clics[0] != 1: err += 1; print("ERREUR rayon sur ", b.text, " clics ", clics[0])
	var c := OpenXRCompositionLayerQuad.new()
	for p in c.get_property_list(): if "settings" in p.name: print(p.name, " ", p.type, " ", p.hint_string, " = ", c.get(p.name))
	c.free(); print("essai tete : ", err, " erreur(s), noms max ", max_vus); get_tree().quit()
