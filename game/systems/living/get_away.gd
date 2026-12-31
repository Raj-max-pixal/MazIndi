class_name GetAway extends Node3D
## The way out of a chase: a friend calls. Leave the car at a door, run through the house of an aunt who is just cooking, out at the back,
## and up behind the friend on the motorbike. The police search the front of the house while you two are already three streets away.
const FAMILY := ["Ayyo! Shoes! Shoes off!", "Who are you? Through there, quick!", "Mind the rice!", "The back door is open, run!"]
const RIDER := ["Up! Hold tight!", "Do not look back, nanba!", "They are still at the front door.", "Next time you pay the petrol."]
var main: Node
var stage := 0
var wins := 0
var bike: Vehicle
var pal: CharacterRig
var way := PackedVector3Array()
var s := 0.0
var v := 0.0
var _len := 0.0
var _back := Vector3.ZERO
var _gate := Vector3.ZERO           # the back door inside the room
var _house := {}
var _t := 0.0
var _say := 0.0
var _chase := 0.0
var _bub: Bubble
var _asked := -999.0
func on() -> bool: return main.tasks.job.get("k", "") == "away"
func _process(dt: float) -> void:
	if main.state != main.PLAY or World.P == null: return
	if on(): return
	if stage > 0: _over()
	var P: Player = main.player; var car: bool = P.vehicle != null and P.vehicle.size.x > 1.0 and not P.vehicle is Boat and not P.vehicle is Aeroplane
	_chase = _chase + dt if car and main.traffic.law.stars() >= 2 else 0.0; if _chase < 22.0 or not (Settings.persist or main.street_life.auto): return
	_chase = 0.0; var now := Time.get_ticks_msec() / 1000.0; if now - _asked < 240.0 or main.tasks.busy(): return
	_asked = now; main.street_life.asking.ask("Selvam", "I see you on every phone in town! Leave the car at my aunt's door and run straight through. I wait behind the house with the bike. Yes?", func(yes: bool): if yes: begin())
## A house with a door to the street and free ground behind it. [facility, place behind]
func _find() -> Array:
	var L: Array = World.P.head.get("facilities", []).filter(func(f): var g: float = main.tasks._gap(Life.at(f)); return g > 70.0 and g < 650.0 and not Town.shut(f)); L.sort_custom(func(a, b): return main.tasks._gap(Life.at(a)) < main.tasks._gap(Life.at(b)))
	for f in L:
		var d := Vector3(sin(f.yaw), 0, cos(f.yaw)); var a := Life.at(f); if Nav.at(World.P, a - d * 2.5) < 0: continue
		for k in range(8, 40):
			var q := a - d * float(k); var free := true
			for o in [Vector3.ZERO, Vector3(1.2, 0, 0), Vector3(-1.2, 0, 0), Vector3(0, 0, 1.2), Vector3(0, 0, -1.2)]: free = free and Nav.at(World.P, q + o) < 0
			if not free: continue
			var r := World.P.nearest(q, 11, 2); if r[0] >= 0 and World.ground(q) > World.water_level() + 0.4 and World.P.along(r[0], r[1])[0].distance_to(q) < 55.0: return [f, Vector3(q.x, World.ground(q) + 0.2, q.z)]
			break
	return []
func begin() -> bool:
	var T: Tasks = main.tasks; if T.busy(): return false
	var r := _find(); if r.is_empty(): GameState.toast.emit("Selvam", "No, wrong part of town. Drive on!"); return false
	_house = r[0]; _back = r[1]; stage = 1; T.job = {"k": "away", "who": null, "title": "The back door", "pay": 0, "left": -1.0}; T._sign.hide(); main.missions._beam.hide(); main.missions._clear(); var to := Life.front(_house, 1.2); T._point(to); main.way = World.P.route(main.player.global_position, to); T._say("Drive to the door of Selvam's aunt and get out"); return true
