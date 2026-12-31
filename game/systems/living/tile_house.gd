class_name TileHouse extends Node3D
## An old tiled house at the edge of the town and its whole life: the yellow digger bites it down wall by wall, the mason lays it up again brick by brick (lend a hand for a wage),
## tiles go on, and one day a bus that missed the bend stands in the front room. Every brick and every tile is one piece.
const W := 7.0
const D := 4.8
const BR := Vector3(0.50, 0.25, 0.22)
const COURSES := 11
const BITES := 14
const PAY := 60
const TURNS := 6
var main: Node
var s: Fair.Site
var bricks: Array = []            # [transform, course, x along the house, front]
var tiles: Array = []
var gone := {}                    # bricks that are out after a crash, by number
var bus: Node3D
var mason: Interior.Person
var digger: Vehicle
var bites := 0
var _tear: Array = []             # order in which the digger takes them
var _bm: MultiMesh
var _tm: MultiMesh
var _body: StaticBody3D
var _walls: Array = []            # [shape, box, centre]
var _trim: Node3D
var _site: Node3D
var _heap: Node3D
var _fall: CPUParticles3D
var _chips: CPUParticles3D
var _dust: CPUParticles3D
var _g := 0.0
var _t := 0.0
var _k := 0
var _from := [0.0, 0.0, 0.0]
var _road := PackedVector3Array()
var _u := 0.0
var _look := 1.0
var _day := -1
var _shown := ""
var _r := RandomNumberGenerator.new()
func book() -> Dictionary: return GameState.more.get_or_add("tilehouse", {}).get_or_add(World.P.id, {"phase": "old", "day": GameState.day - 1, "n": 0, "work": -1, "turns": 0, "bus": -9})
static func place(F: Fair) -> void:
	if World.P == null or World.P.head.kind in ["ruins", "island"] or F.site("tilehouse"): return
	var dice := F._r.state; F._r.seed = hash(World.P.id) + 6607; var at := Vector3.INF; for q in [[60.0, 700.0, 0.10], [60.0, 1500.0, 0.16], [60.0, 2600.0, 0.24]]: if at == Vector3.INF: at = F.free_land(11.0, q[0], q[1], q[2])
	F._r.state = dice; if at == Vector3.INF: return
	var st := Fair.Site.new(); st.kind = "tilehouse"; st.r = 11.0; st.fair = F; st.name_ = "The old tiled house"; st.position = at; st.process_mode = Node.PROCESS_MODE_PAUSABLE; F.add_child(st); F.sites.append(st); F._level(st); var h := TileHouse.new(); h.main = F.main; h.s = st; h.name = "tilehouse"; st.add_child(h); h._build()
