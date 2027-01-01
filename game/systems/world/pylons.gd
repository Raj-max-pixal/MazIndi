class_name Pylons extends Node3D
## The big power line that walks over the land at the edge of a town: towers of steel bars in a row, six wires and one on top, hanging in long bows.
## One mesh for all towers, one for the wires. A tower stands only where no house, road or water is.
const GAP := 230.0
const HIGH := 34.0
var main: Node
var _near_ok := 15.0
var towers: Array = []                 # [Transform3D]
func arrive() -> void:
	var t0 := Time.get_ticks_msec()
	for c in get_children(): c.queue_free()
	towers.clear(); _near_ok = 15.0; var P := World.P; if P == null: return
	var r := RandomNumberGenerator.new(); r.seed = hash("%s/pylons" % P.id); var best := []; var c := main.spawn_point() as Vector3
	for k in 18:      # the best of some lines: many towers that find a place, not too far from the middle
		var a := r.randf() * PI; var d := Vector3(sin(a), 0, cos(a)); var o := c + d.cross(Vector3.UP) * r.randf_range(240.0, 800.0) * (1.0 if r.randf() < 0.5 else -1.0); var row := _row(P, o, d); if row.size() > best.size(): best = row
		if best.size() >= 9: break
	if best.size() < 4: _near_ok = 8.0; for k in 24: var a := r.randf() * PI; var d := Vector3(sin(a), 0, cos(a)); var row := _row(P, c + d.cross(Vector3.UP) * r.randf_range(260.0, 900.0) * (1.0 if r.randf() < 0.5 else -1.0), d); if row.size() > best.size(): best = row
	if best.size() < 3: return
	towers = best; _build(); print("PYLONS ", towers.size(), " in ", Time.get_ticks_msec() - t0, " ms") if OS.has_feature("editor") else null
func _row(P: Place, o: Vector3, d: Vector3) -> Array:
	var out := []; var run := []; var t := -P.R
	while t < P.R:
		var p := o + d * t; var q := Vector3.INF; if maxf(absf(p.x), absf(p.z)) < P.R - 40.0: for s in [0.0, 14.0, -14.0, 28.0, -28.0, 42.0, -42.0]: if _free(P, p + d * s): q = p + d * s; break      # a little nearer or farther when a house is in the way
		if q != Vector3.INF: run.append(q)
		else:
			if run.size() > out.size(): out = run
			run = []
		t += GAP
	if run.size() > out.size(): out = run
	return out.slice(0, 12).map(func(p): return Transform3D(Basis(Vector3.UP, atan2(d.x, d.z)), Vector3(p.x, P.height(p.x, p.z), p.z)))
func _free(P: Place, p: Vector3) -> bool:
	if p.distance_to(main.spawn_point()) < 90.0: return false
	for x in [-4.5, 0.0, 4.5]: for z in [-4.5, 0.0, 4.5]:
		var q := p + Vector3(x, 0, z); q.y = P.height(q.x, q.z); if P.on_road(q, 1.5) or Nav.at(P, q) >= 0 or Sea.height(q) > q.y - 0.15 or P.sea and q.y < 1.0: return false
	if Plot.house(P, Vector2(p.x, p.z), _near_ok): return false
	for s in main.fair.sites: if Vector2(s.position.x - p.x, s.position.z - p.z).length() < s.r + 8.0: return false
	return not (P.head.get("civic", []) + P.head.get("own", [])).any(func(b): return Vector2(b[0] - p.x, b[2] - p.z).length() < 8.0 + Vector2(b[5], b[6]).length()) and not P.head.get("landmarks", []).any(func(l): return Vector2(l.p[0] - p.x, l.p[2] - p.z).length() < 60.0)
static var _mesh: ArrayMesh
## Half the width of the tower at a height: wide feet, a waist, straight to the top.
static func wide(y: float) -> float: return lerpf(3.3, 0.95, y / 20.0) if y < 20.0 else lerpf(0.95, 0.35, (y - 20.0) / (HIGH - 20.0))
static func _bar(t: SurfaceTool, p: Vector3, q: Vector3, w: float) -> void:      # a flat L of steel, seen from every side
	var y := (q - p).normalized(); var x := y.cross(Vector3.FORWARD if absf(y.z) < 0.9 else Vector3.RIGHT).normalized() * w; var z := x.cross(y).normalized() * w
	for s: Vector3 in [x, z]: var n := s.cross(y).normalized(); for v: Vector3 in [p - s, q - s, q + s, p - s, q + s, p + s]: t.set_normal(n); t.add_vertex(v)
