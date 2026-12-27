class_name Viseur extends Control
## Mode GPS : repere central, fleche vers l'astre cherche et texte sur ce qui est en face du telephone.
const COTES := ["le nord","le nord-est","l'est","le sud-est","le sud","le sud-ouest","l'ouest","le nord-ouest"]
var main: Node

func _process(_dt: float) -> void: if visible: queue_redraw()

func ligne(t: String, y: float, taille: int, c: Color) -> void:
	var f := get_theme_default_font(); var x := size.x*.5-f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, taille).x*.5
	draw_string_outline(f, Vector2(x,y), t, HORIZONTAL_ALIGNMENT_LEFT, -1, taille, 10, Color(0,0,0,.8)); draw_string(f, Vector2(x,y), t, HORIZONTAL_ALIGNMENT_LEFT, -1, taille, c)

func _draw() -> void:
	var c := size*.5; var bl := Color(.8,.88,1); var ja := Color(1,.84,.4); var b: Boussole = main.bous
	draw_arc(c, 26.0, 0.0, TAU, 40, Color(bl, .45), 2.0, true)
	var titre := ""; var nom := ""
	if main.cherche_ciel != "":
		nom = main.ciel.noms[main.cherche_ciel].nom if main.ciel.noms.has(main.cherche_ciel) else main.u.par_id[main.cherche_ciel].nom
		var v: Vector3 = main.vise; var a := rad_to_deg(acos(clampf(-v.z,-1.0,1.0))); var sous: bool = main.dir_ciel(main.cherche_ciel).dot(main.repere_sol().y) < 0.0
		if a > 6.0:
			var d := Vector2(v.x, -v.y).normalized(); if d == Vector2.ZERO: d = Vector2.RIGHT
			var n := d.orthogonal(); var p := c+d*150.0; draw_colored_polygon(PackedVector2Array([p, p-d*62.0+n*30.0, p-d*46.0, p-d*62.0-n*30.0]), ja)
			titre = nom+" : suis la flèche"
		else: titre = nom+" est en face de toi"
		if sous and not main.u.vitre: titre = nom+" est sous l'horizon : touche « Cacher la Terre »"
		elif sous and a <= 6.0: titre = nom+" est en face de toi, de l'autre côté de la Terre"
	else:
		var k: String = main.en_face(); if k != "" and (main.haut > -5.0 or main.u.vitre): titre = "En face : "+main.ciel.noms[k].nom
	ligne(titre, size.y-104.0, 36, ja)
	ligne("Tu regardes vers %s, à %d° %s" % [COTES[int(round(main.az/45.0))%8], absi(int(main.haut)), "sous l'horizon" if main.haut <= -1.0 else "de hauteur"], size.y-62.0, 24, bl)
	var aide := "Choisis un astre dans Destinations pour le trouver. Si le ciel est décalé, fais-le glisser du doigt."
	if not b.pret: aide = "Je ne reçois pas les capteurs de mouvement de ce téléphone."
	elif not b.aimant: aide = "Pas de boussole sur ce téléphone : fais glisser le ciel pour le mettre à sa place."
	elif b.perturbee(): aide = "Boussole perturbée : éloigne le téléphone du métal et dessine un 8 dans l'air."
	elif not b.trouvee: aide = "Position inconnue, je montre le ciel de Paris. Active la localisation du téléphone."
	ligne(aide, size.y-24.0, 21, Color(bl, .85))
