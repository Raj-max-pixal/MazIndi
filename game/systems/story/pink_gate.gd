class_name PinkGate extends Node3D
## The old town of Jaipur: a high pink gate over the street, and the slowest patrol of the police - an elephant with a blue and red light - that walks after a thief.
const PINK := Color(0.86, 0.50, 0.42)
var main: Node
var gate: Node3D = null
var at := Vector3.INF
var way := PackedVector3Array()      # along the street, through the gate
var beast: Animal = null
var show_: Node3D = null
var thief: CharacterRig = null
var state := ""                      # "", run, caught, home
var hands_up := 0.0
var stats := {"caught": 0, "by_you": 0, "metres": 0.0}
var _s := 0.0                        # how far the elephant has walked
var _th := 0.0                       # and the thief
var _side := 0.0
var _t := 0.0
var _wait := 12.0
var _L := 0.0
var _lights: Array[MeshInstance3D] = []
var _glow: OmniLight3D
var _bub: Bubble
var _cry: Bubble
var _w := 8.0
var _body: AnimatableBody3D
var _for: Place = null
func arrive() -> void: _ensure()
func _ensure() -> void:
	if _for == World.P: return
	_for = World.P; end(); if gate: gate.queue_free()
	gate = null; at = Vector3.INF; way = PackedVector3Array(); if World.P and World.P.id == "jaipur": _find()
func _find() -> void:
	var P := World.P; var c := Vector3(117, 0, -100); var best := INF; var be := -1; var bs := 0.0
	for e in P.elen.size():
		if P.elen[e] < 46 or P.ecls(e) > 8 or P.ecls(e) < 1 or P.ebridge(e) or P.ewidth(e) < 6.0 or P.ewidth(e) > 17.0: continue
		var m: Vector3 = P.along(e, P.elen[e] / 2)[0]; var far := Vector2(m.x - c.x, m.z - c.z).length(); if far > 620: continue
		for k in 5:
			var s: float = P.elen[e] * (0.3 + 0.1 * k); var q: Array = P.along(e, s); var p: Vector3 = q[0]; var r: Vector3 = q[1].cross(Vector3.UP).normalized(); var w := P.ewidth(e) / 2 + 1.5; var bad := 0
			for sd: float in [-1.0, 1.0]: var o: Vector3 = p + r * sd * w; if P.corners_near(P.chunk_of(o), Vector2(o.x, o.z), 1.7) > 0 or Nav.at(P, o) >= 0 or P.on_road(o, 0.2) or absf(P.height(o.x, o.z) - p.y) > 1.2: bad += 1
			if bad: continue
			if far < best: best = far; be = e; bs = s
	if be < 0: return
	var q: Array = P.along(be, bs); at = q[0]; at.y = P.height(at.x, at.z); _w = P.ewidth(be); _build(q[1])
	# the walk: the street itself, and on along the straightest streets behind its ends
	var A := _follow(be, 0, 80.0); A.reverse(); way = PackedVector3Array(A); for z in range(0, int(P.elen[be]) + 1, 4): way.append(P.along(be, minf(z, P.elen[be]))[0])
	way.append_array(_follow(be, 1, 80.0)); _L = 0.0; for i in way.size() - 1: _L += way[i].distance_to(way[i + 1])
func _follow(e: int, end_: int, far: float) -> Array:
	var P := World.P; var o := []; var d := 0.0; var used := [e]
	while d < far:
		var nn: int = P.enode(e, end_); var dir: Vector3 = P.along(e, P.elen[e] if end_ else 0.0)[1] * (1.0 if end_ else -1.0); var best := 0.35; var g := -1
		for q in P.nodes[nn]: if not q / 2 in used and P.ecls(q / 2) <= 9 and P.ecls(q / 2) > 0: var v: Vector3 = P.along(q / 2, 0.0 if q % 2 == 0 else P.elen[q / 2])[1] * (1.0 if q % 2 == 0 else -1.0); if v.dot(dir) > best: best = v.dot(dir); g = q
		if g < 0: break
		e = g / 2; end_ = 1 if g % 2 == 0 else 0; used.append(e); for z in range(4, int(P.elen[e]), 4): o.append(P.along(e, float(z) if end_ else P.elen[e] - z)[0]); d += 4.0; if d > far: break
	return o
