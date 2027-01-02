class_name Shapes
## The body shop: every model of every maker gets a body of its own. The sheet metal of the kind is drawn longer or shorter in front and behind, the roof higher or lower,
## the rear glass steeper or flatter, the bonnet fuller, the wings wider; the wheels get one of ten rims. Worked out beside the game and kept for the models seen last.
const CARS := ["car", "hatch", "sedan", "suv", "luxury", "sport", "hyper", "jeep", "kutti", "raja", "rani", "begum", "van", "pickup"]
const RIMS := ["five", "ten", "pairs", "turned", "steel", "fork", "mesh", "disc", "blocks", "wire"]
const METAL := [Color(0.70, 0.71, 0.74), Color(0.16, 0.165, 0.18), Color(0.50, 0.52, 0.55), Color(0.045, 0.045, 0.05), Color(0.44, 0.33, 0.17), Color(0.84, 0.85, 0.88)]
const KEEP := 36
static var _raw := {}          # kind -> [[surfaces of the body], ...] as read once from the model
static var _done := {}         # model -> [[body meshes], wheel meshes]
static var _jobs := {}
static var _facts := {}
## The plan of one model: always the same for the same name.
static func plan(id: String) -> Dictionary:
	var c: Array = Motors.CAT[id]; var k: String = c[2]; var r := RandomNumberGenerator.new(); r.seed = hash("body " + id); var x := Makers.extras(id); var low := "_" in x; var tall := "^" in x
	if not k in CARS: return {}
	var soft: float = {"hyper": 0.45, "sport": 0.75, "raja": 0.5, "rani": 0.6, "begum": 0.5, "van": 0.5, "jeep": 0.5, "pickup": 0.5}.get(k, 1.0)
	var p := {"nose": r.randf_range(-0.19, 0.24) * soft, "tail": r.randf_range(-0.20, 0.27) * soft, "roof": (r.randf_range(-0.07, 0.10) + (0.03 if tall else 0.0) - (0.025 if low else 0.0)) * soft, "slope": r.randf_range(-0.30, 0.34) * soft, "hood": r.randf_range(-0.035, 0.055) * soft,
		"hip": r.randf_range(0.0, 0.045) * soft, "waist": r.randf_range(-0.025, 0.02) * soft, "rim": r.randi() % RIMS.size(), "metal": r.randi() % METAL.size(), "lid": r.randf_range(-0.03, 0.05) * soft}
	if k in ["sedan", "car", "luxury", "suv", "hatch"]:      # some are estates with the roof drawn to the tail, some are coupes
		var t := r.randf(); if t < 0.26 and k != "suv" and k != "hatch": p.slope = r.randf_range(0.55, 0.72); p.roof += 0.02; p.tail = maxf(p.tail, 0.05)
		elif t > 0.70: p.slope = r.randf_range(-0.55, -0.38); p.roof -= 0.03
	match Makers.version(id):      # what the name promises, the body shows
		"estate": p.slope = r.randf_range(0.60, 0.74); p.roof = maxf(p.roof, 0.0) + 0.02; p.tail = maxf(p.tail, 0.08)
		"coupe": p.slope = r.randf_range(-0.60, -0.46); p.roof = minf(p.roof, 0.0) - 0.045; p.nose += 0.05 * soft
		"cross", "trek": p.roof += 0.025; p.hood += 0.02
		"long": p.tail += 0.14 * soft; p.slope = maxf(p.slope, 0.25)
		"gt", "track": p.hip += 0.03 * soft; p.nose += 0.06 * soft; p.lid += 0.02
	var dear: float = c[4]; var style: Array = ["steel", "five", "disc", "blocks", "ten"] if dear < 50000 else (["five", "pairs", "turned", "fork", "blocks", "ten"] if dear < 200000 else ["ten", "pairs", "turned", "fork", "mesh", "five"])
	if k in ["raja", "rani", "begum", "kutti"]: style = ["steel", "wire", "blocks"]
	if c.size() > 8 and c[8] == "volta": style = ["disc", "turned"]
	p.rim = RIMS.find(style[r.randi() % style.size()]); if RIMS[p.rim] in ["steel", "wire"]: p.metal = 5 if RIMS[p.rim] == "wire" else [0, 3, 2][r.randi() % 3]
	return p
