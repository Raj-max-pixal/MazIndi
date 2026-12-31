class_name TeamBus extends Node3D
## The town's cricket team is home with the cup. The open bus rolls down the closed street, people stand on both sides, paper falls from the sky,
## and behind it drives the only vehicle let through: a pink auto with a garland of flowers, and you at the handle.
const FEE := 600
const CALL := ["Champions! Champions!", "Look here! One wave!", "Seven sixes, brother! SEVEN!", "The cup! Show the cup!", "Who is in the pink auto?", "Throw me a cap!"]
var main: Node
var bus: Node3D
var auto: Vehicle
var crowd: Array = []                # [rig, home, away]
var way := PackedVector3Array()
var s := 0.0
var v := 0.0
var wins := 0
var _len := 0.0
var _off := 1.5
var _lost := 0.0
var _say := 0.0
var _wait := 420.0
var _team: Array = []
var _bub: Bubble
var _closed := false
var _r := RandomNumberGenerator.new()
func on() -> bool: return main.tasks.job.get("k", "") == "teambus"
func _process(dt: float) -> void:
	if main.state != main.PLAY or World.P == null: return
	if on(): return
	if bus: clear()
	_wait -= dt; if _wait > 0.0 or not (Settings.persist or main.street_life.auto): return
	_wait = 90.0; if DayNight.dark() or main.player.vehicle or not main.street_life._calm() or not World.P.head.kind in ["city", "town"] or GameState.day < int(GameState.more.get("teambus", 1)) or _r.randf() > 0.35 or main.tasks.busy(): return
	GameState.more["teambus"] = GameState.day + 6; main.street_life.asking.ask("Auto stand", "The team is home with the cup! The street is closed, only one auto may drive behind the bus. It is pink. It has flowers. The driver is shy. You?", func(yes: bool): if yes: begin())
func begin() -> bool:
	var T: Tasks = main.tasks; if T.busy(): return false
	var P := World.P; var p: Vector3 = main.player.global_position; var e := P.nearest(p, 6, 3); if e[0] < 0 or P.ebridge(e[0]): GameState.toast.emit("Auto stand", "Not here, this lane is too narrow for the bus."); return false
	way = PackedVector3Array(); var a := P.along(e[0], e[1]); var back := World.clamp_pos(a[0] - a[1] * 30.0); for g in 12:      # the longest straight run without a U-turn
		var ang := g * TAU / 12.0; var w := P.route(back, World.clamp_pos(a[0] + Vector3(cos(ang), 0, sin(ang)) * 330.0)); var L := 0.0; var bad := 0.0; for i in range(1, w.size()):
			L += w[i].distance_to(w[i - 1]); if i > 1: bad += absf(angle_difference(atan2(w[i].x - w[i - 1].x, w[i].z - w[i - 1].z), atan2(w[i - 1].x - w[i - 2].x, w[i - 1].z - w[i - 2].z)))
		if L > 160.0 and L < 700.0 and (way.is_empty() or bad < _lost): way = w; _lost = bad; _len = L
	_lost = 0.0; if way.is_empty(): GameState.toast.emit("Auto stand", "The bus took another street. Next time!"); return false
	_len = minf(_len, 340.0); _closed = main.traffic.closed; main.traffic.closed = true; var ew: float = P.ewidth(e[0]); _off = clampf(ew * 0.25, 0.8, 2.6); _make(); s = 16.0; v = 0.0; _pose(1.0)
	var at := Fair.at_way(way, 4.0); auto = Vehicle.make("auto", Transform3D(Basis(Vector3.UP, atan2(at[1].x, at[1].z)), DareRide.floor_(lane(4.0) + Vector3.UP * 0.3)), Livery.PINK); main.add_child(auto); main.vehicles.append(auto); _garland(auto); _folk()
	T.job = {"k": "teambus", "who": null, "title": "The team is home", "pay": FEE, "left": -1.0}; T._sign.hide(); main.missions._beam.hide(); main.missions._clear(); T._point(auto.global_position); T._say("Take the pink auto and stay behind the bus"); Sfx.play("whistle", -8); return true
