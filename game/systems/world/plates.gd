class_name Plates extends Node
## A number plate of its own for every vehicle near you. The models all carry the same painted one; close by, a plate with the real number
## is laid over it: black on white, black on yellow for hire and goods, white on green for electric ones.
const FAR := 18.0
const HIRE := ["cargoauto", "shareauto", "parcel", "container", "garbage", "hydra", "roller", "foodtruck", "gaslorry", "minibus", "ebus", "harvester", "towtruck", "icecream", "canelorry", "erick", "traveller", "mixer", "tanker", "schoolbus", "decker", "taxi", "auto", "bus", "coach", "tourer", "lorry", "tipper", "pickup", "van"]
var main: Node
var _t := 0.0
static var _spots := {}            # kind of vehicle -> [[place on the model, width, height], ...]
static var _mats := {}
## Finds the painted plates in the model: the four-cornered pieces with the plate's part of the picture.
static func spots(k: String, m: Node3D) -> Array:
	if _spots.has(k): return _spots[k]
	var o := []
	for mi: MeshInstance3D in m.find_children("*", "MeshInstance3D", true, false):
		if mi.name in ["lite", "pool"] or mi.mesh == null or mi.has_meta("full"): continue
		for i in mi.mesh.get_surface_count():
			var q := mi.mesh.surface_get_material(i); if q == null or q.resource_name != "signs": continue
			var A := mi.mesh.surface_get_arrays(i); var V: PackedVector3Array = A[Mesh.ARRAY_VERTEX]; var U: PackedVector2Array = A[Mesh.ARRAY_TEX_UV]; var N: PackedVector3Array = A[Mesh.ARRAY_NORMAL]
			for j in range(0, V.size() - 3, 4):
				var lo := Vector2(9, 9); var hi := Vector2(-9, -9); for z in 4: lo = lo.min(U[j + z]); hi = hi.max(U[j + z])
				if lo.y < 0.93 or hi.x - lo.x < 0.2: continue
				var c := Vector3.ZERO; var l := Vector3.ZERO; var t := Vector3.ZERO
				for z in 4: c += V[j + z] / 4.0; l += V[j + z] * (0.5 if U[j + z].x > (lo.x + hi.x) / 2 else -0.5); t += V[j + z] * (0.5 if U[j + z].y < (lo.y + hi.y) / 2 else -0.5)
				var x := l.normalized(); var y := t.normalized(); o.append([(mi.transform if mi != m else Transform3D()) * Transform3D(Basis(x, y, x.cross(y)), c + N[j] * 0.006), l.length(), t.length()])
	_spots[k] = o; return o
static func number(o: Node3D) -> String:
	if o is Vehicle: return str(o.get_meta("st").plate) if o.has_meta("st") else Garage.plate(o)
	if not o.has_meta("num"): o.set_meta("num", Garage.plate(o))
	return o.get_meta("num")
static func colours(k: String) -> Array: return [Color("ffcf1f"), Color("111111")] if k in HIRE else ([Color("1c8a46"), Color.WHITE] if k == "escooter" else [Color("f4f4f0"), Color("111111")])
static func put(o: Node3D) -> void:
	var t := number(o); o.set_meta("np", t); var m: Node3D = o._model; if m == null: return
	for old in m.find_children("np_*", "", false, false): old.free()
	if o.has_meta("st") and o.get_meta("st").get("kit", {}).has("plate"): return      # one chosen in the garage
	_paint(o, m); var q := colours(o.kind); var f := Style.font(false, 800); var n := 0
	for s in spots(o.kind, m):
		var w: float = s[1]; var h: float = s[2]; var p := MeshInstance3D.new(); var g := QuadMesh.new(); g.size = Vector2(w, h); p.mesh = g; p.name = "np_%d" % n; n += 1
		if not _mats.has(q[0]): var a := StandardMaterial3D.new(); a.albedo_color = q[0]; a.roughness = 0.55; _mats[q[0]] = a
		p.material_override = _mats[q[0]]; p.transform = s[0]; p.position = Shapes.moved(m, p.position); p.visibility_range_end = FAR; p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.add_child(p)
		var l := Label3D.new(); l.text = t; l.font = f; l.font_size = 48; l.outline_size = 0; l.shaded = true; l.double_sided = false; l.modulate = q[1]; l.pixel_size = minf(w * 0.90 / maxf(1.0, f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 48).x), h * 0.92 / 48.0); l.position.z = 0.004; l.visibility_range_end = FAR; p.add_child(l)
