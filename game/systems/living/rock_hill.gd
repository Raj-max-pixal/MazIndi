class_name RockHill extends Node3D
## A hill of bare granite in the town with small painted houses on it. One path winds round it twice, up to a shrine, a bench and the view over the roofs.
## The form of the hill is one formula: a terrace that climbs like a screw (way outside, houses inside), behind it a wall of rock up to the next turn.
const R := 19.0
const EDGE := 17.3               # the outer edge of the terrace where it begins
const TURN := 6.0                # so much narrower after one turn
const FLAT := 4.5                # width of the terrace
const UP := 5.0                  # so much higher after one turn
const COLS := [Color(0.42, 0.66, 0.82), Color(0.94, 0.72, 0.36), Color(0.90, 0.52, 0.50), Color(0.56, 0.78, 0.62), Color(0.94, 0.90, 0.80), Color(0.72, 0.60, 0.82), Color(0.96, 0.84, 0.48), Color(0.40, 0.70, 0.68)]
const TEA := 10
var main: Node
var s: Fair.Site
var g0 := 0.0
var houses: Array = []           # [place, yaw]
var teas := 0
var _body := StaticBody3D.new()
static func here(m: Node) -> RockHill: var q: Fair.Site = m.fair.site("rockhill"); return q.get_node_or_null("rock") if q else null
static func place(F: Fair) -> void:
	if World.P == null or World.P.head.kind in ["ruins", "island", "hill"] or F.site("rockhill"): return
	var dice := F._r.state; F._r.seed = hash(World.P.id) + 6607; var at := Vector3.INF; for q in [[120.0, 900.0, 0.12], [90.0, 1800.0, 0.18], [90.0, 3000.0, 0.26]]: if at == Vector3.INF: at = F.free_land(R, q[0], q[1], q[2])
	F._r.state = dice; if at == Vector3.INF: return
	var st := Fair.Site.new(); st.kind = "rockhill"; st.r = R; st.fair = F; st.name_ = "Rock hill"; st.position = at; st.process_mode = Node.PROCESS_MODE_PAUSABLE; F.add_child(st); F.sites.append(st); F._level(st); var t := RockHill.new(); t.main = F.main; t.s = st; t.name = "rock"; st.add_child(t); t._build()
## w is how far one has gone round, from 0 to 4 PI. The place on the path, off = metres inwards from the edge.
static func edge(w: float) -> float: return EDGE - TURN * w / TAU
static func rise(w: float) -> float: return 0.25 + UP * w / TAU
static func spot(w: float, off: float) -> Vector3: var r := maxf(edge(w) - off, 0.0); return Vector3(sin(w) * r, rise(w), cos(w) * r)
func _y(x: float, z: float) -> float: var q := Basis(Vector3.UP, rotation.y) * Vector3(x, 0, z); return s.fair._y(s, q.x, q.z)
func _build() -> void:
	var P := World.P; var e := P.nearest(s.position, 9, 2); var to: Vector3 = (P.along(e[0], e[1])[0] - s.position) if e[0] >= 0 else Vector3.BACK; rotation.y = atan2(to.x, to.z)
	g0 = -INF; for k in 12: var a := k * TAU / 12; g0 = maxf(g0, _y(sin(a) * 14.0, cos(a) * 14.0))
	_body.collision_layer = 17; _body.collision_mask = 0; add_child(_body); _rock(); _homes(); _top(); _folk()