## The colour of the roof if it has one of its own.
static func tone(id: String) -> Color:
	if not Motors.CAT[id][2] in ["car", "hatch", "sedan", "suv", "luxury", "kutti"]: return Color(0, 0, 0, 0)
	if "d" in Makers.extras(id): return Color(0.04, 0.04, 0.05) if Motors.CAT[id].size() < 9 or Motors.CAT[id][8] != "crest" else Color(0.62, 0.63, 0.66)
	return Color(0.02, 0.022, 0.028) if "pano" in Parts.list(id) else Color(0, 0, 0, 0)
## What is known of a kind: axles, where the glass begins, how high the roof is.
static func facts(k: String) -> Dictionary: return _facts.get(k, {})
static func _look(m: Node3D, k: String) -> void:
	if _raw.has(k): return
	var L := []; var F := {"fa": 1.2, "ra": -1.2, "r": 0.32, "belt": 1.0, "top": 1.4, "z1": 2.0, "z0": -2.0, "g0": -1.2, "g1": 0.8, "half": 0.8}; var body := []; var hull := AABB(); var glass := AABB(); var any := false; var ga := false
	for mi: MeshInstance3D in pieces(m):      # doors, bonnet and windows are pieces with a place of their own
		var T := mi.transform; var up := mi.get_parent(); while up != m and up is Node3D: T = up.transform * T; up = up.get_parent()
		var S := []; for i in mi.mesh.get_surface_count():
			var a := mi.mesh.surface_get_arrays(i); var mat := mi.mesh.surface_get_material(i); S.append([a, Props.simpler(mi.mesh, i), mat]); var n: String = mat.resource_name; if n not in ["paint", "glass"]: continue
			var b := AABB(T * a[Mesh.ARRAY_VERTEX][0], Vector3.ZERO); for v: Vector3 in a[Mesh.ARRAY_VERTEX]: b = b.expand(T * v)
			hull = hull.merge(b) if any else b; any = true; if n == "glass": glass = glass.merge(b) if ga else b; ga = true
		body.append([S, T])
	for w: Node3D in m.find_children("wheel*", "Node3D", true, false):
		if String(w.get_parent().name).begins_with("wheel"): continue
		F.r = w.position.y; F["fa" if w.position.z > 0 else "ra"] = w.position.z
	F.z1 = hull.end.z; F.z0 = hull.position.z; F.top = hull.end.y; F.half = minf(hull.end.x, Vehicle.SPECS[k].size.x * 0.5)
	if ga: F.belt = glass.position.y; F.g0 = glass.position.z; F.g1 = glass.end.z
	if k in ["jeep", "van", "pickup"]: F.belt = lerpf(F.r, F.top, 0.5); F.g0 = F.z0 + 0.2
	L = body; _raw[k] = L; _facts[k] = F
static func pieces(m: Node3D) -> Array: return m.find_children("*", "MeshInstance3D", true, false).filter(func(o): return o.mesh is ArrayMesh and not o.name in ["lite", "pool"] and not String(o.name).begins_with("wheel") and not String(o.get_parent().name).begins_with("wheel") and not o.has_meta("full") and String(o.get_parent().name) != "maker")
static func bend(v: Vector3, p: Dictionary, f: Dictionary) -> Vector3:
	var a: float = f.fa + f.r * 1.22; var b: float = f.ra - f.r * 1.22; var o := v
	if v.z > a: o.z = a + (v.z - a) * (1.0 + p.nose / maxf(0.2, f.z1 - a))
	elif v.z < b: o.z = b + (v.z - b) * (1.0 + p.tail / maxf(0.2, b - f.z0))
	var t := clampf((v.y - f.belt) / maxf(0.1, f.top - f.belt), 0.0, 1.25)
	if t > 0.0:      # roof and glass
		o.y += p.roof * t; var mid: float = (f.g0 + f.g1) / 2; var k := clampf((mid - v.z) / maxf(0.3, mid - f.g0), 0.0, 1.0); o.z -= p.slope * t * k * (1.0 if p.slope < 0 else clampf((v.z - f.z0) / 0.5, 0.0, 1.0))
	else:
		var hi := smoothstep(f.r * 1.9, f.belt, v.y)      # bonnet and boot lid
		if v.z > f.g1 - 0.1: o.y += p.hood * hi * sin(PI * clampf((v.z - f.g1 + 0.1) / maxf(0.3, f.z1 - f.g1 + 0.1), 0.0, 1.0))
		elif v.z < f.g0 + 0.1: o.y += p.lid * hi * clampf((f.g0 + 0.1 - v.z) / 0.5, 0.0, 1.0)
		var side := clampf(absf(v.x) / f.half * 1.6 - 0.6, 0.0, 1.0); var q := minf(absf(v.z - f.fa), absf(v.z - f.ra)) / 0.42; o.x += signf(v.x) * side * (p.hip * exp(-q * q) + p.waist * (1.0 - exp(-q * q)) * smoothstep(0.0, 0.4, v.y - 0.2))
	return o
