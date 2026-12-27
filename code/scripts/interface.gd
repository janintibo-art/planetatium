class_name Interface extends Control
## Menu des destinations, fiche educative, barre du temps, quiz. Sert aussi d'ecran flottant en VR.
const VIT := ["Pause","Temps réel","10 min/s","1 h/s","6 h/s","1 jour/s","10 jours/s","100 jours/s"]
const CONNUES := ["Ori","UMa","Cas","Cyg","Lyr","Leo","Sco","Tau","Gem","Cru","Peg","And","Boo","Aql","CMa","Sgr","Vir","Per","Aur","Her","Dra","Cen"]
const ORDRE := ["Étoile et planètes","Ciel de ce soir","Se poser ailleurs","Éclipses","Lieux à voir de près","Visites guidées","Vues d'ensemble","Comparer les tailles","Lunes","Planètes naines et astéroïdes","Engins spatiaux","Étoiles","Constellations","Exoplanètes","Nébuleuses et amas","Trous noirs","Galaxies"]
var main: Node
var arbre := Tree.new()
var cherche := LineEdit.new()
var titre := Label.new()
var sorte := Label.new()
var infos := RichTextLabel.new()
var date := Label.new()
var bvit := Button.new()
var bvis := Button.new()
var bloc: Control
var fiche: PanelContainer
var menu: PanelContainer
var bas: PanelContainer
var bmenu := Button.new()
var quiz: PanelContainer
var qt := Label.new()
var qr: Array[Button] = []
var bonne := ""
var points := 0
var expl := ""
var apres := ""
var pile: Array = []
var vus := {}
var total := 0
var parle := Button.new()
var lu := ""
var distl := Label.new()
var noir := ColorRect.new()
var hec := HBoxContainer.new()
var bec: Button
var bpos := Button.new()
var annonce := Label.new()
var monde_ici := ""
var bgps := Button.new()
var bvitre := Button.new()
var defil := ScrollContainer.new() # texte de la fiche : defile quand il est trop long pour l'ecran
var contenu := VBoxContainer.new()
var viseur := Viseur.new()
var avant_gps: Array = []