func _y(x: float, z: float) -> float: var q := Basis(Vector3.UP, rotation.y) * Vector3(x, 0, z); return s.fair._y(s, q.x, q.z)
func _build() -> void:
	var P := World.P; _r.seed = hash(P.id) + 5; var e := P.nearest(s.position, 8, 4); var to: Vector3 = (P.along(e[0], e[1])[0] - s.position) if e[0] >= 0 else Vector3.BACK; rotation.y = atan2(to.x, to.z)
	_g = -INF; for q in [[-3.5, -2.4], [3.5, -2.4], [-3.5, 2.4], [3.5, 2.4]]: _g = maxf(_g, _y(q[0], q[1]))
	_g += 0.18; _body = StaticBody3D.new(); _body.collision_layer = 16; _body.collision_mask = 0; add_child(_body); var b := MeshBuilder.new(); b.box("concrete", Vector3(0, _g - 0.45, 0), Vector3(W + 0.5, 0.9, D + 0.5), Color(0.55, 0.42, 0.36), "fblrt"); b.box("concrete", Vector3(0, _g - 0.30, D / 2 + 0.55), Vector3(1.6, 0.36, 0.7), Color(0.58, 0.45, 0.38), "fblrt"); _box(Vector3(0, _g - 0.45, 0), Vector3(W + 0.5, 0.9, D + 0.5)); _box(Vector3(0, _g - 0.30, D / 2 + 0.55), Vector3(1.6, 0.36, 0.7))
	var m := MeshInstance3D.new(); m.mesh = b.commit(); m.visibility_range_end = 200; add_child(m)
	for c in COURSES:      # running bond: every second course begins half a brick further
		var y := _g + (c + 0.5) * BR.y; for sd in 4:
			var long: bool = sd < 2; var L := W if long else D - BR.z * 2; var n := int(ceil(L / BR.x)); for i in n:
				var u := -L / 2 + (i + 0.5) * L / n + (0.06 if c % 2 else -0.06) * float(i > 0 and i < n - 1); var p := Vector3(u, y, (D / 2 - BR.z / 2) * (1.0 if sd == 0 else -1.0)) if long else Vector3((W / 2 - BR.z / 2) * (1.0 if sd == 2 else -1.0), y, u)
				if sd == 0 and (absf(u) < 0.62 and c < 8 or absf(absf(u) - 2.2) < 0.55 and c > 2 and c < 7): continue      # door and windows
				var len := L / n; bricks.append([Transform3D(Basis(Vector3.UP, 0.0 if long else PI / 2).scaled_local(Vector3(len / BR.x, 1, 1)), p), c, p.x, sd == 0, i > 0 and i < n - 1])
	for sd in [-1.0, 1.0]:      # the two gables
		for c in 6: var w := D * (1.0 - (c + 0.5) / 6.0); var n := maxi(1, int(w / BR.x)); for i in n: bricks.append([Transform3D(Basis(Vector3.UP, PI / 2).scaled_local(Vector3(w / n / BR.x, 1.05, 1)), Vector3(sd * (W / 2 - BR.z / 2), _g + (COURSES + c + 0.5) * BR.y, -w / 2 + (i + 0.5) * w / n)), COURSES + c, sd * W / 2, false, false])
	bricks.sort_custom(func(x, y): return x[1] < y[1] or x[1] == y[1] and x[2] < y[2])
	_tear = range(bricks.size()); var key := bricks.map(func(q): return q[2] - q[1] * 0.05 + _r.randf() * 0.35); _tear.sort_custom(func(x, y): return key[x] < key[y])
	var top := _g + COURSES * BR.y; var a := atan2(6 * BR.y, D / 2); var sl := Vector2(D / 2, 6 * BR.y).length() + 0.45; var C := int(sl / 0.24); var N := int((W + 0.8) / 0.25)
	for sd in [1.0, -1.0]:
		for c in C: for i in N: var d := (c + 0.5) * 0.24; tiles.append([Transform3D(Basis(Vector3.UP, 0.0 if sd > 0 else PI) * Basis(Vector3.RIGHT, a + 0.06), Vector3(-W / 2 - 0.4 + (i + 0.5) * 0.25, top + 6 * BR.y + 0.10 - sin(a) * d, sd * cos(a) * d)), -W / 2 - 0.4 + (i + 0.5) * 0.25, sd > 0])
	var bx := BoxMesh.new(); bx.size = BR * Vector3(1.0, 1.0, 1.0); _bm = _many(bx, bricks.size(), false); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var arc := func(k: int, z: float, r: float) -> Vector3: var w := PI * k / 4.0; return Vector3(-cos(w) * r * 1.18, sin(w) * r * 0.62, z)
	for i in 4:
		for z in [[0, 0, 0], [1, 0, 0], [1, 1, 1], [0, 0, 0], [1, 1, 1], [0, 1, 1]]: st.add_vertex(arc.call(i + z[0], 0.15 if z[1] else -0.13, 0.11 if z[1] else 0.095))
	st.generate_normals(); _tm = _many(st.commit(), tiles.size(), true)
	for i in tiles.size(): _tm.set_instance_color(i, Color(0.60, 0.25, 0.14).lerp(Color(0.40, 0.20, 0.14), _r.randf() * 0.8))
	for q in [[Vector3(-2.06, 0, D / 2 - 0.11), Vector3(2.88, 0, 0.24)], [Vector3(2.06, 0, D / 2 - 0.11), Vector3(2.88, 0, 0.24)], [Vector3(0, 0, -D / 2 + 0.11), Vector3(W, 0, 0.24)], [Vector3(-W / 2 + 0.11, 0, 0), Vector3(0.24, 0, D)], [Vector3(W / 2 - 0.11, 0, 0), Vector3(0.24, 0, D)], [Vector3(0, 0, D / 2 - 0.11), Vector3(1.26, 0, 0.2)]]: var c := _box(q[0], Vector3(q[1].x, 1, q[1].z)); _walls.append([c, c.shape, q[0], q[1]])
	_wood(); _yard(); _fall = _shower(_tile_mesh(), 60, 1.6, Color(0.55, 0.24, 0.14)); _chips = _shower(bx, 26, 1.3, Color(0.62, 0.34, 0.24)); _dust = VehicleFx.puff(60, 3.2, 0.8, 4.2, Color(0.72, 0.62, 0.52, 0.55)); _dust.one_shot = true; _dust.explosiveness = 0.7; _dust.emitting = false; add_child(_dust)
	_way(e); _show()