class Job:
	var id := ""; var k := ""; var p := {}; var f := {}; var raw := []; var out := []; var wheels := []; var task := -1; var nodes := []; var made := []; var step := 0
	var tone := Color(0, 0, 0, 0); var gloss: Material; var top := []
	func _part(I: PackedInt32Array, V: PackedVector3Array, T: Transform3D) -> Array:
		var a := PackedInt32Array(); var b := PackedInt32Array()
		for i in range(0, I.size() - 2, 3):
			var p0 := T * V[I[i]]; var p1 := T * V[I[i + 1]]; var p2 := T * V[I[i + 2]]; var n := (p2 - p0).cross(p1 - p0); var up: bool = minf(p0.y, minf(p1.y, p2.y)) > f.top - 0.15 and n.y > 0.72 * n.length()
			if up: b.append_array([I[i], I[i + 1], I[i + 2]])
			else: a.append_array([I[i], I[i + 1], I[i + 2]])
		return [a, b]
	func work() -> void:
		for piece in raw:
			var S: Array = piece[0]; var T: Transform3D = piece[1]; var B := T.affine_inverse(); var O := []; for s in S:
				var a: Array = s[0].duplicate(); var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX].duplicate(); for i in V.size(): V[i] = B * Shapes.bend(T * V[i], p, f)
				var R := PackedInt32Array(); var rl := {}; var lod: Dictionary = s[1]
				if tone.a > 0.0 and s[2].resource_name == "paint":      # the roof in a second colour: its triangles become a surface of their own
					var V0: PackedVector3Array = s[0][Mesh.ARRAY_VERTEX]; var two := _part(a[Mesh.ARRAY_INDEX], V0, T); a[Mesh.ARRAY_INDEX] = two[0]; R = two[1]; var keep := {}
					for d in lod: var x := _part(lod[d], V0, T); if x[0].size() > 0: keep[d] = x[0]; if x[1].size() > 0: rl[d] = x[1]
					lod = keep
				a[Mesh.ARRAY_VERTEX] = V; O.append([a, lod, s[2]])
				if R.size() > 0: var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = V; A[Mesh.ARRAY_NORMAL] = a[Mesh.ARRAY_NORMAL]; A[Mesh.ARRAY_INDEX] = R; top = [A, rl, gloss]
			if top.size() > 0: O.append(top); top = []
			out.append(O)
		for sd in [-1.0, 1.0]: wheels.append(Shapes.rim(int(p.rim), Shapes.METAL[p.metal], f.rim, f.wide, sd))