func _rock() -> void:
	var g := RandomNumberGenerator.new(); g.seed = 23; var b := MeshBuilder.new(); var n := 128; var top := rise(TAU * 2.0); var grey := Color(0.66, 0.58, 0.50); var way := Color(0.74, 0.67, 0.56)
	# one row of points for every step of the way: apron, edge, terrace, wall, next edge
	var rows := []
	for i in n + 1:
		var w := 2.0 * TAU * i / n; var y := rise(w); var row := []; var r := edge(w)
		if w < TAU + 0.001: for q in [[1.0, 0.0], [0.80, 0.30], [0.62, 0.42], [0.34, 0.78], [0.16, 0.90]]: var out := lerpf(r, EDGE + 1.5, q[0]); var x := sin(w) * out; var z := cos(w) * out; var low := _y(x, z) - 0.3; var j := (g.randf_range(-0.30, 0.30) + 0.28 * sin(w * 9.0 + q[0] * 4.0)) * float(q[0] < 1.0) * minf(1.0, y * 0.5); row.append(Vector3(sin(w) * (out + j), lerpf(low, y + g0, q[1]), cos(w) * (out + j)))
		else: row.append_array([null, null, null, null, null])
		for q in [0.0, 1.6, FLAT - 0.1]: row.append(spot(w, q) + Vector3.UP * g0)
		var nr := maxf(r - TURN, 0.0); var ny := minf(rise(w + TAU), top)
		for q in [[0.16, 0.34], [0.50, 0.44], [0.66, 0.84], [0.92, 0.92]]: var rr := lerpf(maxf(r - FLAT, 0.0), nr, q[0]) + g.randf_range(-0.16, 0.16) * float(nr > 0.6); row.append(Vector3(sin(w) * rr, g0 + lerpf(y, ny, clampf(q[1] + g.randf_range(-0.05, 0.05), 0, 1)), cos(w) * rr))
		row.append(Vector3(sin(w) * nr, g0 + ny, cos(w) * nr)); rows.append(row)
	rows[0][0].y += 0.0
	for i in n:
		var A: Array = rows[i]; var B: Array = rows[i + 1]
		for j in A.size() - 1:
			if A[j] == null or B[j] == null or A[j + 1] == null or B[j + 1] == null: continue
			var flat: bool = j in [5, 6]; var c := (way if j == 5 else (way.darkened(0.14) if j == 6 else grey)).darkened(g.randf_range(0.0, 0.05 if flat else 0.20)); if not flat: c = Color(0.86, 0.80, 0.74).darkened(0.10 + 0.10 * sin(i * 0.37) + g.randf() * 0.06)
			_tri(b, "granite" if not flat else "ground", B[j], A[j], A[j + 1], c); _tri(b, "granite" if not flat else "ground", B[j], A[j + 1], B[j + 1], c)
		if i >= n / 2: _tri(b, "ground", B[-1], A[-1], Vector3(0, g0 + top, 0), way.darkened(0.08))
	var m := MeshInstance3D.new(); m.mesh = b.commit(); m.visibility_range_end = 460; add_child(m)
	for i in m.mesh.get_surface_count(): if b.surfs.keys()[i] == "granite": m.set_surface_override_material(i, _stone())
	_boulders(g); var t: ConcavePolygonShape3D = m.mesh.create_trimesh_shape(); t.backface_collision = true; var q := CollisionShape3D.new(); q.shape = t; _body.add_child(q)
	# a low wall on the outside of the way, where it is high enough to fall
	var k := MeshBuilder.new(); var w := 0.9
	while w < TAU * 2.0 - 0.35:
		var d := 1.15 / edge(w); var p := (spot(w, 0.12) + spot(w + d, 0.12)) / 2.0 + Vector3.UP * (g0 + 0.28); var v := spot(w + d, 0.12) - spot(w, 0.12); var x := Transform3D(Basis.looking_at(v.normalized()), p); k.xf = x; k.box("plaster", Vector3.ZERO, Vector3(0.20, 0.62, v.length() + 0.02), Color(0.90, 0.88, 0.82).darkened(0.05 * float(int(w * 9) % 3)), "fblrt"); _solid(x, Vector3(0.20, 0.9, v.length() + 0.04)); w += d
	_show(k, 300)
static var _st: StandardMaterial3D
## Bare rock: the picture is laid on from three sides, so no wall shows streaks.
static func _stone() -> StandardMaterial3D:
	if _st: return _st
	_st = StandardMaterial3D.new(); _st.albedo_texture = Mats.tex("rock.jpg"); _st.normal_enabled = true; _st.normal_texture = Mats.tex("rock_n.jpg"); _st.normal_scale = 1.2; _st.uv1_triplanar = true; _st.uv1_scale = Vector3.ONE * 0.30; _st.roughness = 0.95; _st.albedo_color = Color(1.35, 1.30, 1.24); _st.vertex_color_use_as_albedo = true; _st.vertex_color_is_srgb = true; return _st