func style(c: Color, r := 14, m := 14) -> StyleBoxFlat:
	var s := StyleBoxFlat.new(); s.bg_color=c; s.set_corner_radius_all(r); s.set_content_margin_all(m); s.set_border_width_all(1); s.border_color=Color(.4,.6,1,.18); return s

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE
	var th := Theme.new(); th.default_font_size = 21; var bl := Color(.93,.96,1)
	for k in [["normal",Color(.12,.18,.32,.75)],["hover",Color(.20,.32,.56,.9)],["pressed",Color(.25,.45,.85,.95)],["focus",Color(0,0,0,0)]]:
		th.set_stylebox(k[0],"Button",style(k[1],10,10)); if k[0] in ["normal","focus"]: th.set_stylebox(k[0],"LineEdit",style(k[1],10,10))
	th.set_stylebox("panel","PanelContainer",style(Color(.025,.045,.10,.80))); th.set_stylebox("panel","Tree",StyleBoxEmpty.new()); th.set_stylebox("focus","Tree",StyleBoxEmpty.new())
	for k in ["selected","selected_focus"]: th.set_stylebox(k,"Tree",style(Color(.2,.4,.8,.6),8,4))
	th.set_stylebox("hovered","Tree",style(Color(.2,.35,.6,.35),8,4)); th.set_constant("v_separation","Tree",11); th.set_constant("scroll_speed","Tree",40); th.set_color("font_color","Tree",bl); th.set_color("guide_color","Tree",Color(1,1,1,.04)); theme = th
	menu = PanelContainer.new(); add_child(menu); menu.set_anchors_and_offsets_preset(PRESET_LEFT_WIDE); menu.offset_left=18; menu.offset_top=84; menu.offset_right=398; menu.offset_bottom=-100
	var vb := VBoxContainer.new(); vb.add_theme_constant_override("separation",10); menu.add_child(vb)
	cherche.placeholder_text = "Chercher un astre…"; cherche.clear_button_enabled = true; cherche.text_changed.connect(remplir); vb.add_child(cherche)
	arbre.hide_root = true; arbre.size_flags_vertical = SIZE_EXPAND_FILL; arbre.item_selected.connect(clic); vb.add_child(arbre)
	bmenu.text = "☰  Destinations"; bmenu.position = Vector2(18,18); bmenu.custom_minimum_size = Vector2(210,54); add_child(bmenu); bmenu.pressed.connect(func(): menu.visible = not menu.visible)
	var bf := Button.new(); bf.text = "Fiche"; bf.position = Vector2(238,18); bf.custom_minimum_size = Vector2(90,54); add_child(bf); bf.pressed.connect(func(): fiche.visible = not fiche.visible)
	var bc := Button.new(); bc.text = "Carnet"; bc.position = Vector2(338,18); bc.custom_minimum_size = Vector2(104,54); add_child(bc); bc.pressed.connect(montrer_carnet)
	bgps.text = "Mode GPS"; bgps.position = Vector2(452,18); bgps.custom_minimum_size = Vector2(140,54); add_child(bgps); bgps.pressed.connect(func(): main.mode_gps(not main.gps)); bgps.visible = OS.has_feature("android") and not OS.has_feature("vr") or "--gps" in OS.get_cmdline_user_args()
	bvitre.text = "Cacher la Terre"; bvitre.position = Vector2(624,18); bvitre.custom_minimum_size = Vector2(190,54); bvitre.visible = false; add_child(bvitre); bvitre.pressed.connect(func(): main.cacher_terre(not main.u.vitre))
	viseur.main = main; viseur.visible = false; viseur.mouse_filter = MOUSE_FILTER_IGNORE; add_child(viseur); viseur.set_anchors_and_offsets_preset(PRESET_FULL_RECT); move_child(viseur, 0)
	fiche = PanelContainer.new(); add_child(fiche); fiche.set_anchors_and_offsets_preset(PRESET_TOP_RIGHT); fiche.offset_left=-468; fiche.offset_right=-18; fiche.offset_top=18; fiche.offset_bottom=18; fiche.custom_minimum_size = Vector2(450,0); fiche.grow_horizontal = GROW_DIRECTION_BEGIN
	var fb := VBoxContainer.new(); fb.add_theme_constant_override("separation",8); fiche.add_child(fb)
	titre.add_theme_font_size_override("font_size",36); titre.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; sorte.add_theme_color_override("font_color",Color(.55,.75,1)); distl.add_theme_color_override("font_color",Color(.65,.72,.85)); distl.add_theme_font_size_override("font_size",18); distl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	infos.bbcode_enabled = true; infos.fit_content = true; infos.scroll_active = false; infos.mouse_filter = MOUSE_FILTER_IGNORE
	defil.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; defil.scroll_deadzone = 8; fb.add_child(defil); contenu.size_flags_horizontal = SIZE_EXPAND_FILL; contenu.add_theme_constant_override("separation",8); defil.add_child(contenu)
	for n in [titre,sorte,infos]: contenu.add_child(n)
	fb.add_child(distl)
	bpos.text = "Se poser ici"; bpos.focus_mode = FOCUS_NONE; bpos.visible = false; bpos.pressed.connect(func(): main.visite = []; main.aller(monde_ici)); fb.add_child(bpos)
	fb.add_child(hec); hec.visible = false; bec = bouton(hec,"Voir depuis l'espace",func(): main.voir_eclipse(main.eclipse.id, not main.eclipse.espace)); bouton(hec,"Rejouer",func(): main.voir_eclipse(main.eclipse.id, main.eclipse.espace))
	parle.text = "Écouter la fiche"; parle.pressed.connect(ecouter); fb.add_child(parle); parle.visible = DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH)
	bas = PanelContainer.new(); add_child(bas); bas.set_anchors_and_offsets_preset(PRESET_BOTTOM_WIDE); bas.offset_left=18; bas.offset_right=-18; bas.offset_top=-86; bas.offset_bottom=-14
	var h := HBoxContainer.new(); h.alignment = BoxContainer.ALIGNMENT_CENTER; h.add_theme_constant_override("separation",10); bas.add_child(h)
	date.custom_minimum_size = Vector2(232,0); h.add_child(date)
	bouton(h,"◀",func(): main.vit = maxi(0,main.vit-1)); bvit.custom_minimum_size = Vector2(140,0); bvit.pressed.connect(func(): main.vit = 0 if main.vit > 0 else 1); h.add_child(bvit); bouton(h,"▶",func(): main.vit = mini(7,main.vit+1))
	bouton(h,"  −  ",func(): main.zoomer(1.5)); bouton(h,"Zoom +",func(): main.zoomer(.62))
	bascule(h,"Orbites",func(v): main.u.voir_orbites = v); bascule(h,"Noms",func(v): main.u.voir_noms = v); bascule(h,"Constellations",func(v): main.ciel.voir_lignes = v); bascule(h,"Son",func(v): main.regler_son(v))
	bvis = bouton(h,"Visite",func(): main.lancer_visite()); bouton(h,"Quiz",poser); bouton(h,"Crédits",credits)
	quiz = PanelContainer.new(); add_child(quiz); quiz.set_anchors_and_offsets_preset(PRESET_CENTER_BOTTOM); quiz.offset_left=-330; quiz.offset_right=330; quiz.offset_top=-390; quiz.offset_bottom=-104; quiz.visible = false
	var q := VBoxContainer.new(); quiz.add_child(q); qt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; qt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; q.add_child(qt); var g := GridContainer.new(); g.columns = 2; q.add_child(g)
	for i in 4:
		var b := Button.new(); b.custom_minimum_size = Vector2(310,52); b.pressed.connect(func(): repondre(b)); g.add_child(b); qr.append(b)
	var hq := HBoxContainer.new(); hq.alignment = BoxContainer.ALIGNMENT_CENTER; q.add_child(hq); bouton(hq,"Question suivante",poser); bouton(hq,"Fermer",echap)
	annonce.add_theme_font_size_override("font_size",34); annonce.add_theme_color_override("font_color",Color(1,.84,.4)); annonce.add_theme_constant_override("outline_size",12); annonce.add_theme_color_override("font_outline_color",Color(0,0,0,.8)); annonce.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; annonce.mouse_filter = MOUSE_FILTER_IGNORE; annonce.modulate.a = 0.0; add_child(annonce); annonce.set_anchors_and_offsets_preset(PRESET_TOP_WIDE); annonce.offset_top = 96; annonce.offset_bottom = 150
	noir.color = Color(0,0,0,0); noir.mouse_filter = MOUSE_FILTER_IGNORE; add_child(noir); noir.set_anchors_and_offsets_preset(PRESET_FULL_RECT); move_child(noir, 0)
	remplir("")