func work(dt: float) -> void:
	var T: Tasks = main.tasks; var P: Player = main.player; var L: Life = main.life; _t += dt; _say -= dt
	match stage:
		1:
			if P.vehicle == null and T._gap(Life.front(_house, 1.0)) < 2.8: _inside()
		2:
			if L.room == null: stage = 1; return
			main.hud.say_prompt("Through the back door!"); if _say < 0.0 and L.room.staff.size() > 0: _say = 2.2; GameState.toast.emit("Aunt", FAMILY[randi() % FAMILY.size()])
			if (P.global_position - L.room.position - _gate).length() < 1.25: _outside()
		3:
			if not is_instance_valid(bike): T._end(false, "The bike is gone."); return
			if P.global_position.distance_to(bike.global_position) < 2.3 and P.vehicle == null and not P.rig.rag: _up()
			elif _t > 90.0: T._end(false, "Selvam could not wait any longer.")
		4: _ride(dt)
func _inside() -> void:
	var f := _house.duplicate(); f.t = "flat"; f["rk"] = "flat"; f.erase("n"); f["n"] = ""; f["open"] = "0-24"; var L: Life = main.life; L.go_in(f); if L.room == null: L.go_in(f)
	if L.room == null: main.tasks._end(false, "The door is locked."); return
	var z: Vector3 = Interior.SIZE.get("flat", Vector3(8.4, 2.8, 7.6)); var far := 0.0; _gate = Vector3(-L.room.enter.x, L.room.enter.y, -L.room.enter.z)
	var sp := main.player.get_world_3d().direct_space_state as PhysicsDirectSpaceState3D; var b := SphereShape3D.new(); b.radius = 0.35; for ix in range(-3, 4): for iz in range(-3, 4):      # the free place furthest from the front door
		var p := Vector3(ix * z.x / 7.6, L.room.enter.y, iz * z.z / 7.6); var d := p.distance_to(L.room.enter); if d < far: continue
		var q := PhysicsShapeQueryParameters3D.new(); q.shape = b; q.collision_mask = 25; q.transform.origin = L.room.position + p + Vector3.UP * 0.75; if sp.intersect_shape(q, 1).is_empty() and _path(L.room.enter, p, sp, L.room.position): far = d; _gate = p
	stage = 2; _say = 0.4; var g := Label3D.new(); g.text = "BACK DOOR"; g.font_size = 64; g.pixel_size = 0.0035; g.billboard = BaseMaterial3D.BILLBOARD_ENABLED; g.modulate = Color(1.0, 0.86, 0.40); g.outline_size = 14; g.position = _gate + Vector3.UP * 1.9; L.room.add_child(g); main.tasks._say("Run through to the back door")
func _path(a: Vector3, b: Vector3, sp: PhysicsDirectSpaceState3D, o: Vector3) -> bool: return sp.intersect_ray(PhysicsRayQueryParameters3D.create(o + a + Vector3.UP * 0.7, o + b + Vector3.UP * 0.7, 25)).is_empty()
func _outside() -> void:
	var P := World.P; main.life.go_out(_back); main.traffic.law.lose(); var r := P.nearest(_back, 11, 2); var at: Array = P.along(r[0], r[1]); var a: Vector3 = at[0]; var end := P.roadside(a + (a - Life.at(_house)).normalized() * 420.0, 1.0, 0.0); way = P.route(a, end); if way.size() < 2: way = PackedVector3Array([a, a + (at[1] as Vector3) * 30.0])
	_len = 0.0; for i in range(1, way.size()): _len += way[i].distance_to(way[i - 1])
	s = 0.0; v = 0.0; bike = Vehicle.make("bike", Transform3D(Basis(), DareRide.floor_(a)), Color(0.10, 0.10, 0.12)); main.add_child(bike); bike.collision_layer = 0; bike.collision_mask = 0; bike.set_physics_process(false); var d := (way[1] - way[0]).normalized(); bike.rotation.y = atan2(d.x, d.z)
	pal = CharacterRig.make("man_tee", {}); bike.add_child(pal); pal.transform = Vehicle.seat_xf("bike"); pal.sit = 1.0; pal.ride = Stunts.pose("bike"); pal.position.z += float(pal.ride.fwd); pal.ride.hand -= pal.position; pal.animate(0.25); _bub = Bubble.on(bike, 2.2); _bub.put(RIDER[0], 3.0)
	stage = 3; _t = 0.0; main.tasks._point(a); main.tasks._say("Up behind Selvam!")
