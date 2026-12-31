class_name Quarry extends Node3D
## Two places at the edge of the town. By day a stone quarry with its own board and honest work. By night people without a permit who cut a hill away:
## a digger, a lamp, a lorry without number plates. You can drive a load for them, or call the police, and then the lorry runs.
const R := 13.0
const PAY := 900
const DARK := 2600
const REWARD := 3000
var main: Node
var pit: Fair.Site = null
var cut: Fair.Site = null
var st := "none"                 # of the cutters: none, dig, called, run, over
var stats := {"broke": 0, "drove": 0, "caught": 0, "lost": 0}
var lorry: Vehicle = null
var digger: Vehicle = null
var way := PackedVector3Array()
var _s := 0.0
var _long := 0.0
var _v := 0.0
var _t := 0.0
var _talk := Fair.Spot.new()
var _lamp := SpotLight3D.new()
var _unit: Responder = null
var _day := -1
var _snd := AudioStreamPlayer3D.new()
func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(_talk); _talk.f = ask; _talk.hide(); add_child(_lamp); _lamp.hide(); _lamp.light_color = Color(1.0, 0.93, 0.78); _lamp.spot_range = 24.0; _lamp.spot_angle = 48.0; _lamp.light_energy = 6.0; add_child(_snd); _snd.unit_size = 8.0; _snd.max_distance = 180.0; _snd.volume_db = -5.0
func open(P: Place) -> void:
	for s in [pit, cut]: if is_instance_valid(s): s.queue_free()
	pit = null; cut = null; st = "none"; lorry = null; digger = null; way = PackedVector3Array(); _day = -1; _snd.stop(); _lamp.hide(); _talk.hide(); if P.head.kind == "island": return
	var F: Fair = main.fair; var dice: int = F._r.state; F._r.seed = hash(P.id) + 9091
	for k in 2:
		var at := Vector3.INF; for q in [[260.0, 900.0, 0.22], [160.0, 1600.0, 0.34], [120.0, 3000.0, 0.45], [100.0, 1400.0, 0.45], [100.0, 2400.0, 0.45]]: if at == Vector3.INF: at = F.free_land(R, q[0], q[1], q[2])
		if at == Vector3.INF: at = F.free_land(R, 80.0, 2400.0, 0.45, true)
		if at == Vector3.INF: continue
		F.taken.append([at, R]); var s := Fair.Site.new(); s.kind = "quarry" if k == 0 else "hillcut"; s.r = R; s.fair = F; s.process_mode = Node.PROCESS_MODE_PAUSABLE; add_child(s); s.global_position = at; F._level(s)
		if k == 0: pit = s; _stone(s)
		else: cut = s; _hill(s)
	F._r.state = dice
## A wall of rock in steps round the back of the place. earth = the red inside of a hill instead of grey stone.
static func rock(s: Fair.Site, F: Fair, earth: bool, sd: int) -> void:
	var g := RandomNumberGenerator.new(); g.seed = sd; var b := MeshBuilder.new(); var n := 30; var L := [[R - 3.4, 0.0], [R - 3.0, 2.3], [R - 1.9, 2.5], [R - 1.6, 4.6], [R - 0.9, 4.8], [R - 0.7, 6.4], [R + 0.4, 6.7], [R + 3.2, 0.0]]; var P := []
	for i in n + 1:
		var a := lerpf(-2.05, 2.05, float(i) / n) + PI; var k := pow(sin(PI * float(i) / n), 0.45); var row := []
		for q in L: var r: float = q[0] + g.randf_range(-0.38, 0.38); var x := sin(a) * r; var z := cos(a) * r; row.append(Vector3(x, F._y(s, x, z) - 0.25 + (float(q[1]) + g.randf_range(-0.25, 0.25) * float(q[1] > 0)) * k, z))
		P.append(row)
	for i in n: for j in L.size() - 1:
		var flat: bool = j in [1, 3, 5]; var c := (Color(0.56, 0.33, 0.20) if earth else Color(0.55, 0.52, 0.48)).darkened(g.randf_range(0.0, 0.22) + (0.0 if not flat else -0.08)); if j == 6: c = Color(0.30, 0.36, 0.16).darkened(g.randf() * 0.15)
		b.quad("concrete" if not earth else "ground", P[i][j + 1], P[i + 1][j + 1], P[i + 1][j], P[i][j], c)
	for i in 26:      # broken pieces at its foot
		var a := g.randf_range(-1.7, 1.7) + PI; var r := g.randf_range(R - 7.5, R - 3.6); var x := sin(a) * r; var z := cos(a) * r; var h := g.randf_range(0.18, 0.75); b.xf = Transform3D(Basis.from_euler(Vector3(g.randf() * 3, g.randf() * 3, g.randf() * 3)), Vector3(x, F._y(s, x, z) + h * 0.3, z)); b.box("concrete" if not earth else "ground", Vector3.ZERO, Vector3(h, h * g.randf_range(0.6, 1.0), h * g.randf_range(0.7, 1.2)), (Color(0.60, 0.32, 0.18) if earth else Color(0.56, 0.54, 0.50)).darkened(g.randf() * 0.25), "fblrtd")
	b.xf = Transform3D(); var m := MeshInstance3D.new(); m.mesh = b.commit(); m.visibility_range_end = 420; s.add_child(m); var y := StaticBody3D.new(); y.collision_layer = 16; y.collision_mask = 0; var sh := CollisionShape3D.new(); var t: ConcavePolygonShape3D = m.mesh.create_trimesh_shape(); t.backface_collision = true; sh.shape = t; y.add_child(sh); s.add_child(y)
