class_name Lite
## One-piece versions of vehicles and people for the middle distance: every surface joined, one colour per surface, few triangles.
## A car is 45 draws and 39,000 triangles up close; from across the street this is one draw and about 3,000.
static var _c := {}
static var _avg := {}
static var _j := {}
## From this distance on the light version is drawn, by quality.
static func near(person := false) -> float: return ([18.0, 23.0, 32.0, 44.0, 120.0] if person else [18.0, 24.0, 36.0, 60.0, 180.0])[Settings.v.shadows]
static func colour(m: Material) -> Color:
	if m is ShaderMaterial: return Color(0.10, 0.12, 0.14)
	var s := m as StandardMaterial3D; if s == null: return Color(0.5, 0.5, 0.5)
	var c := s.albedo_color; if s.albedo_texture == null: return c
	var t := s.albedo_texture; var k := t.get_rid()
	if not _avg.has(k):
		var im := t.get_image(); if im == null or im.is_empty(): _avg[k] = Color(0.5, 0.5, 0.5)
		else:
			if im.is_compressed(): im.decompress()
			im.convert(Image.FORMAT_RGBA8); im.resize(8, 8, Image.INTERPOLATE_TRILINEAR); var a := Vector3.ZERO; var w := 0.0
			for i in 64: var p := im.get_pixel(i % 8, i / 8); a += Vector3(p.r, p.g, p.b) * p.a; w += p.a
			a /= maxf(w, 0.01); _avg[k] = Color(a.x, a.y, a.z)
	return c * _avg[k]
## parts: [[mesh, surface, transform, colour]]
## Returns [arrays, which part each point belongs to, flags]; done once per kind, the colours are filled in per figure.
static func join(parts: Array, err: float, skin := false) -> Array: return merge(raw(parts), err, skin)
## What must be asked from the meshes; everything after this is plain arithmetic and may run beside the game.
static func raw(parts: Array) -> Array: return parts.map(func(q): return [(q[0] as Mesh).surface_get_arrays(q[1]), Props.simpler(q[0], q[1]), q[2]])
static func merge(R: Array, err: float, skin := false) -> Array:
	var V := PackedVector3Array(); var N := PackedVector3Array(); var C := PackedColorArray(); var X := PackedInt32Array(); var B := PackedInt32Array(); var W := PackedFloat32Array(); var eight := 0; var S := PackedByteArray(); var at := -1
	for q in R:
		at += 1
		var a: Array = q[0]; var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var n := PackedVector3Array(); if a[Mesh.ARRAY_NORMAL]: n = a[Mesh.ARRAY_NORMAL]
		if n.size() < v.size(): n.resize(v.size()); n.fill(Vector3.UP)      # a few small things were made without them
		var ix := PackedInt32Array()
		if a[Mesh.ARRAY_INDEX]: ix = a[Mesh.ARRAY_INDEX]
		else: for i in v.size(): ix.append(i)
		var lods: Dictionary = q[1]; var ks := lods.keys(); ks.sort()
		for e in ks: if e < err and ix.size() > 90: ix = lods[e]
		var vc: Variant = a[Mesh.ARRAY_COLOR]; var t: Transform3D = q[2]; var seen := {}; var b: Variant = a[Mesh.ARRAY_BONES]; var w: Variant = a[Mesh.ARRAY_WEIGHTS]; var k: int = b.size() / v.size() if skin and b else 0; eight = maxi(eight, k)
		for i in ix:
			if not seen.has(i):
				seen[i] = V.size(); V.append(t * v[i]); N.append((t.basis * n[i]).normalized()); C.append(vc[i] if vc else Color.WHITE); S.append(at)
				if skin: for j in k: B.append(b[i * k + j]); W.append(w[i * k + j])
			X.append(seen[i])
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = V; arr[Mesh.ARRAY_NORMAL] = N; arr[Mesh.ARRAY_COLOR] = C; arr[Mesh.ARRAY_INDEX] = X; var fl := 0
	if skin: arr[Mesh.ARRAY_BONES] = B; arr[Mesh.ARRAY_WEIGHTS] = W; fl = Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS if eight == 8 else 0
	var im := ImporterMesh.new(); im.add_surface(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, null, "", fl); im.generate_lods(25.0, 60.0, []); var best: PackedInt32Array = X
	for l in im.get_surface_lod_count(0): var y := im.get_surface_lod_indices(0, l); if im.get_surface_lod_size(0, l) < err * 1.6 and y.size() < best.size() and y.size() > 2400: best = y
	arr[Mesh.ARRAY_INDEX] = best; return [arr, S, fl]
