class_name Boussole extends RefCounted
## Position et orientation du telephone, pour montrer le ciel qui est en face de lui.
## Repere local : x vers l'est, y vers le zenith, z vers le sud. Repere de l'ecran : x a droite, y en haut, z vers l'utilisateur.
class Ecoute: # Android appelle ces fonctions quand la position change ; on relit la position ailleurs
	func onLocationChanged(_l) -> void: pass
	func onProviderEnabled(_p) -> void: pass
	func onProviderDisabled(_p) -> void: pass
	func onStatusChanged(_p, _s, _e) -> void: pass
	func onFlushComplete(_c) -> void: pass

const DROITS := ["android.permission.ACCESS_FINE_LOCATION", "android.permission.ACCESS_COARSE_LOCATION"]
var coefs: Array = []
var lat := 48.86        # Paris tant que la position est inconnue
var lon := 2.35
var trouvee := false
var date_pos := 0
var declin := 0.0       # du nord magnetique au vrai nord, en degres vers l'est
var recalage := 0.0     # correction faite au doigt, en degres
var B := Basis.IDENTITY
var pret := false
var gyro := false
var aimant := false
var force := 0.0        # champ mesure, en microteslas
var t := 0.0
var faux := false       # essais sur PC, sans capteurs
var lm = null
var relais = null
var ecoute := Ecoute.new()

func demarrer() -> void:
	pret = false; recalage = 0.0; t = 0.0; calculer_declinaison()
	if OS.has_feature("android") and not autorise(): OS.request_permissions()

func autorise() -> bool:
	for d in OS.get_granted_permissions(): if d in DROITS: return true
	return false

func arreter() -> void:
	if lm != null and relais != null: lm.removeUpdates(relais)
	relais = null; lm = null

func suivre(dt: float) -> void:
	if faux: return
	t -= dt
	if t <= 0.0: t = 2.0; chercher()
	fusion(Input.get_gravity() if Input.get_gravity().length() > 1.0 else Input.get_accelerometer(), Input.get_magnetometer(), Input.get_gyroscope(), dt)

func chercher() -> void:
	if not Engine.has_singleton("AndroidRuntime") or not autorise(): return
	var jcw = Engine.get_singleton("JavaClassWrapper")
	if lm == null:
		lm = Engine.get_singleton("AndroidRuntime").getApplicationContext().getSystemService("location")
		if lm == null: return
		relais = jcw.create_proxy(ecoute, PackedStringArray(["android.location.LocationListener"])); var fil = jcw.wrap("android.os.Looper").getMainLooper()
		if relais != null: for p in ["gps", "network"]: lm.requestLocationUpdates(p, 5000, 0.0, relais, fil)
	for p in ["gps", "network", "fused", "passive"]:
		var l = lm.getLastKnownLocation(p)
		if l == null: continue
		var d := int(l.getTime())
		if d > date_pos: date_pos = d; placer(l.getLatitude(), l.getLongitude())

func placer(la: float, lo: float) -> void:
	lat = la; lon = lo; trouvee = true; calculer_declinaison()

func calculer_declinaison() -> void:
	declin = declinaison(lat, lon, 0.0, 1970.0+Time.get_unix_time_from_system()/31556952.0)

## Oriente l'ecran d'apres la pesanteur et la boussole ; le gyroscope suit les mouvements rapides.
## Godot donne la pesanteur vers le bas, et le champ magnetique d'Android change de signe.
func fusion(g: Vector3, m: Vector3, w: Vector3, dt: float) -> void:
	force = m.length(); aimant = force > 1.0
	if g.length() < 1.0: return
	if w.length() > 1e-5: gyro = true; B = (B*Basis(w.normalized(), w.length()*dt)).orthonormalized()
	var h := -g.normalized(); var e := (-m).cross(h)
	if not aimant or e.length() < .05*force: e = B.transposed()*Vector3.RIGHT; e -= h*e.dot(h)
	if e.length() < 1e-3: return
	e = e.normalized(); var a := Quaternion(Basis(e, h, e.cross(h)).transposed()); var b := Quaternion(B)
	if not pret or a.angle_to(b) > 1.0: B = Basis(a); pret = true
	else: B = Basis(b.slerp(a, 1.0-exp(-dt*(.9 if gyro else 5.0))))

func vue() -> Basis: return Basis(Vector3.UP, -deg_to_rad(declin+recalage))*B

## Vrai si un objet en metal ou un aimant fausse sans doute la boussole : la Terre donne de 22 a 67 microteslas.
func perturbee() -> bool: return aimant and (force < 18.0 or force > 78.0)

func declinaison(la: float, lo: float, alt: float, annee: float) -> float:
	if coefs.is_empty():
		for l in FileAccess.get_file_as_string("res://data/magnetisme.txt").split("\n"):
			if l != "" and not l.begins_with("#"): var c := l.strip_edges().split("|"); coefs.append([int(c[0]),int(c[1]),float(c[2]),float(c[3]),float(c[4]),float(c[5])])
	var f := deg_to_rad(clampf(la, -89.9, 89.9)); var l0 := deg_to_rad(lo); var a := 6378.137; var e2 := .0066943799901413; var n0 := a/sqrt(1.0-e2*sin(f)*sin(f))
	var p := (n0+alt)*cos(f); var z := (n0*(1.0-e2)+alt)*sin(f); var r := sqrt(p*p+z*z); var fc := asin(z/r); var s := sin(fc); var c := cos(fc)
	var P := []; for n in 14: P.append([]); P[n].resize(14); P[n].fill(0.0)
	P[0][0] = 1.0
	for n in range(1, 14):
		for m in n+1:
			if n == m: P[n][n] = c*P[n-1][n-1]*(1.0 if n == 1 else sqrt((2.0*n-1.0)/(2.0*n)))
			else: P[n][m] = ((2.0*n-1.0)*s*P[n-1][m]-(sqrt((n-1.0)*(n-1.0)-m*m)*P[n-2][m] if n > 1 and m <= n-2 else 0.0))/sqrt(float(n*n-m*m))
	var x := 0.0; var y := 0.0; var zz := 0.0; var dt := annee-2025.0
	for k in coefs:
		var n: int = k[0]; var m: int = k[1]; var g: float = k[2]+dt*k[4]; var h: float = k[3]+dt*k[5]; var q := pow(6371.2/r, n+2); var cm := cos(m*l0); var sm := sin(m*l0)
		var dp: float = (n+1.0)*s/c*P[n][m]-sqrt((n+1.0)*(n+1.0)-m*m)/c*P[n+1][m]
		x -= q*(g*cm+h*sm)*dp; y += q*m*(g*sm-h*cm)*P[n][m]/c; zz -= (n+1.0)*q*(g*cm+h*sm)*P[n][m]
	return rad_to_deg(atan2(y, x*cos(fc-f)-zz*sin(fc-f)))