func fondu() -> void:
	if main.vr or not main.captures.is_empty(): return
	noir.color.a = 1.0; create_tween().tween_property(noir, "color:a", 0.0, .9)

func bouton(p: Control, t: String, f: Callable) -> Button:
	var b := Button.new(); b.text=t; b.focus_mode=FOCUS_NONE; b.pressed.connect(f); p.add_child(b); return b

func bascule(p: Control, t: String, f: Callable) -> void:
	var b := Button.new(); b.text=t; b.toggle_mode=true; b.button_pressed=true; b.focus_mode=FOCUS_NONE; b.toggled.connect(f); p.add_child(b)

func simple(s: String) -> String:
	s = s.to_lower()
	for k in ["éèêëe","àâäa","îïi","ôöo","ûùüu","çc"]:
		for i in k.length()-1: s = s.replace(k[i], k[-1])
	return s

func remplir(f: String) -> void:
	arbre.clear(); var rac := arbre.create_item(); var q := simple(f.strip_edges())
	for cat in ORDRE:
		var l := []
		if cat == "Constellations":
			for k in main.ciel.noms: l.append([k, main.ciel.noms[k].nom])
			l.sort_custom(func(a,b): return simple(a[1]) < simple(b[1]))
		elif cat in ["Se poser ailleurs","Éclipses","Ciel de ce soir","Visites guidées","Vues d'ensemble","Comparer les tailles"]:
			var src: Dictionary = {"Se poser ailleurs":main.mondes,"Éclipses":main.eclipses,"Ciel de ce soir":main.sols,"Visites guidées":main.visites,"Vues d'ensemble":main.vues,"Comparer les tailles":main.tailles}[cat]
			for k in src: l.append([k, src[k].nom])
		elif cat == "Lieux à voir de près":
			for k in main.u.lieux: l.append([k, main.u.lieux[k].nom+"  ("+main.u.lieux[k].astre.nom+")"])
		else:
			for x in main.u.astres: if x.cat == cat: l.append([x.id, x.nom+("" if cat != "Lunes" else "  ("+x.parent.nom+")")])
		if q != "": l = l.filter(func(a): return simple(a[1]).contains(q))
		if l.is_empty(): continue
		var it := arbre.create_item(rac); it.set_text(0,"%s  (%d)" % [cat,l.size()]); it.set_custom_color(0,Color(.55,.75,1)); it.collapsed = q == "" and cat != ORDRE[0]
		for a in l: var e := arbre.create_item(it); e.set_text(0,a[1]); e.set_metadata(0,a[0])