## Round stones at the foot and on the rock walls.
func _boulders(g: RandomNumberGenerator) -> void:
	var T := []
	for i in 30:
		var w := g.randf_range(0.7, TAU - 0.15); var e := edge(w); var k := g.randf_range(0.5, 1.5); var out := lerpf(e + 0.9, EDGE + 1.2, g.randf() if i % 3 else 1.0); var f := clampf((out - e) / maxf(EDGE + 1.5 - e, 0.1), 0, 1); var x := sin(w) * out; var z := cos(w) * out; T.append([Vector3(x, lerpf(rise(w) + g0, _y(x, z), pow(f, 0.8)) - k * 0.45, z), g.randf() * TAU, k])
	for i in 9: var w := 0.9 + i * 0.66 + g.randf() * 0.3; var p := spot(w, FLAT + 0.9); T.append([p + Vector3.UP * (g0 + 1.7), g.randf() * TAU, g.randf_range(0.4, 0.8)])
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = Props.mesh("boulder_a"); mm.instance_count = T.size()
	for i in T.size(): mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, T[i][1]).scaled(Vector3.ONE * float(T[i][2])), T[i][0]))
	var n := MultiMeshInstance3D.new(); n.multimesh = mm; n.visibility_range_end = 260; n.material_override = _stone(); add_child(n)
func _tri(b: MeshBuilder, mat: String, p: Vector3, q: Vector3, r: Vector3, c: Color) -> void:
	var v := b.surf(mat); var i := v.v.size(); var n := (r - p).cross(q - p); if n.length_squared() < 1e-10: return
	n = n.normalized(); if n.y < 0.0: n = -n
	var tx := n.cross(Vector3.FORWARD); if tx.length() < 0.1: tx = Vector3.RIGHT
	tx = tx.normalized(); for o in [p, q, r]: v.v.append(o); v.n.append(n); v.t.append_array([tx.x, tx.y, tx.z, 1.0]); v.u.append((Vector2(o.x, o.z) if n.y > 0.7 else Vector2(atan2(o.x, o.z) * 12.0, o.y)) * 0.5); v.c.append(c)
	if (r - p).cross(q - p).y >= 0.0: v.i.append_array([i, i + 1, i + 2])
	else: v.i.append_array([i, i + 2, i + 1])