func _heap(s: Fair.Site, x: float, z: float, c: Color) -> void:
	var b := MeshBuilder.new(); b.lathe("ground", Vector3(x, main.fair._y(s, x, z) - 0.1, z), [Vector2(1.9, 0), Vector2(1.5, 0.35), Vector2(0.8, 0.95), Vector2(0.2, 1.35), Vector2(0, 1.4)], 14, c); main.fair._mesh(s, b)
func _stone(s: Fair.Site) -> void:
	var F: Fair = main.fair; rock(s, F, false, 41); _heap(s, 4.6, 2.2, Color(0.60, 0.58, 0.55)); _heap(s, 6.6, 0.4, Color(0.52, 0.50, 0.47)); F._sign(s, "Stone quarry · permit 118", -4.5, R - 2.6, 0.0, 3.4); var g := F._man(s, -2.2, 5.4, 0.3, "man_shirt", "hold"); F._voice(s, g, "Helmets on! Heads are not made of granite.|One load for the new school, one for the temple wall.|Who drives? The mixer is waiting.")
	for q in [[-4.6, -4.4, 2.6], [-1.6, -6.0, 3.0], [2.4, -5.6, 3.4]]: var w := F._man(s, q[0], q[1], q[2], "man_work", "drum"); w.rig.hold("rod")
	F._spot(s, -2.2, 6.2, "Talk to the foreman", foreman); F._spot(s, 0.6, -5.0, "Break stones · ₹%d" % (PAY / 3), break_)
	var v := _car("tipper", s, Vector3(3.4, 0, 6.4), PI / 2 + 0.2); if v: v.set_meta("quarry", true)
func _car(k: String, s: Node3D, o: Vector3, yaw: float) -> Vehicle:
	var at := s.global_position + o; at.y = World.ground(at) + 0.35; var v := Vehicle.make(k, Transform3D(Basis(Vector3.UP, yaw), at)); main.add_child(v); v.process_mode = Node.PROCESS_MODE_PAUSABLE; main.vehicles.append(v); v.stolen = true; return v
func _hill(s: Fair.Site) -> void: rock(s, main.fair, true, 77); _heap(s, 6.8, -1.0, Color(0.58, 0.34, 0.20)); _heap(s, -5.4, 1.4, Color(0.62, 0.36, 0.22))
func foreman() -> void: main.life.ask("Foreman", "Honest dust, honest money. What will it be?", [["Drive a load of stone · ₹%d" % PAY, func(): main.life.close(); drive(false)], ["Break stones · ₹%d" % (PAY / 3), func(): main.life.close(); break_()], ["Not today", main.life.close]])
func break_() -> void: main.play.begin("stones", [], func(share: float): var p := int(PAY / 3 * share); GameState.coins += p; stats.broke += 1; main.life.note("Quarry", p); main.living.restore("work"); GameState.toast.emit("Stones broken", "₹%d in your hand, dust in your hair." % p))
## A load on the road: honest stone by day, stolen hill by night.
func drive(dark: bool) -> void:
	var T: Tasks = main.tasks; if T.busy(): GameState.toast.emit("First finish your job", "One wheel after the other."); return
	var P := World.P; var s := cut if dark else pit; var v: Vehicle = lorry if dark else null; if v == null: for w in main.vehicles: if is_instance_valid(w) and w.kind == "tipper" and w.global_position.distance_to(s.global_position) < 40.0: v = w
	if v == null: v = _car("tipper", s, Vector3(3.4, 0, 6.4), PI / 2)
	v.stolen = false; var to := _goal(v.global_position, 320, 900); if to == Vector3.INF: GameState.toast.emit("No road", "The drivers are arguing about the way."); return
	if v.has_method("load_up"): v.load_up()
	T.job = {"k": "stone", "who": null, "title": "A load of stone" if not dark else "A load without papers", "pay": PAY if not dark else DARK, "left": -1.0, "v": v, "goal": to, "in": false, "dark": dark, "luck": randf()}; T._sign.hide(); main.missions._beam.hide(); main.missions._clear(); T._point(v.global_position); T._say("Get into the lorry")
