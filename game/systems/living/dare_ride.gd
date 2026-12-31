class_name DareRide extends Node
## A dare on two wheels: a high hay lorry stands across the road, and the only way is under it, flat on the tank. Behind it a herd of buffaloes fills the lane,
## and the only way is over it, with the big kite on your back. No buffalo is ever hurt: they do not even look up.
const FEE := 900
const LOW := 1.36                   # underside of the lorry
const CATTLE := 11
var main: Node
var flat := 0.0                     # how far the rider lies on the tank, 0..1
var stage := 0
var wins := 0
var root: Node3D
var bike: Vehicle
var a := Vector3.ZERO               # start of the stretch, way, places along it
var way := Vector3.FORWARD
var goal := Vector3.ZERO
var lorry := Transform3D()
var herd := Transform3D()
var cattle: Array = []
var _wait := 420.0
var _t := 0.0
var _under := false
func on() -> bool: return main.tasks.job.get("k", "") == "dare"
func _process(dt: float) -> void:
	if main.state != main.PLAY or World.P == null: return
	if root: _herd(dt)
	if on(): return
	flat = move_toward(flat, 0.0, dt * 4.0)
	if stage > 0: _over()
	_wait -= dt; if _wait > 0.0 or not (Settings.persist or main.street_life.auto): return
	_wait = 75.0; if DayNight.dark() or main.player.vehicle or not main.street_life._calm() or World.P.head.kind in ["ruins", "island"] or GameState.day < int(GameState.more.get("dare", 2)) or randf() > 0.25: return
	GameState.more["dare"] = GameState.day + 3; main.street_life.asking.ask("Bullet Mani", "You and a bike against a hay lorry and a herd of buffaloes. ₹%d if you come out on the other side. Afraid?" % FEE, func(yes: bool): if yes: begin())
## A straight, quiet piece of road, long enough for both. [edge, from, length]
func stretch() -> Array:
	var P := World.P; var here: Vector3 = main.player.global_position; var best := []; var bs := INF
	for e in P.elen.size():
		if P.elen[e] < 150.0 or P.ecls(e) < 2 or P.ecls(e) > 6 or P.ebridge(e) or P.ewidth(e) < 5.0 or P.ewidth(e) > 13.0: continue
		var L := minf(P.elen[e] - 16.0, 205.0); var s0 := 8.0; var p0: Vector3 = P.along(e, s0)[0]; var d := p0.distance_to(here); if d < 60.0 or d > 1600.0 or d >= bs: continue
		var p1: Vector3 = P.along(e, s0 + L)[0]; var u := (p1 - p0).normalized(); var ok := true
		for i in range(1, 12): var q: Vector3 = P.along(e, s0 + L * i / 12.0)[0]; var o := (q - p0) - u * (q - p0).dot(u); ok = ok and Vector2(o.x, o.z).length() < 2.2 and absf(o.y) < 1.6 and q.y > World.water_level() + 0.8
		if ok: bs = d; best = [e, s0, L]
	return best
func begin() -> bool:
	var T: Tasks = main.tasks; var P: Player = main.player; if T.busy(): return false
	var r := stretch(); if r.is_empty(): GameState.toast.emit("Bullet Mani", "No good road for it here. Another town."); return false
	var e: int = r[0]; var s: float = r[1]; var L: float = r[2]; a = World.P.along(e, s)[0]; goal = World.P.along(e, s + L)[0]; way = Vector3(goal.x - a.x, 0, goal.z - a.z).normalized(); lorry = _across(World.P.along(e, s + L * 0.42)[0]); herd = _across(World.P.along(e, s + L * 0.68)[0]); stage = 1
	if Stunts.two(P.vehicle): bike = P.vehicle
	else:
		if P.vehicle: P.leave_vehicle()
		var at := World.P.nearest(P.global_position, 7, 2); var q: Array = World.P.along(at[0], at[1]); var u: Vector3 = q[1]; bike = Vehicle.make("bike", Transform3D(Basis(Vector3.UP, atan2(u.x, u.z)), DareRide.floor_(q[0], 1.5, 3.0) + Vector3.UP * 0.2)); main.add_child(bike); main.vehicles.append(bike); GameState.toast.emit("Bullet Mani", "Take my bike, it stands on the road beside you. Bring it back in one piece.")
	T.job = {"k": "dare", "who": null, "title": "Under and over", "pay": FEE, "left": -1.0}; T._sign.hide(); main.missions._beam.hide(); main.missions._clear(); T._point(a); main.way = World.P.route(P.global_position, a); T._say("Ride the bike to the start")
	return true