func clic() -> void:
	var it := arbre.get_selected()
	if it == null: return
	if it.get_metadata(0) == null: it.collapsed = not it.collapsed; it.deselect.call_deferred(0); return
	main.visite = []; quiz.visible = false; main.u.voir_noms = true; main.ciel.secret = false; fiche.visible = not main.gps; main.aller(it.get_metadata(0)); if main.gps: menu.visible = false

func remplir_fiche(n: String, s: String, inf: String, t: String) -> void:
	bpos.visible = false; titre.text = n; sorte.text = s; var b := ""
	for l in inf.split(";", false): var k := l.split(":", true, 1); b += "[color=#8fb4ff]%s :[/color] %s\n" % [k[0], k[1].strip_edges() if k.size() > 1 else ""]
	infos.text = b+("\n" if b != "" else "")+t; lu = n+". "+t; defil.scroll_vertical = 0; ajuster_fiche.call_deferred()
	if DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH): DisplayServer.tts_stop()

func montrer_astre(x: Astre) -> void:
	if quiz.visible: fiche.visible = false
	var s := x.cat
	if x.cat == "Lunes": s = "Lune de "+x.parent.nom
	elif x.id == "soleil": s = "Notre étoile"
	elif x.cat == "Étoile et planètes": s = "Planète"
	remplir_fiche(x.nom, s, x.infos, x.texte); monde_ici = main.monde_de(x.id); bpos.visible = monde_ici != ""

func montrer_eclipse(e: Dictionary) -> void:
	remplir_fiche(e.nom, "Éclipse de Soleil" if e.solaire else "Éclipse de Lune", e.infos, e.texte+("\n\nDans la réalité, ne regarde jamais le Soleil sans lunettes spéciales pour éclipse." if e.solaire else ""))
	hec.visible = true; bec.text = "Voir depuis le sol" if main.eclipse.espace else "Voir depuis l'espace"

func montrer_monde(m: Dictionary) -> void:
	remplir_fiche(m.nom, "Se poser ailleurs", m.infos, m.texte+"\n\nL'heure a été réglée pour bien voir le paysage. Fais glisser pour regarder autour de toi, et accélère le temps pour voir le Soleil bouger.")

func montrer_carnet() -> void:
	fiche.visible = true; quiz.visible = false; var b := ""; var tout: Array = main.destinations(); var o := 0; var l: Array = main.medailles()
	for m in l: o += int(m[2]); b += "[color=%s]%s %s[/color]\n%s" % ["#ffd666" if m[2] else "#8fb4ff", "★" if m[2] else "☆", m[0], "" if m[2] else "[font_size=17][color=#9fb0cc]"+m[1][0].to_upper()+m[1].substr(1)+" ("+m[3]+")[/color][/font_size]\n"]
	remplir_fiche("Mon carnet", "%d destinations vues sur %d, %d médailles sur %d" % [main.vus(tout), tout.size(), o, l.size()], "", ""); infos.text = b; lu = "Tu as visité %d destinations sur %d, et gagné %d médailles." % [main.vus(tout), tout.size(), o]

func annoncer(t: String) -> void:
	annonce.text = t; var w := create_tween(); w.tween_property(annonce, "modulate:a", 1.0, .4); w.tween_interval(3.5); w.tween_property(annonce, "modulate:a", 0.0, .8)

func montrer_gps(v: bool) -> void:
	if v: avant_gps = [menu.visible, fiche.visible, main.u.voir_orbites]; menu.visible = false; fiche.visible = false; quiz.visible = false; main.u.voir_orbites = false
	else: menu.visible = avant_gps[0]; fiche.visible = true; main.u.voir_orbites = avant_gps[2]
	bas.visible = not v; viseur.visible = v; bvitre.visible = v; bgps.text = "Quitter le GPS" if v else "Mode GPS"

func montrer_vitre(v: bool) -> void: bvitre.text = "Montrer la Terre" if v else "Cacher la Terre"

func finir_eclipse() -> void: hec.visible = false