func _goal(from: Vector3, a: float, b: float) -> Vector3:
	var P := World.P; var e := P.nearest(from, 8, 5); if e[0] < 0: return Vector3.INF
	var o: Vector3 = P.along(e[0], e[1])[0]; for i in 30: var w := randf() * TAU; var far := World.clamp_pos(from + Vector3(cos(w), 0, sin(w)) * randf_range(a, b)); var x := P.nearest(far, 8, 4); if x[0] >= 0 and not P.ebridge(x[0]): var c: Vector3 = P.along(x[0], x[1])[0]; if c.distance_to(from) > a * 0.7 and P.route(o, c).size() > 2: return c
	return Vector3.INF
func work(_dt: float) -> void:
	var T: Tasks = main.tasks; var J: Dictionary = T.job; var v = J.v; if not is_instance_valid(v): T._end(false, "The lorry is gone."); return
	if not J["in"]:
		if main.player.vehicle == v: J["in"] = true; T._point(J.goal); main.nav.go(J.goal, "The building site"); T._say("Bring the load to the building site")
		return
	if J.dark and not J.has("seen") and v.global_position.distance_to(cut.global_position) > 170.0 and float(J.luck) < 0.6: J["seen"] = true; main.traffic.law.add("rob", true); GameState.toast.emit("Checkpoint!", "They saw the lorry without plates. Drive!")
	if v.global_position.distance_to(J.goal) < 11.0 and v.velocity.length() < 1.5: stats.drove += 1; GameState.count("stone"); v.set_meta("keep", null); if J.dark: Deeds.add(-3)
	if v.global_position.distance_to(J.goal) < 11.0 and v.velocity.length() < 1.5: T._end(true, "Unloaded. The mixer turns." if not J.dark else "Unloaded in the dark. A hill is missing now.")

# --- the people of the night --------------------------------------------------------------------------
static func late() -> bool: return DayNight.dark()
func ask() -> void:
	main.life.ask("A man with a torch", "You saw nothing. It is only... gardening.", [["At night? With a digger?", func(): main.life.ask("A man with a torch", "The hill is big, brother. Nobody counts hills. One load to the building site, ₹%d. Yes or no?" % DARK, [["I drive a load", func(): main.life.close(); drive(true)], ["That hill belongs to everybody. I call the police", func(): main.life.close(); report()], ["I am gone", main.life.close]])], ["I call the police", func(): main.life.close(); report()], ["Good night", main.life.close]])
func report() -> void:
	if st != "dig": return
	st = "called"; _t = 5.0; GameState.count("report"); GameState.toast.emit("Control room", "Illegal mining? A jeep is on its way. Do not let the lorry get away, if you can."); Sfx.play("talk", -6); _talk.hide()
func _begin() -> void:
	st = "dig"; _day = GameState.day; var F: Fair = main.fair; for q in [[-2.6, -5.4, 3.2, "sweep"], [3.6, -3.6, 2.4, "sweep"]]: var w := F._man(cut, q[0], q[1], q[2], "man_work", q[3]); w.rig.hold("rod")
	var g := F._man(cut, -1.4, 7.4, 0.0, "man_shirt", "look"); F._voice(cut, g, "Faster! The moon is a policeman.|No horn. NO HORN!"); digger = _car("digger", cut, Vector3(0.4, 0, -3.4), PI); lorry = _car("tipper", cut, Vector3(4.2, 0, 4.6), PI / 2); for v in [digger, lorry]: v.set_physics_process(true)
	_talk.label = "Talk to the man with the torch"; _talk.global_position = g.global_position + Vector3(0, 0, 0.7); _talk.show(); _lamp.global_position = cut.global_position + Vector3(-6.5, 4.2, 5.5); _lamp.look_at(cut.global_position + Vector3(1, 0.6, -5)); _lamp.show()
func _empty() -> void:
	if not is_instance_valid(cut): return
	for f in cut.folk: if is_instance_valid(f): f.queue_free()
	cut.folk.clear(); cut.call_ = ""; cut.bub = null
func _gone() -> void:
	st = "over"; _talk.hide(); _lamp.hide(); _snd.stop(); _empty()
	for v in [digger, lorry]: if is_instance_valid(v) and v != main.player.vehicle and not main.tasks.job.get("v") == v: main.vehicles.erase(v); v.queue_free()
	digger = null; lorry = null
