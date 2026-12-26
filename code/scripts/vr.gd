extends Node
## Casque VR (PC OpenXR ou Quest 3) : deux rayons, menu flottant, sticks pour tourner et zoomer.
var main: Node
var origine := XROrigin3D.new()
var camera := XRCamera3D.new()
var mains: Array[XRController3D] = []
var ecran := MeshInstance3D.new()
var vue := SubViewport.new()
var rayons: Array[MeshInstance3D] = []
var voile := MeshInstance3D.new()
var vm := StandardMaterial3D.new()
var noir := 0.0
var appui := [false, false]
var dernier := Vector2.ZERO
var actif := 1
const T := Vector2(2.4, 1.35)

func _ready() -> void:
	get_viewport().use_xr = true; get_viewport().msaa_3d = Viewport.MSAA_4X
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	if RenderingServer.get_rendering_device(): get_viewport().vrs_mode = Viewport.VRS_XR
	main.rig.add_child(origine); origine.add_child(camera); camera.current = true
	for k in 2:
		var c := XRController3D.new(); c.tracker = ["left_hand","right_hand"][k]; c.pose = "aim"; origine.add_child(c); mains.append(c)
		c.button_pressed.connect(bouton.bind(k, true)); c.button_released.connect(bouton.bind(k, false))
		var r := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = Vector3(.004,.004,1); r.mesh = b; r.position.z = -.5
		var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = Color(.4,.7,1,.6); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; r.material_override = m; c.add_child(r); rayons.append(r)
	vue.size = Vector2i(1920,1080); vue.transparent_bg = true; vue.disable_3d = true; vue.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(vue); vue.add_child(main.ui)
	var q := QuadMesh.new(); q.size = T; ecran.mesh = q; var em := StandardMaterial3D.new(); em.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; em.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; em.albedo_texture = vue.get_texture(); em.no_depth_test = true; em.render_priority = 20; em.cull_mode = BaseMaterial3D.CULL_DISABLED
	em.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR; ecran.material_override = em; origine.add_child(ecran); placer.call_deferred()
	var sm := SphereMesh.new(); sm.radius = .3; sm.height = .6; voile.mesh = sm; vm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; vm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; vm.cull_mode = BaseMaterial3D.CULL_DISABLED; vm.no_depth_test = true; vm.render_priority = 100; vm.albedo_color = Color(0,0,0,0); voile.material_override = vm; camera.add_child(voile)
	var xr := XRServer.find_interface("OpenXR")
	xr.session_begun.connect(func(): recentrer.call_deferred()); xr.pose_recentered.connect(recentrer)
	get_tree().create_timer(1.0).timeout.connect(recentrer)

func recentrer() -> void:
	XRServer.center_on_hmd(XRServer.RESET_BUT_KEEP_TILT, false); placer()

## Le menu se place devant le regard, legerement plus bas.
func placer() -> void:
	var f := -camera.transform.basis.z; f.y = 0; f = f.normalized() if f.length() > .1 else Vector3.FORWARD
	ecran.position = camera.position+f*1.9+Vector3(0,-.25,0); ecran.basis = Basis.looking_at(f, Vector3.UP)

func fondu() -> void: noir = 1.0

func visee(k: int) -> Variant:
	if not main.ui.visible: return null
	var t := ecran.transform.affine_inverse()*mains[k].transform; var d := -t.basis.z
	if absf(d.z) < 1e-4: return null
	var s := -t.origin.z/d.z
	if s < 0: return null
	var p := t.origin+d*s
	if absf(p.x) > T.x*.5 or absf(p.y) > T.y*.5: return null
	return Vector2((p.x/T.x+.5)*1920.0, (.5-p.y/T.y)*1080.0)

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

func _process(dt: float) -> void:
	noir = maxf(0.0, noir-dt*1.1); vm.albedo_color.a = smoothstep(0.0,1.0,noir); voile.visible = noir > 0.0
	for k in 2:
		var p: Variant = visee(k); rayons[k].visible = p != null or k == actif
		if p != null and k == actif:
			var e := InputEventMouseMotion.new(); e.position = p; e.global_position = p; e.relative = p-dernier; e.button_mask = MOUSE_BUTTON_MASK_LEFT if appui[k] else 0; vue.push_input(e, true); dernier = p
		var s := mains[k].get_vector2("primary")
		if p != null and absf(s.y) > .5:
			if Engine.get_process_frames() % 6 == 0: souris(p, MOUSE_BUTTON_WHEEL_UP if s.y > 0 else MOUSE_BUTTON_WHEEL_DOWN, true)
		elif s.length() > .15:
			if absf(s.y) > .15: main.zoomer(pow(.35, s.y*dt))
			if absf(s.x) > .15 and k == 0: main.tourner(-s.x*dt*220.0, 0.0)
			elif absf(s.x) > .15: main.tourner(-s.x*dt*220.0, 0.0)
