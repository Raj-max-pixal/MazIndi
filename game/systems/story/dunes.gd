class_name Dunes extends Node3D
## Outside Jaipur: a camel driver waits in town, and takes you to the sand. There the camel is yours.
var main: Node
var stand: Node3D = null
var area: Arena = null
var camel: Camel = null
var caravan: Array = []              # other camels in a line: [animal, distance]
var stats := {"rides": 0, "metres": 0.0}
var _hour := 0.0
var _t := 0.0
var _at := Vector3.INF
class Camel extends Horse:
	static func seat_up(xf: Transform3D) -> Camel:
		var v := Camel.new(); v.kind = "camel"; v.spec = SPECS.camel.duplicate(); v.size = v.spec.size; v.transform = xf; v.home = xf; v.stable = xf.origin; v._model = Node3D.new(); v.rig = Animal.make("camel"); v._model.add_child(v.rig); v.add_child(v._model); v._model.add_child(tack())
		var r := MeshBuilder.new(); for q in [-1.0, 1.0]: Horse._strap(r, Vector3(q * 0.10, 2.45, 0.42), Vector3(q * 0.08, 2.10, 1.72))
		var mr := MeshInstance3D.new(); mr.mesh = r.commit(); v._model.add_child(mr); v.reins = mr; return v
	## A saddle of quilts and brass with tassels.
	static func tack() -> MeshInstance3D:
		var b := MeshBuilder.new(); var R := Color(0.72, 0.10, 0.12); b.lathe("cloth", Vector3(0, 1.86, -0.10), [Vector2(0.50, -0.40), Vector2(0.48, 0.0), Vector2(0.38, 0.24), Vector2(0.16, 0.33), Vector2(0.0, 0.34)], 18, R, Color(0.90, 0.48, 0.08)); b.lathe("cloth", Vector3(0, 1.44, -0.10), [Vector2(0.515, 0.0), Vector2(0.51, 0.07)], 18, Color(0.98, 0.80, 0.18)); b.lathe("cloth", Vector3(0, 1.62, -0.10), [Vector2(0.505, 0.0), Vector2(0.50, 0.05)], 18, Color(0.10, 0.36, 0.36))
		for i in 14: var a := TAU * i / 14; b.lathe("cloth", Vector3(cos(a) * 0.51, 1.30, -0.10 + sin(a) * 0.51), [Vector2(0.012, 0.14), Vector2(0.028, 0.05), Vector2(0.0, 0.0)], 5, [Color(0.98, 0.80, 0.18), Color(0.86, 0.20, 0.40), Color(0.15, 0.50, 0.48)][i % 3])
		var m := MeshInstance3D.new(); m.mesh = b.commit(); m.scale = Vector3(0.86, 1, 1.45); return m
	func _crash(_f: Vector3) -> void: speed = 0.0; if _said <= 0: _said = 4.0; Sfx.at("moo", global_position, -4, 0.7); rig.nod = -0.5; GameState.toast.emit("The camel refuses", "It looks down at you. That is all you get.")
	func _physics_process(dt: float) -> void: super(dt); if driver: spec.top = minf(spec.top, 7.5); bob *= 1.5
static func h(x: float, z: float) -> float:
	var r := Vector2(x, z).length(); var a := sin(x * 0.045 + sin(z * 0.021) * 1.7) * 0.5 + 0.5; var b := sin(z * 0.031 + sin(x * 0.027 + 1.3) * 1.4) * 0.5 + 0.5; var c := sin((x + z) * 0.011 + 0.7) * 0.5 + 0.5; var y := pow(a, 1.6) * 5.2 + pow(b, 2.0) * 6.5 + c * 9.0 + 0.25 * sin(x * 0.31 + z * 0.12); var far := smoothstep(140.0, 700.0, r) * 34.0 * (0.4 + 0.6 * a * b)
	return lerpf(4.0, y, smoothstep(9.0, 30.0, Vector2(x + 60, z - 70).length())) + far