func _process(dt: float) -> void:
	if cut == null or main.state != main.PLAY: return
	var p: Vector3 = main.player.global_position; var d := p.distance_to(cut.global_position)
	match st:
		"none": if late() and d < 230.0: _begin()
		"dig":
			if is_instance_valid(digger): digger.rotation.y = PI + sin(Time.get_ticks_msec() * 0.0006) * 0.5
			if not late() and d > 60.0 or d > 420.0: _gone(); st = "none"
		"called": _t -= dt; if _t <= 0: _flee()
		"over": if GameState.day != _day and d > 230.0: st = "none"
func _flee() -> void:
	st = "run"; _t = 0.0; _lamp.hide(); for f in cut.folk: if is_instance_valid(f): f.act = ""; f.go = f.position + Vector3(randf_range(-20, 20), 0, 26); f.pace = 3.4
	get_tree().create_timer(9.0).timeout.connect(_empty)
	if not is_instance_valid(lorry): _over(false, ""); return
	var to := _goal(lorry.global_position, 420, 1100); var e := World.P.nearest(lorry.global_position, 8, 5); if to == Vector3.INF or e[0] < 0: _over(true, "They run on foot. The lorry stays, and so does the hill."); return
	way = PackedVector3Array([lorry.global_position]); way.append_array(Valet._left(World.P.route(World.P.along(e[0], e[1])[0], to), World.P, 2.4)); _long = 0.0; for j in range(1, way.size()): _long += way[j].distance_to(way[j - 1])
	_s = 0.0; _v = 0.0; lorry.set_physics_process(false); lorry.collision_layer = 8; var r := TrafficCar.driver("tipper", 5) if Vehicle.SPECS.tipper.seat != null else null; if r: lorry.add_child(r)
	_snd.stream = Sfx.stream("engine_bus"); _snd.play(); _unit = main.force.send("police", Vector3.INF, lorry); if _unit: _unit.job["nab"] = null
	main.hud.set_dialogue("Control room", "The lorry runs! Block it, or stay behind it."); main.missions.marker = lorry.global_position; get_tree().create_timer(5.0).timeout.connect(func(): main.hud.set_dialogue("", ""))
func _at(s: float) -> Vector3:
	for j in range(1, way.size()):
		var L := way[j].distance_to(way[j - 1]); if s <= L: return way[j - 1].lerp(way[j], s / maxf(L, 0.01))
		s -= L
	return way[-1]
func _physics_process(dt: float) -> void:
	if st != "run": return
	if not is_instance_valid(lorry): _over(false, ""); return
	var P: Player = main.player; var f := Vector3(sin(lorry.rotation.y), 0, cos(lorry.rotation.y)); var q := P.global_position - lorry.global_position; var ahead := q.dot(f); var side := absf(q.dot(f.cross(Vector3.UP))); var want := 12.5; if P.vehicle and ahead > 0.0 and ahead < 11.0 and side < 2.4: want = 0.0
	elif is_instance_valid(_unit) and _unit.global_position.distance_to(lorry.global_position) < 9.0: want = 7.0; _t += dt * 2.0
	_v = move_toward(_v, want, dt * (3.0 if want > _v else 8.0)); _s += _v * dt; var p := _at(_s); var n := _at(minf(_s + 4.0, _long)); var g := (n - p) * Vector3(1, 0, 1); var y := World.surface(p + Vector3.UP, 1.6, 6.0); p.y = (y if y != INF else World.ground(p)) + 0.02; lorry.global_position = p; if g.length() > 0.3: lorry.rotation.y = lerp_angle(lorry.rotation.y, atan2(g.x, g.z), 1.0 - exp(-4.0 * dt))
	for w in lorry._wheels: lorry.spin(w, _v * dt, 0.0, lorry._fork)
	_snd.global_position = p; _snd.pitch_scale = 0.7 + _v / 20.0; main.missions.marker = p
	if _v < 0.4 and want == 0.0: _t += dt * 6.0
	if _t > 12.0: _over(true, "They climb out with their hands up. The hill keeps its shape. Reward from the forest office: ₹%d." % REWARD)
	elif _s >= _long - 1.0: _over(false, "It is gone, without lights, without plates. But the digging has stopped.")
func _over(ok: bool, line: String) -> void:
	main.missions.marker = Vector3.INF; main.missions._clear(); _snd.stop(); if ok: GameState.coins += REWARD; stats.caught += 1; Deeds.add(4); GameState.count("hillsaved"); Sfx.play("complete", -5); main.life.note("Reward", REWARD)
	else: stats.lost += 1; Deeds.add(1)
	if line != "": GameState.toast.emit("The hill is saved" if ok else "The lorry got away", line)
	if is_instance_valid(_unit) and not _unit.leaving: _unit.gone_quiet()
	_unit = null; if is_instance_valid(lorry): lorry.set_physics_process(true); lorry.speed = 0.0
	if ok: lorry = null
	_gone()
