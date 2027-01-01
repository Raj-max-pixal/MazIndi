class_name Props
## Meshes that repeat across the city, drawn with MultiMesh instancing.
static var _c := {}
const RANGE := {"neem": 0.0, "rain": 0.0, "palm": 0.0, "oak": 0.0, "jack": 0.0, "far_neem": -1.0, "far_rain": -1.0, "far_palm": -1.0, "far_oak": -1.0, "lamp": 1.5, "bollard": 0.8, "pole": 1.6, "tank": 1.4, "boulder_a": 4.0, "boulder_b": 4.0, "stall": 1.2, "shrub_a": 0.7, "periwinkle": 0.45, "gazania": 0.35, "sorrel": 0.35, "anthurium": 0.6, "pot_a": 0.7, "pot_b": 0.3, "hibiscus": 0.6, "marigold": 0.45, "jasmine": 0.5, "banana": 1.1, "fern": 0.45, "tetrapod": 1.3, "tetrapod_b": 1.3, "rock": 0.6, "chair": 0.55, "crate": 0.55, "box_a": 0.9, "box_b": 0.9, "tyre": 0.55, "cement": 0.5, "wood_crate": 0.6, "trash": 0.55}   # 0: trees up close, -1: their distant photograph
static func reset() -> void: for n in _c.keys(): if n.begins_with("far_") or n.begins_with("lite_") or n in ["scooter", "auto", "car", "pole"]: _c.erase(n)
## The lighter versions of a surface that the importer made: {size of the error in metres: triangles}.
static func simpler(m: Mesh, i: int) -> Dictionary:
	var q := RenderingServer.mesh_get_surface(m.get_rid(), i); var out := {}
	for l in q.get("lods", []):
		var b: PackedByteArray = l.index_data; var ix := PackedInt32Array()
		if q.vertex_count > 65535: ix = b.to_int32_array()
		else:
			ix.resize(b.size() / 2); for k in ix.size(): ix[k] = b.decode_u16(k * 2)
		out[l.edge_length] = ix
	return out
const FLOWERS := ["periwinkle", "gazania", "sorrel", "anthurium", "pot_a", "pot_b"]      # scanned from real plants (Poly Haven, CC0)
static func nature(n: String) -> Mesh:
	var src: Node3D = load("res://assets/nature/%s.glb" % n).instantiate(); var out := ArrayMesh.new()
	for mi: MeshInstance3D in src.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			var a := mi.mesh.surface_get_arrays(i); var m: Material = mi.mesh.surface_get_material(i); var lods := simpler(mi.mesh, i); var ks := lods.keys(); ks.sort()
			if n.begins_with("shrub") and ks.size() > 0: var pick: int = mini({"shrub_a": 2, "shrub_b": 1}[n], ks.size()) - 1; a[Mesh.ARRAY_INDEX] = lods[ks[pick]]; for z in pick + 1: lods.erase(ks[z])      # hundreds stand on open plots: a lighter bush looks the same from standing height
			out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], lods)
			if n in FLOWERS: m = Mats.shader(Shaders.LEAF, {"tex": m.albedo_texture, "sway": 0.05 if not n.begins_with("pot") else 0.012, "cut": 0.45, "tint": Color(1.12, 1.10, 1.05)})
			elif n in ["shrub_a", "shrub_b", "fern"]: m = Mats.shader(Shaders.LEAF.replace("c=COLOR.rgb", "c=COLOR.rgb*1.15"), {"tex": m.albedo_texture, "sway": 0.08, "cut": 0.35, "tint": Color(0.80, 1.0, 0.62)})
			else: m = m.duplicate(); m.vertex_color_use_as_albedo = true; m.vertex_color_is_srgb = true; m.albedo_color = Color(1.25, 1.18, 1.12)
			out.surface_set_material(out.get_surface_count() - 1, m)
	src.free(); return out