func arrive() -> void:
	area = null; caravan.clear(); camel = null; if stand: stand.queue_free()
	stand = null; _at = Vector3.INF; if World.P == null or World.P.id != "jaipur": return
	_at = main.fair.free_land(4.5, 25, 700, 0.12, true); if _at == Vector3.INF: return
	main.fair.taken.append([_at, 4.5]); stand = Node3D.new(); stand.position = _at; stand.process_mode = Node.PROCESS_MODE_PAUSABLE; add_child(stand); stand.reset_physics_interpolation(); var e := World.P.nearest(_at, 8, 4); if e[0] >= 0: var m: Vector3 = World.P.along(e[0], e[1])[0]; stand.rotation.y = atan2(m.x - _at.x, m.z - _at.z)
	var b := MeshBuilder.new(); b.box("cloth", Vector3(0, 0.03, 0), Vector3(3.4, 0.03, 2.2), Color(0.62, 0.12, 0.14), "fblrt"); b.box("cloth", Vector3(0, 0.05, 0), Vector3(3.0, 0.02, 1.8), Color(0.90, 0.62, 0.18), "t"); Tales.mesh(stand, b, 120)
	for i in 2: var c := Animal.make("camel"); c.position = Vector3(-1.6 + i * 3.0, 0, -1.3); c.rotation.y = 0.5 - i * 0.9; c.act = "sit" if i == 0 else ""; c.add_child(Camel.tack()); stand.add_child(c); _idle.append(c)
	var w := Tales.who(stand, main.player, Vector3(0.2, 0, 1.0), 0.0, "man_kurta", "wave", {"top": Color(0.95, 0.94, 0.90)}); w.rig.until(70); Tales.use(stand, Vector3(0.2, 0.1, 1.9), "Ride a camel in the dunes · ₹200", ride); Tales.use(stand, Vector3(2.4, 0.1, 1.9), "Drive a sand buggy in the dunes · ₹350", hire.bind("buggy", 350)); Tales.use(stand, Vector3(-2.2, 0.1, 1.9), "Ride a trail bike in the dunes · ₹250", hire.bind("trail", 250))
var _idle: Array[Animal] = []
func spot(k: String) -> Vector3: return Vector3.INF if _at == Vector3.INF else _at + stand.global_basis.z * 2.2
func ride(free_ := false) -> void:
	if area or main.missions.talking() or main.race.active(): return
	if not free_ and not main.life.pay(200, "Camel ride"): return
	open()
var motor: Vehicle = null           # a buggy or a trail bike hired for the sand
## Hired in town or at the camp: it stands on the sand and you sit in it at once.
func hire(k: String, n: int) -> void:
	if main.missions.talking() or main.race.active(): return
	if not main.life.pay(n, "Hire: " + Vehicle.SPECS[k].name): return
	if area == null: open()
	if main.player.vehicle: main.player.leave_vehicle()
	if is_instance_valid(motor): main.vehicles.erase(motor); motor.queue_free()
	motor = Vehicle.make(k, Transform3D(Basis(Vector3.UP, 2.4), area.at(-52, 61, 0.3)), Color(0.86, 0.36, 0.04)); motor.process_mode = Node.PROCESS_MODE_PAUSABLE; main.add_child(motor); main.vehicles.append(motor); motor.reset_physics_interpolation(); Garage.state(motor).on = true; main.player.enter_vehicle(motor); main.cam.snap()
	GameState.toast.emit("Full throttle", "The sand slides away under the wheels: brake early, steer softly. The camp with the flags takes you back to town.")
func open() -> void:
	stats.rides += 1; GameState.count("camel"); area = Arena.open(main, h, Color(0.60, 0.40, 0.22), Color(0.74, 0.54, 0.33)); area.enter(-60, 66, 2.4); _hour = GameState.hour; if GameState.hour < 6.5 or GameState.hour > 17.0: GameState.hour = 16.8
	var c := area.at(-57, 62, 0.05); camel = Camel.seat_up(Transform3D(Basis(Vector3.UP, 2.4), c)); camel.process_mode = Node.PROCESS_MODE_PAUSABLE; main.add_child(camel); main.vehicles.append(camel); camel.reset_physics_interpolation(); main.player.enter_vehicle(camel); main.cam.snap()
	_camp(); caravan.clear(); for i in 4: var a := Animal.make("camel"); a.add_child(Camel.tack()); area.add_child(a); var r := CharacterRig.make(["man_kurta", "woman_salwar", "man_shirt", "woman_kurta"][i], Tales.col(["man_kurta", "woman_salwar", "man_shirt", "woman_kurta"][i], i * 5 + 2)); r.position = Vector3(0, 1.36, -0.08); r.sit = 1.0; r.astride = 1.0; r.act = "rein"; a.add_child(r); r.animate(0.3); r.animate(0.3); caravan.append([a, 6.0 * i, r])
	GameState.toast.emit("The sand sea", "Steer as always. Hold run to trot. The camp with the flags brings you back to town.")