func _solid(x: Transform3D, z: Vector3) -> void: var q := CollisionShape3D.new(); var o := BoxShape3D.new(); o.size = z; q.shape = o; q.transform = x; _body.add_child(q)
func _show(b: MeshBuilder, far: float) -> void: var m := MeshInstance3D.new(); m.mesh = b.commit(); m.visibility_range_end = far; add_child(m)
func _homes() -> void:
	var g := RandomNumberGenerator.new(); g.seed = 5 + hash(World.P.id) % 1000; var b := MeshBuilder.new(); var w := 0.42; var i := 0
	while w < 10.4:
		var wide := g.randf_range(2.9, 3.9); var mid := edge(w) - 3.05; var d := (wide * 0.5) / mid; var p := spot(w + d, 3.05); var yaw := w + d; var deep := 2.5; var h := g.randf_range(2.45, 2.75) + (2.3 if i % 4 == 2 else 0.0)
		var x := Transform3D(Basis(Vector3.UP, yaw), p + Vector3.UP * g0); b.xf = x; var c: Color = COLS[(i * 3 + hash(World.P.id) % 8) % 8]; var t := c.darkened(0.35)
		b.box("plaster", Vector3(0, h / 2 - 0.3, 0), Vector3(wide, h + 0.6, deep), c, "fblr"); b.box("concrete", Vector3(0, h + 0.05, 0), Vector3(wide + 0.3, 0.12, deep + 0.35), Color(0.74, 0.70, 0.64), "fblrtd"); b.box("concrete", Vector3(0, -0.10, deep / 2 + 0.02), Vector3(wide, 0.34, 0.05), t, "flrt"); _solid(x * Transform3D(Basis(), Vector3(0, h / 2 - 0.3, 0)), Vector3(wide, h + 0.6, deep))
		var s1 := 1.0 if g.randf() < 0.5 else -1.0; var f := deep / 2
		b.box("wood", Vector3(s1 * wide * 0.24, 1.02, f + 0.02), Vector3(0.82, 1.98, 0.06), [Color(0.16, 0.36, 0.44), Color(0.42, 0.22, 0.12), Color(0.20, 0.40, 0.24)][i % 3], "flrt"); b.box("plaster", Vector3(s1 * wide * 0.24, 1.04, f + 0.005), Vector3(0.98, 2.08, 0.05), Color(0.94, 0.92, 0.86), "flrt")
		for up in (2 if h > 4.0 else 1):
			for q in ([-s1] if up == 0 else [-1.0, 1.0]): b.box("plaster", Vector3(q * wide * 0.24, 1.45 + up * 2.3, f + 0.005), Vector3(0.96, 0.96, 0.05), Color(0.94, 0.92, 0.86), "flrt"); b.box("glass", Vector3(q * wide * 0.24, 1.45 + up * 2.3, f + 0.03), Vector3(0.78, 0.78, 0.03), Color(0.30, 0.36, 0.40), "f"); for z in 3: b.box("metal", Vector3(q * wide * 0.24 + (z - 1) * 0.24, 1.45 + up * 2.3, f + 0.06), Vector3(0.02, 0.78, 0.02), Color(0.16, 0.16, 0.17), "fblr")
		b.box("concrete", Vector3(0, 2.25, f + 0.30), Vector3(wide * 0.9, 0.07, 0.60), t.lightened(0.25), "fblrtd"); b.box("lampw", Vector3(s1 * wide * 0.02, 2.05, f + 0.05), Vector3(0.10, 0.14, 0.08), Color(1.0, 0.86, 0.62), "fblrtd")
		for q in [[0, f + 0.12, wide + 0.3, 0.08], [0, -f - 0.12, wide + 0.3, 0.08]]: b.box("plaster", Vector3(q[0], h + 0.32, q[1]), Vector3(q[2], 0.44, q[3]), c.lightened(0.15), "fblrt")
		match i % 4:
			0: b.lathe("plaster", Vector3(-wide * 0.25, h + 0.10, -0.3), [Vector2(0.46, 0), Vector2(0.46, 0.85), Vector2(0.36, 0.98), Vector2(0.14, 1.0), Vector2(0, 1.02)], 12, Color(0.07, 0.07, 0.08))
			1:
				for z in [-1.0, 1.0]: b.box("metal", Vector3(z * wide * 0.4, h + 0.85, 0), Vector3(0.04, 1.5, 0.04), Color(0.5, 0.5, 0.5), "fblr")
				for z in 4: b.box("cloth", Vector3((z - 1.5) * wide * 0.19, h + 1.20, 0), Vector3(wide * 0.15, 0.7, 0.02), COLS[(i + z * 3) % 8], "fb")
			2: b.box("concrete", Vector3(0, 2.36, f + 0.45), Vector3(wide * 0.9, 0.08, 0.9), Color(0.72, 0.68, 0.62), "fblrtd"); for z in 7: b.box("metal", Vector3((z - 3) * wide * 0.14, 2.78, f + 0.86), Vector3(0.03, 0.8, 0.03), t, "fblr"); if z == 6: b.box("metal", Vector3(0, 3.18, f + 0.86), Vector3(wide * 0.88, 0.04, 0.05), t, "fblrt")
			3: for z in 3: b.lathe("rooftile", Vector3((z - 1) * 0.5 - 0.2, h + 0.1, 0.5), [Vector2(0.16, 0), Vector2(0.20, 0.26), Vector2(0.17, 0.28), Vector2(0, 0.24)], 8, Color(0.62, 0.32, 0.20)); b.lathe("bark", Vector3((z - 1) * 0.5 - 0.2, h + 0.34, 0.5), [Vector2(0.20, 0), Vector2(0.30, 0.22), Vector2(0.14, 0.46), Vector2(0, 0.5)], 6, Color(0.22, 0.46, 0.16))
		houses.append([x.origin, yaw]); w += d * 2.0 + g.randf_range(0.5, 1.3) / mid; i += 1
	b.xf = Transform3D(); _show(b, 460)
