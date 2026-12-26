class_name Plates extends Node
## A number plate of its own for every vehicle near you. The models all carry the same painted one; close by, a plate with the real number
## is laid over it: black on white, black on yellow for hire and goods, white on green for electric ones.
const FAR := 18.0
const HIRE := ["taxi", "auto", "bus", "coach", "lorry", "tipper", "pickup", "van"]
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
	var q := colours(o.kind); var f := Style.font(false, 800); var n := 0
	for s in spots(o.kind, m):
		var w: float = s[1]; var h: float = s[2]; var p := MeshInstance3D.new(); var g := QuadMesh.new(); g.size = Vector2(w, h); p.mesh = g; p.name = "np_%d" % n; n += 1
		if not _mats.has(q[0]): var a := StandardMaterial3D.new(); a.albedo_color = q[0]; a.roughness = 0.55; _mats[q[0]] = a
		p.material_override = _mats[q[0]]; p.transform = s[0]; p.visibility_range_end = FAR; p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.add_child(p)
		var l := Label3D.new(); l.text = t; l.font = f; l.font_size = 48; l.outline_size = 0; l.shaded = true; l.double_sided = false; l.modulate = q[1]; l.pixel_size = minf(w * 0.90 / maxf(1.0, f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 48).x), h * 0.92 / 48.0); l.position.z = 0.004; l.visibility_range_end = FAR; p.add_child(l)
func _process(dt: float) -> void:
	_t -= dt; if _t > 0 or main.state != main.PLAY: return
	_t = 0.12; var c := get_viewport().get_camera_3d(); if c == null: return
	for L in [main.vehicles, main.traffic.cars]:
		for o in L:
			if is_instance_valid(o) and (not o.has_meta("np") or o is Vehicle and o.has_meta("st") and o.get_meta("np") != str(o.get_meta("st").plate)) and o.global_position.distance_squared_to(c.global_position) < 484.0: put(o); return      # one at a time