func _make() -> void:
	bus = AnimatableBody3D.new(); bus.sync_to_physics = false; bus.collision_layer = 16; bus.collision_mask = 0; bus.process_mode = Node.PROCESS_MODE_PAUSABLE; main.add_child(bus); bus.add_child(Vehicle.model("bus", Livery.BLUE)); var q := CollisionShape3D.new(); var x := BoxShape3D.new(); x.size = Vector3(2.5, 3.0, 9.4); q.shape = x; q.position.y = 1.6; bus.add_child(q)
	var top := 2.66
	var b := MeshBuilder.new(); b.box("wood", Vector3(0, top + 0.05, -0.2), Vector3(2.4, 0.10, 8.4), Color(0.40, 0.26, 0.15), "fblrt"); for sd in [-1.0, 1.0]:
		b.box("metal", Vector3(sd * 1.18, top + 0.95, -0.2), Vector3(0.05, 0.05, 8.4), Color(0.80, 0.80, 0.82), "fblrtd"); b.box("metal", Vector3(0, top + 0.95, -0.2 + sd * 4.2), Vector3(2.4, 0.05, 0.05), Color(0.80, 0.80, 0.82), "fblrtd"); b.box("cloth", Vector3(sd * 1.21, top + 0.50, -0.2), Vector3(0.02, 0.72, 8.4), Color(0.93, 0.44, 0.06), "lr")
		for i in 9: b.box("metal", Vector3(sd * 1.18, top + 0.5, -4.4 + i * 1.05), Vector3(0.04, 0.9, 0.04), Color(0.80, 0.80, 0.82), "fblr")
		for i in 40: b.lathe("cloth", Vector3(sd * 1.24, top + 0.96 - 0.20 * absf(sin(i * 0.32)), -4.3 + i * 0.21), [Vector2(0, 0), Vector2(0.06, 0.03), Vector2(0.06, 0.07), Vector2(0, 0.10)], 6, [Color(0.96, 0.60, 0.06), Color(0.98, 0.80, 0.12), Color(0.95, 0.93, 0.88)][i % 3])
	b.lathe("gold", Vector3(0, top + 0.95, 3.7), [Vector2(0.16, 0), Vector2(0.05, 0.10), Vector2(0.05, 0.24), Vector2(0.24, 0.46), Vector2(0.27, 0.72), Vector2(0.24, 0.72), Vector2(0, 0.5)], 18, Color(1.0, 0.80, 0.30)); b.box("wood", Vector3(0, top + 0.5, 3.7), Vector3(0.5, 0.9, 0.5), Color(0.26, 0.10, 0.06), "fblrt"); var mi := MeshInstance3D.new(); mi.mesh = b.commit(); bus.add_child(mi)
	for sd in [-1.0, 1.0]: var l := Label3D.new(); l.text = "CHAMPIONS · %s" % String(World.P.head.name).get_slice(",", 0).to_upper(); l.font = Style.font(true, 900); l.font_size = 96; l.pixel_size = 0.0042; l.position = Vector3(sd * 1.235, top + 0.42, -0.2); l.rotation.y = sd * PI / 2; l.modulate = Color(1, 0.98, 0.92); l.outline_size = 0; l.double_sided = false; bus.add_child(l)
	_team.clear(); for i in 9: var g := CharacterRig.make("man_tee", {"skin": Npc.SKINS[i % 4], "top": Color(0.05, 0.20, 0.56), "bottom": Color(0.07, 0.16, 0.42)}); bus.add_child(g); g.position = Vector3([-0.7, 0.7, 0.0][i % 3], top + 0.10, 2.7 - int(i / 3) * 2.3 - 0.5 * (i % 3)); g.rotation.y = [-0.9, 0.9, 0.0][i % 3]; g.act = ["wave", "dance", "clap", "wave", "wave", "dance"][i % 6]; g._t = i * 1.7; _team.append(g)
	_bub = Bubble.on(bus, top + 2.4); var p := CPUParticles3D.new(); p.amount = 90; p.lifetime = 5.0; p.local_coords = false; p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; p.emission_box_extents = Vector3(5, 0.3, 7); p.position.y = top + 3.4; p.gravity = Vector3(0, -1.1, 0); p.direction = Vector3.UP; p.spread = 80; p.initial_velocity_min = 0.3; p.initial_velocity_max = 1.3; p.angular_velocity_min = -300; p.angular_velocity_max = 300
	var qm := QuadMesh.new(); qm.size = Vector2(0.09, 0.06); var mt := StandardMaterial3D.new(); mt.vertex_color_use_as_albedo = true; mt.cull_mode = BaseMaterial3D.CULL_DISABLED; mt.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES; qm.material = mt; p.mesh = qm; var gr := Gradient.new(); gr.colors = PackedColorArray([Color(0.95, 0.35, 0.05), Color(1, 0.8, 0.1), Color(0.1, 0.6, 0.3), Color(0.9, 0.1, 0.4), Color(0.2, 0.4, 0.9)]); gr.offsets = PackedFloat32Array([0, 0.25, 0.5, 0.75, 1.0]); p.color_initial_ramp = gr; bus.add_child(p)
	var mu := AudioStreamPlayer3D.new(); mu.stream = Sfx.stream("procession"); mu.unit_size = 9; mu.max_distance = 90; mu.volume_db = -6; mu.position.y = 3; bus.add_child(mu); mu.play()
