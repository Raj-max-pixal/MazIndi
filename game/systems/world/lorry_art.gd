class_name LorryArt
## The goods lorry as painters along the highway make it: peacocks, lotus, hills and roses between the ribs, a tail board with words,
## a tied-down load under a tarpaulin with ropes, woollen tassels, a marigold garland, and lemon with chillies at the bumper.
## The pictures are own drawings (tools/build_lorry_art.py). Every mesh is made once and shared by all lorries.
const TARP := [Color(0.20, 0.30, 0.46), Color(0.50, 0.38, 0.20), Color(0.26, 0.38, 0.22)]
const WOOL := [Color(0.72, 0.05, 0.06), Color(0.92, 0.62, 0.06), Color(0.05, 0.34, 0.16), Color(0.80, 0.12, 0.38)]
static var _c := {}
static var _mat: StandardMaterial3D
static func put(m: Node3D, k: String, sd: int) -> void:
	if k != "lorry": return
	var v := absi(sd) % 3; if not _c.has("art"): _c.art = _panels(); _c.fringe = _fringe()
	if not _c.has(v): _c[v] = _load(TARP[v], v)
	for q in [[_c.art, 110.0, 0], [_c.fringe, 55.0, 0], [_c[v], 260.0, 1]]:
		var mi := MeshInstance3D.new(); mi.mesh = q[0]; mi.visibility_range_end = q[1]; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if q[2] else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.add_child(mi)
static func _uv(x: float, y: float, w: float, h: float) -> Rect2: return Rect2((x + 1) / 1024.0, (y + 1) / 768.0, (w - 2) / 1024.0, (h - 2) / 768.0)
static func _panels() -> ArrayMesh:
	var b := MeshBuilder.new(); var W := Color.WHITE; var no := Color(0, 0, 0, 0); var M := "signpaint"
	for sd in [1.0, -1.0]:
		var side := func(x0: float, x1: float, z: float, w: float, y0: float, y1: float, uv: Rect2) -> void: b.quad(M, Vector3(sd * x0, y0, z + sd * w / 2), Vector3(sd * x0, y0, z - sd * w / 2), Vector3(sd * x1, y1, z - sd * w / 2), Vector3(sd * x1, y1, z + sd * w / 2), W, no, uv)
		for i in 5: side.call(1.207, 1.207, 1.04 - i * 0.92, 0.81, 1.12, 2.13, _uv([0, 768, 512, 256, 0][i] if sd > 0 else [0, 256, 512, 768, 0][i], 0, 256, 256))      # one picture between each pair of ribs
		for i in 3: side.call(1.222, 1.222, 0.93 - i * 1.78, 1.78, 2.15, 2.30, _uv(0, 640, 1024 * 0.7, 64))      # flower border along the rail
		side.call(1.122, 1.105, 2.66, 1.16, 0.80, 1.47, _uv(640, 256, 384, 320)); side.call(1.185, 1.185, -0.85, 5.0, 0.965, 1.075, _uv(0, 640, 1024, 64))
	b.quad(M, Vector3(1.13, 1.06, -3.548), Vector3(-1.13, 1.06, -3.548), Vector3(-1.13, 2.18, -3.548), Vector3(1.13, 2.18, -3.548), W, no, _uv(0, 256, 640, 320))
	b.quad(M, Vector3(-0.98, 2.55, 3.80), Vector3(0.98, 2.55, 3.80), Vector3(0.98, 2.97, 3.606), Vector3(-0.98, 2.97, 3.606), W, no, _uv(0, 576, 1024, 64))
	b.quad(M, Vector3(-1.05, 0.585, 3.775), Vector3(1.05, 0.585, 3.775), Vector3(1.05, 0.775, 3.775), Vector3(-1.05, 0.775, 3.775), W, no, _uv(0, 640, 1024, 64))
	var r := b.commit(); if _mat == null: _mat = StandardMaterial3D.new(); _mat.albedo_texture = load("res://assets/textures/lorry_art.png"); _mat.roughness = 0.42; _mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	r.surface_set_material(0, _mat); return r
## Height of the load under the tarpaulin: full in the middle, pulled in at the rim, a little lumpy.
static func _h(x: float, z: float, v: int) -> float:
	var u := absf(x) / 1.14; var w := absf(z + 0.80) / 2.62; return 2.20 + 0.60 * (1.0 - pow(u, 3.2)) * (1.0 - pow(w, 5.0)) + 0.045 * sin(x * 5.1 + v * 2.0) * cos(z * 3.3 + v) * (1.0 - u)