func _box(c: Vector3, size: Vector3) -> CollisionShape3D: var q := CollisionShape3D.new(); var x := BoxShape3D.new(); x.size = size; q.shape = x; q.position = c; _body.add_child(q); return q
func _many(m: Mesh, n: int, two: bool) -> MultiMesh:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.mesh = m; mm.instance_count = n; var t := StandardMaterial3D.new(); t.vertex_color_use_as_albedo = true; t.vertex_color_is_srgb = true; t.roughness = 0.9; if two: t.cull_mode = BaseMaterial3D.CULL_DISABLED
	var i := MultiMeshInstance3D.new(); i.multimesh = mm; i.material_override = t; i.visibility_range_end = 200; i.custom_aabb = AABB(Vector3(-W, _g - 1, -D), Vector3(W * 2, 7, D * 2)); add_child(i); return mm
func _tile_mesh() -> Mesh: var x := BoxMesh.new(); x.size = Vector3(0.22, 0.025, 0.28); return x
func _shower(m: Mesh, n: int, life: float, c: Color) -> CPUParticles3D:
	var p := CPUParticles3D.new(); p.mesh = m; p.amount = n; p.lifetime = life; p.one_shot = true; p.emitting = false; p.explosiveness = 0.75; p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; p.emission_box_extents = Vector3(1.1, 0.3, 1.2); p.direction = Vector3(0, 0.3, 1); p.spread = 70; p.initial_velocity_min = 0.6; p.initial_velocity_max = 2.6; p.gravity = Vector3(0, -9.4, 0); p.angular_velocity_min = -400; p.angular_velocity_max = 400; p.particle_flag_rotate_y = true
	var t := StandardMaterial3D.new(); t.albedo_color = c; t.roughness = 1.0; p.material_override = t; add_child(p); return p