static func painted(j: Array, cols: Array) -> Array:
	var a: Array = j[0].duplicate(); var c: PackedColorArray = a[Mesh.ARRAY_COLOR].duplicate(); var s: PackedByteArray = j[1]
	for i in c.size(): c[i] *= cols[s[i]]
	a[Mesh.ARRAY_COLOR] = c; return [a, j[2]]
static func made(q: Array, skin: bool) -> ArrayMesh: var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, q[0], [], {}, q[1]); m.surface_set_material(0, _mat(skin)); return m

# --- made beside the game: joining and colouring takes 10 to 60 ms, which was felt each time somebody new came along ---
static var later := false                     # on while the game is played, off behind the loading screen
static var _open := {}                        # key -> Job
class Job:
	var key := ""; var skin := false; var parts: Array = []      # [key of the joined shapes, them or null, raw surfaces, colours]
	var out: Array = []; var nodes: Array = []; var id := -1
	func work() -> void:
		for p in parts: if p[1] == null: p[1] = Lite.merge(p[2], 0.03 if skin else 0.09, skin)
		out = Lite.weld(parts.map(func(p): return [p[1], p[3]])) if skin else Lite.painted(parts[0][1], parts[0][3])
static func _order(key: String, skin: bool, P: Array, o: MeshInstance3D) -> void:
	if not _open.has(key):
		var j := Job.new(); j.key = key; j.skin = skin; j.parts = P; _open[key] = j
		if not later: j.work(); j.nodes = [o]; _done(j); return
		j.id = WorkerThreadPool.add_task(j.work); var T := Engine.get_main_loop() as SceneTree; if not T.process_frame.is_connected(_poll): T.process_frame.connect(_poll)
	_open[key].nodes.append(o); o.mesh = _none      # an empty shape, so that nobody who looks through the pieces finds nothing at all
static var _none := ArrayMesh.new()
static func _poll() -> void:      # some milliseconds per frame for what is finished
	var t := Time.get_ticks_usec(); for k in _open.keys(): if WorkerThreadPool.is_task_completed(_open[k].id): _done(_open[k]); if Time.get_ticks_usec() - t > 2500: return
	if _open.is_empty(): (Engine.get_main_loop() as SceneTree).process_frame.disconnect(_poll)
## The game closes: nothing may be left with the helpers.
static func finish() -> void:
	for j: Job in _open.values(): if j.id >= 0: WorkerThreadPool.wait_for_task_completion(j.id)
	_open.clear()
static func _done(j: Job) -> void:
	Watchdog.mark("far figure " + j.key.left(30))
	if j.id >= 0: WorkerThreadPool.wait_for_task_completion(j.id)
	_open.erase(j.key); var C := _ps if j.skin else _c; for p in j.parts: _j[p[0]] = p[1]
	if j.skin and _ps.size() > 90: for k in _ps.keys().slice(0, 30): _ps.erase(k)
	C[j.key] = made(j.out, j.skin); for o in j.nodes: if is_instance_valid(o): o.mesh = C[j.key]; _full(o, near(j.skin), WAIT)
const WAIT := 61.0                            # how far the full figure is drawn while its light one is not ready yet
static func _full(o: MeshInstance3D, r: float, only := -1.0) -> void: for m in o.get_meta("full", []): if is_instance_valid(m) and (only < 0 or m.visibility_range_end == only): m.visibility_range_end = r
## For whoever needs the finished figure at once.
static func now(o: MeshInstance3D) -> void: for j in _open.values(): if o in j.nodes: _done(j); return
static func _mat(person: bool) -> Material:
	if not _c.has(person): var s := StandardMaterial3D.new(); s.vertex_color_use_as_albedo = true; s.vertex_color_is_srgb = true; s.roughness = 0.8 if person else 0.38; s.metallic_specular = 0.4 if person else 0.6; s.cull_mode = BaseMaterial3D.CULL_DISABLED if person else BaseMaterial3D.CULL_BACK; _c[person] = s
	return _c[person]
static func vehicle(m: Node3D, k: String, tint: Color, tag := "") -> void:
	var o := MeshInstance3D.new(); k += tag; var key := k + tint.to_html(); var L := m.find_children("*", "MeshInstance3D", true, false)
	if not _c.has(key):
		var parts := []
		for mi: MeshInstance3D in L:
			var t := mi.transform; var p := mi.get_parent(); while p != m: t = p.transform * t; p = p.get_parent()
			for i in mi.mesh.get_surface_count(): var n: String = mi.mesh.surface_get_material(i).resource_name; parts.append([mi.mesh, i, t, tint if n == "paint" else (Color(0.10, 0.12, 0.14) if n == "glass" else (Color(0.95, 0.93, 0.85) if n == "lamp" else (Color(0.6, 0.05, 0.04) if n == "tail" else (Color(0.8, 0.7, 0.5) if n == "signs" else colour(mi.get_active_material(i))))))])
		_order(key, false, [[k, _j.get(k), [] if _j.has(k) else raw(parts), parts.map(func(q): return q[3])]], o)
	else: o.mesh = _c[key]
	var r := near(); o.set_meta("full", L); _full(o, r if o.mesh != _none else maxf(r, WAIT)); o.name = "lite"; o.visibility_range_begin = r; o.visibility_range_end = 420; m.add_child(o)
