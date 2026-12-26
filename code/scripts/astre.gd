class_name Astre extends RefCounted
## Un lieu de l'univers. Les positions sont en kilometres, en double precision :
## sys = origine du systeme (depuis le Soleil), loc = position dans ce systeme.
var id := ""
var nom := ""
var cat := ""
var parent: Astre = null
var rayon := 1.0
var a := 0.0
var periode := 0.0
var incl := 0.0
var c1 := Color.GRAY
var c2 := Color.WHITE
var style := ""
var infos := ""
var texte := ""
var sx := 0.0
var sy := 0.0
var sz := 0.0
var lx := 0.0
var ly := 0.0
var lz := 0.0
var elem := []
var phase := 0.0
var pole := Vector3.UP
var noeud: Node3D
var mats: Array[ShaderMaterial] = []
var orbite: MeshInstance3D
var orbite_ech := 1.0
var label: Label3D
var solaire := false
var temperature := 0.0
var dir_ciel := Vector3.ZERO
var angle := 0.0
var dist := 0.0
var base := Basis.IDENTITY
var forme := Vector3.ONE

func vue() -> float:
	match style:
		"trounoir": return 24.0
		"nebuleuse", "anneau": return 2.1
		"amas", "globulaire": return 2.4
		"spirale", "irreguliere": return 2.3
		"etoile": return 4.2
		"iss", "hubble", "jwst", "voyager": return 2.6
	return 5.2 if id == "saturne" else 3.1

func vue_min() -> float:
	match style:
		"trounoir": return 5.0
		"nebuleuse", "anneau", "amas", "globulaire": return 0.15
		"spirale", "irreguliere": return 1.0 if id == "voielactee" else 0.2
		"etoile": return 1.25
		"iss", "hubble", "jwst", "voyager": return 1.1
	return 1.04
