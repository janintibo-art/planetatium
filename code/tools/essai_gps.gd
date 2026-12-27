extends SceneTree
## Compare la declinaison aux valeurs publiees et verifie l'orientation. Usage : --script tools/essai_gps.gd -- fichier_valeurs_WMM
func _init() -> void:
	var b := Boussole.new(); var pire := 0.0; var n := 0
	for l in FileAccess.get_file_as_string(OS.get_cmdline_user_args()[0]).split("\n"):
		var v := l.split(" ", false)
		if v.size() < 18 or l.begins_with("#"): continue
		n += 1; pire = maxf(pire, absf(wrapf(b.declinaison(float(v[2]), float(v[3]), float(v[1]), float(v[0]))-float(v[4]), -180.0, 180.0)))
	print("declinaison : ", n, " valeurs, ecart max ", pire, " deg")
	var alea := RandomNumberGenerator.new(); alea.seed = 4; pire = 0.0; var lent := 0.0; var signe := 0.0
	for k in 500: # telephone tenu n'importe comment : le champ d'Android vise le nord magnetique et plonge de 64 degres
		var vrai := Basis(Quaternion(alea.randfn(), alea.randfn(), alea.randfn(), alea.randfn()).normalized()); var d := vrai.transposed()
		var g := d*Vector3(0,-9.81,0); var m := -(d*Vector3(0,-sin(deg_to_rad(64)),-cos(deg_to_rad(64))))*48.0
		b.pret = false; b.fusion(g, m, Vector3.ZERO, .016); pire = maxf(pire, Quaternion(b.B).angle_to(Quaternion(vrai)))
		var w := Vector3(alea.randfn(), alea.randfn(), alea.randfn())*1.5 # puis mouvement de deux secondes
		for i in 120:
			vrai = (vrai*Basis(w.normalized(), w.length()/60.0)).orthonormalized(); d = vrai.transposed()
			b.fusion(d*Vector3(0,-9.81,0), -(d*Vector3(0,-sin(deg_to_rad(64)),-cos(deg_to_rad(64))))*48.0, w, 1.0/60.0)
		lent = maxf(lent, Quaternion(b.B).angle_to(Quaternion(vrai)))
	print("orientation immobile : ecart max ", rad_to_deg(pire), " deg ; en mouvement : ", rad_to_deg(lent), " deg")
	# Ecran debout, dos au nord : on doit regarder le nord a l'horizon ; un quart de tour vers la droite mene a l'est.
	b = Boussole.new(); b.fusion(Vector3(0,-9.81,0), Vector3(0,43,20), Vector3.ZERO, .016); var f := -(b.vue().z); print("face nord : ", f.snapped(Vector3.ONE*.01), " attendu (0, 0, -1)")
	b.recalage = 90.0; f = -(b.vue().z); print("90 degres vers l'est : ", f.snapped(Vector3.ONE*.01), " attendu (1, 0, 0)")
	b.recalage = 0.0; b.pret = false; b.fusion(Vector3(0,0,-9.81), Vector3(0,-20,43), Vector3.ZERO, .016); print("pose sur une table, ecran en haut : ", (-(b.vue().z)).snapped(Vector3.ONE*.01), " attendu (0, -1, 0)")
	quit()