## A parked vehicle as one piece with painted-on colours and few triangles, for everything farther away than NEAR metres.
const LITE := ["scooter", "auto", "car"]
const NEAR := 26.0
const FLAT := {"paint": Color(1, 1, 1), "glass": Color(0.10, 0.12, 0.14), "signs": Color(0.75, 0.7, 0.6)}
static func lite(n: String) -> Mesh:
	var k := "lite_" + n; if _c.has(k): return _c[k]
	var m := mesh(n); var V := PackedVector3Array(); var N := PackedVector3Array(); var C := PackedColorArray(); var X := PackedInt32Array(); var names: Array = m.get_meta("names", [])
	for i in m.get_surface_count():
		var a := m.surface_get_arrays(i); var lods := simpler(m, i); var ks := lods.keys(); ks.sort(); var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
		for e in ks: if ix.size() > 540 and e < 0.12: ix = lods[e]
		var mt := m.surface_get_material(i); var c: Color = FLAT.get(names[i] if i < names.size() else "", mt.albedo_color if mt is StandardMaterial3D else Color(0.5, 0.5, 0.5)); var o := V.size(); var vc: Variant = a[Mesh.ARRAY_COLOR]
		V.append_array(a[Mesh.ARRAY_VERTEX]); N.append_array(a[Mesh.ARRAY_NORMAL]); for j in a[Mesh.ARRAY_VERTEX].size(): C.append((c * vc[j] if vc else c))
		for j in ix: X.append(o + j)
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = V; arr[Mesh.ARRAY_NORMAL] = N; arr[Mesh.ARRAY_COLOR] = C; arr[Mesh.ARRAY_INDEX] = X
	var out := ArrayMesh.new(); out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); var s := StandardMaterial3D.new(); s.vertex_color_use_as_albedo = true; s.roughness = 0.42; s.metallic_specular = 0.6; out.surface_set_material(0, s); _c[k] = out; return out
## One palm leaf: an arching rib of n pieces with the two sides hanging from it.
static func _frond(b: MeshBuilder, m: String, top: Vector3, a: float, up: float, long: float, n: int, w: float, light: float, bow: float, tint := Color.WHITE) -> void:
	var o := Vector3(cos(a), 0, sin(a)); var sd := Vector3(-sin(a), 0, cos(a)); var p := top; var v := (o + Vector3.UP * up).normalized(); var L := long / n; var f0 := 0.10
	for g in n:
		var e := p + v * L; var v2 := (v + Vector3.DOWN * bow).normalized(); var f1 := lerpf(0.22, 0.60, (g + 1.0) / n); var c := tint * light * lerpf(0.66, 1.05, clampf(up * 0.4 + 0.5, 0, 1)); c.a = 1.0
		for s: float in [1.0, -1.0]:
			var q0 := p + (sd * s * cos(f0) + Vector3.DOWN * sin(f0)) * w; var q1 := e + (sd * s * cos(f1) + Vector3.DOWN * sin(f1)) * w; var nn := (Vector3.UP + sd * s * 0.55 + o * 0.35).normalized(); var y := 1.0 - float(g + 1) / n
			if s > 0: b.card(m, q0, p, e, q1, nn, c, Rect2(0, y, 0.5, 1.0 / n))
			else: b.card(m, p, q0, q1, e, nn, c, Rect2(0.5, y, 0.5, 1.0 / n))
		p = e; v = v2; f0 = f1
## One banana leaf: rises, bends over under its own weight, both halves hang from the rib, the edge is torn here and there.
static func _blade(b: MeshBuilder, top: Vector3, a: float, up: float, long: float, w: float, c: Color) -> void:
	var o := Vector3(cos(a), 0, sin(a)); var sd := Vector3(-sin(a), 0, cos(a)); var v := (o + Vector3.UP * up).normalized(); var p := top; const N := 7; var R := []
	for g in N + 1:
		var t := float(g) / N; var wide := w * (0.12 if g == 0 else sin(PI * clampf(0.10 + t * 0.88, 0, 1)) ** 0.6); var dip := lerpf(0.25, 0.75, t); R.append([p, wide, dip]); p += v * long / N; v = (v + Vector3.DOWN * 0.27).normalized()
	for g in N: for s: float in [1.0, -1.0]:
		var A: Array = R[g]; var B: Array = R[g + 1]; var torn := 0.72 if (g * 3 + int(a * 7.0) + int(s)) % 4 == 0 else 1.0; var q0: Vector3 = A[0] + (sd * s * cos(A[2]) + Vector3.DOWN * sin(A[2])) * float(A[1]); var q1: Vector3 = B[0] + (sd * s * cos(B[2]) + Vector3.DOWN * sin(B[2])) * float(B[1]) * torn; var k := c.darkened(0.10 * (g % 2) + (0.06 if s > 0 else 0.0))
		b.quad("flat", A[0], q0, q1, B[0], k); b.quad("flat", B[0], q1, q0, A[0], k.lightened(0.10))