## Door, shutters, beams and the bench: only there while the house stands.
func _wood() -> void:
	var b := MeshBuilder.new(); var G := Color(0.13, 0.36, 0.24); var z := D / 2 - 0.04; b.box("wood", Vector3(0, _g + 1.0, z + 0.05), Vector3(1.36, 2.0, 0.04), Color(0.36, 0.22, 0.12), "fb"); for x in [-0.70, 0.70]: b.box("wood", Vector3(x, _g + 1.0, z), Vector3(0.10, 2.02, 0.22), G, "fblrt")
	b.box("wood", Vector3(0, _g + 2.04, z), Vector3(1.50, 0.10, 0.22), G, "fblrtd"); b.box("wood", Vector3(0, _g + 1.0, z + 0.075), Vector3(0.03, 1.96, 0.03), Color(0.24, 0.14, 0.08), "fblr"); for x in [-2.2, 2.2]:
		b.box("flat", Vector3(x, _g + 1.25, z + 0.045), Vector3(1.16, 1.06, 0.02), Color(0.045, 0.045, 0.05), "fb"); for q in [[Vector3(0, 0.56, 0), Vector3(1.34, 0.09, 0.09)], [Vector3(0, -0.56, 0.02), Vector3(1.40, 0.08, 0.14)], [Vector3(-0.62, 0, 0), Vector3(0.09, 1.1, 0.09)], [Vector3(0.62, 0, 0), Vector3(0.09, 1.1, 0.09)]]: b.box("wood", Vector3(x, _g + 1.25, z + 0.07) + q[0], q[1], G, "fblrtd")
		for k in 5: b.box("metal", Vector3(x - 0.4 + k * 0.2, _g + 1.25, z + 0.07), Vector3(0.022, 1.0, 0.022), Color(0.2, 0.2, 0.2), "fblr")
		for sd in [-1.0, 1.0]: b.box("wood", Vector3(x + sd * 0.92, _g + 1.25, z + 0.07), Vector3(0.50, 1.02, 0.04), G, "fblrtd"); for k in 6: b.box("wood", Vector3(x + sd * 0.92, _g + 0.85 + k * 0.16, z + 0.10), Vector3(0.42, 0.03, 0.03), G.lightened(0.12), "fblrt")
	_trim = Node3D.new(); add_child(_trim); var m := MeshInstance3D.new(); m.mesh = b.commit(); m.visibility_range_end = 160; _trim.add_child(m)
## What a building site needs: a stack of bricks, sand, a pan with mortar, bamboo poles; and the heap of rubble.
func _yard() -> void:
	var b := MeshBuilder.new(); _site = Node3D.new(); add_child(_site); var y := _y(5.6, 3.6); for i in 6: for k in 5: for j in 2: b.box("flat", Vector3(5.2 + k * 0.26, y + 0.09 + i * 0.135, 3.3 + j * 0.52), Vector3(0.235, 0.12, 0.48), Color(0.62, 0.27, 0.17).darkened(0.25 * _r.randf()), "fblrt")
	y = _y(-5.2, 4.2); b.lathe("flat", Vector3(-5.2, y - 0.05, 4.2), [Vector2(1.3, 0), Vector2(0.95, 0.28), Vector2(0.45, 0.62), Vector2(0, 0.76)], 14, Color(0.66, 0.54, 0.36)); b.lathe("metal", Vector3(-3.4, _y(-3.4, 3.9), 3.9), [Vector2(0.16, 0), Vector2(0.30, 0.12), Vector2(0.27, 0.10), Vector2(0, 0.08)], 14, Color(0.40, 0.40, 0.40))
	for x in [-3.9, -1.3, 1.3, 3.9]: b.lathe("wood", Vector3(x, _g - 0.3, D / 2 + 0.95), [Vector2(0.045, 0), Vector2(0.04, 3.7)], 7, Color(0.66, 0.55, 0.30))
	for h in [1.4, 2.7]: ShoreNets.bar(b, "wood", Vector3(-4.2, _g + h, D / 2 + 0.95), Vector3(4.2, _g + h, D / 2 + 0.95), 0.035, Color(0.66, 0.55, 0.30))
	var m := MeshInstance3D.new(); m.mesh = b.commit(); m.visibility_range_end = 160; _site.add_child(m); _heap = Node3D.new(); add_child(_heap); b = MeshBuilder.new()
	for i in 90: var a := _r.randf() * TAU; var r := sqrt(_r.randf()); var p := Vector3(cos(a) * r * 3.2, (1.0 - r) * 0.85, sin(a) * r * 2.0); b.xf = Transform3D(Basis.from_euler(Vector3(_r.randf() * 3, _r.randf() * 3, _r.randf() * 3)), p); b.box("flat", Vector3.ZERO, Vector3(0.5, 0.25, 0.22) * _r.randf_range(0.5, 1.1), Color(0.60, 0.36, 0.26).lerp(Color(0.78, 0.72, 0.62), _r.randf()), "fblrtd")
	b.xf = Transform3D(); b.lathe("flat", Vector3(0, -0.12, 0), [Vector2(3.3, 0), Vector2(2.2, 0.35), Vector2(1.0, 0.72), Vector2(0, 0.85)], 16, Color(0.50, 0.40, 0.33)); m = MeshInstance3D.new(); m.mesh = b.commit(); m.visibility_range_end = 160; _heap.add_child(m); _heap.position = Vector3(0, _g, 0)
	mason = Cast.person(self, main, "man_work", global_transform * Vector3(0.9, _y(0.9, 3.5), 3.5), rotation.y + PI, "kneel", "Mason"); mason.position = Vector3(0.9, _g - 0.02, D / 2 + 0.75); mason.yaw = PI; s.folk.append(mason)
	for q in [[Vector3(-1.9, _y(-1.9, 4.2) + 0.2, 4.2), "Lay a row of bricks", lay], [Vector3(2.2, _y(2.2, 4.4) + 0.2, 4.4), "Talk to the mason", talk]]: var sp := Fair.Spot.new(); sp.label = q[1]; sp.f = q[2]; _site.add_child(sp); sp.position = q[0]