## The point on the paving under p.
static func floor_(p: Vector3, up := 2.0, down := 4.0) -> Vector3: var y := World.surface(p, up, down); return Vector3(p.x, y if y != INF else World.ground(p) + 0.15, p.z)
func _across(p: Vector3) -> Transform3D: return Transform3D(Basis(Vector3.UP, atan2(way.x, way.z)), DareRide.floor_(p, 2.0, 4.0))
func _loc(x: Transform3D, p: Vector3) -> Vector3: return x.affine_inverse() * p
func _build() -> void:
	lorry.origin = floor_(lorry.origin); herd.origin = floor_(herd.origin); root = Node3D.new(); main.add_child(root); main.traffic.closed = true; var l := hay_lorry(); root.add_child(l); l.global_transform = lorry; bike.add_collision_exception_with(l); _under = false      # the shape of a bike counts the rider sitting up; here the lying rider decides
	cattle.clear(); for i in CATTLE:
		var c := Animal.make("buffalo", i); root.add_child(c); var x := -3.4 + (i % 4) * 2.2 + (i / 4) * 0.6; var z := -2.2 + (i / 4) * 2.3; c.global_position = herd * Vector3(x, 0, z); c.global_position = DareRide.floor_(c.global_position + Vector3.UP, 1.0, 3.0); c.global_rotation.y = herd.basis.get_euler().y + PI / 2 * (1 if i % 3 else -1) + randf_range(-0.3, 0.3); cattle.append([c, x, z, randf() * 6.0, 1.0 if i % 3 else -1.0])
	Cast.person(root, main, "man_lungi", DareRide.floor_(herd * Vector3(5.2, 1, 0.5), 1.0, 3.0), herd.basis.get_euler().y - PI / 2, "wave", "", {}); Cast.person(root, main, "man_shirt", DareRide.floor_(lorry * Vector3(6.6, 1, 3.0), 1.0, 3.0), lorry.basis.get_euler().y + PI, "cheer", "", {})
func _herd(dt: float) -> void:
	for q in cattle:
		var c: Animal = q[0]; q[3] += dt; var k := sin(q[3] * 0.35); c.speed = 0.5 * maxf(0.0, k); c.act = "graze" if k < -0.4 else ""; q[1] += c.speed * q[4] * dt; if absf(q[1]) > 4.6: q[4] = -q[4]; q[1] = clampf(q[1], -4.6, 4.6)
		c.rotation.y = lerp_angle(c.rotation.y, herd.basis.get_euler().y + PI / 2 * q[4], 1.0 - exp(-1.5 * dt)); var g := DareRide.floor_(herd * Vector3(q[1], 1.0, q[2]), 1.0, 3.0); c.global_position = g
## Cab and wheels at the ends, nothing in the middle: over six metres of room below the hay.
static func hay_lorry() -> Node3D:
	var n := StaticBody3D.new(); n.collision_layer = 16; n.collision_mask = 0; var b := MeshBuilder.new(); var red := Color(0.74, 0.16, 0.10); var straw := Color(0.80, 0.64, 0.30); var dark := Color(0.07, 0.07, 0.08)
	b.box("paint", Vector3(0, LOW + 0.13, 0), Vector3(9.4, 0.26, 2.3), Color(0.16, 0.30, 0.52), "fblrtd"); b.box("paint", Vector3(0, LOW + 0.42, 1.17), Vector3(9.4, 0.36, 0.06), Color(0.95, 0.74, 0.14), "fblrtd"); b.box("paint", Vector3(0, LOW + 0.42, -1.17), Vector3(9.4, 0.36, 0.06), Color(0.95, 0.74, 0.14), "fblrtd")
	var r := RandomNumberGenerator.new(); r.seed = 5; for y in 4: for i in 9: for z in 2: b.box("cloth", Vector3(-4.1 + i * 1.03 + r.randf_range(-0.05, 0.05), LOW + 0.55 + y * 0.52, (z - 0.5) * 1.22 + r.randf_range(-0.07, 0.07)), Vector3(1.0, 0.50, 1.26), straw * r.randf_range(0.82, 1.08), "fblrt")
	for x in [-1.0, 1.0]: ShoreNets.bar(b, "cloth", Vector3(x * 2.4, LOW + 0.3, 1.36), Vector3(x * 2.4, LOW + 2.62, 1.30), 0.02, dark); ShoreNets.bar(b, "cloth", Vector3(x * 2.4, LOW + 2.62, 1.30), Vector3(x * 2.4, LOW + 2.62, -1.30), 0.02, dark)
	b.box("paint", Vector3(5.75, 1.75, 0), Vector3(1.9, 2.2, 2.3), red, "fblrtd"); b.box("paint", Vector3(6.72, 2.25, 0), Vector3(0.05, 0.85, 1.95), dark, "fblrtd"); for s in [-1.0, 1.0]: b.box("paint", Vector3(5.9, 2.25, s * 1.16), Vector3(1.0, 0.75, 0.05), dark, "fblrtd"); b.box("paint", Vector3(5.75, 1.25, s * 1.16), Vector3(1.9, 0.12, 0.05), Color(0.96, 0.84, 0.30), "fblrtd")
	b.box("paint", Vector3(5.75, 3.05, 0), Vector3(1.7, 0.42, 2.1), Color(0.95, 0.74, 0.14), "fblrtd"); b.box("paint", Vector3(-3.5, 0.95, 0), Vector3(2.2, 0.6, 0.9), dark, "fblrtd")
	var tyre := CylinderMesh.new(); tyre.top_radius = 0.52; tyre.bottom_radius = 0.52; tyre.height = 0.40; tyre.radial_segments = 20; tyre.rings = 0; var rub := StandardMaterial3D.new(); rub.albedo_color = dark; rub.roughness = 0.95; tyre.material = rub; var hub := CylinderMesh.new(); hub.top_radius = 0.25; hub.bottom_radius = 0.25; hub.height = 0.46; hub.radial_segments = 14; hub.rings = 0; var pain := StandardMaterial3D.new(); pain.albedo_color = Color(0.72, 0.18, 0.13); pain.roughness = 0.5; hub.material = pain
	for x in [-4.1, -2.95, 5.6]: for s in [-0.93, 0.93]: for q in [tyre, hub]: var w := MeshInstance3D.new(); w.mesh = q; w.position = Vector3(x, 0.52, s); w.rotation.x = PI / 2; n.add_child(w)
	var m := MeshInstance3D.new(); m.mesh = b.commit(); n.add_child(m)
	for q in [[Vector3(0, LOW + 1.35, 0), Vector3(9.4, 2.6, 2.5)], [Vector3(5.75, 1.6, 0), Vector3(2.0, 3.2, 2.4)], [Vector3(-3.5, 0.7, 0), Vector3(2.3, 1.4, 2.4)]]: var c := CollisionShape3D.new(); var x := BoxShape3D.new(); x.size = q[1]; c.shape = x; c.position = q[0]; n.add_child(c)
	return n