const FLESH := Color(0.76, 0.545, 0.415)      # the common tone of all skin pictures
static var _ps := {}                          # finished figures, the latest first to stay
static func person(r: CharacterRig, kind: String) -> void:
	var o := MeshInstance3D.new(); var t := r.tints; var w: Dictionary = t.get("who", {}); var key := kind + str(t.guest) if kind.begins_with("guest ") else kind + str(t) if w.is_empty() else "%s %s %s %s %s %s %s %s" % [kind, t.get("skin"), t.get("top"), t.get("bottom"), t.get("accent"), w.h, w.hc if w.hc.a > 0 else w.c, w.a + w.d]
	if not _ps.has(key):
		var J := [_part(r.mesh, kind, r.tints)]; if r.head: J.append(_part(r.head, "head " + kind, t)); if r.hair.mesh: J.append(_part(r.hair, "hair %s %s %s" % [kind, w.h, w.fl], t))
		_order(key, true, J, o)
	else: o.mesh = _ps[key]
	var src := r.mesh; o.name = "lite"; src.get_parent().add_child(o); o.transform = src.transform; o.skin = src.skin; o.skeleton = src.skeleton; o.custom_aabb = src.custom_aabb; o.extra_cull_margin = src.extra_cull_margin
	o.set_meta("full", r.pieces()); _full(o, near(true) if o.mesh != _none else maxf(near(true), WAIT)); o.visibility_range_begin = near(true); r.lite = o
## [joined surfaces, their colours] of one piece of a person; the shapes are joined once per piece, the colours are looked up per figure
static func _part(mi: MeshInstance3D, key: String, t: Dictionary) -> Array:
	var cols := []; var parts := []; var w: Dictionary = t.get("who", {})
	for i in mi.mesh.get_surface_count():
		var m := mi.get_active_material(i); var n: String = (mi.mesh as ArrayMesh).surface_get_name(i) if key.begins_with("head") else mi.mesh.surface_get_material(i).resource_name; if n.contains("lash") or n == "beard" or n == "flower": continue
		var c := colour(m); if n == "skin" and not w.is_empty(): c = (m as StandardMaterial3D).albedo_color * FLESH
		if n.contains("eye") and not n.contains("brow"): c = Color(0.13, 0.09, 0.07)      # without these a person across the street has no face
		elif n.contains("brow"): c = Color(0.16, 0.11, 0.09)
		if m.has_meta("ink"): c = c.lerp(m.get_meta("ink"), People.PATTERN.get(m.get_meta("print"), 0.1))
		cols.append(c); parts.append([mi.mesh, i, Transform3D(), c])
	return [key, _j.get(key), [] if _j.has(key) else raw(parts), cols]
static func weld(J: Array) -> Array:
	var a := []; a.resize(Mesh.ARRAY_MAX); var X := PackedInt32Array(); var V := PackedVector3Array(); var N := PackedVector3Array(); var C := PackedColorArray(); var B := PackedInt32Array(); var W := PackedFloat32Array(); var fl := 0
	for j in J:
		var q: Array = j[0][0]; var s: PackedByteArray = j[0][1]; var o := V.size(); var at := C.size(); fl |= j[0][2]; V.append_array(q[Mesh.ARRAY_VERTEX]); N.append_array(q[Mesh.ARRAY_NORMAL]); C.append_array(q[Mesh.ARRAY_COLOR]); B.append_array(q[Mesh.ARRAY_BONES]); W.append_array(q[Mesh.ARRAY_WEIGHTS]); var cols: Array = j[1]
		for i in s.size(): C[at + i] *= cols[s[i]]
		if o == 0: X.append_array(q[Mesh.ARRAY_INDEX])
		else: for i in q[Mesh.ARRAY_INDEX]: X.append(i + o)
	a[Mesh.ARRAY_VERTEX] = V; a[Mesh.ARRAY_NORMAL] = N; a[Mesh.ARRAY_COLOR] = C; a[Mesh.ARRAY_INDEX] = X; a[Mesh.ARRAY_BONES] = B; a[Mesh.ARRAY_WEIGHTS] = W
	return [a, fl]