## The bend from the road into the front room, when the way is free.
func _way(e: Array) -> void:
	if e[0] < 0: return
	var P := World.P; var a: Vector3 = P.along(e[0], clampf(e[1] - 34.0, 1.0, P.elen[e[0]] - 1.0))[0]; var m: Vector3 = P.along(e[0], e[1])[0]; var z := global_transform * Vector3(1.7, 0, D / 2 + 3.4)
	if a.distance_to(m) < 12.0: a = P.along(e[0], clampf(e[1] + 34.0, 1.0, P.elen[e[0]] - 1.0))[0]
	if a.distance_to(m) < 12.0 or m.distance_to(s.position) > 60.0: return
	for i in 41:
		var t := i / 40.0; var q := a.lerp(m, t).lerp(m.lerp(z, t), t); if Nav.at(P, q) >= 0 or absf(P.height(q.x, q.z) - s.position.y) > 5.0: _road.clear(); return
		_road.append(q)
func _process(dt: float) -> void:
	_look -= dt; if _look <= 0.0: _look = 0.7; _judge()
	var near: bool = global_position.distance_to(main.player.global_position) < 90.0
	if digger and near: _chew(dt)
	if bus and _u < 1.0: _drive(dt)
	if near and _shown == "build" and not mason.rig.rag: _t += dt; if _t > 7.0: _t = 0.0; _brick(1)
func _judge() -> void:
	var B := book(); var T := GameState.day; var h := GameState.hour; if _day != T: _day = T; _next(B, T)
	if B.phase == "tear" and h > 7.0 and h < 19.0 and digger == null and s.is_visible_in_tree(): _bring()
	if _shown != B.phase: _show()
	if B.phase in ["old", "new"] and bus == null and not _road.is_empty() and T - int(B.bus) > 3 and h > 7.0 and h < 22.0 and (Settings.persist or main.street_life.auto) and _r.randf() < 0.03:
		var d := global_position.distance_to(main.player.global_position); if d > 14.0 and d < 60.0 and main.street_life._calm(): miss_bend()
	var v: Vehicle = main.player.vehicle; if v and B.phase in ["old", "new"] and v.global_position.distance_to(global_position) < 8.0 and v.last_hit.get("speed", 0.0) > 7.0 and gone.size() < 200 and Time.get_ticks_msec() - int(v.get_meta("tiled", -9999)) > 3000: v.set_meta("tiled", Time.get_ticks_msec()); crash(to_local(v.global_position).x, 1.2)