func _pt(s: float) -> Array:
	var d := 0.0
	for i in way.size() - 1:
		var l := way[i].distance_to(way[i + 1]); if d + l >= s or i == way.size() - 2: return [way[i].lerp(way[i + 1], clampf((s - d) / maxf(l, 0.01), 0, 1)), (way[i + 1] - way[i]).normalized()]
		d += l
	return [at, Vector3.FORWARD]
func _build(dir: Vector3) -> void:
	gate = Node3D.new(); gate.position = at; gate.rotation.y = atan2(dir.x, dir.z); add_child(gate); gate.reset_physics_interpolation(); var b := MeshBuilder.new(); var h := _w / 2 + 0.2; var W := Color(0.96, 0.90, 0.84); var B := Tales.body(gate, 16); var H := 10.6; var D := 2.6; var spring := 5.6; var pw := 2.5
	for s in [-1.0, 1.0]:
		var x: float = s * (h + pw / 2); b.box("plaster", Vector3(x, H / 2 - 0.8, 0), Vector3(pw, H + 1.6, D), PINK, "fblr"); Tales.solid(B, Vector3(x, 4, 0), Vector3(pw, 10, D))
		b.box("sandstone", Vector3(x, 0.2, 0), Vector3(pw + 0.24, 1.8, D + 0.24), PINK * 0.82, "fblrt")
		for z in [-1.0, 1.0]:      # white line work and a blind window with a small balcony, as all over the old town
			for y in [1.3, 5.1, 6.9, H - 1.0]: b.box("plaster", Vector3(x, y, z * (D / 2 + 0.03)), Vector3(pw + 0.06, 0.09, 0.08), W, "fblrtd")
			var f := "f" if z > 0 else "b"; b.box("flat", Vector3(x, 3.1, z * (D / 2 + 0.012)), Vector3(1.05, 2.3, 0.01), Color(0.36, 0.15, 0.13), f); for k in 7: var a := PI * k / 6.0; b.box("plaster", Vector3(x + cos(a) * 0.60, 4.2 + sin(a) * 0.42, z * (D / 2 + 0.03)), Vector3(0.16, 0.12, 0.06), W, "fblrtd")
			for q in [-0.60, 0.60]: b.box("plaster", Vector3(x + q, 3.1, z * (D / 2 + 0.03)), Vector3(0.09, 2.3, 0.06), W, "fblrtd")
			b.box("sandstone", Vector3(x, 7.1, z * (D / 2 + 0.28)), Vector3(1.7, 0.14, 0.60), PINK * 0.9, "fblrtd"); for q in 7: b.box("plaster", Vector3(x - 0.72 + q * 0.24, 7.36, z * (D / 2 + 0.52)), Vector3(0.05, 0.40, 0.05), W, "fblr"); b.box("plaster", Vector3(x, 7.58, z * (D / 2 + 0.52)), Vector3(1.6, 0.06, 0.08), W, "fblrtd")
			b.box("flat", Vector3(x, 8.0, z * (D / 2 + 0.012)), Vector3(0.7, 1.3, 0.01), Color(0.30, 0.12, 0.11), f)
		_tower(b, Vector3(x, H, 0), 1.0, W)
	# the pointed arch, in slices
	var N := 14; var top := 2.6; for i in N:
		var x0 := -h + 2 * h * i / N; var x1 := -h + 2 * h * (i + 1) / N; var y := func(x: float) -> float: var u := absf(x) / h; return spring + top * (1.0 - pow(u, 2.2)) * (1.0 + 0.10 * (1.0 - u))
		var a: float = y.call(x0); var c: float = y.call(x1); var zz := D / 2; b.quad("plaster", Vector3(x0, a, zz), Vector3(x1, c, zz), Vector3(x1, H, zz), Vector3(x0, H, zz), PINK); b.quad("plaster", Vector3(x1, c, -zz), Vector3(x0, a, -zz), Vector3(x0, H, -zz), Vector3(x1, H, -zz), PINK); b.quad("sandstone", Vector3(x0, a, -zz), Vector3(x1, c, -zz), Vector3(x1, c, zz), Vector3(x0, a, zz), PINK * 0.8)
		for z in [-1.0, 1.0]: var m := Vector3((x0 + x1) / 2, (a + c) / 2 + 0.16, z * (zz + 0.03)); b.xf = Transform3D(Basis(Vector3.BACK, atan2(c - a, x1 - x0)), m); b.box("plaster", Vector3.ZERO, Vector3((x1 - x0) * 1.12, 0.12, 0.08), W, "fblrtd"); b.xf = Transform3D()
	b.box("plaster", Vector3(0, H - 1.0, 0), Vector3(h * 2, 0.10, D + 0.14), W, "fbtd"); b.box("sandstone", Vector3(0, H + 0.08, 0), Vector3((h + pw) * 2 + 0.5, 0.2, D + 0.6), PINK * 0.9, "fblrtd")
	var n := int(h * 2 / 0.62); for i in n: for z in [-1.0, 1.0]: b.box("plaster", Vector3(-h + 0.31 + i * h * 2 / n, H + 0.50, z * D / 2), Vector3(0.40, 0.66, 0.16), PINK, "fblrt"); b.lathe("plaster", Vector3(-h + 0.31 + i * h * 2 / n, H + 0.83, z * D / 2), [Vector2(0.2, 0), Vector2(0.14, 0.16), Vector2(0.0, 0.30)], 8, W)
	for x in [-h * 0.45, h * 0.45]: _tower(b, Vector3(x, H + 0.1, 0), 0.62, W)
	for i in 8: b.box("cloth", Vector3(-h + (i + 0.5) * h / 4, 5.9 + 0.9 * sin(PI * (i + 0.5) / 8), D / 2 + 0.1), Vector3(0.30, 0.42, 0.01), [Color(0.95, 0.55, 0.05), Color(0.80, 0.10, 0.20), Color(0.98, 0.82, 0.15), Color(0.15, 0.45, 0.35)][i % 4], "fb")
	Tales.mesh(gate, b, 900); main.fair.taken.append([at, _w / 2 + 4.0])