func montrer_sol(l: Dictionary, attendu: bool) -> void:
	remplir_fiche("Le ciel vu de "+l.nom, "Ciel de ce soir", l.infos, l.texte+("\n\nIl y faisait encore jour : l'heure a été avancée au début de la nuit." if attendu else "")+"\n\nFais glisser pour regarder autour de toi. Accélère le temps pour voir le ciel tourner, ou choisis une constellation pour la trouver.")

func montrer_taille(l: Dictionary) -> void:
	remplir_fiche(l.nom, "Comparer les tailles", "", l.texte+"\n\nLes tailles sont à l'échelle, pas les distances. Fais glisser pour te déplacer, et zoome pour approcher.")

func taire() -> void:
	if DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH): DisplayServer.tts_stop()

func parle_encore() -> bool:
	return DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH) and DisplayServer.tts_is_speaking()

func lire() -> void:
	if not DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH): return
	var v := DisplayServer.tts_get_voices_for_language("fr")
	if v.size() > 0: DisplayServer.tts_stop(); DisplayServer.tts_speak(lu, v[0])

func montrer_lieu(l: Dictionary) -> void:
	remplir_fiche(l.nom, "Lieu à voir de près, sur "+("la " if l.astre.id in ["lune","terre"] else "")+l.astre.nom, l.infos, l.texte)

func montrer_constellation(c: Dictionary) -> void:
	remplir_fiche(c.nom, "Constellation", "Abréviation officielle: "+c.abr, c.texte if c.texte != "" else "Une des 88 constellations officielles du ciel. Ses étoiles semblent voisines, mais elles sont en réalité à des distances très différentes.")

func credits() -> void:
	fiche.visible = true
	remplir_fiche("Crédits", "Sources des données", "Cartes des planètes: Solar System Scope, licence CC BY 4.0;Pluton, Cérès, Vesta et onze lunes: USGS, NASA, JPL, ESA, DLR (recadrées, teintées et complétées);Étoiles: HYG 4.1, David Nash, licence CC BY-SA 4.0;Constellations: d3-celestial, Olaf Frohn, licence BSD;Nord magnétique: modèle WMM2025, NOAA et British Geological Survey;Moteur: Godot Engine, licence MIT", "Les positions des planètes suivent les éléments orbitaux publiés par le JPL. Celles des petites lunes et des planètes naines sont approchées. Du côté nuit, une lumière d'appoint éclaire les lieux à voir de près. Les nébuleuses, trous noirs, galaxies, exoplanètes et lunes sans carte sont des vues d'artiste.")

func ecouter() -> void:
	if DisplayServer.tts_is_speaking(): DisplayServer.tts_stop(); return
	var v := DisplayServer.tts_get_voices_for_language("fr")
	if v.size() > 0: DisplayServer.tts_speak(lu, v[0])
	else: parle.text = "Aucune voix française installée"

func nombre(v: float) -> String:
	if v >= 1e6: return ("%.1f millions de" % (v/1e6)).replace(".",",")
	var s := str(int(v)); var r := ""
	for i in s.length(): r += s[i]; if (s.length()-i-1)%3 == 0 and i < s.length()-1: r += " "
	return r

func distance(km: float) -> String:
	if km > .05*Univers.AL: return (("%.2f" % (km/Univers.AL)) if km < 100*Univers.AL else nombre(km/Univers.AL)).replace(".",",")+" années-lumière"
	if km < 10.0: return "%d m" % int(km*1000)
	return nombre(km)+" km"

## La fiche s'arrete au-dessus de la barre du bas : le texte defile, les boutons restent visibles.
func limite_fiche() -> float: return size.y-(100.0 if bas.visible else 140.0)

func ajuster_fiche() -> void:
	var dq := minf(0.0, size.x*.5-810.0); quiz.offset_left = -330.0+dq; quiz.offset_right = 330.0+dq
	var fixe := fiche.get_combined_minimum_size().y-defil.custom_minimum_size.y; var h := ceilf(minf(contenu.get_combined_minimum_size().y, maxf(80.0, limite_fiche()-fiche.position.y-fixe)))
	if h != defil.custom_minimum_size.y: defil.custom_minimum_size.y = h
	if fiche.size.y > fiche.get_combined_minimum_size().y+.5: fiche.size = Vector2(450,0)