## One day after the other: torn down, rebuilt, roofed, lived in, and old again.
func _next(B: Dictionary, T: int) -> void:
	var d := T - int(B.day); if d <= 0: return
	match str(B.phase):
		"old": B.phase = "tear"; B.day = T; B["cut"] = 0
		"tear": B.phase = "build"; B.day = T; B.n = 0; _clear_digger()
		"build":
			B.n = int(B.n) + 150 * d; B.day = T; if int(B.n) >= bricks.size(): B.phase = "new"
			_shown = ""
		"new": gone.clear(); _shown = ""; if d >= 6: B.phase = "old"; B.day = T
	if is_instance_valid(bus) and _u >= 1.0: bus.queue_free(); bus = null
func _show() -> void:
	var B := book(); _shown = B.phase; bites = int(B.get("cut", 0)); var n := bricks.size(); if B.phase == "build": n = mini(int(B.n), n)
	var out := {}; if B.phase == "tear": for i in int(float(bites) / BITES * bricks.size()): out[_tear[i]] = true
	for i in bricks.size():
		var q: Array = bricks[i]; var on: bool = i < n and not out.has(i) and not gone.has(i); var X: Transform3D = q[0]; if B.phase == "build": X.basis = X.basis.scaled_local(Vector3(0.95, 0.90, 1.0))
		elif q[4]: X.basis = X.basis.scaled_local(Vector3(1.28, 1.0, 1.0))      # no gaps under the plaster
		_bm.set_instance_transform(i, X if on else Transform3D(Basis().scaled(Vector3.ONE * 0.001), Vector3(0, -5, 0))); var c := Color(0.62, 0.27, 0.17).darkened(0.28 * fposmod(i * 0.618, 1.0)); if B.phase in ["old", "tear"]: c = Color(0.50, 0.17, 0.12) if q[1] < 3 else Color(0.80, 0.74, 0.60)
		elif B.phase == "new": c = Color(0.16, 0.36, 0.52) if q[1] < 3 else Color(0.90, 0.92, 0.88)
		_bm.set_instance_color(i, c)
	var cut := -W / 2 - 0.4 + (W + 0.8) * float(bites) / BITES if B.phase == "tear" else -INF; for i in tiles.size(): var on: bool = B.phase in ["old", "new"] and not gone.has("t%d" % i) or B.phase == "tear" and tiles[i][1] > cut; _tm.set_instance_transform(i, tiles[i][0] if on else Transform3D(Basis().scaled(Vector3.ONE * 0.001), Vector3(0, -5, 0)))
	_trim.visible = B.phase in ["old", "new"] and gone.is_empty() or B.phase == "tear" and bites == 0; _site.visible = B.phase == "build"; if B.phase != "build": mason.position.y = -60.0
	else: mason.position = Vector3(0.9, _g - 0.02, D / 2 + 0.75)
	_site.process_mode = Node.PROCESS_MODE_INHERIT if _site.visible else Node.PROCESS_MODE_DISABLED; _heap.visible = B.phase == "tear" and bites > 2 or B.phase == "build" and int(B.n) < 90; _heap.scale = Vector3.ONE * (clampf(float(bites) / BITES, 0.3, 1.0) if B.phase == "tear" else 0.6)
	if B.phase == "tear": _heap.position.x = lerpf(-W / 2 + 1.0, 0.0, float(bites) / BITES)
	var y := COURSES * BR.y; if B.phase == "build": y = float(bricks[clampi(n, 0, bricks.size() - 1)][1]) * BR.y if n > 0 else 0.0
	for i in _walls.size(): var q: Array = _walls[i]; var h := minf(y, COURSES * BR.y); var off: bool = h < 0.2 or B.phase == "tear" and (bites > 0 and i == 5 or q[2].x < cut) or not gone.is_empty() and i in [1, 5] or i == 5 and B.phase == "build"; q[0].disabled = off; q[1].size = Vector3(q[3].x, maxf(h, 0.1), q[3].z); q[0].position = Vector3(q[2].x, _g + h / 2, q[2].z)