## Gives the model the body of its plan. Comes some moments later when the game is running, at once behind the loading screen.
static func wear(m: Node3D, id: String) -> void:
	m.remove_meta("shape") if m.has_meta("shape") else null
	var p := plan(id); if p.is_empty(): return
	var k: String = Motors.CAT[id][2]; _look(m, k); var f: Dictionary = _facts[k]; m.set_meta("shape", id)
	if not f.has("rim"):
		f.rim = 0.23; f.wide = 0.08
		for w: MeshInstance3D in _wheels(m).slice(0, 1):
			for i in w.mesh.get_surface_count():
				if w.mesh.surface_get_material(i).resource_name != "matte": continue
				var b := AABB(); for v: Vector3 in w.mesh.surface_get_arrays(i)[Mesh.ARRAY_VERTEX]: b = b.expand(v)
				f.rim = b.end.y * 0.725; f.wide = b.end.x * 0.80
	if _done.has(id): _put(m, _done[id]); return
	if _jobs.has(id):
		var w: Job = _jobs[id]; w.nodes.append(m); if Lite.later: return
		if w.step == 0: WorkerThreadPool.wait_for_task_completion(w.task)
		_jobs.erase(id); while not _step(w): pass
		return
	var j := Job.new(); j.id = id; j.k = k; j.p = p; j.f = f; j.raw = _raw[k]; j.nodes = [m]; j.tone = tone(id)
	if j.tone.a > 0.0: var g := StandardMaterial3D.new(); g.resource_name = "roof"; g.albedo_color = j.tone; g.roughness = 0.16; g.metallic_specular = 0.6; j.gloss = g
	if not Lite.later: j.work(); while not _step(j): pass
	else:
		_jobs[id] = j; j.task = WorkerThreadPool.add_task(j.work, false, "body of a car"); var T := Engine.get_main_loop() as SceneTree; if not T.process_frame.is_connected(_poll): T.process_frame.connect(_poll)
static func _poll() -> void:      # a little per frame: a whole car at once would be felt
	for id in _jobs.keys():
		var j: Job = _jobs[id]; if j.step == 0 and not WorkerThreadPool.is_task_completed(j.task): continue
		if j.step == 0: WorkerThreadPool.wait_for_task_completion(j.task)
		Watchdog.mark("body of " + id); var t := Time.get_ticks_usec()
		while Time.get_ticks_usec() - t < 1300: if _step(j): _jobs.erase(id); break
		return
	if _jobs.is_empty(): (Engine.get_main_loop() as SceneTree).process_frame.disconnect(_poll)
static func _step(j: Job) -> bool:
	var n := 0; for b in j.out.size(): for s in j.out[b]:
		if n == j.step:
			while j.made.size() <= b: j.made.append(ArrayMesh.new())
			var q: ArrayMesh = j.made[b]; q.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, s[0], [], s[1]); q.surface_set_material(q.get_surface_count() - 1, s[2]); j.step += 1; return false
		n += 1
	var W := []; for a in j.wheels: var w := ArrayMesh.new(); w.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); W.append(w)
	_done[j.id] = [j.made, W]; while _done.size() > KEEP: _done.erase(_done.keys()[0])
	for m in j.nodes: if is_instance_valid(m) and m.get_meta("shape", "") == j.id: _put(m, _done[j.id])
	return true
static func _wheels(m: Node3D) -> Array: return m.find_children("*", "MeshInstance3D", true, false).filter(func(o): return o.mesh is ArrayMesh and (String(o.name).begins_with("wheel") or String(o.get_parent().name).begins_with("wheel")) and o.name != "rim")
static var _bare := {}      # the tyre alone, without the rim it came with
static func _put(m: Node3D, d: Array) -> void:
	var B := pieces(m); for i in mini(B.size(), d[0].size()): B[i].mesh = d[0][i]
	for w: MeshInstance3D in _wheels(m):
		var t: ArrayMesh = w.mesh; var hub := w.get_node_or_null("rim") as MeshInstance3D
		if not _bare.has(t): _bare[t] = t; for i in t.get_surface_count(): if t.surface_get_material(i).resource_name == "metal": _bare[t] = _without(t, i); _bare[_bare[t]] = _bare[t]; break
		if _bare[t] != t: w.mesh = _bare[t]
		if hub == null: hub = MeshInstance3D.new(); hub.name = "rim"; w.add_child(hub); hub.material_override = _shine(); hub.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; hub.visibility_range_end = w.visibility_range_end if w.visibility_range_end > 0 else 60.0
		var x: float = w.position.x if absf(w.position.x) > 0.2 else w.get_parent().position.x; hub.mesh = d[1][0 if x < 0 else 1]
static func _without(t: ArrayMesh, skip: int) -> ArrayMesh:
	var o := ArrayMesh.new(); for i in t.get_surface_count(): if i != skip: o.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, t.surface_get_arrays(i), [], Props.simpler(t, i)); o.surface_set_material(o.get_surface_count() - 1, t.surface_get_material(i))
	return o