static func _load(c: Color, v: int) -> ArrayMesh:
	var b := MeshBuilder.new(); var nx := 14; var nz := 22; var P := func(i: int, j: int) -> Vector3: var x := -1.14 + 2.28 * i / nx; var z := 1.82 - 5.24 * j / nz; return Vector3(x, _h(x, z, v), z)
	var N := func(p: Vector3) -> Vector3: var e := 0.05; return Vector3((_h(p.x - e, p.z, v) - _h(p.x + e, p.z, v)) / (2 * e), 1.0, (_h(p.x, p.z - e, v) - _h(p.x, p.z + e, v)) / (2 * e)).normalized()
	for j in nz:
		for i in nx:
			var q := [P.call(i, j), P.call(i + 1, j), P.call(i + 1, j + 1), P.call(i, j + 1)]; b.quad("cloth", q[0], q[1], q[2], q[3], c.darkened(0.10 * absf(sin(i * 1.7 + j * 2.3)))); var s := b.surf("cloth"); for t in 4: s.n[s.n.size() - 4 + t] = N.call(q[t])
	for k in 6:      # ropes laced across in both directions, tied to hooks on the rail
		for d in [1.0, -1.0]:
			var z0 := 1.35 - k * 0.86; var last := Vector3.ZERO
			for i in 17:
				var t := i / 16.0; var x: float = d * (-1.14 + 2.28 * t); var z := clampf(z0 + (t - 0.5) * 0.86, -3.38, 1.78); var p := Vector3(x, _h(x, z, v) + 0.018, z)
				if i == 0: _rope(b, Vector3(d * -1.245, 1.98, z), Vector3(d * -1.245, 2.315, z)); _rope(b, Vector3(d * -1.245, 2.315, z), p)
				else: _rope(b, last, p)
				if i == 16: _rope(b, p, Vector3(d * 1.245, 2.315, z)); _rope(b, Vector3(d * 1.245, 2.315, z), Vector3(d * 1.245, 1.98, z)); b.box("metal", Vector3(d * 1.24, 1.97, z), Vector3(0.03, 0.05, 0.05), Color(0.25, 0.25, 0.27))
				last = p
	return b.commit()
static func _rope(b: MeshBuilder, a: Vector3, e: Vector3) -> void:
	var f := e - a; if f.length() < 0.01: return
	var s := f.cross(Vector3.UP if absf(f.normalized().y) < 0.9 else Vector3.BACK).normalized() * 0.016; var u := s.cross(f).normalized() * 0.016; var R := [s, u, -s, -u]; var c := Color(0.72, 0.60, 0.38)
	for i in 4: b.quad("cloth", a + R[i], a + R[(i + 1) % 4], e + R[(i + 1) % 4], e + R[i], c.darkened(0.12 * (i % 2)))
static func _tassel(b: MeshBuilder, p: Vector3, L: float, c: Color) -> void:
	b.lathe("cloth", p, [Vector2(0.030, -L), Vector2(0.036, -L * 0.55), Vector2(0.020, -L * 0.34), Vector2(0.012, -L * 0.30), Vector2(0.026, -L * 0.20), Vector2(0.004, 0)], 7, c)
static func _fringe() -> ArrayMesh:
	var b := MeshBuilder.new()
	for i in 13: _tassel(b, Vector3(-0.96 + i * 0.16, 2.52, 3.70), 0.17 + 0.05 * (i % 2), WOOL[i % 4])
	for i in 15: if absf(i - 7) > 2: _tassel(b, Vector3(-1.02 + i * 0.146, 0.585, 3.72), 0.20, Color(0.035, 0.03, 0.035) if i % 2 else WOOL[0])
	for sd in [1.0, -1.0]:
		_tassel(b, Vector3(sd * 1.24, 1.68, 3.35), 0.34, Color(0.035, 0.03, 0.035)); for i in 9: _tassel(b, Vector3(sd * 1.16, 0.97, 1.5 - i * 0.56), 0.16, WOOL[i % 4])
	for i in 31:      # marigolds in two bows over the grille
		var t := i / 30.0; var x := -0.98 + 1.96 * t; var y := 1.56 - 0.17 * absf(sin(t * TAU)); var r := 0.030; b.lathe("cloth", Vector3(x, y, 3.69 - 0.08 * clampf((y - 1.42) / 0.14, 0, 1)), [Vector2(0.004, -r), Vector2(r, -r * 0.3), Vector2(r, r * 0.3), Vector2(0.004, r)], 7, Color(0.95, 0.50, 0.03) if i % 3 else Color(0.95, 0.75, 0.08))
	var q := Vector3(0.62, 0.56, 3.81); _rope(b, q + Vector3(0, 0.05, 0), q - Vector3(0, 0.30, 0)); b.lathe("gloss", q - Vector3(0, 0.11, 0), [Vector2(0.004, -0.045), Vector2(0.032, -0.012), Vector2(0.032, 0.012), Vector2(0.004, 0.045)], 8, Color(0.92, 0.84, 0.10))
	for i in 6: var a := i * 2.1; b.lathe("gloss", q + Vector3(cos(a) * 0.022, -0.20 - 0.018 * i, sin(a) * 0.022), [Vector2(0.002, -0.06), Vector2(0.009, -0.01), Vector2(0.010, 0.02), Vector2(0.002, 0.03)], 5, Color(0.08, 0.42, 0.08))
	return b.commit()