## Flowers round the wind screen and the roof of the auto.
static func _garland(v: Vehicle) -> void:
	var b := MeshBuilder.new(); var C := [Color(0.96, 0.55, 0.05), Color(0.98, 0.80, 0.12), Color(0.96, 0.94, 0.90), Color(0.90, 0.16, 0.40)]; var z: Vector3 = v.size / 2.0; var pts := []; for i in 15: var t := i / 14.0; pts.append(Vector3(lerpf(-z.x * 0.92, z.x * 0.92, t), 0.86 + 0.24 * absf(t - 0.5) * 2.0 - 0.10, z.z * 0.80 + 0.12 * (1.0 - absf(t - 0.5) * 2.0)))
	for sd in [-1.0, 1.0]: for i in 22: var t := i / 21.0; pts.append(Vector3(sd * (z.x + 0.03), 1.62 - 0.13 * absf(sin(t * PI * 3.0)), lerpf(z.z * 0.38, -z.z * 0.82, t)))
	for i in pts.size(): b.lathe("cloth", pts[i] - Vector3.UP * 0.05, [Vector2(0, 0), Vector2(0.062, 0.03), Vector2(0.062, 0.075), Vector2(0, 0.105)], 7, C[i % 4])
	var m := MeshInstance3D.new(); m.mesh = b.commit(); m.name = "garland"; v.add_child(m)
func _folk() -> void:
	crowd.clear(); var n := 48 if Settings.v.npcs >= 20 else 28; var looks := ["man_shirt", "woman_sari", "man_tee", "woman_kurta", "man_veshti", "woman_salwar", "woman_tee", "man_kurta"]; for i in n:
		var k: String = looks[_r.randi() % looks.size()]; var t := {"skin": Npc.SKINS[_r.randi() % 4]}; for q in Npc.LOOKS[k]: t[q] = Npc.LOOKS[k][q][_r.randi() % Npc.LOOKS[k][q].size()]
		var g := CharacterRig.make(k, t); main.add_child(g); g.act = ["wave", "clap", "film", "wave", "dance", "clap"][_r.randi() % 6]; if g.act == "film": g.hold("phone")
		g._t = _r.randf() * 9.0; var c := [g, 0.0, 1.0 if i % 2 else -1.0, Vector3.ZERO]; crowd.append(c); _stand(c, s - 14.0 + i * GAP)