## A small open tower with a dome on four legs.
static func _tower(b: MeshBuilder, p: Vector3, k: float, W: Color) -> void:
	b.box("sandstone", p + Vector3(0, 0.12, 0) * k, Vector3(2.0, 0.24, 2.0) * k, PINK * 0.9, "fblrt"); for x in [-0.72, 0.72]: for z in [-0.72, 0.72]: b.lathe("plaster", p + Vector3(x, 0.24, z) * k, [Vector2(0.13, 0) * k, Vector2(0.09, 0.2) * k, Vector2(0.09, 1.3) * k, Vector2(0.15, 1.5) * k], 8, PINK * 1.05)
	b.box("plaster", p + Vector3(0, 1.80, 0) * k, Vector3(2.3, 0.14, 2.3) * k, W, "fblrtd"); b.lathe("plaster", p + Vector3(0, 1.87, 0) * k, [Vector2(0.92, 0) * k, Vector2(1.0, 0.3) * k, Vector2(0.86, 0.72) * k, Vector2(0.45, 1.12) * k, Vector2(0.10, 1.35) * k, Vector2(0.0, 1.4) * k], 16, PINK, PINK.lightened(0.15)); b.lathe("gold", p + Vector3(0, 3.24, 0) * k, [Vector2(0.0, 0) * k, Vector2(0.10, 0.08) * k, Vector2(0.03, 0.2) * k, Vector2(0.06, 0.3) * k, Vector2(0.0, 0.62) * k], 8, Color.WHITE)
