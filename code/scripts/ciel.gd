class_name Ciel extends Node3D
## Etoiles du catalogue, traces des constellations et fond de Voie lactee.
var m_et: ShaderMaterial
var m_li: ShaderMaterial
var m_fond: ShaderMaterial
var li: MeshInstance3D
var noms := {}      # abreviation -> {nom, dir, texte, label, i}
var voir_lignes := true
var au_sol := false
var vitre := false
var jour := false
var zenith := Vector3.UP
var secret := false   # quiz : ne pas afficher le nom
var nb_etoiles := 0
var env := Environment.new()

func construire(u: Univers) -> void:
	var v := PackedVector3Array(); var uv := PackedVector2Array(); var c := PackedColorArray(); var lv := PackedVector3Array(); var lu := PackedVector2Array()
	var i := 0
	for l in u.lignes("constellations"):
		noms[l[0]] = {"abr":l[0],"nom":l[1],"dir":Univers.ecl(float(l[2]),float(l[3])),"texte":l[4],"i":i}; i += 1
	if FileAccess.file_exists("res://data/etoiles.bin"):
		var f := FileAccess.open("res://data/etoiles.bin", FileAccess.READ); var n := f.get_32(); var d := f.get_buffer(n*20).to_float32_array()
		var lim := 9.0 if u.leger else 99.0
		for k in n:
			var p := Vector3(d[k*5],d[k*5+1],d[k*5+2]); var mg := d[k*5+3]
			if mg+5.0*log(p.length()/10.0)/log(10.0) > lim: continue
			v.append(p); uv.append(Vector2(mg,0)); c.append(Univers.couleur_temp(d[k*5+4]))
		n = f.get_32(); d = f.get_buffer(n*16).to_float32_array()
		for k in n: lv.append(Vector3(d[k*4],d[k*4+1],d[k*4+2])); lu.append(Vector2(d[k*4+3],0))
	else:
		var r := RandomNumberGenerator.new(); r.seed = 3
		for k in 9000: v.append(Vector3(r.randfn(),r.randfn(),r.randfn()).normalized()*r.randf_range(8,400)); uv.append(Vector2(r.randfn(1.5,2.0),0)); c.append(Univers.couleur_temp(r.randf_range(3000,14000)))
		for x in u.astres:
			if x.style == "etoile" and x.id != "soleil": v.append(Vector3(x.sx/Univers.PC,x.sy/Univers.PC,x.sz/Univers.PC)); uv.append(Vector2(4.74-2.5*log(pow(x.rayon/695700.0,2)*pow(x.temperature/5772.0,4))/log(10.0),0)); c.append(Univers.couleur_temp(x.temperature))
	v.append(Vector3.ZERO); uv.append(Vector2(4.83,0)); c.append(Color(1,.95,.88))
	nb_etoiles = v.size(); m_et = Univers.mat("etoiles", {"taille":1.0}); u.mi(Univers.maille(v,uv,PackedInt32Array(),Mesh.PRIMITIVE_POINTS,c), m_et, self)
	m_et.render_priority = -10; m_li = Univers.mat("lignes"); m_li.render_priority = -9
	if lv.size() > 0: li = u.mi(Univers.maille(lv,lu,PackedInt32Array(),Mesh.PRIMITIVE_LINES), m_li, self)
	for k in noms:
		var l := Label3D.new(); l.text = noms[k].nom; l.billboard = BaseMaterial3D.BILLBOARD_ENABLED; l.fixed_size = true; l.no_depth_test = true; l.font_size = 38; l.pixel_size = .00055; l.outline_size = 8
		l.modulate = Color(.55,.72,1.0,.75); l.outline_modulate = Color(0,0,0,.6); l.position = noms[k].dir*9000.0; add_child(l); noms[k].label = l
	m_fond = Univers.mat("fond"); var t := Univers.tex("voie_lactee", u.leger)
	if t: m_fond.set_shader_parameter("carte", t); m_fond.set_shader_parameter("a_carte", true)
	var z := Univers.ecl(192.8595,27.1283); var x0 := Univers.ecl(266.405,-28.936); x0 = (x0-z*z.dot(x0)).normalized(); m_fond.set_shader_parameter("gal", Basis(x0, z.cross(x0), z).transposed())
	var sk := Sky.new(); sk.sky_material = m_fond; sk.radiance_size = Sky.RADIANCE_SIZE_32; sk.process_mode = Sky.PROCESS_MODE_QUALITY
	env.background_mode = Environment.BG_SKY; env.sky = sk; env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = Color(.3,.4,.6); env.ambient_light_energy = .7
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	if not u.leger:
		env.glow_enabled = true; env.glow_intensity = .55; env.glow_bloom = .03; env.glow_hdr_threshold = 1.0; env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	var we := WorldEnvironment.new(); we.environment = env; add_child(we)

func afficher(u: Univers, cx: float, cy: float, cz: float, choix: String, zoom_ciel: bool, voir_noms: bool) -> void:
	var f := u.foyer; var o := Vector3((f.sx+f.lx+cx)/Univers.PC, (f.sy+f.ly+cy)/Univers.PC, (f.sz+f.lz+cz)/Univers.PC); var d := o.length()
	m_et.set_shader_parameter("obs", o); m_li.set_shader_parameter("obs", o)
	var loin := smoothstep(3000.0, 9000.0, d); m_fond.set_shader_parameter("force", 1.0-loin)
	m_et.set_shader_parameter("taille", 1.0 if get_viewport().use_xr else clampf(get_viewport().get_visible_rect().size.y*get_viewport().get_screen_transform().get_scale().y/1080.0, .8, 3.0))
	m_et.set_shader_parameter("gain", .03 if jour else 2.2 if zoom_ciel else 1.1)
	var lv := (voir_lignes or choix != "") and d < 60.0 and not jour
	if li: li.visible = lv; m_li.set_shader_parameter("force", .55 if zoom_ciel else .16); m_li.set_shader_parameter("choix", float(noms[choix].i) if choix != "" else -1.0)
	for k in noms: noms[k].label.visible = not secret and ((lv and voir_noms and zoom_ciel and d < 5.0) or choix == k) and (not au_sol or vitre or noms[k].dir.dot(zenith) > .06)