static var _sh: StandardMaterial3D
static func _shine() -> Material:
	if _sh == null: _sh = StandardMaterial3D.new(); _sh.vertex_color_use_as_albedo = true; _sh.vertex_color_is_srgb = true; _sh.roughness = 0.30; _sh.metallic = 0.55; _sh.metallic_specular = 0.7
	return _sh

# --- rims ------------------------------------------------------------------------------------------------
class Rim:
	var V := PackedVector3Array(); var N := PackedVector3Array(); var C := PackedColorArray(); var s := 1.0
	func at(r: float, a: float, x: float) -> Vector3: return Vector3(x * s, sin(a) * r, cos(a) * r)
	func tri(a: Vector3, b: Vector3, c: Vector3, n: Vector3, col: Color) -> void:
		var q := (b - a).cross(c - a); if q.length_squared() < 1e-14: return
		if q.dot(n) > 0: var t := b; b = c; c = t
		var u := q.normalized() * (1.0 if q.dot(n) > 0 else -1.0); V.append_array([a, b, c]); N.append_array([u, u, u]); C.append_array([col, col, col])
	func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, col: Color) -> void: tri(a, b, c, n, col); tri(a, c, d, n, col)
	func ring(r0: float, x0: float, r1: float, x1: float, col: Color, seg := 28, out := 0.0) -> void:      # out 0: looks outwards along the axle, -1: towards the middle, 1: away from it
		for i in seg: var a := i * TAU / seg; var b := (i + 1) * TAU / seg; quad(at(r0, a, x0), at(r0, b, x0), at(r1, b, x1), at(r1, a, x1), Vector3(s, 0, 0) if out == 0.0 else at(1.0, (a + b) / 2, 0.0) * out, col)
	## One spoke between two radii: half its width at both ends, turned by lean on the way out.
	func spoke(a: float, r0: float, w0: float, r1: float, w1: float, x0: float, x1: float, deep: float, col: Color, lean := 0.0) -> void:
		var n := 3 if lean != 0.0 else 1; for i in n:
			var t := float(i) / n; var u := float(i + 1) / n; var ra := lerpf(r0, r1, t); var rb := lerpf(r0, r1, u); var wa := lerpf(w0, w1, t) / ra; var wb := lerpf(w0, w1, u) / rb; var xa := lerpf(x0, x1, t); var xb := lerpf(x0, x1, u); var ca := a + lean * t; var cb := a + lean * u
			var p0 := at(ra, ca - wa, xa); var p1 := at(ra, ca + wa, xa); var p2 := at(rb, cb + wb, xb); var p3 := at(rb, cb - wb, xb); var d := Vector3(-deep * s, 0, 0); quad(p0, p1, p2, p3, Vector3(s, 0, 0), col); var side := at(1.0, (ca + cb) / 2 + PI / 2, 0.0); quad(p1, p2, p2 + d, p1 + d, side, col.darkened(0.25)); quad(p0, p3, p3 + d, p0 + d, -side, col.darkened(0.25))