func actualiser() -> void:
	ajuster_fiche()
	var d := Time.get_datetime_dict_from_unix_time(int((main.u.jd-2440587.5)*86400.0)); date.text = "%02d/%02d/%d  %02d:%02d UTC" % [d.day,d.month,d.year,d.hour,d.minute]
	bvit.text = "Automatique" if main.eclipse.get("auto", false) else VIT[main.vit]; bvis.text = "Visite" if main.visite.is_empty() else "Arrêter"
	main.musique.volume_db = lerpf(main.musique.volume_db, -24.0 if Engine.get_process_frames()%30 == 0 and parle_encore() else -15.0, .02)
	if not main.eclipse.is_empty():
		var e: Dictionary = main.eclipse
		if e.espace: distl.text = "Cherche la tache sombre : c'est l'ombre de la Lune sur la Terre" if e.solaire else "La Lune traverse l'ombre de la Terre"
		else: distl.text = ("Éclipse totale !" if e.get("totale", false) else "L'anneau de feu !" if e.get("anneau", false) else "%s à %d %%" % ["Soleil caché" if e.solaire else "Lune dans l'ombre", int(e.cache*100.0)])
		return
	if not main.sol.is_empty(): distl.text = "Tu regardes vers %s, à %d° de hauteur" % [["le nord","le nord-est","l'est","le sud-est","le sud","le sud-ouest","l'ouest","le nord-ouest"][int(round(main.az/45.0))%8], int(main.haut)]; return
	if not main.compar.is_empty(): distl.text = ""; return
	var x: Astre = main.u.foyer; distl.text = "" if main.ciel_mode else "Vous êtes à %s de %s" % [distance(maxf(0,x.dist-(x.rayon if x.style not in ["iss","hubble","jwst","voyager","nebuleuse","anneau","amas","globulaire","spirale","irreguliere"] else 0.0))), "la surface" if x.style not in ["iss","hubble","jwst","voyager","nebuleuse","anneau","amas","globulaire","spirale","irreguliere","trounoir","gaz","etoile"] else "votre destination"]

func poser() -> void:
	main.visite = []; quiz.visible = true; fiche.visible = false; menu.visible = false; expl = ""; main.u.voir_noms = false; main.ciel.secret = true
	var ch: Array = []; var but := ""; var genre := randi()%3
	if genre == 0:
		var l: Array = main.u.astres.filter(func(x): return x.cat in ["Étoile et planètes","Lunes","Engins spatiaux","Galaxies"] and x.id != "voielactee" and x.rayon > .001)
		var x: Astre = l.pick_random(); var memes: Array = l.filter(func(y): return y.cat == x.cat and y != x); memes.shuffle()
		bonne = x.nom; but = x.id; ch = [x.nom]; qt.text = "Quel est cet astre ?" if x.cat != "Engins spatiaux" else "Quel est cet engin ?"
		for y in memes.slice(0,3): ch.append(y.nom)
	elif genre == 1:
		var k: Array = CONNUES.duplicate(); k.shuffle(); but = k[0]; bonne = main.ciel.noms[but].nom; qt.text = "Quelle est cette constellation ?"
		for y in k.slice(0,4): ch.append(main.ciel.noms[y].nom)
	else:
		if pile.is_empty(): pile = main.u.lignes("quiz"); pile.shuffle()
		var q: PackedStringArray = pile.pop_back(); qt.text = q[0]; bonne = q[1]; ch = [q[1],q[2],q[3],q[4]]; expl = q[5]; but = q[6]
	vus[genre] = vus.get(genre,0)+1; ch.shuffle(); apres = but if genre == 2 else ""
	for i in 4:
		qr[i].visible = i < ch.size(); qr[i].disabled = false; qr[i].modulate = Color.WHITE
		if i < ch.size(): qr[i].text = ch[i]
	if genre != 2: main.aller(but); fiche.visible = false

func repondre(b: Button) -> void:
	total += 1; var ok := b.text == bonne; points += int(ok); if ok: main.noter("", true)
	main.ciel.secret = false
	for r in qr: r.disabled = true; r.modulate = Color(.5,1,.6) if r.text == bonne else (Color(1,.5,.5) if r == b else Color(1,1,1,.5))
	qt.text = ("Bravo ! " if ok else "Non. ")+("La réponse est : %s." % bonne)+(" "+expl if expl != "" else "")+"   Score : %d sur %d" % [points,total]
	if apres != "": main.aller(apres)
	fiche.visible = true

func echap() -> void:
	if quiz.visible: quiz.visible = false; fiche.visible = true; menu.visible = true; main.u.voir_noms = true; main.ciel.secret = false
	else: main.visite = []

func basculer() -> void: visible = not visible