static func mesh(n: String) -> Mesh:
	if _c.has(n): return _c[n]
	var b := MeshBuilder.new(); var r := RandomNumberGenerator.new(); r.seed = hash(n)
	match n:
		"neem", "rain", "jack", "oak", "bougain":     # photographed leaf clusters on cards around a real branching trunk
			var q: Array = {"neem": [3.0, 2.6, 0.80, 60, "leaf_a", 1.0], "rain": [3.4, 4.4, 0.55, 84, "leaf_b", 1.05], "jack": [2.2, 1.9, 1.05, 44, "leaf_c", 0.85], "oak": [7.0, 1.7, 3.1, 60, "leaf_a", 0.92], "bougain": [0.7, 1.0, 0.8, 22, "leaf_bougain", 1.0]}[n]
			var h: float = q[0]; var R: float = q[1]; var flat: float = q[2]; var N: int = q[3]; var col := Color(0.95, 0.88, 0.80); var top := h + R * flat * (0.75 if n != "oak" else 0.55); var bg := n == "bougain"; var th := 1.0 if not bg else 0.3
			var bend := [Vector3.ZERO, Vector3(0.10, h * 0.45, 0.05), Vector3(0.02, h, -0.06)]; b.lathe("treebark", bend[0], [Vector2(0.42, -0.4) * th, Vector2(0.30, 0.25) * th, Vector2(0.21, h * 0.5), Vector2(0.17, h)] if not bg else [Vector2(0.05, 0), Vector2(0.03, h)], 9, col)
			if not bg:
				for i in 6:
					var a := i * TAU / 6 + r.randf() * 0.6; var up := 0.9 if n != "oak" else 1.6; var d := Vector3(cos(a), up, sin(a)).normalized(); var keep := b.xf; b.xf = Transform3D(Basis(Quaternion(Vector3.UP, d)), Vector3(0, h * (0.80 + 0.03 * i), 0)); var L := R * 0.95; b.lathe("treebark", Vector3.ZERO, [Vector2(0.13, 0), Vector2(0.08, L * 0.5), Vector2(0.03, L)], 6, col)
					b.xf = b.xf * Transform3D(Basis(Vector3.RIGHT, 0.7), Vector3(0, L * 0.5, 0)); b.lathe("treebark", Vector3.ZERO, [Vector2(0.06, 0), Vector2(0.02, L * 0.55)], 5, col); b.xf = keep
				if n == "oak": b.lathe("treebark", Vector3(0, h, 0), [Vector2(0.17, 0), Vector2(0.04, R * flat * 1.2)], 7, col)
			var ctr := Vector3(0, top, 0)
			for i in N:
				var y := 1.0 - 1.72 * (i + 0.5) / N; var a := i * 2.39996; var w := sqrt(maxf(0, 1 - y * y)); var dir := Vector3(cos(a) * w, y, sin(a) * w); var rad := r.randf_range(0.55, 0.95) * (1.0 + 0.16 * sin(a * 3.0)); var p := ctr + dir * Vector3(R, R * flat, R) * rad
				var s := R * (r.randf_range(0.36, 0.48) if not bg else r.randf_range(0.40, 0.56)) * (1.0 if n != "oak" else 1.15); var nb := Basis(Quaternion(Vector3.BACK, (dir + Vector3(r.randf() - 0.5, 0.35 + r.randf() * 0.5, r.randf() - 0.5) * 1.1).normalized())) * Basis(Vector3.BACK, r.randf() * TAU); var ao := lerpf(0.42, 1.05, clampf(dir.y * 0.5 + 0.5, 0, 1)) * lerpf(0.62, 1.0, rad) * float(q[5])
				var uv := Rect2((i % 2) * 0.5, (i / 2 % 2) * 0.5, 0.5, 0.5) if not bg else Rect2(0, 0, 1, 1); b.card(q[4], p + nb * Vector3(-s, -s, 0), p + nb * Vector3(s, -s, 0), p + nb * Vector3(s, s, 0), p + nb * Vector3(-s, s, 0), dir + Vector3.UP * 0.45, Color(ao, ao, ao), uv)
		"banana":      # a clump: two tall stems and a young one, broad leaves folded along the rib and torn by the wind, one heavy bunch
			for q in [[Vector3.ZERO, 2.3, 9, 2.0], [Vector3(0.62, 0, 0.34), 1.6, 7, 1.6], [Vector3(-0.40, 0, 0.52), 0.55, 4, 0.9]]:
				var f: Vector3 = q[0]; var h: float = q[1]; b.lathe("flat", f, [Vector2(0.14, -0.3), Vector2(0.125, 0.1), Vector2(0.10, h * 0.6), Vector2(0.06, h), Vector2(0.02, h + 0.25)], 8, Color(0.36, 0.45, 0.17)); b.lathe("flat", f, [Vector2(0.145, 0.0), Vector2(0.135, h * 0.35), Vector2(0.11, h * 0.4)], 8, Color(0.33, 0.25, 0.14))
				for i in int(q[2]): _blade(b, f + Vector3.UP * (h + 0.05 - 0.02 * i), i * 2.39996 + h, lerpf(2.2, 0.35, float(i) / float(q[2])), float(q[3]) * r.randf_range(0.85, 1.1), 0.27 if h > 1 else 0.16, Color(0.24, 0.50, 0.12).lerp(Color(0.40, 0.60, 0.16), r.randf()) if i < int(q[2]) - 1 else Color(0.56, 0.48, 0.20))
			var bu := Vector3(0.30, 1.95, 0.10); b.lathe("flat", bu, [Vector2(0.02, -0.62), Vector2(0.02, 0.35)], 5, Color(0.40, 0.48, 0.18))
			for j in 5: for i in 9: var a := i * TAU / 9 + j * 0.35; var o := Vector3(cos(a), 0, sin(a)); var k := b.xf; b.xf = Transform3D(Basis(Vector3.UP.cross(o).normalized(), 0.45), bu + o * (0.11 - j * 0.008) + Vector3.UP * (0.18 - j * 0.13)); b.lathe("flat", Vector3.ZERO, [Vector2(0.006, -0.06), Vector2(0.022, -0.02), Vector2(0.020, 0.06), Vector2(0.006, 0.10)], 5, Color(0.56, 0.68, 0.18)); b.xf = k
			b.lathe("flat", bu + Vector3.DOWN * 0.86, [Vector2(0.0, 0), Vector2(0.065, 0.09), Vector2(0.05, 0.20), Vector2(0.015, 0.27)], 7, Color(0.36, 0.08, 0.16))
		"hibiscus", "marigold", "jasmine":     # flower bushes: leaves on cards, blossoms of five petals
			var q: Array = {"hibiscus": [0.62, 0.72, 26, 15, 0.085, Color(0.80, 0.05, 0.07), Color(0.95, 0.75, 0.20)], "marigold": [0.24, 0.42, 18, 20, 0.055, Color(0.95, 0.42, 0.03), Color(0.98, 0.62, 0.08)], "jasmine": [0.48, 0.66, 26, 26, 0.045, Color(0.96, 0.95, 0.90), Color(0.92, 0.90, 0.62)]}[n]; var h: float = q[0]; var R: float = q[1]
			for i in int(q[2]):
				var y: float = 1.0 - 1.5 * (i + 0.5) / q[2]; var a := i * 2.39996; var w := sqrt(maxf(0, 1 - y * y)); var dir := Vector3(cos(a) * w, y, sin(a) * w); var p := Vector3(0, h * 0.62, 0) + dir * Vector3(R, h * 0.62, R) * r.randf_range(0.55, 0.85); var s := R * r.randf_range(0.30, 0.42); var nb := Basis(Quaternion(Vector3.BACK, (dir + Vector3(r.randf() - 0.5, 0.5, r.randf() - 0.5)).normalized())) * Basis(Vector3.BACK, r.randf() * TAU); var ao := 0.60 + 0.35 * maxf(0.0, y)
				b.card("leaf_a", p + nb * Vector3(-s, -s, 0), p + nb * Vector3(s, -s, 0), p + nb * Vector3(s, s, 0), p + nb * Vector3(-s, s, 0), dir + Vector3.UP * 0.5, Color(ao, ao, ao), Rect2((i % 2) * 0.5, (i / 2 % 2) * 0.5, 0.5, 0.5))
			for i in int(q[3]):
				var a := i * 2.39996 + 0.7; var y: float = 0.95 - 1.05 * (i + 0.5) / q[3]; var w := sqrt(maxf(0, 1 - y * y)); var dir := Vector3(cos(a) * w, y, sin(a) * w); var p := Vector3(0, h * 0.62, 0) + dir * Vector3(R, h * 0.66, R) * r.randf_range(0.92, 1.06); var f: float = q[4] * r.randf_range(0.8, 1.15); var B := Basis(Quaternion(Vector3.UP, (dir + Vector3.UP * 0.25).normalized())) * Basis(Vector3.UP, a); var c: Color = q[5].lerp(q[6], r.randf() * 0.18)
				for k in 5: var t := k * TAU / 5; var d := Vector3(cos(t), 0, sin(t)); var e := Vector3(-d.z, 0, d.x); b.card("cloth", p, p + B * (d * f * 0.62 + e * f * 0.42 + Vector3.UP * f * 0.22), p + B * (d * f + Vector3.UP * f * 0.12), p + B * (d * f * 0.62 - e * f * 0.42 + Vector3.UP * f * 0.22), B.y, c)
				b.lathe("cloth", p + B.y * f * 0.05, [Vector2(f * 0.16, 0), Vector2(0, f * 0.34)], 5, q[6])
		"far_neem", "far_rain", "far_oak":     # two crossed photographs of the whole tree
			var q: Array = {"far_neem": ["far_leaf_a", 3.2, 6.4, 0.103], "far_rain": ["far_leaf_b", 5.4, 8.6, 0.11], "far_oak": ["far_leaf_c", 2.6, 14.5, 0.11]}[n]; var w: float = q[1]; var H: float = q[2]; var y0: float = -H * q[3]
			for i in 2: var d := Vector3(w, 0, 0).rotated(Vector3.UP, i * PI / 2 + 0.4); b.card(q[0], -d + Vector3.UP * y0, d + Vector3.UP * y0, d + Vector3.UP * (H + y0), -d + Vector3.UP * (H + y0), Vector3(0, 1, 0.2), Color(0.82, 0.82, 0.82), Rect2(i * 0.5, 0, 0.5, 1))
		"far_palm":
			b.quad("far_palmbark", Vector3(-0.16, 0, 0), Vector3(0.16, 0, 0), Vector3(1.0, 8.6, 0), Vector3(0.75, 8.6, 0), Color(0.6, 0.55, 0.5)); b.quad("far_palmbark", Vector3(0, 0, -0.16), Vector3(0, 0, 0.16), Vector3(0.87, 8.6, 0.12), Vector3(0.87, 8.6, -0.12), Color(0.6, 0.55, 0.5)); var top := Vector3(0.87, 8.6, 0)
			for i in 11: _frond(b, "far_palm", top, i * 2.39996, lerpf(0.95, -0.42, i / 10.0), 4.1, 3, 0.62, 0.8, 0.52)
		"boulder_a", "boulder_b", "rock", "shrub_a", "shrub_b", "fern", "chair", "crate", "box_a", "box_b", "tyre", "cement", "wood_crate", "trash", "periwinkle", "gazania", "sorrel", "anthurium", "pot_a", "pot_b": _c[n] = nature(n); return _c[n]
		"grass":     # real blades: no see-through cards, so it stays cheap and crisp
			for i in 22:
				var a := i * 2.4; var o := Vector3(cos(a), 0, sin(a)) * r.randf_range(0.0, 0.27); var d := Vector3(cos(a + r.randf()), 0, sin(a + r.randf())); var H := r.randf_range(0.09, 0.25); var wd := Vector3(-d.z, 0, d.x) * 0.008; var m := o + Vector3.UP * H * 0.6 + d * H * 0.12; var t := o + Vector3.UP * H + d * H * 0.42; var c := Color(0.20, 0.27, 0.09).lerp(Color(0.42, 0.44, 0.17), r.randf()); var dk := c.darkened(0.25); var up := Vector3(0, 1, 0) + d * 0.25
				b.quad("grass", o - wd, o + wd, m + wd * 0.8, m - wd * 0.8, c, dk); b.quad("grass", m - wd * 0.8, m + wd * 0.8, t + wd * 0.1, t - wd * 0.1, c.lightened(0.08), c)
				var q := b.surf("grass"); for k in 8: q.n[q.n.size() - 1 - k] = up.normalized()
		"tea":      # clipped tea bush, 1.2 m wide
			for i in 3: b.lathe("leaf_solid", Vector3((i - 1) * 0.75, 0, 0.06 * (i - 1)), [Vector2(0.42, 0.0), Vector2(0.60, 0.38), Vector2(0.55, 0.70), Vector2(0.34, 0.84), Vector2(0.0, 0.88)], 8, Color(0.62, 0.62, 0.62) if i % 2 else Color(0.72, 0.72, 0.72))
			for i in 22: var a := i * 2.4; var x := r.randf_range(-1.15, 1.15); var z := r.randf_range(-0.42, 0.42); var y := 0.76 - 0.5 * z * z; var s := r.randf_range(0.20, 0.32); var nb := Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, r.randf_range(-1.3, -0.5)); b.card("leaf_a", Vector3(x, y, z) + nb * Vector3(-s, -s, 0), Vector3(x, y, z) + nb * Vector3(s, -s, 0), Vector3(x, y, z) + nb * Vector3(s, s, 0), Vector3(x, y, z) + nb * Vector3(-s, s, 0), Vector3(x * 0.2, 1, z), Color(0.92, 1.05, 0.72), Rect2((i % 2) * 0.5, (i / 2 % 2) * 0.5, 0.5, 0.5))
		"palm":
			var H := 8.6; var prev := Vector3.ZERO; var pr := []
			for i in 9: pr.append(Vector3(sin(i / 8.0 * 1.3) * 0.9, i / 8.0 * H, 0))
			for i in 8:
				var d: Vector3 = pr[i + 1] - pr[i]; var k := b.xf; b.xf = Transform3D(Basis(Quaternion(Vector3.UP, d.normalized())), pr[i]); b.lathe("treepalm", Vector3.ZERO, [Vector2(0.21 - i * 0.012, 0), Vector2(0.185 - i * 0.012, d.length() + 0.02)], 8, Color(0.95, 0.92, 0.88)); b.xf = k
			var top: Vector3 = pr[8]
			# long arching leaves, each folded along its rib so that it is never a flat card; the old ones hang down brown
			for i in 22: _frond(b, "leaf_palm", top, i * 2.39996, lerpf(1.25, -0.40, i / 21.0), 4.3 if i > 3 else 3.2, 5, 0.66, 1.0, 0.33)
			for i in 3: _frond(b, "leaf_palm", top + Vector3.DOWN * 0.12, i * 2.1 + 0.7, -1.5, 2.6, 3, 0.5, 1.0, 0.25, Color(1.25, 0.80, 0.55))
			b.lathe("treepalm", top + Vector3.DOWN * 0.5, [Vector2(0.10, 0), Vector2(0.20, 0.22), Vector2(0.17, 0.62), Vector2(0.03, 0.95)], 7, Color(0.85, 0.80, 0.62))
			for i in 9: var ca := i * 2.39996; b.xf = Transform3D(Basis(Vector3(sin(ca), 0, cos(ca)), 0.3), top + Vector3(cos(ca) * 0.30, -0.34 - 0.13 * (i % 3), sin(ca) * 0.30)); b.lathe("treepalm", Vector3.ZERO, [Vector2(0.01, -0.16), Vector2(0.10, -0.10), Vector2(0.135, 0.0), Vector2(0.10, 0.10), Vector2(0.02, 0.15)], 7, Color(0.66, 0.95, 0.22) if i % 4 else Color(1.0, 0.80, 0.24))
			b.xf = Transform3D()
		"bollard":      # a knee-high post in black and yellow, with a white band that shines
			b.lathe("paint", Vector3.ZERO, [Vector2(0.11, 0), Vector2(0.11, 0.03), Vector2(0.055, 0.05)], 10, Color(0.06, 0.06, 0.06)); for i in 4: b.lathe("paint", Vector3(0, 0.05 + i * 0.18, 0), [Vector2(0.052, 0), Vector2(0.052, 0.18)], 10, Color(0.95, 0.70, 0.03) if i % 2 == 0 else Color(0.05, 0.05, 0.05))
			b.lathe("paint", Vector3(0, 0.77, 0), [Vector2(0.052, 0), Vector2(0.052, 0.03), Vector2(0.03, 0.06), Vector2(0, 0.065)], 10, Color(0.95, 0.70, 0.03)); b.lathe("gloss", Vector3(0, 0.63, 0), [Vector2(0.055, 0), Vector2(0.055, 0.05)], 10, Color(0.95, 0.95, 0.92))
		"tetrapod", "tetrapod_b": SeaRoad.tetrapod(b, n == "tetrapod_b")
		"lamp":
			b.lathe("metal", Vector3.ZERO, [Vector2(0.09, 0), Vector2(0.08, 0.8), Vector2(0.055, 0.85), Vector2(0.045, 6.4)], 7, Color(0.42, 0.44, 0.46)); b.box("metal", Vector3(0, 6.42, 0.75), Vector3(0.06, 0.06, 1.6), Color(0.42, 0.44, 0.46)); b.box("flat", Vector3(0, 6.42, 1.65), Vector3(0.24, 0.10, 0.62), Color(0.3, 0.31, 0.33)); b.box("bulb", Vector3(0, 6.355, 1.65), Vector3(0.18, 0.04, 0.5), Color.WHITE, "dlrfb")
		"pole":
			b.lathe("concrete", Vector3.ZERO, [Vector2(0.17, 0), Vector2(0.11, 8.2)], 8, Color(0.85, 0.83, 0.80)); for y in [7.9, 7.3]: b.box("metal", Vector3(0, y, 0), Vector3(1.7, 0.09, 0.09), Color(0.3, 0.3, 0.32), "fblrtd"); for x in [-0.75, 0, 0.75]: b.box("flat", Vector3(x, y + 0.12, 0), Vector3(0.08, 0.16, 0.08), Color(0.55, 0.25, 0.18))
			b.box("flat", Vector3(0, 1.5, 0.2), Vector3(0.34, 0.5, 0.16), Color(0.55, 0.58, 0.55), "fblrtd"); b.quad("signs", Vector3(-0.2, 2.1, 0.17), Vector3(0.2, 2.1, 0.17), Vector3(0.2, 2.7, 0.165), Vector3(-0.2, 2.7, 0.165), Color.WHITE, Color(0, 0, 0, 0), Rect2(0.5, 0.875, 0.084, 0.125))
		"tank":
			var p := [Vector2(0.62, 0)]; for i in 5: p.append_array([Vector2(0.66, 0.12 + i * 0.22), Vector2(0.62, 0.23 + i * 0.22)])
			p.append_array([Vector2(0.55, 1.28), Vector2(0.24, 1.42), Vector2(0.24, 1.5), Vector2(0.0, 1.52)]); b.lathe("flat", Vector3(0, 0.35, 0), p, 14, Color(0.07, 0.07, 0.08)); for x in [-0.4, 0.4]: b.box("concrete", Vector3(x, 0.17, 0), Vector3(0.3, 0.36, 1.2))
		"bench":
			b.box("concrete", Vector3(0, 0.46, 0), Vector3(1.8, 0.09, 0.5), Color.WHITE, "fblrtd"); b.box("concrete", Vector3(0, 0.80, -0.22), Vector3(1.8, 0.45, 0.07)); for x in [-0.65, 0.65]: b.box("concrete", Vector3(x, 0.22, 0), Vector3(0.14, 0.44, 0.42))
		"boat":   # painted fibre fishing boat
			var st := [[-3.2, 0.10, 0.95], [-2.2, 0.62, 0.72], [-0.6, 0.90, 0.62], [1.2, 0.88, 0.62], [2.6, 0.70, 0.68]]
			for i in 4:
				for s in [-1.0, 1.0]:
					var A = st[i]; var B = st[i + 1]; var p := [Vector3(s * A[1] * 0.45, 0.05 + (0.35 if i == 0 else 0.0), A[0]), Vector3(s * B[1] * 0.45, 0.05, B[0]), Vector3(s * B[1], B[2], B[0]), Vector3(s * A[1], A[2], A[0])]
					if s < 0: p = [p[0], p[1], p[2], p[3]]
					else: p = [p[1], p[0], p[3], p[2]]
					b.quad("flat", p[0], p[1], p[2], p[3], Color(0.10, 0.45, 0.62), Color(0.85, 0.30, 0.12)); b.quad("flat", p[1], p[0], p[3], p[2], Color(0.80, 0.78, 0.70))
				b.quad("flat", Vector3(-st[i][1] * 0.45, 0.12, st[i][0]), Vector3(-st[i + 1][1] * 0.45, 0.12, st[i + 1][0]), Vector3(st[i + 1][1] * 0.45, 0.12, st[i + 1][0]), Vector3(st[i][1] * 0.45, 0.12, st[i][0]), Color(0.55, 0.42, 0.28))
			b.box("flat", Vector3(0, 0.38, 2.6), Vector3(1.4, 0.62, 0.06), Color(0.95, 0.75, 0.1)); for z in [-1.4, 0.3, 1.6]: b.box("flat", Vector3(0, 0.5, z), Vector3(1.6, 0.05, 0.25), Color(0.6, 0.45, 0.3), "tdfb")
		"stall":   # beach cart with umbrella
			b.box("flat", Vector3(0, 0.75, 0), Vector3(1.7, 0.6, 0.9), Color(0.85, 0.22, 0.16), "fblrtd"); b.box("metal", Vector3(0, 1.07, 0), Vector3(1.8, 0.05, 1.0), Color(0.7, 0.72, 0.74)); for x in [-0.8, 0.8]: for z in [-0.4, 0.4]: b.box("flat", Vector3(x, 1.5, z), Vector3(0.04, 0.95, 0.04), Color(0.9, 0.9, 0.85)); b.box("flat", Vector3(x, 0.24, z), Vector3(0.08, 0.48, 0.3), Color(0.08, 0.08, 0.08))
			for i in 6: b.box("flat", Vector3(-0.8 + i * 0.32, 2.0, 0), Vector3(0.32, 0.06, 1.3), Color(0.98, 0.78, 0.14) if i % 2 else Color(0.95, 0.95, 0.92), "fblrtd"); b.box("flat", Vector3(-0.65 + i * 0.26, 1.16, 0.1), Vector3(0.18, 0.15, 0.3), [Color(0.9, 0.5, 0.1), Color(0.35, 0.6, 0.2), Color(0.95, 0.85, 0.3)][i % 3])
		"scooter", "auto", "car":
			var src := Vehicle.model(n, Color.WHITE, false); var am := ArrayMesh.new(); var by := {}
			for mi: MeshInstance3D in src.find_children("*", "MeshInstance3D", true, false):
				for i in mi.mesh.get_surface_count():
					var nm: String = mi.mesh.surface_get_material(i).resource_name; if not by.has(nm): var st := SurfaceTool.new(); by[nm] = [st, mi.get_surface_override_material(i) if mi.get_surface_override_material(i) else mi.mesh.surface_get_material(i)]
					by[nm][0].append_from(mi.mesh, i, mi.transform)
			for k in by:
				am = by[k][0].commit(am); var mt: Material = by[k][1]; if mt is StandardMaterial3D: mt = mt.duplicate(); mt.vertex_color_use_as_albedo = true
				am.surface_set_material(am.get_surface_count() - 1, mt)
			var im := ImporterMesh.new()      # with lighter versions for the far end of the street
			for i in am.get_surface_count(): im.add_surface(Mesh.PRIMITIVE_TRIANGLES, am.surface_get_arrays(i), [], {}, am.surface_get_material(i))
			im.generate_lods(25.0, 60.0, []); src.free(); _c[n] = im.get_mesh(); _c[n].set_meta("names", by.keys()); return _c[n]
	_c[n] = b.commit(); return _c[n]