func spot(_n: String) -> Vector3: _ensure(); return World.P.roadside(_pt(_L * 0.30)[0], 1.0) if way.size() > 3 else Vector3.INF
# --- the patrol -----------------------------------------------------------------------------------------------------
func start() -> void:
	end(); if way.size() < 6: return
	show_ = Node3D.new(); show_.process_mode = Node.PROCESS_MODE_PAUSABLE; add_child(show_); beast = Animal.make("elephant"); show_.add_child(beast); var b := MeshBuilder.new(); var K := Color(0.10, 0.16, 0.34)
	b.lathe("cloth", Vector3(0, 1.62, -0.15), [Vector2(0.80, -0.05), Vector2(0.79, 0.35), Vector2(0.62, 0.72), Vector2(0.30, 0.90), Vector2(0.0, 0.95)], 20, K, K.lightened(0.05)); b.lathe("cloth", Vector3(0, 1.55, -0.15), [Vector2(0.815, 0.0), Vector2(0.81, 0.09)], 20, Color(0.95, 0.75, 0.2)); b.box("metal", Vector3(0, 2.66, -0.35), Vector3(0.95, 0.05, 0.22), Color(0.12, 0.12, 0.13), "fblrtd"); b.box("metal", Vector3(0, 2.58, -0.35), Vector3(0.12, 0.14, 0.12), Color(0.12, 0.12, 0.13), "fblr"); var m := Tales.mesh(beast, b, 200); m.scale = Vector3(1.0, 1, 1.5)
	_lights.clear(); for i in 2: var q := MeshBuilder.new(); q.box("bulb", Vector3(-0.24 + i * 0.48, 2.77, -0.52), Vector3(0.42, 0.15, 0.18), Color(1.0, 0.05, 0.04) if i == 0 else Color(0.08, 0.20, 1.0), "fblrt"); _lights.append(Tales.mesh(beast, q, 260))
	for s in [-1.0, 1.0]: var l := Label3D.new(); l.text = "POLICE"; l.font = Style.font(false, 700); l.font_size = 64; l.pixel_size = 0.0042; l.modulate = Color(0.98, 0.96, 0.90); l.position = Vector3(s * 0.86, 1.88, -0.2); l.rotation.y = s * PI / 2; l.double_sided = false; l.visibility_range_end = 60; beast.add_child(l)
	var c := CharacterRig.make("man_formal", Tales.col("man_formal", 5, {"top": Color(0.62, 0.50, 0.30), "bottom": Color(0.58, 0.46, 0.28), "plain": true})); c.wear_cap(); c.position = Vector3(0, 1.76, 0.80); c.astride = 1.0; c.sit = 1.0; beast.add_child(c); c.hold("lathi"); rider = c; _bub = Bubble.on(beast, 4.0)
	_glow = OmniLight3D.new(); _glow.omni_range = 11.0; _glow.position = Vector3(0, 3.1, -0.4); beast.add_child(_glow)
	thief = CharacterRig.make("man_tee", Tales.col("man_tee", 9, {"top": Color(0.12, 0.12, 0.14)})); show_.add_child(thief); thief.hold("load"); _cry = Bubble.on(thief, 2.1); var u := Tales.use(thief, Vector3(0, 0.2, 0), "Hold the thief!", _hold); u.set_meta("thief", 1)
	_body = AnimatableBody3D.new(); _body.collision_layer = 8 | 16; _body.sync_to_physics = false; var sh := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = Vector3(1.4, 2.3, 3.2); sh.shape = bx; sh.position.y = 1.2; _body.add_child(sh); show_.add_child(_body)
	_side = -(_w / 2 - 1.3); _s = 2.0; _th = 15.0; state = "run"; _t = 0.0; Sfx.at("elephant", _pt(_s)[0], 2); GameState.count("elephantpolice"); _put(0.02)
var rider: CharacterRig
func end() -> void:
	if show_: show_.queue_free()
	show_ = null; beast = null; thief = null; state = ""; _lights.clear(); _body = null