func _top() -> void:
	var y := g0 + rise(TAU * 2.0); var b := MeshBuilder.new(); var st := Color(0.80, 0.72, 0.60); var at := Vector3(0, y, 0)
	# a small open shrine with a lamp, and a bench that looks over the town
	_slab(b, at + Vector3(0, 0.15, 0), Vector3(2.2, 0.5, 2.2), st); for q in [[-0.85, -0.85], [0.85, -0.85], [-0.85, 0.85], [0.85, 0.85]]: _slab(b, at + Vector3(q[0], 1.45, q[1]), Vector3(0.24, 2.1, 0.24), Color(0.90, 0.36, 0.20)); b.box("plaster", at + Vector3(q[0], 0.9, q[1]), Vector3(0.26, 0.22, 0.26), Color(0.95, 0.93, 0.88), "fblr")
	b.box("templecarve", at + Vector3(0, 2.62, 0), Vector3(2.5, 0.26, 2.5), st, "fblrtd"); for i in 4: b.box("templecarve", at + Vector3(0, 2.92 + i * 0.34, 0), Vector3(2.0 - i * 0.45, 0.34, 2.0 - i * 0.45), [Color(0.94, 0.70, 0.30), Color(0.40, 0.68, 0.72), Color(0.90, 0.52, 0.50), Color(0.94, 0.70, 0.30)][i], "fblrt")
	b.lathe("gold", at + Vector3(0, 4.28, 0), [Vector2(0.10, 0), Vector2(0.17, 0.12), Vector2(0.08, 0.24), Vector2(0.03, 0.46), Vector2(0, 0.5)], 12, Color(0.90, 0.68, 0.26)); b.lathe("templestone", at + Vector3(0, 0.4, 0), [Vector2(0.30, 0), Vector2(0.34, 0.10), Vector2(0.20, 0.16), Vector2(0.20, 0.55), Vector2(0.12, 0.72), Vector2(0, 0.78)], 14, Color(0.20, 0.19, 0.18)); b.lathe("bulb", at + Vector3(0.5, 0.42, 0.5), [Vector2(0, 0), Vector2(0.04, 0.05), Vector2(0, 0.16)], 6, Color(1.0, 0.66, 0.2))
	var se := spot(TAU * 2.0 - 0.45, 1.3); var x := Transform3D(Basis(Vector3.UP, -0.45), se + Vector3.UP * g0); b.xf = x; b.box("granite", Vector3(0, 0.44, 0), Vector3(1.7, 0.10, 0.46), Color(0.62, 0.58, 0.54), "fblrtd"); for z in [-0.65, 0.65]: b.box("granite", Vector3(z, 0.2, 0), Vector3(0.16, 0.42, 0.40), Color(0.56, 0.52, 0.48), "fblr")
	b.xf = Transform3D(); _solid(x * Transform3D(Basis(), Vector3(0, 0.25, 0)), Vector3(1.7, 0.5, 0.46)); _show(b, 460)
	for q in [["boulder_a", 11.75, 4.0, 0.9], ["palm", 11.2, 3.9, 0.55], ["palm", 0.12, 3.4, 0.8], ["palm", 6.15, 0.9, 0.0]]:
		if q[3] <= 0.0: continue
		var t := MeshInstance3D.new(); t.mesh = Props.mesh(q[0]); t.position = spot(q[1], q[2]) + Vector3.UP * (g0 - 0.15); t.rotation.y = q[1]; t.scale = Vector3.ONE * float(q[3]); t.visibility_range_end = 320; add_child(t); _solid(Transform3D(Basis(), t.position + Vector3.UP), Vector3(0.5, 2.4, 0.5) if q[0] == "palm" else Vector3(0.8, 2.0, 0.8) * float(q[3]))
func _slab(b: MeshBuilder, c: Vector3, z: Vector3, col: Color) -> void: b.box("templestone", c, z, col, "fblrtd"); _solid(Transform3D(Basis(), c), z)
func _spot(p: Vector3, label: String, f: Callable) -> void: var q := Fair.Spot.new(); q.label = label; q.f = f; q.position = p; add_child(q)
func _man(w: float, off: float, yaw: float, look: String, act := "", sit := 0.0) -> Interior.Person:
	var q := s.fair._man(s, 0, 0, 0, look, act, sit); q.position = Basis(Vector3.UP, rotation.y) * (spot(w, off) + Vector3.UP * (g0 + 0.03)); q.yaw = rotation.y + yaw; q.rotation.y = q.yaw; return q
func _folk() -> void:
	var p := _man(3.2, 1.35, 3.2, "woman_elder", "stir"); s.fair._voice(s, p, "From here I saw the first bus come. And the first traffic jam.|My son says: move down. I say: you carry the view.|Slowly, slowly. The hill does not run away.")
	_spot(spot(3.2, 0.9) + Vector3.UP * (g0 + 0.9), "Tea from Rukku patti · ₹%d" % TEA, tea); _man(7.6, 1.2, 9.2, "man_veshti"); _man(5.2, 0.9, 5.2 + PI, "woman_sari", "talk")
	_spot(spot(TAU * 2.0 - 0.45, 0.95) + Vector3.UP * (g0 + 0.9), "Look over the town", view)
func tea() -> void:
	if not main.life.pay(TEA, "Tea on the rock hill"): return
	teas += 1; main.life.eat(0.06, 1.0); GameState.toast.emit("Ginger tea", "\"Drink it hot. Down there they only sell sugar water.\"")
func view() -> void:
	var first: bool = not GameState.more.get_or_add("rockhill", []).has(World.P.id); if first: GameState.more.rockhill.append(World.P.id); GameState.count("rockhill")
	GameState.energy = minf(1.0, GameState.energy + 0.04); GameState.toast.emit("The whole town", "Roofs, trees and horns far below. You breathe out." if first else "Still there, all of it.")