func _burst(p: Vector3, tilesy: bool) -> void:
	_dust.position = p; _dust.restart(); _chips.position = p; _chips.restart(); if tilesy: _fall.position = Vector3(p.x, _g + 3.4, p.z); _fall.restart()
	Sfx.at("hit", to_global(p), 0, 0.45); Sfx.at("hit", to_global(p), -4, 1.7)

# --- the digger -----------------------------------------------------------------------------------------------
func _bring() -> void:
	digger = Vehicle.make("digger", global_transform * Transform3D(Basis(Vector3.UP, 0.0), Vector3(-W / 2 + 0.6, _y(-W / 2, 7.0) + 0.1, D / 2 + 4.9))); add_child(digger); digger.top_level = true; digger.global_transform = global_transform * Transform3D(Basis(), Vector3(-W / 2 + 0.6, _y(-W / 2, 7.0) + 0.1, D / 2 + 4.9));
	_k = 0; _t = 0.0; _from = [0.0, 0.0, 0.0]
func _clear_digger() -> void:
	if is_instance_valid(digger) and main.player.vehicle != digger: digger.queue_free()
	digger = null
const MOVE := [[1.5, 0.22, -0.18, 0.70], [0.55, -0.46, 0.42, 0.30], [1.0, -0.30, -0.10, -1.0], [1.2, -0.05, 0.10, 0.75]]
func _chew(dt: float) -> void:
	if not is_instance_valid(digger) or main.player.vehicle == digger: digger = null; return
	var A := DiggerArms.parts(digger); var B := book(); if B.phase != "tear" or bites >= BITES: A.boom = move_toward(A.boom, 0.0, dt * 0.2); A.stick = move_toward(A.stick, 0.0, dt * 0.2); DiggerArms._pose(digger, A); return
	var c := to_global(Vector3(lerpf(-W / 2, W / 2, float(bites) / BITES), _g + 1.0, D / 2 + 0.6));
	if c.distance_to(main.player.global_position) < 3.4 and _k == 0:      # nobody works while somebody stands under the wall
		if _t <= 0.0: Sfx.at("horn_auto", digger.global_position, -6, 0.7); _t = 0.01
		return
	var M: Array = MOVE[_k]; _t += dt / M[0]; var w := smoothstep(0.0, 1.0, _t); A.boom = lerpf(_from[0], M[1], w); A.stick = lerpf(_from[1], M[2], w); A.scoop = lerpf(_from[2], M[3], w); DiggerArms._pose(digger, A); if _k == 3 or _k == 0: var x := lerpf(-W / 2 + 0.6, W / 2 - 0.4, float(bites) / BITES); var L := to_local(digger.global_position); L.x = move_toward(L.x, x, dt * 0.5); digger.global_position = to_global(L)
	if _t < 1.0: return
	_t = 0.0; _from = [M[1], M[2], M[3]]; if _k == 1: bite()
	_k = (_k + 1) % MOVE.size()
func bite() -> void: var B := book(); B["cut"] = mini(BITES, int(B.get("cut", 0)) + 1); _show(); _burst(Vector3(lerpf(-W / 2, W / 2, (bites - 0.5) / BITES), _g + 1.7, D / 4), true)

# --- the mason --------------------------------------------------------------------------------------------------
func _brick(n: int) -> void:
	var B := book(); if B.phase != "build": return
	var i := mini(int(B.n), bricks.size() - 1); B.n = mini(int(B.n) + n, bricks.size()); _show(); var q: Array = bricks[i]; Sfx.at("click", to_global(q[0].origin), -10, 0.6); mason.position = Vector3(clampf(q[2], -W / 2, W / 2), _g - 0.16, D / 2 + 0.62); mason.act = "kneel" if q[1] < 4 else "load"
	if int(B.n) >= bricks.size(): B.phase = "new"; B.day = GameState.day; gone.clear(); _show(); GameState.toast.emit("The tiled house", "The last brick is laid and the tiles go on. It stands again.")