static func tower() -> ArrayMesh:
	if _mesh: return _mesh
	var t := SurfaceTool.new(); t.begin(Mesh.PRIMITIVE_TRIANGLES); var L := [0.0, 5.5, 10.2, 14.2, 17.4, 20.0, 22.6, 25.2, 27.8, 30.4, 32.4, HIGH]; var C := [Vector3(1, 0, 1), Vector3(-1, 0, 1), Vector3(-1, 0, -1), Vector3(1, 0, -1)]
	for i in L.size() - 1:
		var a := wide(L[i]); var b := wide(L[i + 1])
		for k in 4:
			var n := (k + 1) % 4; var A: Vector3 = C[k] * a + Vector3.UP * L[i]; var B: Vector3 = C[k] * b + Vector3.UP * L[i + 1]; var D: Vector3 = C[n] * a + Vector3.UP * L[i]; var E: Vector3 = C[n] * b + Vector3.UP * L[i + 1]
			_bar(t, A, B, 0.10 if i < 5 else 0.07); _bar(t, A, E, 0.045); _bar(t, D, B, 0.045); _bar(t, B, E, 0.045)
	for h: float in ARMS: for s: float in [1.0, -1.0]:
		var w: float = ARMS[h]; var b := wide(h); var tip := Vector3(s * w, h + 0.25, 0); for z: float in [b, -b]: _bar(t, Vector3(s * b, h, z), tip, 0.06); _bar(t, Vector3(s * wide(h + 1.9), h + 1.9, z * 0.8), tip, 0.05)
		for k in 7: _bar(t, tip + Vector3(0, -0.10 - k * 0.19, 0), tip + Vector3(0, -0.22 - k * 0.19, 0), 0.13)      # the string of insulators
	_mesh = t.commit(); var m := StandardMaterial3D.new(); m.albedo_color = Color(0.56, 0.59, 0.61); m.metallic = 0.35; m.roughness = 0.55; m.cull_mode = BaseMaterial3D.CULL_DISABLED; _mesh.surface_set_material(0, m); return _mesh
const ARMS := {21.5: 4.6, 25.8: 5.6, 30.2: 4.2}
func _build() -> void:
	for x: Transform3D in towers: var mi := MeshInstance3D.new(); mi.mesh = tower(); mi.transform = x; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(mi)
	var body := StaticBody3D.new(); body.collision_layer = 16; body.collision_mask = 0; add_child(body)
	for x: Transform3D in towers: for a: float in [1.0, -1.0]: for b: float in [1.0, -1.0]: var q := CollisionShape3D.new(); var s := BoxShape3D.new(); s.size = Vector3(0.5, 3.0, 0.5); q.shape = s; q.transform = x * Transform3D(Basis(), Vector3(a * 3.15, 1.2, b * 3.15)); body.add_child(q)
	var b := MeshBuilder.new(); var F := Color(0.42, 0.40, 0.37)
	for x: Transform3D in towers: b.xf = x; for c: float in [1.0, -1.0]: for d: float in [1.0, -1.0]: b.box("concrete", Vector3(c * 3.3, 0.0, d * 3.3), Vector3(0.9, 0.9, 0.9), F, "fblrt")
	for x: Transform3D in towers: b.xf = x; b.box("signpaint", Vector3(0, 2.3, wide(2.3) + 0.10), Vector3(0.62, 0.5, 0.02), Color(0.90, 0.74, 0.06), "fb"); b.box("signpaint", Vector3(0, 2.3, wide(2.3) + 0.10), Vector3(0.10, 0.30, 0.03), Color(0.62, 0.03, 0.03), "fb")
	b.xf = Transform3D(); _put(b)
	var t := SurfaceTool.new(); t.begin(Mesh.PRIMITIVE_LINES)
	for i in towers.size() - 1:
		var A: Transform3D = towers[i]; var B: Transform3D = towers[i + 1]; var ends := [Vector3(0, HIGH, 0)]; for h: float in ARMS: for s: float in [1.0, -1.0]: ends.append(Vector3(s * ARMS[h], h - 1.2, 0))
		for e: Vector3 in ends:
			var p := A * e; var q := B * e; var sag := 6.5 if e.x != 0.0 else 4.0; for k in 18: for u: float in [k / 14.0, (k + 1) / 14.0]: t.add_vertex(p.lerp(q, u) - Vector3.UP * 4.0 * sag * u * (1.0 - u))
	var w := MeshInstance3D.new(); w.mesh = t.commit(); var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = Color(0.13, 0.14, 0.15); w.material_override = m; w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(w)
func _put(b: MeshBuilder) -> void: var m := MeshInstance3D.new(); m.mesh = b.commit(); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.visibility_range_end = 260.0; add_child(m)