func _camp() -> void:
	var b := MeshBuilder.new(); var g := RandomNumberGenerator.new(); g.seed = 5
	for i in 3:      # tents of striped cloth
		var o := area.at(-68 + i * 7.5, 74 + (i % 2) * 3) - area.global_position; b.xf.origin = o; var c: Color = [Color(0.86, 0.28, 0.12), Color(0.12, 0.42, 0.46), Color(0.92, 0.66, 0.16)][i]
		for k in 10:
			if k == 7: continue
			var a := TAU * k / 10; var d := TAU * (k + 1) / 10; var q := func(t: float, r: float, y: float) -> Vector3: return Vector3(cos(t) * r, y, sin(t) * r)
			var cc := c if k % 2 else Color(0.95, 0.90, 0.80); b.quad("cloth", q.call(d, 2.1, 0.0), q.call(a, 2.1, 0.0), q.call(a, 1.9, 1.9), q.call(d, 1.9, 1.9), cc); b.quad("cloth", q.call(a, 2.1, 0.0), q.call(d, 2.1, 0.0), q.call(d, 1.9, 1.9), q.call(a, 1.9, 1.9), cc * 0.7)
		b.lathe("cloth", Vector3(0, 1.85, 0), [Vector2(2.2, 0.0), Vector2(1.0, 0.9), Vector2(0.08, 1.7), Vector2(0.0, 1.75)], 10, c, c.lightened(0.2)); b.lathe("wood", Vector3(0, 3.5, 0), [Vector2(0.03, 0), Vector2(0.02, 1.1)], 5, Color(0.4, 0.3, 0.2)); b.box("cloth", Vector3(0.35, 4.4, 0), Vector3(0.7, 0.32, 0.01), Color(0.95, 0.75, 0.1), "fb")
	b.xf = Transform3D()
	for i in 26:      # dry bushes and stones
		var x := g.randf_range(-115, 115); var z := g.randf_range(-115, 115); var o := area.at(x, z) - area.global_position; if i % 2: for k in 7: var a := k * 0.9; b.quad("grass", o, o + Vector3(0.03, 0, 0.03), o + Vector3(cos(a) * 0.5, 0.45 + 0.1 * (k % 3), sin(a) * 0.5), o + Vector3(cos(a) * 0.48, 0.45, sin(a) * 0.5), Color(0.50, 0.46, 0.24)); b.quad("grass", o + Vector3(0.03, 0, 0.03), o, o + Vector3(cos(a) * 0.48, 0.45, sin(a) * 0.5), o + Vector3(cos(a) * 0.5, 0.45 + 0.1 * (k % 3), sin(a) * 0.5), Color(0.44, 0.40, 0.22))
		else: b.lathe("sandstone", o - Vector3(0, 0.1, 0), [Vector2(0.32, 0), Vector2(0.36, 0.2), Vector2(0.18, 0.38), Vector2(0, 0.42)], 7, Color(0.62, 0.46, 0.32))
	Tales.mesh(area, b, 900); var o := area.at(-60, 71) - area.global_position; Tales.who(area, main.player, o, 2.6, "man_kurta", "wave"); Tales.use(area, o + Vector3(0.6, 0.1, -1.0), "Go back to the town", home_); Tales.use(area, area.at(-50, 70, 0.1) - area.global_position, "Take the buggy · ₹350", hire.bind("buggy", 350)); Tales.use(area, area.at(-48, 67, 0.1) - area.global_position, "Take the trail bike · ₹250", hire.bind("trail", 250)); Tales.use(area, area.at(-55, 74, 0.1) - area.global_position, "Sweet tea by the fire · ₹20", func(): if main.life.pay(20, "Tea"): main.life.eat(0.05, 10); main.player.play_act("drink", 3.0))
	Tales.smoke(area, area.at(-54.5, 75, 0.3) - area.global_position, Color(0.7, 0.68, 0.65, 0.3), 0.7, 8)
func home_() -> void: Arena.shut()
func tick() -> bool: return false
func _process(dt: float) -> void:
	if stand and _idle.size() > 0 and main.player.global_position.distance_to(_at) < 70: for a in _idle: if is_instance_valid(a): a.animate(dt)
	if area == null and not is_instance_valid(camel) and not is_instance_valid(motor): return
	if not is_instance_valid(area) or Arena.now != area:      # back in town
		area = null; caravan.clear(); if is_instance_valid(camel): main.vehicles.erase(camel); camel.queue_free()
		if is_instance_valid(motor): main.vehicles.erase(motor); motor.queue_free()
		motor = null; camel = null; return
	_t += dt; if is_instance_valid(camel): stats.metres += absf(camel.speed) * dt
	for q in caravan: q[1] += 1.35 * dt; var a: Animal = q[0]; var t: float = q[1] / 62.0; var x := 20.0 + cos(t) * 62.0; var z := -10.0 + sin(t) * 62.0; var d := Vector2(-sin(t), cos(t)); a.position = area.at(x, z) - area.global_position; var up := h(x + d.x, z + d.y) - h(x - d.x, z - d.y); a.rotation = Vector3(-atan2(up, 2.0) * 0.8, atan2(d.x, d.y), 0); a.speed = 1.35; a.animate(dt)
func begin(_s: Dictionary) -> void: stats.metres = 0.0; if area == null: open()
func step(s: Dictionary, _dt: float) -> int:
	if area == null: return -1 if stats.metres < 60.0 else 1
	main.missions.marker = area.at(40, -50); main.missions.objective.emit("%s   %d m" % [s.objective, int(stats.metres)], main.missions.mission().title); return 1 if main.player.vehicle == camel and camel.global_position.distance_to(area.at(40, -50)) < 16.0 else 0
func stop() -> void: pass