static func rim(kind: int, col: Color, R: float, w: float, side: float) -> Array:
	var g := Rim.new(); g.s = side; var dark := Color(0.035, 0.035, 0.04); var lip := col.lightened(0.18); var disc := Color(0.33, 0.33, 0.35); var name: String = RIMS[kind]
	g.ring(R, w, R * 0.93, w * 0.96, lip); g.ring(R * 0.93, w * 0.96, R * 0.88, -w * 0.3, col.darkened(0.45), 28, -1.0); g.ring(R * 0.90, -w * 0.28, 0.01, -w * 0.28, dark)
	g.ring(R, -w, 0.01, -w, dark, 20)
	if name not in ["steel", "disc"]: g.ring(R * 0.66, w * 0.02, R * 0.30, w * 0.02, disc, 24); g.spoke(0.9, R * 0.42, R * 0.17, R * 0.72, R * 0.20, w * 0.20, w * 0.20, w * 0.3, Color(0.45, 0.05, 0.04) if kind % 2 == 1 else Color(0.20, 0.20, 0.21))
	var hx := w * 0.66; var ex := w * 0.90
	match name:
		"five": for i in 5: g.spoke(i * TAU / 5, R * 0.14, R * 0.11, R * 0.94, R * 0.15, hx, ex, w * 0.5, col)
		"ten": for i in 10: g.spoke(i * TAU / 10, R * 0.14, R * 0.045, R * 0.94, R * 0.055, hx, ex, w * 0.5, col)
		"pairs": for i in 5: for e in [-1.0, 1.0]: g.spoke(i * TAU / 5 + e * 0.12, R * 0.15, R * 0.045, R * 0.94, R * 0.06, hx, ex, w * 0.5, col, e * 0.10)
		"turned": for i in 7: g.spoke(i * TAU / 7, R * 0.14, R * 0.07, R * 0.94, R * 0.09, hx, ex, w * 0.5, col, 0.55 * side)
		"fork": for i in 6: g.spoke(i * TAU / 6, R * 0.14, R * 0.07, R * 0.52, R * 0.06, hx, w * 0.74, w * 0.5, col); for e in [-1.0, 1.0]: g.spoke(i * TAU / 6, R * 0.50, R * 0.045, R * 0.94, R * 0.045, w * 0.74, ex, w * 0.5, col, e * 0.26)
		"mesh": for i in 12: for e in [-1.0, 1.0]: g.spoke(i * TAU / 12 - e * 0.13, R * 0.18, R * 0.022, R * 0.94, R * 0.028, hx, ex, w * 0.4, col, e * 0.26)
		"blocks": for i in 4: g.spoke(i * TAU / 4 + 0.4, R * 0.16, R * 0.15, R * 0.94, R * 0.30, hx, ex, w * 0.5, col)
		"wire": for i in 16: g.spoke(i * TAU / 16, R * 0.10, R * 0.014, R * 0.94, R * 0.014, w * 0.95 if i % 2 else w * 0.3, ex * 0.9, w * 0.05, col, 0.35 if i % 4 < 2 else -0.35)
		"steel":
			g.ring(R * 0.88, w * 0.55, R * 0.62, w * 0.78, col); g.ring(R * 0.62, w * 0.78, R * 0.34, w * 0.60, col.darkened(0.08)); g.ring(R * 0.34, w * 0.60, 0.01, w * 0.60, col); for i in 8: var a := i * TAU / 8; g.quad(g.at(R * 0.66, a - 0.13, w * 0.785), g.at(R * 0.66, a + 0.13, w * 0.785), g.at(R * 0.80, a + 0.12, w * 0.665), g.at(R * 0.80, a - 0.12, w * 0.665), Vector3(side, 0, 0), dark)
		"disc":
			g.ring(R * 0.93, w * 0.94, R * 0.30, w * 0.80, col); g.ring(R * 0.30, w * 0.80, 0.01, w * 0.84, col.darkened(0.1)); for i in 5: var a := i * TAU / 5; g.quad(g.at(R * 0.40, a - 0.07, w * 0.835), g.at(R * 0.40, a + 0.07, w * 0.835), g.at(R * 0.86, a + 0.20, w * 0.938), g.at(R * 0.86, a + 0.08, w * 0.938), Vector3(side, 0, 0), dark)
	g.ring(R * 0.17, hx * 0.9, R * 0.15, hx * 1.10, lip, 14, 1.0); g.ring(R * 0.155, hx * 1.10, 0.005, hx * 1.13, lip, 14)
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = g.V; a[Mesh.ARRAY_NORMAL] = g.N; a[Mesh.ARRAY_COLOR] = g.C; return a
## Something bolted onto the unbent body: a grille, a number plate. Moves with the metal under it.
static func carry(b: MeshBuilder, id: String) -> void:
	var p := plan(id); var f: Dictionary = _facts.get(Motors.CAT[id][2], {}); if p.is_empty() or f.is_empty(): return
	for s in b.surfs.values(): for i in s.v.size(): s.v[i] = bend(s.v[i], p, f)
static func moved(m: Node3D, at: Vector3) -> Vector3:
	var id: String = m.get_meta("shape", ""); if id == "": return at
	return bend(at, plan(id), _facts[Motors.CAT[id][2]])
## Nothing may still be drawn when the game closes: the engine waits for its helpers and would wait for ever.
static func finish() -> void:
	for id in _jobs: var j: Job = _jobs[id]; if j.step == 0 and j.task >= 0: WorkerThreadPool.wait_for_task_completion(j.task)
	_jobs.clear()