# --- words painted on the back, as every driver has his own ---------------------------------------
## kind: [height of the words, width, height of the letters, colour]
const BACK := {"taxi": [1.17, 0.95, 0.13, Color(0.96, 0.96, 0.92)], "auto": [1.33, 0.95, 0.14, Color(0.10, 0.10, 0.10)], "lorry": [1.625, 1.7, 0.20, Color(0.98, 0.94, 0.80)], "tipper": [1.55, 1.7, 0.22, Color(0.98, 0.94, 0.80)], "van": [1.50, 1.1, 0.14, Color(0.96, 0.96, 0.92)], "pickup": [0.78, 1.1, 0.14, Color(0.98, 0.94, 0.80)]}
const SAY := {"ta": ["அம்மா துணை", "அன்பே கடவுள்", "மெதுவாக செல்", "யாதும் ஊரே", "நன்றி, மீண்டும் வருக"], "ml": ["അമ്മ", "സ്നേഹം", "സാവധാനം പോകൂ", "നന്ദി"], "kn": ["ತಾಯಿಯ ಆಶೀರ್ವಾದ", "ನಿಧಾನವಾಗಿ ಚಲಿಸಿ", "ಧನ್ಯವಾದ"], "te": ["అమ్మ ఆశీర్వాదం", "నెమ్మదిగా వెళ్ళు", "ధన్యవాదాలు"], "hi": ["माँ का आशीर्वाद", "फिर मिलेंगे", "धीरे चलो", "धन्यवाद"],
	"en": ["Horn OK Please", "Keep distance", "Slow drive, long life", "No hurry, no worry", "My mother's gift", "Smile, please", "Mind it", "Wife waits at home. Drive slow", "Friend of the road", "If you can read this,\ngo back a little"]}
static var _rear := {}
## Where the back of a model is at this height: [z, how much it leans]. Asked once for each kind.
static func rear(k: String, m: Node3D, y: float) -> Array:
	if _rear.has(k): return _rear[k]
	var z := [INF, INF]
	for mi: MeshInstance3D in m.find_children("*", "MeshInstance3D", true, false):
		if mi.name in ["lite", "pool"] or mi.mesh == null: continue
		var T := Transform3D(); var q: Node = mi; while q != m and q is Node3D: T = q.transform * T; q = q.get_parent()
		var F := mi.mesh.get_faces()
		for i in range(0, F.size() - 2, 3):
			var a := T * F[i]; var b := T * F[i + 1]; var c := T * F[i + 2]
			for h in 2:
				var g := Vector2(0.03, y + (0.07 if h else -0.07)); var A := Vector2(a.x, a.y); var B := Vector2(b.x, b.y); var C := Vector2(c.x, c.y); var d := (B - A).cross(C - A); if absf(d) < 1e-7: continue
				var u := (g - A).cross(C - A) / d; var v := (B - A).cross(g - A) / d; if u < -0.001 or v < -0.001 or u + v > 1.001: continue
				z[h] = minf(z[h], a.z + (b.z - a.z) * u + (c.z - a.z) * v)
	_rear[k] = [] if z[0] == INF or z[1] == INF else [(z[0] + z[1]) / 2, atan2(z[1] - z[0], 0.14)]; return _rear[k]
static func words(o: Node3D) -> String:
	var h := absi(hash(number(o))); if h % 5 == 0: return ""
	var lg: String = Local.LANG.get(World.P.head.get("state", ""), "hi") if World.P else "en"; var L: Array = SAY[lg if h % 2 else "en"]; return L[(h / 10) % L.size()]
static func _paint(o: Node3D, m: Node3D) -> void:
	if not BACK.has(o.kind): return
	var t := words(o); if t == "": return
	var q: Array = BACK[o.kind]; var r := rear(o.kind, m, q[0]); if r.is_empty() or absf(r[1]) > 1.2: return
	var l := Label3D.new(); l.name = "np_say"; l.text = t; l.font = Style.font(false, 700); l.font_size = 64; l.outline_size = 0; l.shaded = true; l.double_sided = false; l.modulate = q[3]; var z := l.font.get_multiline_string_size(t, HORIZONTAL_ALIGNMENT_CENTER, -1, 64); l.pixel_size = minf(q[1] / maxf(1.0, z.x), q[2] * (1.6 if "\n" in t else 1.0) / maxf(1.0, z.y))
	l.transform = Transform3D(Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, r[1]), Vector3(0, q[0], r[0] - 0.02)); l.visibility_range_end = 32; m.add_child(l)
func _process(dt: float) -> void:
	_t -= dt; if _t > 0 or main.state != main.PLAY: return
	_t = 0.12; var c := get_viewport().get_camera_3d(); if c == null: return
	for L in [main.vehicles, main.traffic.cars]:
		for o in L:
			if is_instance_valid(o) and (not o.has_meta("np") or o is Vehicle and o.has_meta("st") and o.get_meta("np") != str(o.get_meta("st").plate)) and o.global_position.distance_squared_to(c.global_position) < 484.0: put(o); return      # one at a time
# --- done behind the loading screen: looking for the plates and the back of a model took up to 50 ms, felt when the first taxi came near ---
static func ready_for(k: String, m: Node3D) -> void:
	spots(k, m); if BACK.has(k): rear(k, m, BACK[k][0])
static func texts() -> Array[Node3D]:
	var o: Array[Node3D] = []; var lg: String = Local.LANG.get(World.P.head.get("state", ""), "hi") if World.P else "en"
	for L in [SAY.get(lg, []), SAY["en"]]: for t in L: var l := Label3D.new(); l.text = t; l.font = Style.font(false, 700); l.font_size = 64; l.outline_size = 0; o.append(l)
	var n := Label3D.new(); n.text = "TN KL KA AP TS MH DL WB GJ RJ UP 0123456789"; n.font = Style.font(false, 800); n.font_size = 48; n.outline_size = 0; o.append(n); return o