## They stand close together round the bus; whoever has seen it runs ahead unseen to see it again.
const GAP := 0.95
func _stand(c: Array, x: float) -> void:
	c[1] = x; var g: CharacterRig = c[0]; var a := Fair.at_way(way, x); var e := World.P.nearest(a[0], 8, 2); var w: float = World.P.ewidth(e[0]) / 2.0 if e[0] >= 0 else 4.0; var side: Vector3 = (a[1] as Vector3).cross(Vector3.UP).normalized() * float(c[2]); var p := Vector3.INF; var o := _r.randf_range(-0.5, 0.9)
	for k in [o, -0.4, -1.0]: var q: Vector3 = a[0] + side * (w + k); if p == Vector3.INF and Nav.at(World.P, q) < 0: p = q
	g.visible = p != Vector3.INF and x < _len + 20.0; if not g.visible: return
	g.global_position = DareRide.floor_(p); c[3] = side; g.rotation.y = atan2(-side.x, -side.z) + _r.randf_range(-0.4, 0.4); if g.act == "akimbo": g.act = "clap"
## The left half of the street, where one drives here.
func lane(x: float) -> Vector3:
	var a := Fair.at_way(way, x); return a[0] - (a[1] as Vector3).cross(Vector3.UP).normalized() * _off
func _pose(k: float) -> void:
	var a := lane(s + 3.4); var c := lane(s - 3.4); var f := (a - c).normalized(); var m := (a + c) / 2.0; m.y = (DareRide.floor_(a).y + DareRide.floor_(c).y) / 2.0; bus.global_position = m; bus.global_basis = bus.global_basis.orthonormalized().slerp(Basis.looking_at(-f, Vector3.UP), k)
func work(dt: float) -> void:
	var T: Tasks = main.tasks; var P: Player = main.player; if not is_instance_valid(auto): T._end(false, "The pink auto has had enough."); return
	var eye := get_viewport().get_camera_3d(); for g in _team: g.animate(dt)
	for q in crowd:
		var g: CharacterRig = q[0]; if q[1] < s - 24.0: _stand(q, q[1] + crowd.size() * GAP)
		if not g.visible or eye and g.global_position.distance_squared_to(eye.global_position) > 3600.0: continue
		var d: Vector3 = (g.global_position - auto.global_position) * Vector3(1, 0, 1); if d.length() < 1.7 and absf(auto.speed) > 1.0: g.global_position += q[3] * dt * 3.5; g.act = "akimbo"
		g.animate(dt)
	if P.vehicle != auto: v = move_toward(v, 0.0, dt * 2.0); if P.global_position.distance_to(auto.global_position) > 90.0: T._end(false, "The bus rolled on without its pink auto.")
	if P.vehicle != auto: return
	v = move_toward(v, 4.2, dt * 1.2); s += v * dt; _pose(1.0 - exp(-3.0 * dt)); for w in bus.find_children("*wheel*", "Node3D", true, false): w.rotate_x(v * dt / 0.5)
	var gap := auto.global_position.distance_to(bus.global_position); T._point(bus.global_position); _lost = _lost + dt if gap > 34.0 else 0.0; main.hud.say_prompt("Stay behind the bus, %d m" % maxi(0, roundi(_len - 8.0 - s)) if gap < 34.0 else "Closer! The street closes behind the bus")
	if _lost > 9.0: T._end(false, "The street is open again, and the bus is gone."); return
	_say -= dt; if _say < 0.0: _say = _r.randf_range(3.0, 5.5); var w: String = CALL[_r.randi() % CALL.size()]; _bub.put(w, 2.6); Voice.say(w, _r.randi() % 90, false, 1.0, true)
	if s > _len - 8.0: wins += 1; GameState.count("teambus"); T._end(true, "The captain throws you the ball of the final. The pink auto is yours for today.")
func clear() -> void:
	main.traffic.closed = _closed; if is_instance_valid(bus): bus.queue_free()
	bus = null; _team.clear(); for q in crowd: if is_instance_valid(q[0]): q[0].queue_free()
	crowd.clear()