func work(dt: float) -> void:
	var T: Tasks = main.tasks; var P: Player = main.player; _t += dt; var v := P.vehicle; flat = move_toward(flat, 1.0 if stage >= 2 and v and GameInput.held("stance") else 0.0, dt * 4.0)
	if stage == 1:
		if Stunts.two(v) and T._gap(a) < 7.0: stage = 2; bike = v; _build(); T._point(goal); main.way = PackedVector3Array(); T._say("Under the lorry: hold [X] and lie flat"); GameState.toast.emit("Under and over", "Speed up. Hold [X] before the lorry. Before the buffaloes press [SPACE].")
		return
	var p := P.global_position; var q := _loc(lorry, p); var h := _loc(herd, p)
	if stage == 2:
		if v == null: T._end(false, "On the bike, they said."); return
		if absf(q.z) < 1.4:
			var end := q.x < -2.0 or q.x > 4.5
			if q.x < -5.0 or q.x > 7.0: T._end(false, "Round it is for everybody. Under it was the dare."); return
			elif end or flat < 0.6: var f := way; T._end(false, "Straight into the wheels." if end else "The lorry was lower than your head."); v.speed = maxf(v.speed, 10.5); v._crash(f); return
			else: _under = true
		elif q.z > 1.6 and _under: stage = 3; Sfx.play("complete", -10); T._say("Over the buffaloes: [SPACE] opens the kite"); return
		elif q.z > 6.0: T._end(false, "Round it is for everybody. Under it was the dare."); return
	elif stage == 3:
		if v == null: T._end(false, "On the bike, they said."); return
		var gap := -3.4 - h.z; if gap < 45.0: main.hud.say_prompt("[SPACE]  Open the kite" if gap < 34.0 else "Faster!")
		if gap < 34.0 and GameInput.just("jump"): _fly(v)
		elif gap < 0.6 and h.z < 3.6: var f := -way; T._end(false, "The herd is stronger than a motorbike. They chew on."); v.speed = 0.0; P.tumble(f * 2.5 + Vector3.UP * 1.5); return
	elif stage == 4:
		if P.air: return
		if h.z > 3.4: wins += 1; GameState.count("dare"); _bring(); T._end(true, "Under the lorry and over the herd. The whole street shouts.")
		else: T._end(false, "Down in the middle of the buffaloes. They look at you kindly.")
func _fly(v: Vehicle) -> void:
	var P: Player = main.player; var sp := maxf(v.speed, 11.0); var at := v.global_position; P.leave_vehicle(); P.global_position = at + Vector3.UP * 1.3; P.heading = atan2(way.x, way.z); stage = 4; flat = 0.0; main.sky_dive.kite(); main.sky_dive._gust = 2.0; P.velocity = way * sp + Vector3.UP * 6.5; main.tasks._say("Over them, and land on the road"); Sfx.play("whistle", -12, 1.2)
## A boy brings the bike after you.
func _bring() -> void:
	if not is_instance_valid(bike): return
	var p := DareRide.floor_(main.player.global_position - way * 3.0 + way.cross(Vector3.UP) * 1.6 + Vector3.UP, 1.0, 3.0); bike.global_transform = Transform3D(Basis(Vector3.UP, atan2(way.x, way.z)), p + Vector3.UP * 0.15); bike.speed = 0.0; bike.tipped = 0.0
func _over() -> void:
	main.traffic.closed = false; stage = 0; var r := root; root = null; cattle.clear(); if r: get_tree().create_timer(25.0, false).timeout.connect(func(): if is_instance_valid(r): r.queue_free())