func _put(dt: float) -> void:
	var a := _pt(_s); var r: Vector3 = a[1].cross(Vector3.UP).normalized(); var p: Vector3 = a[0] + r * -_side; var g := World.surface(p + Vector3.UP, 1.5, 4.0); p.y = g if g != INF and absf(g - p.y) < 1.5 else World.ground(p); beast.global_position = p; beast.rotation.y = lerp_angle(beast.rotation.y, atan2(a[1].x, a[1].z), 1 - exp(-3 * dt)) if _t > 0.2 else atan2(a[1].x, a[1].z); beast.animate(dt); _body.global_transform = Transform3D(Basis(Vector3.UP, beast.rotation.y), p)
	rider.act = "point" if fmod(_t, 7.0) < 2.5 and state == "run" else "rein"; rider.position.y = 1.76 + 0.02 * sin(_t * 4.0); rider.animate(dt)
	var b := _pt(_th); var rb: Vector3 = b[1].cross(Vector3.UP).normalized(); var q: Vector3 = b[0] + rb * (-_side + 0.8 * sin(_th * 0.21)); var h := World.surface(q + Vector3.UP, 1.5, 4.0); q.y = h if h != INF and absf(h - q.y) < 1.5 else World.ground(q); thief.global_position = q; thief.rotation.y = atan2(b[1].x, b[1].z) + (PI if state == "caught" else 0.0); thief.animate(dt)
func _hold() -> void:
	if state != "run": return
	stats.by_you += 1; _catch(true)
func _catch(you: bool) -> void:
	state = "caught"; _t = 0.0; stats.caught += 1; thief.speed = 0.0; thief.hold(""); thief.act = "giveup"; _cry.put("All right, all right! Tell the elephant to stop looking at me!", 4.0); Sfx.at("elephant", beast.global_position, 3); Sfx.play("cheer", -8); if you: GameState.coins += 300; Deeds.add(3); Tales.toast("You held the thief", "₹300 from the police, and a trunk pats your shoulder.")
	else: Tales.toast("The elephant got him", "Slow, but it never gives up.")
func tick() -> bool: return false
func _process(dt: float) -> void:
	if gate == null or main.state != main.PLAY: return
	var p: Vector3 = main.player.global_position; var d := p.distance_to(at); gate.visible = d < 900 and main.life.room == null
	if state == "": _wait -= dt; if _wait <= 0 and d < 95 and d > 12 and GameState.hour > 6.5 and GameState.hour < 22.5 and main.life.room == null: start()
	if state == "": return
	show_.visible = d < 260 and main.life.room == null; _t += dt; for i in _lights.size(): _lights[i].visible = int(_t * 5.0) % 2 == i
	_glow.light_color = Color(1, 0.15, 0.1) if int(_t * 5.0) % 2 == 0 else Color(0.15, 0.3, 1.0); _glow.light_energy = 1.6 if d < 60 else 0.0
	match state:
		"run":
			var near := _th - _s; beast.speed = 1.9; _s += beast.speed * dt; stats.metres = _s; var v := 2.6 if near < 13.0 and _t < _L / 3.0 else 0.9; thief.speed = v; _th = minf(_th + v * dt, _L - 1.0); thief.act = "" if v > 1.5 else "wounded"; if fmod(_t, 9.0) < dt: _bub.put(["Stop! In the name of the law!", "He is slow, but I have time.", "Thief! Drop the bag!"][randi() % 3], 3.0); Sfx.at("whistle", beast.global_position, -2)
			if fmod(_t + 5.0, 11.0) < dt: _cry.put(["Who sends an elephant?!", "It is still behind me!", "I only borrowed it!"][randi() % 3], 2.6)
			if _th - _s < 3.4 or _s > _L - 5.0: _catch(false)
		"caught":
			beast.speed = 0.0 if _th - _s < 3.6 else 1.9; _s += beast.speed * dt; beast.nod = move_toward(beast.nod, -0.25, dt) if _t < 5 else 0.0; if _t > 12.0 and p.distance_to(beast.global_position) > 28 or _t > 60.0: end(); _wait = 200.0; return
	_put(dt)
func begin(_s2: Dictionary) -> void: _mark = stats.caught; if state == "": start()
var _mark := 0
func step(s: Dictionary, _dt: float) -> int:
	if way.size() < 6 or stats.caught > _mark: return 1
	if state == "run": main.missions.marker = thief.global_position; main.missions.objective.emit(s.objective, main.missions.mission().title)
	elif state == "": start()
	return 0
func stop() -> void: pass