func turns() -> int: var B := book(); return int(B.turns) if int(B.work) == GameState.day else 0
func lay() -> void:
	if turns() >= TURNS: GameState.toast.emit("Mason", "\"Your hands are done for today. Tomorrow again.\""); return
	main.life._do("kneel", 8.0, laid, Vector3.INF, INF, "Mortar, brick, tap, tap, next one")
func laid() -> void: var B := book(); B.turns = turns() + 1; B.work = GameState.day; GameState.coins += PAY; GameState.count("bricks", 12); Sfx.play("coin", -6); GameState.toast.emit("Twelve bricks", "+₹%d. The wall has %d of %d." % [PAY, mini(int(B.n) + 12, bricks.size()), bricks.size()]); _brick(12)
func talk() -> void: main.life.ask("Mason", "\"%d bricks are in, %d are missing. The string is straight, I am not. ₹%d for every twelve, if you help.\"" % [int(book().n), bricks.size() - int(book().n), PAY], [["I help", func(): main.life.close(); lay()], ["Goodbye", func(): main.life.close()]])

# --- the bus ----------------------------------------------------------------------------------------------------
func miss_bend() -> bool:
	if _road.is_empty() or bus: return false
	book()["bus"] = GameState.day; bus = Vehicle.model("bus", Color(0.75, 0.16, 0.12)); add_child(bus); bus.top_level = true; _u = 0.0; _drive(0.0); Sfx.at("horn_bus", bus.global_position, 2); return true
func _drive(dt: float) -> void:
	var L := 0.0; for i in range(1, _road.size()): L += _road[i].distance_to(_road[i - 1])
	_u = minf(1.0, _u + dt * (12.0 if _u < 0.75 else 9.0) / L); var f := _u * (_road.size() - 1); var i := mini(int(f), _road.size() - 2); var p := _road[i].lerp(_road[i + 1], f - i); var d := (_road[i + 1] - _road[i]).normalized(); p.y = World.surface(p + Vector3.UP * 0.5, 1.0, 4.0) if World.P.on_road(p, 1.0) else World.ground(p + Vector3.UP); bus.global_transform = Transform3D(Basis(Vector3.UP, atan2(d.x, d.z)) * Basis(Vector3.BACK, 0.05 * sin(_u * 9.0)), p)
	var P: Player = main.player; if P.vehicle == null and (P.global_position - p).length() < 4.0 and _u < 0.98: var out := (P.global_position - p).normalized(); P.velocity += out * 5.0      # it brakes and you jump aside
	if _u >= 1.0: crash(1.7, 1.8); _solid_bus(); GameState.toast.emit("The bus missed the bend", "Nobody is hurt. Everybody says it was the other one.")
func _solid_bus() -> void: var b := StaticBody3D.new(); b.collision_layer = 16; b.collision_mask = 0; var c := CollisionShape3D.new(); var x := BoxShape3D.new(); x.size = Vector3(2.5, 2.6, 9.4); c.shape = x; c.position.y = 1.4; b.add_child(c); bus.add_child(b)
## A blow against the front at x: bricks out, tiles down, dust. The mason comes the next day.
func crash(x: float, r: float) -> void:
	for i in bricks.size(): var q: Array = bricks[i]; if q[3] and absf(q[2] - x) < r * _r.randf_range(0.75, 1.1): gone[i] = true
	for i in tiles.size(): if tiles[i][2] and absf(tiles[i][1] - x) < r * _r.randf_range(0.9, 1.6) and tiles[i][0].origin.z > 0.5: gone["t%d" % i] = true
	_shown = ""; _show(); _burst(Vector3(x, _g + 1.5, D / 2), true); GameState.count("tiles"); var B := book(); if B.phase == "old": B.phase = "new"; B.day = GameState.day; _shown = "new"; _show()