func _up() -> void:
	var P: Player = main.player; stage = 4; P.riding = self; P.velocity = Vector3.ZERO; P.resting = []; P._col.disabled = true; P._emote = ""; P.rig.hold(""); P.rig.act = ""; P.rig.speed = 0.0; P.rig.airborne = 0.0; P.rig.sit = 1.0; P.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; bike.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	main.cam.yaw = bike.rotation.y + PI; main.cam.fly(4.6, 1.5); _say = 3.0; main.tasks._say("Hold tight"); GameState.count("getaway"); Sfx.play("step1", -4)
func _ride(dt: float) -> void:
	var P: Player = main.player; if not is_instance_valid(bike) or P.riding != self or main.life.room: _end_ride(false); return
	var left := _len - s; var a := Fair.at_way(way, minf(s + 5.0, _len)); var b := Fair.at_way(way, s); var f: Vector3 = (a[0] - b[0]) * Vector3(1, 0, 1); var turn := 0.0; if f.length() > 0.2: turn = wrapf(atan2(f.x, f.z) - bike.rotation.y, -PI, PI)
	v = move_toward(v, minf(clampf(15.0 - absf(turn) * 12.0, 5.0, 15.0), maxf(1.5, left * 0.6)), dt * 6.0); s += v * dt; bike.rotation.y += turn * (1.0 - exp(-5.0 * dt)); var side: Vector3 = (a[1] as Vector3).cross(Vector3.UP) * -1.3; var p := DareRide.floor_(b[0] + side, 1.2, 3.0); bike.global_position = bike.global_position.lerp(p, 1.0 - exp(-10.0 * dt)); bike._model.rotation.z = lerpf(bike._model.rotation.z, clampf(turn * 0.8, -0.4, 0.4), 1.0 - exp(-5.0 * dt)); for w in bike._wheels: Vehicle.spin(w, v * dt, 0.0)
	pal.rotation.z = bike._model.rotation.z; pal.animate(dt); P.global_position = bike.global_position; P.heading = bike.rotation.y; var x := Seats.xf(bike, 0); P.rig.position = bike.basis * x.origin; P.rig.basis = bike.basis * Basis(Vector3.BACK, bike._model.rotation.z); P.rig.sit = 1.0; P.rig.speed = 0.0; P.rig.animate(dt); main.cam.yaw = lerp_angle(main.cam.yaw, bike.rotation.y + PI, 1.0 - exp(-1.6 * dt))
	main.hud.say_prompt("Hold tight, %d m" % maxi(0, roundi(left))); if _say < 0.0: _say = randf_range(5.0, 8.0); _bub.put(RIDER[1 + randi() % 3], 3.0)
	if left < 1.5: _end_ride(true)
func _end_ride(good: bool) -> void:
	_let_go(); if good: wins += 1; main.traffic.law.clear(); main.tasks._end(true, "Three streets away nobody looks at you. Selvam grins and rides on.")
	else: main.tasks._end(false, "You came down from the bike.")
func _let_go() -> void:
	var P: Player = main.player; if P.riding != self: return
	P.riding = null; P._col.disabled = false; P.rig.sit = 0.0; P.rig.position = Vector3.ZERO; P.rig.basis = Basis(Vector3.UP, P.heading); P.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_INHERIT; if is_instance_valid(bike): P.teleport(DareRide.floor_(bike.global_position + bike.basis.x * 1.3) + Vector3.UP * 0.1, P.heading)
	P.cam.follow_player()
func _over() -> void:
	_let_go(); stage = 0; var b := bike; bike = null; if is_instance_valid(b): get_tree().create_timer(12.0, false).timeout.connect(func(): if is_instance_valid(b): b.queue_free())
