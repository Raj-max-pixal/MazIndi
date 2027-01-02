extends "res://tests/pic_night.gd"
## Pictures of the new missions. --part=box | red | delhi
func _go(id: String, i: int) -> void: var M: Missions = main.missions; for k in M.data.missions.size(): if M.data.missions[k].id == id: GameState.done = M.data.missions.slice(0, k).map(func(m): return m.id); GameState.mission = k; GameState.step = i
func _w(t: float) -> void: await get_tree().create_timer(t).timeout
func p_red() -> void:
	await _start("chennai", 16.0); var C: RedChase = main.tales.red; var P: Player = main.player; P.teleport(C.spot("") + Vector3(2.5, 0.3, 0), 0.0); await _w(4.0); _go("032", 1); if main.life.room: main.life.go_out()
	await _w(1.0); main.missions.begin(); while not is_instance_valid(C.car):
		await _w(0.5); print("WAIT room ", main.life.room, " air ", P.air, " shift ", main.life.shift.size(), " race ", main.race.active(), " task ", main.tasks.busy(), " here ", main.missions.here(main.missions.step()), " arm ", main.missions._arm, " st ", main.missions.step().type, " start ", C.start)
	P.enter_vehicle(C.car); await _w(0.5)
	GameInput.virtual = {"forward": 1.0}; await _w(1.2); var f := C.car.global_basis.z; var r := C.car.global_basis.x; var c := C.car.global_position; _look(c + f * 7.0 + r * 2.4 + Vector3.UP * 1.4, c + Vector3.UP * 0.8, 55); await _w(0.4); await shot("d_red_start"); GameInput.virtual = {}
	var a := C.at(95.0); _look(a[0] - a[1] * 12.0 + Vector3.UP * 2.2, a[0] + a[1] * 25.0 + Vector3.UP * 0.6, 60); await _w(3.0); await shot("d_red_market")
func p_delhi() -> void:
	await _start("delhi", 20.0); var D: DelhiDays = main.tales.days; var P: Player = main.player; var y := D.spot("yard"); P.teleport(y + Vector3(0, 0.3, 3), 0.0); await _w(5.0); GameState.hour = 3.0; main.sky.update(); D.begin({"scene": "delhi_lights"}); await _w(7.0); for i in 6: D._light_(i)
	for i in 4: main.fair.fireworks(y + Vector3(-20 + i * 12, 0, -30)); await _w(0.25)
	for c in D._dancers: c.animate(0.5)
	_look(y + Vector3(-3.0, 3.6, 8.5), y + Vector3(0, 1.2, -1), 64); await _w(0.4); await shot("d_lights"); D.stop()
	var p := D.spot("cart"); GameState.hour = 13.0; main.sky.update(); P.teleport(p + Vector3(0, 0.3, 3), 0.0); await _w(4.0); D.begin({"scene": "delhi_food"}); await _w(1.0); var X: Transform3D = D.cart.global_transform; _look(X * Vector3(1.6, 1.8, 3.6), X * Vector3(0, 1.0, 0), 50); await shot("d_cart")
	main.life.go_in({"t": "rented", "rk": "rented", "n": "", "p": [p.x, p.y, p.z], "yaw": 0.0}); await _w(1.0); var o: Vector3 = main.life.room.position; P.rig.hide(); _look(o + Vector3(1.9, 1.75, 2.1), o + Vector3(-0.6, 0.7, -1.2), 72); await _w(0.3); await shot("d_room")
func p_box() -> void:
	await _start("mumbai", 9.0); var B: BoxRider = main.tales.box; var P: Player = main.player; P.teleport(B.spot("bike") + Vector3(1.5, 0.3, 0), 0.0); await _w(4.0); _go("031", 1); if main.life.room: main.life.go_out()
	await _w(1.0); main.missions.begin(); while not is_instance_valid(B.bike): await _w(0.5)
	P.enter_vehicle(B.bike); GameInput.virtual = {"forward": 1.0, "stance": 1.0}; await _w(2.0); var b := B.bike.global_transform; _look(b * Vector3(2.6, 1.8, -3.4), b * Vector3(0, 1.1, 0.8), 50); await _w(0.2); await shot("d_box_ride"); GameInput.virtual = {}; P.leave_vehicle()
	B._find(); P.teleport(B._land, 0.0); await _w(4.0); GameState.step = 5; main.missions.begin(); while not is_instance_valid(B.boat): await _w(0.5)
	var c := B.boat.global_position; P.teleport(c + (B._land - c).normalized() * 6.0, 0.0); await _w(1.5); var d := (B._land - c).normalized(); var e := c + d * 11.0 + d.cross(Vector3.UP) * 3.0; e.y = Sea.height(c) + 1.6; _look(e, c + Vector3.UP * 0.8, 50); await _w(0.4); await shot("d_box_boat")
	_go("031", 0); await _w(0.1)
func p_take() -> void:
	await _start("chennai", 16.5); var C: RedChase = main.tales.red; var P: Player = main.player; P.teleport(C.spot("") + Vector3(2.5, 0.3, 0), 0.0); await _w(3.0); for q in [main.missions, main.tales]: q.process_mode = Node.PROCESS_MODE_DISABLED
	C.begin({}); await _w(1.0); P.enter_vehicle(C.car); await _w(0.6); C.track.clear(); var x := 2.0; while x < C.len_ - 8.0: C.track.append(C.at(x)[0]); x += 1.0
	C.car.global_position = C.track[int(C.track.size() * 0.5)]; await _w(3.0); C._film(); Engine.time_scale = 0.02
	for k in [1, 2, 0]:
		for i in 400:
			if C._ft > RedChase.SHOT * (k + 0.5) or C._lens == null: break
			C._run(0.03); await get_tree().process_frame
		await shot("e_take%d" % k)
func p_hills() -> void:
	for id in ["munnar", "ooty"]:
		await _start(id, 9.5); var H: HillTour = main.hill_tour; var P: Player = main.player; H.plan(); var B := Basis(Vector3.UP, H._yaw); P.teleport(H.stand + B * Vector3(-0.8, 0.1, 3.4), 0.0); main.cam.yaw = H._yaw; await _w(3.0); await shot("e_%s_stand" % id)
		H.begin(); await _w(1.5); main.cam.yaw = H.car.rotation.y + PI * 0.8; await _w(1.0); await shot("e_%s_jeep" % id)
		for k in 2 if id == "munnar" else 1: H.at = k; H.car.global_position = H.points[k][0] + Vector3.UP * 0.3; await _w(3.0); H._film(); H._ft = 3.0; H._run(0.0); H.set_process(false); main.tasks.process_mode = Node.PROCESS_MODE_DISABLED; await _w(2.0); await shot("e_%s_view%d" % [id, k]); main.tasks.process_mode = Node.PROCESS_MODE_INHERIT; H._film_end()
func p_paper() -> void:
	await _start("chennai", 11.0); var P: Player = main.player; var L: Life = main.life; var f := {"t": "govt", "n": "", "p": [P.global_position.x, P.global_position.y, P.global_position.z], "yaw": 0.0}; L.go_in(f); await _w(2.0); var o: Vector3 = L.room.position; var z: Vector3 = Interior.SIZE["office"]
	var cam := Camera3D.new(); cam.fov = 68; add_child(cam); main.cam.active = false; main.hud.visible = false; cam.current = true; cam.look_at_from_position(o + Vector3(-z.x / 2 + 0.5, 2.2, z.z / 2 - 0.5), o + Vector3(1.6, 0.9, -z.z / 2 + 0.6)); await _w(1.0); await shot("e_paper0"); cam.look_at_from_position(o + Vector3(-1.2, 1.7, 0.9), o + Vector3(3.0, 1.0, -z.z / 2)); await _w(0.5); await shot("e_paper1"); cam.look_at_from_position(o + Vector3(-0.5, 1.8, 0.0), o + Vector3(z.x / 2, 1.1, 2.4)); await _w(0.5); await shot("e_paper2")
func p_oldq() -> void:
	for id in ["varanasi", "kochi"]:
		await _start(id, 9.0); var P := World.P; var P_: Player = main.player; var n := P.nearest(Vector3(P.old.x, 0, P.old.y), 8, 3); print("PASS old ", P.old, n); var a := P.along(n[0], minf(n[1] + 2.0, P.elen[n[0]] - 2)); var p: Vector3 = a[0]; P_.teleport(Vector3(p.x, World.ground(p) + 0.2, p.z), 0); await _w(6.0)
		var d: Vector3 = a[1]; var cam := Camera3D.new(); cam.fov = 70; add_child(cam); main.cam.active = false; main.hud.visible = false; cam.current = true; p.y = World.ground(p); cam.look_at_from_position(p + Vector3.UP * 1.9, p + d * 12 + Vector3.UP * 2.2); await _w(0.6); await shot("e_old_%s0" % id.left(3)); cam.look_at_from_position(p + Vector3.UP * 1.9, p - d * 12 + Vector3.UP * 2.4); await _w(0.5); await shot("e_old_%s1" % id.left(3)); cam.look_at_from_position(p + Vector3(20, 42, 62), p + Vector3(0, 0, -20)); await _w(0.5); await shot("e_old_%s2" % id.left(3)); cam.queue_free(); main.hud.visible = true; main.cam.active = true
func p_ghat() -> void:
	await _start("varanasi", 6.9); var R: RiverSteps = main.tales.river; var P_: Player = main.player; P_.teleport(R.spot("low"), 0); await _w(6.0); var cam := Camera3D.new(); cam.fov = 66; cam.far = 3000; add_child(cam); main.cam.active = false; main.hud.visible = false; cam.current = true
	cam.look_at_from_position(R.at(-16, 1.0, R.end_z + 24), R.at(6, 2.5, -14)); await _w(0.8); await shot("e_ghat0"); cam.look_at_from_position(R.at(34, 2.0, R.end_z + 34), R.at(-20, 2.5, -20)); await _w(0.8); await shot("e_ghat1"); cam.look_at_from_position(R.at(0, 14.0, R.end_z + 75), R.at(0, 0, -10)); await _w(0.6); await shot("e_ghat2"); print("PASS bays ", R.bays)
func p_rider() -> void:
	GameState.reset(); var i: int = HeroChoice.jacket() + 1; GameState.wardrobe.append(i); GameState.outfit = i; GameState.worn = {"back": "bag_rider", "cap": "half_y", "wrist": "watch"}; await _start("chennai", 9.5); GameState.outfit = i; GameState.worn = {"back": "bag_rider", "cap": "half_y", "wrist": "watch"}; var P: Player = main.player; Goods.dress(P); await _w(2.0); main.hud.visible = false; var cam := Camera3D.new(); cam.fov = 40; add_child(cam); main.cam.active = false; cam.current = true; var p := P.global_position; var f := Vector3(sin(P.heading), 0, cos(P.heading))
	for k in 3: var d := f.rotated(Vector3.UP, [PI * 0.82, PI * 0.5, 0.3][k]); cam.look_at_from_position(p + d * 2.9 + Vector3.UP * 1.5, p + Vector3.UP * 1.0); await _w(0.5); await shot("e_rider%d" % k)
func p_leg() -> void:
	await _start("chennai", 9.5); var P: Player = main.player; var T: Traffic = main.traffic; var e := World.P.nearest(P.global_position, 5, 3); var a := World.P.along(e[0], minf(e[1] + 10.0, World.P.elen[e[0]] - 12.0)); var d: Vector3 = a[1]; var p: Vector3 = a[0]; p.y = World.ground(p) + 0.1
	var v := Vehicle.make("bike", Transform3D(Basis(Vector3.UP, atan2(d.x, d.z)), p), Color(0.5, 0.05, 0.04)); main.add_child(v); main.vehicles.append(v); P.teleport(p + v.global_basis.x * 2.0, 0); await _w(2.0); P.enter_vehicle(v); await _w(1.0)
	var b := Brain.make(4711, World.P.head.state, "driver"); b.brave = 0.2; var c := TrafficCar.make("moped", b); c.mgr = T; T.add_child(c); T.cars.append(c); c.set_physics_process(false); main.stunts.set_physics_process(false); main.hud.visible = false; var cam := Camera3D.new(); cam.fov = 45; add_child(cam); main.cam.active = false; cam.current = true
	c.global_transform = Transform3D(v.global_basis, v.global_position + v.global_basis.x * 1.35); main.stunts.leg = 1.0; await _w(0.6); main.stunts.leg = 1.0; var o := v.global_position; cam.look_at_from_position(o + v.global_basis.z * 4.2 + v.global_basis.x * 0.8 + Vector3.UP * 1.5, o + v.global_basis.x * 0.5 + Vector3.UP * 0.8); await _w(0.5); await shot("e_leg0"); main.stunts.leg = -1.0; await _w(0.4); await shot("e_leg1")
func p_coach() -> void:
	await _start("nagercoil", 10.0); var f: Array = main.life.facilities("rail"); var P: Player = main.player; if f.size() > 0: P.teleport(Life.front(f[0], 2.0), 0)
	await _w(4.0); var T: Train = null
	for t in 60:
		for x in get_tree().get_nodes_in_group("trains"): if x.k != "metro": T = x
		if T: break
		await _w(1.0)
	print("PASS train ", T); if T == null: return
	var c: Node3D = T.cars[3]; P.teleport(c.global_transform * Vector3(7, 0, 6) + Vector3.UP * 2, 0); main.player.set_physics_process(false); T.set_process(false); await _w(3.0); main.hud.visible = false; var cam := Camera3D.new(); cam.fov = 55; add_child(cam); main.cam.active = false; cam.current = true
	cam.look_at_from_position(c.global_transform * Vector3(7.5, 2.6, 13), c.global_transform * Vector3(1.5, 2.2, 4)); await _w(0.5); await shot("e_coach0"); cam.look_at_from_position(c.global_transform * Vector3(7.0, 2.5, 1), c.global_transform * Vector3(1.5, 2.4, -1)); await _w(0.5); await shot("e_coach1")
func G_(v: Vector3) -> Vector3: return Vector3(v.x, World.P.height(v.x, v.z), v.z)
func p_cliff() -> void:
	await _start("varkala", 16.5); var P: Player = main.player; var b := OwnPlaces.beach_at(World.P); var n: Vector3 = b[1]; var r := n.cross(Vector3.UP); var o: Vector3 = b[0]; P.teleport(G_(o + n * 4.0) + Vector3.UP * 0.3, 0)
	await _w(8.0); main.hud.visible = false; var cam := Camera3D.new(); cam.fov = 62; add_child(cam); main.cam.active = false; cam.current = true
	cam.look_at_from_position(G_(o - n * 12.0 - r * 50.0) + Vector3.UP * 2.2, G_(o - n * 46.0 + r * 60.0) + Vector3.UP * 5.0); await _w(1.0); await shot("e_cliff0")
	cam.look_at_from_position(o + n * 70.0 - r * 60.0 + Vector3.UP * 26.0, G_(o - n * 50.0 + r * 60.0)); await _w(1.0); await shot("e_cliff1")
	var top: Vector3 = G_(o - n * 110.0 + r * 30.0); P.teleport(top + Vector3.UP * 0.3, 0); await _w(6.0); cam.look_at_from_position(top + Vector3.UP * 2.2 - n * 4.0, top + n * 60.0 + r * 70.0 - Vector3.UP * 4.0); await _w(1.0); await shot("e_cliff2")
func p_patrol() -> void:
	await _start("varanasi", 17.0); var W: RiverPatrol = main.patrol; GameState.coins = 3000; W.hire(); await _w(6.0); var B := W.scooter; main.hud.visible = false; var cam := Camera3D.new(); cam.fov = 60; add_child(cam); main.cam.active = false
	B.rotation.y += 1.4; GameInput.virtual = {"forward": 1.0}; await _w(1.6); var f := B.global_basis.z; var s := f.cross(Vector3.UP); cam.current = true; cam.look_at_from_position(B.global_position + f * 5.0 + s * 3.4 + Vector3.UP * 1.5, B.global_position + Vector3.UP * 0.9); await get_tree().process_frame; await shot("e_scoot0"); GameInput.virtual = {}
	B.speed = 0; W.out = 20.0; W._send(B); W.cop.global_position = B.global_position - f * 12.0 + s * 3.0; W.cop.rotation.y = B.rotation.y; await _w(0.3); cam.look_at_from_position(B.global_position + f * 7.0 + s * 2.0 + Vector3.UP * 1.9, B.global_position - f * 6.0 + Vector3.UP * 0.8); await shot("e_scoot1")
	W._end(); GameState.hour = 3.0; await _w(6.0); var n: Node3D = main.tales.river.n; print("PASS lights ", W.lights, " night ", World.night, " d ", B.global_position.distance_to(W._berth), " v ", main.player.vehicle)
	cam.look_at_from_position(W._berth + n.global_basis.z * 22.0 + Vector3.UP * 2.4, n.global_position - n.global_basis.z * 20.0 + Vector3.UP * 26.0)
	for k in 3:
		for i in 5: main.fair.fireworks(n.global_position + n.global_basis.x * (i * 22.0 - 44.0) - n.global_basis.z * 20.0)
		await _w(0.45)
	await shot("e_scoot2"); await _w(0.5); await shot("e_scoot3")
func p_fans() -> void:
	await _start("nagercoil", 11.0); var P: Player = main.player; var W: CrowdScenes = main.crowd_scenes; Settings.v.npcs = 0; await _w(3.0); var t := 0.0
	while W.st == "" and t < 5.0: W.begin(); await _w(0.1); t += 0.1
	t = 0.0
	while W.st == "come" and t < 15.0: await _w(0.25); t += 0.25
	await _w(1.0); main.hud.visible = false; var cam := Camera3D.new(); cam.fov = 55; add_child(cam); main.cam.active = false; cam.current = true; var p := P.global_position; var f := Vector3(sin(P.heading), 0, cos(P.heading)); cam.look_at_from_position(p + f * 4.4 + f.cross(Vector3.UP) * 1.2 + Vector3.UP * 2.3, p + Vector3.UP * 1.1); await _w(0.3); await shot("e_fans0"); print("PASS pushed ", W.push()); await _w(0.9); for m in W.men: print("PASS man ", m[2], " down ", m[0].rig.down, " d ", m[0].global_position.distance_to(P.global_position))
	await shot("e_fans1")
	W._clear(); var G: TownGate = main.gate; var q := G.n.to_global(Vector3(0, 0, 60.0)); P.teleport(Vector3(q.x, World.ground(q) + 0.3, q.z), 0.0); await _w(5.0); main.traffic.law.heat = 99.0; await _w(0.3); if W.gate_st == "": W.block()
	cam.look_at_from_position(G.n.to_global(Vector3(3.0, 2.2, 13.0)), G.n.to_global(Vector3(0, 2.6, 0))); await _w(0.8); await shot("e_arch0"); W.way(); await _w(2.2); await shot("e_arch1")
func p_clouds() -> void:
	await _start("varanasi", 10.0); var P: Player = main.player; var C: CloudHall = main.tales.clouds; await _w(3.0); C.open(); await _w(1.5); main.cam.yaw = 0.0; await _w(0.6); main.hud.visible = false; await shot("e_hall0"); var cam := Camera3D.new(); cam.fov = 60; add_child(cam); main.cam.active = false; cam.current = true; cam.look_at_from_position(C.area.at(5.0, 2.0, 4.0), C.area.at(-1.0, -40.0, 9.0)); await _w(0.5); await shot("e_hall1")
	P.teleport(C.area.at(0, -18.5, 0.1), PI); await _w(0.8); main.hud.visible = true; cam.look_at_from_position(C.area.at(2.2, -12.0, 2.2), C.area.at(0, -36.0, 7.0)); await _w(0.5); await shot("e_hall2"); cam.look_at_from_position(C.area.at(1.0, -27.0, 7.5), C.area.at(0, -36.0, 7.5)); main.hud.visible = false; await _w(0.4); await shot("e_hall4"); C.keeper.scale = Vector3.ONE; C.keeper.position = C.area.to_local(C.area.at(0, -24.0, 0.2)); cam.look_at_from_position(C.area.at(0.3, -22.4, 1.3), C.area.at(0, -24.0, 1.0)); await _w(0.4); await shot("e_hall5"); main.life.close(); main.hud.visible = false; cam.look_at_from_position(C.area.at(-34.0, 40.0, 16.0), C.area.at(0, -10.0, 6.0)); await _w(0.5); await shot("e_hall3")
func p_nightshop() -> void:
	await _start("nagercoil", 3.0); var P: Player = main.player; var W: NightShop = main.night_shop; var f: Dictionary = main.life.facilities("grocery")[0]; P.teleport(Life.front(f, 1.5), f.yaw); await _w(1.0); main.life.go_in(f); await _w(1.5); W.begin(); var t := 0.0
	while not main.life.asking() and t < 20.0: await _w(0.25); t += 0.25
	await _w(0.5); await shot("e_shop0"); main.hud.visible = false; var R: Interior = main.life.room; var cam := Camera3D.new(); cam.fov = 70; add_child(cam); main.cam.active = false; cam.current = true; var m: Vector3 = (W.men[0].position + W.men[1].position) / 2; var d := (R.enter * Vector3(1, 0, 1) - m).normalized(); cam.look_at_from_position(R.to_global(m + d * 2.6 + Vector3(1.2, 1.9, 0)), R.to_global(m + Vector3(0, 1.1, 0) - d)); await _w(0.5); await shot("e_shop1")
func p_surf() -> void:
	await _start("chennai", 16.6); main.to_sea("surf"); await _w(0.5); Sea.big = 1.0; var P: Player = main.player; var b := P.vehicle as Boat; var t := 0.0; var did := {}
	while t < 70.0 and did.size() < 3:
		if P.vehicle != b: main.to_sea("surf"); await _w(0.2); b = P.vehicle
		var o := Sea.out(b.global_position); var back := Sea.shore(b.global_position) < 60.0; var go := b.riding and b.ride_t > 2.6 and did.has("ride"); var want := atan2(o.x, o.z) + 0.6 if go or back else atan2(-o.x, -o.z) + (0.45 if b.riding else 0.0); var e := angle_difference(b.rotation.y, want)
		GameInput.virtual = {"forward": 1.0 if b.riding or back or Sea.slope(b.global_position).dot(o) > 0.03 else 0.25, "left": clampf(e * 3, 0, 1), "right": clampf(-e * 3, 0, 1)}; await get_tree().physics_frame; t += 1.0 / 60.0
		var c := b.global_position
		if b.riding and b.ride_t > 2.2 and not did.has("ride"): did.ride = 1; _look(c - o * 8.0 + o.cross(Vector3.UP) * 3.0 + Vector3.UP * 1.3, c + Vector3.UP * 0.9, 48); await shot("d_surf_ride")
		if b.air_t > 0.28 and not did.has("lip"): did.lip = 1; _look(c - o * 7.0 + o.cross(Vector3.UP) * 3.0 + Vector3.UP * 0.4, c + Vector3.UP * 0.9, 48); await shot("d_surf_lip")
		if did.has("lip") and b.air_t == 0.0 and not did.has("fall"): did.fall = 1; b.riding = true; b.ride_t = 3.0; b._wipe(); await _w(0.45); c = P.global_position; _look(c - o * 4.5 + o.cross(Vector3.UP) * 2.0 + Vector3.UP * 1.8, c + Vector3.UP * 0.5, 50); await shot("d_surf_fall")
	GameInput.virtual = {}; print("NOTE ", did, " ", t)
func p_run() -> void:
	await _start("varanasi", 16.4); var C: RiverRun = main.tales.run; var P: Player = main.player; P.teleport(C.spot("") + Vector3(2.5, 0.3, 0), 0.0); await _w(4.0); for q in [main.missions, main.tales]: q.process_mode = Node.PROCESS_MODE_DISABLED
	C.begin({}); await _w(1.0); P.enter_vehicle(C.scooter); await _w(0.4); C.st = "run"; C.track.clear(); var x := 2.0; while x < C.len_ * 0.5: C.track.append(C.at(x)[0]); x += 1.0
	var a := C.at(x); C.scooter.global_transform = Transform3D(Basis(Vector3.UP, atan2(a[1].x, a[1].z)), a[0] + Vector3.UP * 0.1); C.scooter.speed = 0.0; GameInput.virtual = {"back": 0.3}; await _w(3.0)
	for i in 2: C.bikes[i].set_meta("at", C.track.size() - 5.0 - i * 1.0); for k in 30: C._pose(C.bikes[i], 0.5)
	for i in 2: for k: String in ["driver", "second"]: C.bikes[i].get_node(k).animate(0.3)
	C.scooter.global_transform = Transform3D(Basis(Vector3.UP, atan2(a[1].x, a[1].z)), a[0] + Vector3.UP * 0.1); C.scooter.speed = 0.0; GameInput.virtual = {}; await _w(0.1)
	var X := C.scooter.global_transform; _look(X * Vector3(-0.9, 1.5, 3.2), X * Vector3(0.1, 1.0, -2.0), 55); await _w(0.4); await shot("d_run_bikes")
	var s := C._seller.global_transform; P.teleport(s * Vector3(1.0, 0.3, 4.0), 0.0); await _w(3.0); C._seller.act = "wave"; await _w(0.6); _look(s * Vector3(0.9, 1.55, 2.3), s * Vector3(0.0, 1.35, 0.0), 50); await shot("d_run_fruit")
	var R: RiverSteps = main.tales.river; P.teleport(R.at(6.0, 0.2, -6.0), 0.0); await _w(4.0); for i in 2: var b := C.bikes[i]; b.global_position = R.at(-1.0 + i * 3.0, 0.1, -0.6); b.global_rotation = Vector3(0, R.n.rotation.y, 0); b.set_meta("sp", 9.0); C._crash(b)
	_look(R.at(7.5, 0.8, 8.0), R.at(0.0, -1.5, 2.5), 60)
	for i in 45: await get_tree().physics_frame; for b in C.bikes: C._fall(b, 1.0 / 60.0)
	await shot("d_run_crash"); for i in 170: await get_tree().physics_frame; for b in C.bikes: C._fall(b, 1.0 / 60.0)
	await shot("d_run_lie")
## The picture of the white monument behind the river, taken from our own model: seen from the window of the train to Agra.
func p_monument() -> void:
	await _start("agra", 9.0); var l: Dictionary = {}; for q in World.P.head.landmarks: if q.type == "taj": l = q
	var v := SubViewport.new(); v.size = Vector2i(1024, 512); v.transparent_bg = true; v.own_world_3d = true; v.msaa_3d = Viewport.MSAA_4X; v.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(v)
	var b := ChunkBuilder.new(); b.P = World.P; b.O = Vector3.ZERO; Landmarks._taj(b, l); for q in [b.base, b.detail]: if not q.surfs.is_empty(): var m := MeshInstance3D.new(); m.mesh = q.commit(); v.add_child(m)
	var sun := DirectionalLight3D.new(); sun.rotation = Vector3(-0.7, 0.75, 0); sun.light_energy = 1.0; sun.light_color = Color(1.0, 0.93, 0.82); v.add_child(sun); var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.environment.ambient_light_color = Color(0.72, 0.80, 0.92); e.environment.ambient_light_energy = 0.55; v.add_child(e)
	var c := Camera3D.new(); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = 75.0; c.far = 900.0; v.add_child(c); c.look_at_from_position(Vector3(0, 46, 300), Vector3(0, 36.5, 0), Vector3.UP); c.current = true; await _w(2.0)
	var i := v.get_texture().get_image(); print("NOTE ", i.get_size(), " ", i.get_used_rect()); i.save_png("/tmp/claude-0/s/625934339895/scratchpad/shots/n_mon.png"); i.resize(512, 256, Image.INTERPOLATE_LANCZOS); i.save_png("res://assets/monument.png")
func p_window() -> void:
	await _start("delhi", 15.5); var P: Player = main.player; var L: Life = main.life; var J: Journey = main.journey; J._begin("coach", "Agra", 100, 90.0, "GEN", true, func(): pass); J.checked = true; J._call = 999.0; J._halted = true; await _w(1.0); L.close()
	var o: Vector3 = L.room.position; P.teleport(o + Vector3(0.9, 0.05, 0.5), 0.0); P.rig.hide(); main.cam.cam.look_at(o + Vector3(3, 1.4, 0.5)); _look(o + Vector3(0.1, 1.5, 0.5), o + Vector3(1.6, 1.35, 0.5), 60); var n := 0; await _w(0.5)
	J.speed = 1.4; J.t = 90.0 * 0.72; for i in 60: await _w(0.25); if J._riv > 0.97 and absf(J._mon - (J._side * 0.5 * (Interior.SIZE[L.room.kind].z - 1.2) / 4.0 + 0.125)) < 0.09: n += 1; print("NOTE mon ", J._mon, " side ", J._side); await shot("d_window%d" % n); if n == 2: break
	print("NOTE end ", J._riv, " ", J._mon, " ", J._side, " ", J.t)
func p_seafight() -> void:
	await _start("chennai", 17.3); var P: Player = main.player; var F: SeaFight = main.tales.surf; F._find(); P.teleport(F.land(F.ROLL + 9.0), atan2(F.out.x, F.out.z)); await _w(6.0); F.begin({}); var sd := F.out.cross(Vector3.UP); var c := F.land(5.0)
	for i in 330: F.step({}, 1.0 / 60.0); await get_tree().physics_frame
	_look(F.cart.global_position - F.out * 5.5 + sd * 3.4 + Vector3.UP * 1.7, F.cart.global_position + Vector3.UP * 0.8, 52); await _w(0.3); await shot("d_sea1")
	P.teleport(F.cart.global_position + sd * 2.6, 0.0); for i in 90: F.step({}, 1.0 / 60.0); await get_tree().physics_frame
	_look(F.cart.global_position - F.out * 3.0 + sd * 6.0 + Vector3.UP * 1.5, F.cart.global_position + sd * 1.5 + Vector3.UP * 0.8, 52); await shot("d_sea2")
	for n in F.men: n.brain.health = -1.0; main.fight._down(n, F.out * 4.0 + Vector3.UP * 2.0, 3.0, P)
	for i in 34: F.step({}, 1.0 / 60.0); await get_tree().physics_frame
	var w: Vector3 = F.men[1].global_position; _look(w - F.out * 4.0 + sd * 2.0 + Vector3.UP * 1.4, w + Vector3.UP * 0.5, 50); await shot("d_sea3")
	for i in 300: F.step({}, 1.0 / 60.0); await get_tree().physics_frame
	w = F.men[1].global_position; _look(w - F.out * 3.6 + sd * 2.0 + Vector3.UP * 1.4, w + Vector3.UP * 0.5, 50); await shot("d_sea4")
## Portraits of our own figures for the posters over the shops: seeds x dresses, one picture each.
func p_posters() -> void:
	await _start("chennai", 11.0); var v := SubViewport.new(); v.size = Vector2i(384, 512); v.transparent_bg = true; v.own_world_3d = true; v.msaa_3d = Viewport.MSAA_4X; v.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(v)
	var sun := DirectionalLight3D.new(); sun.rotation = Vector3(-0.6, 0.6, 0); sun.light_energy = 1.25; sun.light_color = Color(1.0, 0.94, 0.86); v.add_child(sun); var rim := DirectionalLight3D.new(); rim.rotation = Vector3(-0.3, 2.7, 0); rim.light_energy = 0.9; v.add_child(rim); var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.environment.ambient_light_color = Color(0.95, 0.90, 0.88); e.environment.ambient_light_energy = 0.55; v.add_child(e)
	var c := Camera3D.new(); c.fov = 24.0; v.add_child(c); c.current = true; var L := ["woman_sari", "woman_sari", "woman_kurta", "woman_salwar", "woman_sari", "woman_sari", "man_formal", "man_kurta"]
	for i in 24:
		var b := Brain.make(5200 + i * 7, "Tamil Nadu", "student"); b.look = L[i % 8]; var n := Npc.make(b); n.set_process(false); n.set_physics_process(false); var r: CharacterRig = n.rig; n.remove_child(r); n.free(); v.add_child(r); r.rotation.y = [0.35, -0.3, 0.15][i % 3]; Folk.give(r, ""); r.act = ["", "akimbo", "greet", "fold"][i % 4]; await _w(0.3); for k in 20: r.animate(0.05)
		c.look_at_from_position(Vector3(0, 1.45, 3.1), Vector3(0, 1.28, 0)); await _w(0.4); v.get_texture().get_image().save_png("/tmp/claude-0/s/625934339895/scratchpad/shots/n_po%d.png" % i); r.queue_free()
	print("NOTE done")
func p_hoard() -> void:
	await _start("chennai", 17.0); var W := World.P; var c: Vector3 = main.spawn_point(); var k0 := W.chunk_of(c); var all := []
	for x in range(-2, 3): for z in range(-2, 3): var b := ChunkBuilder.new(); b.build(W, k0 + Vector2i(x, z)); all += b.posters
	print("NOTE posters ", all.size()); var best := Vector3.INF; var bn := 0
	for q in all: var n: int = all.filter(func(o): return o[0].distance_to(q[0]) < 26.0).size(); if n > bn: bn = n; best = q[0]
	var e := W.nearest(best, 9, 0); var a := W.along(e[0], e[1]); var road: Vector3 = a[0]; var d: Vector3 = a[1]; print("NOTE ", best, " ", bn, " road ", road); main.player.teleport(road + Vector3.UP * 0.2, 0.0); await _w(9.0); var to: Vector3 = (best - road) * Vector3(1, 0, 1)
	for i in 2: _look(road - to.normalized() * 2.5 - d * [9.0, 3.0][i] + Vector3.UP * 1.9, best + d * 2.0 + Vector3.UP * 0.2, 62); await _w(1.0); await shot("d_hoard%d" % (i + 1))
func p_heap() -> void:
	await _start("chennai", 10.0); var H: Heaps = main.heaps; for i in 200: H._t = 0.0; await get_tree().process_frame; if H.heaps.size() > 0: break
	var a: Vector3 = H.heaps[0][1]; main.player.teleport(a + Vector3(1.4, 0.2, 0), -PI / 2); await _w(6.0); _look(a + Vector3(0.6, 1.1, 1.9), a + Vector3(0, 0.15, 0), 50); await _w(0.5); await shot("d_heap1")
	main.player.teleport(a + Vector3(0.05, 0.1, 0), -PI / 2); H._step(0); await _w(0.28); _look(a + Vector3(1.3, 1.5, 2.9), a + Vector3(0, 0.8, 0), 50); await shot("d_heap2")
func p_crown() -> void:
	await _start("chennai", 11.0); main.player.visible = false; var at: Vector3 = main.player.global_position; var L := []
	for i in 4: var t := People.wear("woman_tee", 200 + i * 37, 22, {"dress": "puan"}); t.who.x = ["redrings", "beadrow", "crown"]; t.who.h = ["long01", "ponytail01", "bob02", "braid01"][i]; t.who.o = "puan"; var r := CharacterRig.make("woman_tee", t); main.add_child(r); r.global_position = at + Vector3((i - 1.5) * 0.62, 0, -1.0); r.position.y = World.ground(r.position + Vector3.UP); L.append(r); r.rotation.y = [0.0, 0.5, -0.6, 2.6][i]
	await _w(4.0); var m := at + Vector3(0, 0, -1.0); m.y = World.ground(m + Vector3.UP); _look(m + Vector3(-0.35, 1.62, 1.5), m + Vector3(-0.35, 1.38, 0), 42); await _w(0.6); await shot("d_hills1"); _look(m + Vector3(0.65, 1.60, 1.4), m + Vector3(0.65, 1.40, 0), 42); await _w(0.6); await shot("d_hills2")
func p_redhall() -> void:
	await _start("chennai", 16.5); var R := RedHall.here(main); print("NOTE red hall ", R.global_position); main.player.teleport(R.to_global(Vector3(3.5, 0.2, RedHall.Z + 5.0)), R.global_rotation.y + PI); await _w(9.0)
	_look(R.to_global(Vector3(-7.5, 1.6, RedHall.Z + 13.0)), R.to_global(Vector3(0, 4.2, 0)), 62); await _w(0.8); await shot("d_red1"); _look(R.to_global(Vector3(-1.6, 1.65, RedHall.Z - 0.2)), R.to_global(Vector3(1.6, 1.0, -2.0)), 70); await _w(0.8); await shot("d_red2")
	GameState.hour = 3.0; await _w(1.5); _look(R.to_global(Vector3(9.5, 1.6, RedHall.Z + 11.0)), R.to_global(Vector3(0, 4.0, 0)), 62); await _w(0.8); await shot("d_red3")
func p_buses() -> void:
	await _start("chennai", 10.0); var e: Array = World.P.nearest(main.player.global_position, 8, 2); var a: Array = World.P.along(e[0], e[1]); var i := 0; var R: RedHall = RedHall.here(main); var o := R.to_global(Vector3(0, 0, RedHall.Z + 9.0)); main.player.teleport(o + Vector3.UP, 0.0); await _w(6.0)
	for t in [Livery.SUN, BusDress.BODY, Color.WHITE]: var v := Vehicle.model("bus", t); main.add_child(v); v.global_position = R.to_global(Vector3(i * 4.0 - 4.0, 0, RedHall.Z + 9.0 + i * 0.6)); v.global_position.y = World.ground(v.global_position + Vector3.UP * 3.0); v.rotation.y = R.global_rotation.y + 0.5; BusDress.tell(v, ["21G", "", "27B"][i], "Nagercoil"); i += 1
	_look(R.to_global(Vector3(-6.0, 2.2, RedHall.Z + 20.0)), R.to_global(Vector3(0, 1.8, RedHall.Z + 9.0)), 60); await _w(1.0); await shot("d_buses")
func p_bands() -> void:
	await _start("chennai", 10.0); var R: RedHall = RedHall.here(main); var o := R.to_global(Vector3(0, 0, RedHall.Z + 12.0)); main.player.teleport(R.to_global(Vector3(6.0, 0.5, RedHall.Z + 6.0)), 0.0); await _w(8.0)
	_look(o + Vector3(0, 16.0, 12.0), o, 70); await _w(1.0); await shot("d_bands1"); _look(R.to_global(Vector3(0, 4.0, RedHall.Z + 5.0)), R.to_global(Vector3(-3, 0, RedHall.Z + 14.0)), 75); await _w(1.0); await shot("d_bands2")
func p_tank() -> void:
	await _start("madurai", 9.5); var T := TempleTank.here(main); print("NOTE tank ", T.global_position); main.player.teleport(T.at(6.0, 0.3, 10.0), 0.0); await _w(9.0)
	_look(T.at(-15.0, 9.5, 27.0), T.at(1.0, 2.0, 0), 62); await _w(0.8); await shot("d_tank1"); _look(T.at(6.6, 1.7, 10.0), T.at(-9.0, 1.2, -2.0), 68); await _w(0.8); await shot("d_tank2")
	_look(T.at(12.4, 1.9, 9.6), T.at(12.9, 1.9, 0.0), 68); await _w(0.8); await shot("d_tank3"); _look(T.at(-8.2, 1.7, 3.6), T.at(-12.6, 1.6, 0.0), 55); await _w(0.8); await shot("d_tank4")
	GameState.hour = 3.0; for i in 5: T._float(Vector3(-4.0 + i * 1.7, 0, 5.6 - i * 0.5)); await _w(2.0); _look(T.at(-4.0, 2.4, 10.3), T.at(0, 0.6, -2.0), 68); await _w(0.8); await shot("d_tank5"); _look(T.at(-6.0, 1.7, 10.4), T.at(-12.0, 1.3, 11.8), 60); await _w(0.6); await shot("d_tank6")
func p_bluemarket() -> void:
	await _start("delhi", 9.5); var P: Player = main.player; var C: BlueMarket = main.tales.blue; P.teleport(C.spot("") + Vector3(2, 0.3, 0), 0.0); await _w(6.0); C.begin({}); P.enter_vehicle(C.scooter); var v := C.scooter; var s := 8.0
	for i in 420:
		var h := v.global_position; while s < C.len_ - 1.0 and (C.at(s)[0] - h).length() < 7.0: s += 1.0
		var g: Vector3 = C.at(s)[0] - h; var e := angle_difference(atan2(v.global_basis.z.x, v.global_basis.z.z), atan2(g.x, g.z)); GameInput.virtual = {"forward": 1.0 if v.speed < 9.0 else 0.0, "left": clampf(e * 2.4, 0, 1), "right": clampf(-e * 2.4, 0, 1)}; C.step({}, 1.0 / 60.0); await get_tree().physics_frame
	var X := v.global_transform; _look(X * Vector3(1.2, 2.4, 7.0), X * Vector3(0, 0.9, -2.0), 55); await _w(0.05); await shot("d_blue1"); GameInput.virtual = {"back": 1.0}; await _w(1.0); GameInput.virtual = {}; P.leave_vehicle(); P.teleport(C.gate(3.0) + Vector3.UP * 0.3, 0.0); await _w(7.0); C._on_foot()
func p_bluelane() -> void:
	await _start("delhi", 9.5); var P: Player = main.player; var C: BlueMarket = main.tales.blue; C._plan(); P.teleport(C.gate(3.0) + Vector3.UP * 0.3, 0.0); await _w(5.0); C.begin({}); C._on_foot(); await _lane(C, P)
func _lane(C: BlueMarket, P: Player) -> void:
	_look(C.lane(0.2, 0.62, 1.9), C.lane(0.0, 0.1, 1.5), 62); await _w(0.6); await shot("d_blue2"); _look(C.lane(0.5, 0.20, 1.8), C.lane(-0.3, -0.3, 1.1), 62); await _w(0.6); await shot("d_blue3")
	for i in 50: P.teleport(C.lane(0.25 * sin(i * 0.25), 0.40 - i * 0.012, 0.1), C.B.global_rotation.y + PI); C.foot.append(P.global_position); P.velocity = -C.B.global_basis.z * 4.0; for T in C.towers: if not T[2] and P.global_position.distance_to(T[1]) < 2.0: C._topple(T)
	for k in C.men.size(): C.men[k][1] = C.foot.size() - 22.0 - k * 4
	for i in 30: C._chase(1.0 / 60); C._swing(1.0 / 60); await get_tree().physics_frame
	_look(C.lane(0.4, -0.34, 1.7), C.lane(0.0, 0.2, 1.0), 62); await _w(0.05); await shot("d_blue4"); _look(C.cart.to_global(Vector3(-1.5, 1.9, 3.0)), C.cart.to_global(Vector3(0, 0.7, 0)), 55); await _w(0.6); await shot("d_blue5"); _look(C.lane(0.3, 0.85, 9.0), C.lane(0.0, -0.1), 60); await _w(0.6); await shot("d_blue6")
func p_colony2() -> void:
	await _start("chennai", 8.5); var s: Fair.Site = main.fair.site("colony"); var F: Fair = main.fair; var P: Player = main.player; var g := _in.bind(s)
	P.teleport(g.call(-4.4, 10.0, 0.3), 0.0); await _w(7.0)
	_look(g.call(-4.0, 13.2, 2.1), g.call(-7.1, 9.2, 0.9), 58); await _w(0.8); await shot("d_col1"); _look(g.call(1.6, -1.5, 1.8), g.call(3.9, -5.4, 0.2), 60); await _w(0.8); await shot("d_col2"); _look(g.call(0.6, 13.4, 1.9), g.call(0.0, 2.0, 0.6), 62); await _w(0.8); await shot("d_col3")
	var e := World.P.nearest(s.global_position, 9, 4); var r: Array = World.P.along(e[0], e[1]); var v := Vehicle.make("cruiser", Transform3D(Basis(Vector3.UP, atan2(r[1].x, r[1].z)), r[0] + Vector3.UP * 0.2)); main.add_child(v); main.vehicles.append(v); P.teleport(r[0] + (r[1] as Vector3).cross(Vector3.UP) * 1.4 + Vector3.UP * 0.2, 0.0); await _w(3.0); main.signs.around(v)
	_look(v.to_global(Vector3(2.6, 1.5, 2.6)), v.to_global(Vector3(0, 0.6, 0)), 50); main.signs._of = v; await _w(0.3); await shot("d_col4")
	var n: Node3D = main.force.officer(P.global_position + r[1] * 3.0); main.traffic.law.pending = 1.0; await _w(0.8); if not is_instance_valid(n): print("no officer"); return
	_look(n.global_position + r[1] * -3.0 + Vector3.UP * 1.6, n.global_position + Vector3.UP * 1.3, 55); await _w(0.5); await shot("d_col5")
func _in(x: float, z: float, u: float, s: Fair.Site) -> Vector3: return s.to_global(Vector3(x, main.fair._y(s, x, z) + u, z))

func p_pylons() -> void:
	await _start("nagercoil", 17.0); var L: Array = main.pylons.towers; print("towers ", L.size(), " ", L.slice(0, 3), " ", main.pylons.get_children().map(func(c): return [c, c.is_visible_in_tree(), c.get_aabb() if c is VisualInstance3D else null, c.global_position]), " spawn ", main.spawn_point()); var a: Vector3 = L[1].origin; var b: Vector3 = L[2].origin; var d := (b - a).normalized(); var sd := d.cross(Vector3.UP)
	main.player.teleport(a - d * 12 + sd * 10 + Vector3.UP * 0.5, 0); await _w(3.0); _look(a - d * 62 + sd * 30 + Vector3.UP * 11.0, a + d * 40 + Vector3.UP * 14, 60); await _w(1.0); await shot("d_py1"); _look(a - d * 13 + sd * 13 + Vector3.UP * 1.7, a + Vector3.UP * 12, 72); await _w(0.5); var K := get_viewport().get_camera_3d(); print("CAM ", K, " ", K.global_position, " a ", a, " on screen ", K.unproject_position(a + Vector3.UP * 12), " behind ", K.is_position_behind(a), " mask ", K.cull_mask, " far ", K.far, " kids ", main.pylons.get_children().slice(0, 3).map(func(c): return [c.global_position, c.layers if c is VisualInstance3D else 0, c.mesh.get_faces().size() if c is MeshInstance3D else 0])); await shot("d_py2")
func p_oven() -> void:
	await _start("madurai", 13.0); main.life.go_in({"t": "food", "n": "", "p": [main.player.global_position.x, main.player.global_position.y, main.player.global_position.z], "yaw": 0.0}); await _w(1.0); var o: Vector3 = main.life.room.position
	_look(o + Vector3(-0.6, 1.6, 0.4), o + Vector3(-3.4, 1.0, -3.6), 62); await _w(0.6); await shot("d_ov1"); _look(o + Vector3(-2.2, 1.4, -2.5), o + Vector3(-3.7, 1.1, -3.5), 60); await _w(0.4); await shot("d_ov2")
func p_tinroof() -> void:
	await _start("nagercoil", 10.0); var W := World.P; var best := Vector3.INF; var bd := INF; var c: Vector3 = main.player.global_position
	for q in W.bi.size() / 6:
		if W.bi[q * 6 + 3] != 2: continue
		var v: Vector2 = W.bv[W.bi[q * 6]]; var p := Vector3(v.x, W.bf[q * 4 + 2], v.y); var dd := p.distance_to(c); if dd < bd and dd > 60: bd = dd; best = p
	var e: Array = W.nearest(best, 9, 3); var r: Array = W.along(e[0], e[1]); var t: Vector3 = r[1]; print("EDGE ", e, " cls ", W.ecls(e[0]), " w ", W.ewidth(e[0]), " at ", best, " road ", r[0], " ground ", W.height(r[0].x, r[0].z)); main.player.teleport(r[0] + Vector3.UP * 0.5, 0); await _w(5.0)
	for k in 5: var q: Vector3 = r[0] + t * k * 2.0; var h := get_viewport().world_3d.direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(q + Vector3.UP * 5, q - Vector3.UP * 5, 1)); print("G ", q, " hit ", h.get("position"), " land ", W.land_at(q.x, q.z), " H ", W.height(q.x, q.z), " on ", W.on_road(q, 0))
	var b: Vector3 = best + (r[0] - best) * Vector3(1, 0, 1) * 0.5; _look(b + Vector3(6, 8, 6), best + Vector3.UP * 2, 60); await _w(0.8); await shot("d_tr1"); _look(r[0] - t * 9 + Vector3.UP * 1.8, r[0] + t * 9, 65); await _w(0.5); await shot("d_tr2")
func p_farstreet() -> void:
	await _start("nagercoil", 10.0); var c: Vector3 = main.player.global_position; _look(Vector3(442, 62, 979) + Vector3(60, 20, 60), Vector3(442, 22, 979), 60); main.player.teleport(Vector3(-600, 40, -600), 0); await _w(4.0); await shot("d_fs1"); _look(c + Vector3(0, 90, 0), c + Vector3(260, 0, 200), 60); await _w(0.6); await shot("d_fs2")
func p_express() -> void:
	await _start("chennai", 10.0); var J: Journey = main.journey; var E := J.express; J._begin("express", "Madurai", 500, 999.0, "EX", true, func(): pass); E.auto = false; await _w(0.5); var i := 0
	for q in [[420, "seat"], [560, "window"], [640, "front"], [1120, "side"], [1400, "window"], [1160, "above"], [1750, "above"], [2260, "far"], [2290, "window"], [2900, "side"], [2960, "window"], [3560, "above"]]:
		E.s = float(q[0]); E.view = q[1]; E._cut = true; E.speed = 1.0; E._place(0.0); await _w(0.25 if i else 9.0); i += 1; await shot("d_ex%d" % i)
func p_exseat() -> void:
	await _start("chennai", 10.0); var J: Journey = main.journey; var E := J.express; J._begin("express", "Madurai", 500, 999.0, "EX", true, func(): pass); E.auto = false; await _w(9.0); var i := 0
	for q in [[420, "seat"], [470, "window"], [1400, "window"], [1450, "above"]]: E.s = float(q[0]); E.view = q[1]; E._cut = true; E.speed = 1.0; E._place(0.0); await _w(0.25); i += 1; await shot("d_es%d" % i)
	E.view = "seat"; await _w(0.3); J.set_physics_process(false); var P: Player = main.player; var g := E.seat().origin; print("SIT ", P.rig.sit, " ", P.rig.position, " glob ", P.rig.global_position - g, " proc ", P.is_physics_processing(), " aside ", P.rig._asw, " phys ", P.rig.physics_interpolation_mode); E._lens.look_at_from_position(g + Vector3(1.5, 1.3, 1.9), g + Vector3(0, 0.6, 0.2), Vector3.UP); await _w(0.3); await shot("d_es5")
func _lm(id: String, n: int, off: Vector3, aim: float, fov: float, name_: String) -> void:
	var l: Dictionary = World.P.head.landmarks[n]; var p := Vector3(l.p[0], l.p[1], l.p[2]); var e := p + off; e.y = maxf(e.y, World.ground(e) + 1.7); main.player.global_position = Vector3(e.x, World.ground(e) + 0.2, e.z); await _w(2.5); _look(e, p + Vector3(0, aim, 0), fov); await _w(0.8); print("LM ", id, " ", l.name, " ", p, " eye ", e); await shot(name_)
func p_np1() -> void:
	await _start("chennai_omr", 10.0); var c := Vector3(World.P.head.spawn[0], World.P.head.spawn[1], World.P.head.spawn[2]); _look(c + Vector3(0, 4, 0), c + Vector3(40, 9, 30), 62); await _w(1.0); await shot("d_np1"); var t := World.P.from_latlon(Vector2(12.98959, 80.24960))
	var e := c; var best := 0; for q in World.P.bi.size() / 6: if World.P.bi[q * 6 + 3] == 8: best += 1
	print("TOWERS ", best); e = Vector3(t.x, 0, t.z); main.player.global_position = Vector3(e.x, World.ground(e) + 0.3, e.z); await _w(3.0); _look(e + Vector3(-60, 55, 130), e + Vector3(60, 5, -60), 62); await _w(1.0); await shot("d_np2")
	await _start("gurugram", 17.0); e = Vector3(World.P.head.spawn[0], World.P.head.spawn[1], World.P.head.spawn[2]); _look(e + Vector3(0, 30, 0), e + Vector3(100, 20, 60), 62); await _w(1.0); await shot("d_np3"); await _start("gurugram", 3.5); _look(e + Vector3(0, 30, 0), e + Vector3(100, 20, 60), 62); await _w(1.5); await shot("d_np4")
func p_np2() -> void:
	await _start("amritsar", 10.0); await _lm("amritsar", 0, Vector3(-62, 9, 46), 7, 52, "d_np5"); await _start("konark", 9.0); await _lm("konark", 0, Vector3(62, 10, 46), 12, 58, "d_np6"); await _start("kolkata", 10.0); await _lm("kolkata", 0, Vector3(-60, 14, 330), 28, 66, "d_np7"); await _start("khajuraho", 10.0); await _lm("khajuraho", 0, Vector3(54, 6, 34), 12, 56, "d_np8")
func p_np3() -> void:
	await _start("jaisalmer", 10.0); await _lm("jaisalmer", 0, Vector3(60, 32, 330), 8, 60, "d_np9"); await _start("jodhpur", 10.0); await _lm("jodhpur", 1, Vector3(200, -20, 190), 12, 56, "d_np10"); await _start("udaipur", 10.0); await _lm("udaipur", 0, Vector3(-230, 16, 60), 6, 60, "d_np11"); await _start("leh", 10.0); await _lm("leh", 0, Vector3(40, -14, 130), 14, 58, "d_np12")
func p_np4() -> void:
	await _start("chennai_central", 10.0); await _lm("central", 0, Vector3(40, 4, 62), 16, 62, "d_np13"); await _start("hyderabad_hitec", 10.0); await _lm("hitec", 0, Vector3(80, 30, 220), 22, 62, "d_np14"); await _start("puri", 10.0); await _lm("puri", 0, Vector3(110, 14, 60), 24, 60, "d_np15"); await _start("chennai_anna", 10.0); await _lm("anna", 0, Vector3(26, 3, 48), 15, 60, "d_np16")
func p_np5() -> void:
	await _start("jaisalmer", 10.0); await _lm("jaisalmer", 0, Vector3(60, 32, 330), 8, 60, "d_np9"); await _start("jodhpur", 10.0); await _lm("jodhpur", 1, Vector3(200, 14, 290), 12, 56, "d_np10"); await _start("kolkata", 10.0); await _lm("kolkata", 0, Vector3(-60, 14, 330), 28, 66, "d_np7"); await _start("chennai_omr", 10.0); var c := Vector3(World.P.head.spawn[0], World.P.head.spawn[1], World.P.head.spawn[2]); _look(c + Vector3(0, 4, 0), c + Vector3(40, 9, 30), 62); await _w(1.0); await shot("d_np1"); var t := World.P.from_latlon(Vector2(12.98959, 80.24960)); var e := Vector3(t.x, 0, t.z); main.player.global_position = Vector3(e.x, World.ground(e) + 0.3, e.z); await _w(3.0); _look(e + Vector3(-60, 55, 130), e + Vector3(60, 5, -60), 62); await _w(1.0); await shot("d_np2")
func p_np6() -> void:
	await _start("kolkata", 10.0); await _lm("kolkata", 0, Vector3(-60, 14, 330), 28, 66, "d_np7"); await _start("chennai_omr", 10.0); var c := Vector3(World.P.head.spawn[0], World.P.head.spawn[1], World.P.head.spawn[2]); _look(c + Vector3(0, 4, 0), c + Vector3(40, 9, 30), 62); await _w(1.0); await shot("d_np1"); var t := World.P.from_latlon(Vector2(12.98959, 80.24960)); var e := Vector3(t.x, 0, t.z); main.player.global_position = Vector3(e.x, World.ground(e) + 0.3, e.z); await _w(3.0); _look(e + Vector3(-60, 55, 130), e + Vector3(60, 5, -60), 62); await _w(1.0); await shot("d_np2")
func p_np7() -> void:
	await _start("chennai_omr", 10.0); var c := Vector3(World.P.head.spawn[0], World.P.head.spawn[1], World.P.head.spawn[2]); _look(c + Vector3(0, 4, 0), c + Vector3(40, 9, 30), 62); await _w(1.0); await shot("d_np1"); var t := World.P.from_latlon(Vector2(12.98959, 80.24960)); var e := Vector3(t.x, 0, t.z); main.player.global_position = Vector3(e.x, World.ground(e) + 0.3, e.z); await _w(3.0); _look(e + Vector3(-60, 55, 130), e + Vector3(60, 5, -60), 62); await _w(1.0); await shot("d_np2")
	await _start("chennai_tnagar", 17.0); c = Vector3(World.P.head.spawn[0], World.P.head.spawn[1], World.P.head.spawn[2]); _look(c + Vector3(0, 6, 0), c + Vector3(40, 6, 30), 62); await _w(1.0); await shot("d_np3")
func p_campus() -> void:
	await _start("chennai", 10.0); var C: Node3D = main.fair.site("campus").get_node("campus"); print("CAMPUS r ", C.s.r, " X ", C.X, " Zf ", C.Zf); var g := func(x: float, z: float, u: float) -> Vector3: return C.to_global(Vector3(x, C._y(x, z) + u, z))
	main.player.teleport(g.call(-3.0, C.Zf + 5.0, 0.3), 0.0); await _w(5.0); _look(g.call(-7.0, C.Zf + 12.0, 2.6), g.call(0.5, 0.0, 4.0), 62); await _w(1.0); await shot("d_cp1")
	_look(g.call(C.X * 0.55, C.Zf - 1.6, 2.2), g.call(-2.0, C.Zb + 8.4, 3.4), 64); await _w(0.5); await shot("d_cp2"); _look(C._jeep.to_global(Vector3(-3.4, 1.9, 6.0)), C._jeep.to_global(Vector3(0.3, 1.0, -2.5)), 58); await _w(0.1); await shot("d_cp3")
	_look(g.call(-C.X * 0.2, C.Zb + 7.2, 2.6), g.call(-C.X, C.Zb + 7.0, 1.6), 66); await _w(0.5); await shot("d_cp4"); _look(g.call(-C.X - 8.0, C.Zf + 26.0, 24.0), g.call(0.0, 0.0, 2.0), 55); await _w(0.8); await shot("d_cp5"); _look(g.call(-8.4, C.Zf + 3.2, 1.7), g.call(-5.6, C.Zf, 1.2), 55); await _w(0.3); await shot("d_cp6")
func p_lux1() -> void: await _lux("chennai_anna", ["lux_water", "lux_curve", "lux_court"])
func _lux(town_: String, L: Array) -> void:
	await _start(town_, 10.0)
	for k: String in L:
		var st: Fair.Site = main.fair.site(k); if st == null: print("no ", k); continue
		var h: Node3D = st.get_node(k); var g := func(x: float, y: float, z: float) -> Vector3: return h.to_global(Vector3(x, h._g + y, z))
		main.player.teleport(h.to_global(h.door + Vector3(0, h._g + 0.2, 1.2)), 0.0); await _w(5.0); main.hud.visible = false; main.player.visible = false; var n: String = k.substr(4)
		_look(g.call(3.0, 4.2, 25.0), g.call(-0.5, 3.6, 0.0), 58); await _w(0.8); await shot("d_lx_" + n + "1"); _look(g.call(-19.0, 8.0, 20.0), g.call(-1.0, 3.4, -2.0), 55); await _w(0.5); await shot("d_lx_" + n + "2")
		_look(g.call(1.6, 3.1 if k == "lux_water" else 2.2, -3.0 if k != "lux_court" else -5.4), g.call(-8.0, 2.4 if k == "lux_water" else 1.4, -9.0), 72); await _w(0.5); await shot("d_lx_" + n + "3"); _look(g.call(3.2, 3.6, 9.8), g.call(-7.0, 1.6, 1.5), 62); await _w(0.5); await shot("d_lx_" + n + "4")
func p_lux2() -> void:
	await _start("chennai_anna", 3.0)
	for k: String in ["lux_water", "lux_curve", "lux_court"]:
		var st: Fair.Site = main.fair.site(k); if st == null: continue
		var h: Node3D = st.get_node(k); main.player.teleport(h.to_global(h.door + Vector3(0, h._g + 0.2, 1.2)), 0.0); await _w(6.0); main.hud.visible = false; main.player.visible = false; _look(h.to_global(Vector3(2.0, h._g + 3.2, 23.0)), h.to_global(Vector3(-0.5, h._g + 3.4, 0.0)), 58); await _w(0.8); await shot("d_lxn_" + k.substr(4))
func p_trials() -> void:
	await _start("nagercoil", 9.0); var T: Node3D = main.fair.site("mist").get_node("trials"); var g := func(x: float, y: float, z: float) -> Vector3: return T.to_global(Vector3(x, T.g0 + y, z))
	main.player.teleport(g.call(2.0, 0.2, 6.5), 0.0); await _w(5.0); _look(g.call(5.5, 2.4, 13.0), g.call(-0.5, 1.6, -3.0), 60); await _w(0.8); await shot("d_tr1"); T.stones(); _look(g.call(0.0, 3.4, 6.5), g.call(0.0, 0.2, -3.0), 62); await _w(1.0); await shot("d_tr2"); T._end()
	for k in ["rings", "horse", "stones"]: T.book()[k] = 1.0
	T._lights(); _look(g.call(5.5, 2.4, 13.0), g.call(-0.5, 1.6, -3.0), 60); await _w(0.6); await shot("d_tr3"); T.rings(); main.cam.cam.current = true; await _w(3.6); await shot("d_tr4"); main.sky_dive.stop(); T.hurdles(); GameInput.virtual = {"forward": 1.0, "sprint": 1.0}; await _w(5.3); GameInput.virtual["jump!"] = 1.0; await _w(0.25); await shot("d_tr5"); GameInput.virtual = {}
func p_drone() -> void:
	await _start("madurai", 9.0); for i in 3: main.pets.add_stray(["goat", "dog", "cow"][i], main.player.global_position + Vector3(4 + i * 3, 0, 6 + i * 4))
	main.birds.toggle(); main.cam.yaw = atan2(7.0, 10.0) + PI; await _w(0.8); main.birds.heat = true; main.birds._warm(true); await _w(0.9); await shot("d_dr1"); main.birds.down(); main.drone.toggle(); main.drone.body.global_position += Vector3.UP * 42.0; main.drone._tilt = -0.5; await _w(1.0); await shot("d_dr2"); main.drone.land(); main.menu.show_loading(true, Place.index()["madurai"]); await _w(0.5); await shot("d_dr3")
func p_tidy() -> void:
	await _start("chennai", 10.0); var c := Vector3(World.P.head.spawn[0], World.P.head.spawn[1], World.P.head.spawn[2]); _look(c + Vector3(-6, 3, -6), c + Vector3(30, 3, 30), 62); await _w(1.0); await shot("d_ty1"); await _start("coimbatore", 10.0); c = Vector3(World.P.head.spawn[0], World.P.head.spawn[1], World.P.head.spawn[2]); _look(c + Vector3(-4, 14, -4), c + Vector3(50, 0, 50), 62); await _w(1.0); await shot("d_ty2")
func p_trials2() -> void:
	await _start("nagercoil", 9.0); var T: Node3D = main.fair.site("mist").get_node("trials"); main.player.teleport(T.to_global(Vector3(2.0, T.g0 + 0.2, 6.5)), 0.0); await _w(5.0); main.cam.cam.current = true; main.hud.visible = true
	T.rings(); await _w(1.6); await shot("d_tr4"); await _w(2.2); await shot("d_tr5"); main.sky_dive.stop(); T._end(); T.hurdles(); GameInput.virtual = {"forward": 1.0, "sprint": 1.0}
	for i in 2: await _w(5.3 if i == 0 else 2.4); GameInput.virtual["jump!"] = 1.0; await _w(0.28); await shot("d_tr%d" % (6 + i))
	GameInput.virtual = {}
func p_hurdle() -> void:
	await _start("nagercoil", 9.0); var T: Node3D = main.fair.site("mist").get_node("trials"); main.player.teleport(T.to_global(Vector3(2.0, T.g0 + 0.2, 6.5)), 0.0); await _w(4.0); main.cam.cam.current = true; main.hud.visible = true; T.hurdles(); await _w(1.0); await shot("d_hu1")
	var h: Node3D = T._list[0][0]; var z := h.global_basis.z; T._t = 1.0; T.horse.speed = 0.0; T.horse.global_transform = Transform3D(h.global_basis, h.global_position - z * 9.0 + Vector3.UP * 0.3); T.horse.reset_physics_interpolation(); T._last = T.horse.global_position; main.cam.yaw = atan2(z.x, z.z) + PI; main.cam.snap()
	GameInput.virtual = {"forward": 1.0, "sprint": 1.0}; await _w(0.5); await shot("d_hu2"); for i in 400: await get_tree().physics_frame; if h.to_local(T.horse.global_position).z > -2.2: break
	GameInput.virtual["jump!"] = 1.0; await _w(0.3); _look(h.to_global(Vector3(4.5, 1.6, 1.0)), h.to_global(Vector3(0, 1.2, 0)), 60); await shot("d_hu3"); GameInput.virtual = {}; print("HURDLE ", T._i, " ", T._miss)
func p_haze() -> void:
	await _start("madurai", 1.05); main.sky.running = false; var F: Array = World.P.head.facilities.filter(func(f): return f.t == "bus" and f.has("bays")); var q: Array = F[0].bays; var o := Vector3(q[1], q[2], q[3]); var fw := Vector3(sin(q[4]), 0, cos(q[4])); main.cam.cam.current = true
	var e := World.P.nearest(main.spawn_point(), 8, 3); var c: Array = World.P.along(e[0], e[1]); var a := DayNight.sun_angle(1.05); var sd := Vector3(cos(a), 0, 0.42).normalized(); var d: Vector3 = c[1] if (c[1] as Vector3).dot(sd) > 0 else -c[1]; _look(c[0] + Vector3.UP * 2.0 - d * 6.0, c[0] + Vector3.UP * 3.0 + d * 30.0, 62); await _w(1.0); await shot("d_hz1")
	GameState.hour = 10.0; main.sky.update(); main.cam.cam.current = true; main.life.go_in(main.life.homes()[0]); await _w(0.9); await shot("d_hz3"); await _w(2.0); main.life.go_out(); await _w(0.75); await shot("d_hz4"); await _w(3.0); await shot("d_hz5")
func p_flex() -> void:
	await _start("coimbatore", 10.0); var b := Vector3(345.6, 412.3, 950.8); main.player.teleport(Vector3(b.x + 8.0, World.ground(b + Vector3(8, 0, 0)) + 0.3, b.z), 0.0); Settings.v.npcs = 1; var l: Label3D = null
	for i in 150: await get_tree().process_frame; for k in main.stands.crowds.values(): if is_instance_valid(k): for n in k.get_children(): if n is Label3D: l = n
	print("FLEX ", l); if l: _look(l.to_global(Vector3(1.5, -1.0, 7.0)), l.to_global(Vector3(0, -1.2, 0)), 60); for i in 6: await get_tree().process_frame
	await shot("d_hz2")

func p_rock() -> void:
	await _start("nagercoil", 8.0); var h := RockHill.here(main); print("ROCK ", h, " ", h.global_position if h else Vector3.ZERO, " houses ", h.houses.size() if h else 0); if h == null: return
	var c := h.global_position; var f := h.global_basis.z; var sd := h.global_basis.x; main.player.teleport(h.to_global(RockHill.spot(0.0, -3.0) + Vector3.UP * (h.g0 + 0.5)), h.rotation.y + PI); await _w(5.0)
	_look(c + f * 42.0 + sd * 14.0 + Vector3.UP * 7.0, c + Vector3.UP * 5.0, 50); await _w(1.0); await shot("d_rk1")
	_look(c - f * 30.0 - sd * 22.0 + Vector3.UP * 14.0, c + Vector3.UP * 5.0, 55); await _w(0.6); await shot("d_rk2")
	main.player.teleport(h.to_global(RockHill.spot(2.6, 0.8) + Vector3.UP * (h.g0 + 0.4)), h.rotation.y + 2.6 + PI / 2); main.cam.yaw = h.rotation.y + 2.6 + PI / 2 + PI; main.cam.cam.current = true; await _w(1.5); await shot("d_rk3")
	_look(h.to_global(RockHill.spot(TAU * 2 - 1.0, -3.4) + Vector3.UP * (h.g0 + 3.0)), c + Vector3.UP * 11.5, 70); await _w(0.6); await shot("d_rk4")
	GameState.hour = 2.4; main.sky.update(); _look(c + f * 42.0 + sd * 14.0 + Vector3.UP * 7.0, c + Vector3.UP * 5.0, 50); await _w(1.5); await shot("d_rk5")

func p_clear() -> void:
	await _start("nagercoil", 11.0); var P: Player = main.player; var c: Vector3 = main.spawn_point(); var W := World.P; var e := W.nearest(c, 8, 3); var g: Array = W.along(e[0], e[1]); var d: Vector3 = g[1]; var n := d.cross(Vector3.UP).normalized(); P.teleport(g[0] + Vector3.UP * 0.3, atan2(d.x, d.z)); main.cam.cam.current = true; await _w(3.0)
	var L := []
	for i in 5:
		var r := CharacterRig.make(["man_shirt", "woman_sari", "man_formal", "woman_kurta", "man_veshti"][i], {"n": i}); main.add_child(r); r.global_position = P.global_position + n * (i - 2) * 0.85 + d * 1.0; r.rotation.y = atan2(d.x, d.z); L.append(r)
	P.teleport(P.global_position - d * 1.5, atan2(d.x, d.z)); await _w(1.0); _look(P.global_position + d * 5.0 + Vector3.UP * 1.55, P.global_position + Vector3.UP * 1.35, 45); await _w(1.0); await shot("d_fc1")
	for r in L: r.queue_free()
	_look(P.global_position + d * 1.3 + n * 0.25 + Vector3.UP * 1.62, P.global_position + Vector3.UP * 1.55, 40); await _w(1.0); await shot("d_fc2")
	_look(P.global_position + d * 3.0 + n * 0.8 + Vector3.UP * 1.62, P.global_position + Vector3.UP * 1.2, 55); await _w(0.5); await shot("d_fc3")
	P.teleport(P.global_position, atan2(-d.x, -d.z)); await _w(1.0); _look(P.global_position - d * 1.3 + Vector3.UP * 1.62, P.global_position + Vector3.UP * 1.55, 40); await _w(1.0); await shot("d_fc4")

func p_cave() -> void:
	await _start("chennai", 9.0); var h := CaveTemple.here(main); print("CAVE ", h, " ", h.global_position if h else Vector3.ZERO)
	if h == null: return
	var at := func(x: float, y: float, z: float) -> Vector3: return h.to_global(Vector3(x, h.g0 + y, z))
	main.player.teleport(at.call(-1.0, 0.6, 9.0), h.rotation.y + PI); await _w(5.0)
	_look(at.call(5.0, 2.2, 21.0), at.call(0.0, 2.6, 0.0), 55); await _w(1.0); await shot("d_cv1")
	_look(at.call(-2.0, 2.0, 8.6), at.call(0.4, 1.9, 0.0), 65); await _w(0.5); await shot("d_cv2")
	main.player.teleport(at.call(0.0, 0.8, 0.6), h.rotation.y + PI); h.light(); await _w(3.2); _look(at.call(-1.6, 2.1, 1.9), at.call(1.6, 1.5, -1.8), 70); await _w(0.4); await shot("d_cv3")
	_look(at.call(9.5, 1.9, 12.0), at.call(4.6, 1.0, 6.5), 55); await _w(0.5); await shot("d_cv4"); _look(at.call(-16.0, 7.0, -17.0), at.call(0.0, 2.0, 0.0), 55); await _w(0.5); await shot("d_cv5")

func p_posts() -> void:
	await _start("chennai", 12.4); var W := World.P; var c: Vector3 = main.spawn_point(); var best := 1e9; var at := Vector3.ZERO
	for m in get_tree().root.find_children("*", "MultiMeshInstance3D", true, false): if m.get_meta("tree", "") == "bollard": for t in m.get_meta("at"): var q: Vector3 = m.to_global(t); if q.distance_to(c) < best: best = q.distance_to(c); at = q
	if best > 1e8: return
	print("POSTS ", best, " ", at); var e := W.nearest(at, 9, 3); var g: Array = W.along(e[0], e[1]); main.player.teleport(g[0] + g[1] * 6.0 + Vector3.UP * 0.3, atan2(g[1].x, g[1].z)); for n in main.traffic.people: if n.brain.id % 2 and n.rig._held_n == "": n.rig.hold("umbrella")
	await _w(2.0); var f: Vector3 = ((at - g[0]) * Vector3(1, 0, 1)).normalized(); _look(at - f * 2.5 - g[1] * 3.5 + Vector3.UP * 1.5, at + g[1] * 2.0 + Vector3.UP * 0.5, 60); await _w(0.8); await shot("d_po1")

func p_reel() -> void:
	await _start("nagercoil", 1.1); main.cam.cam.current = true; var R: Reel = main.reel; var P: Player = main.player; var W := World.P; var c: Vector3 = main.spawn_point(); var i := 0; R.toggle()
	for k in ["leaves", "trunk"]:
		if k in ["leaves", "trunk"]:
			var best := 1e9; var at := Vector3.ZERO; for t in range(0, W.trees.size(), 5): var q := Vector3(W.trees[t], W.trees[t + 1], W.trees[t + 2]); if W.trees[t + 4] > 0.0 and (int(W.trees[t + 3]) == 2) == (k == "leaves") and int(W.trees[t + 3]) < 5 and q.distance_to(c) < best and Nav.at(W, q + Vector3(11, 0, 0)) < 0: best = q.distance_to(c); at = q
			P.teleport(Vector3(at.x + 11.0, World.ground(at + Vector3(11, 0, 0)) + 0.3, at.z), -PI / 2); await _w(2.0)
		elif P.vehicle == null:
			var e := W.nearest(c, 8, 3); var g: Array = W.along(e[0], e[1]); var v := Vehicle.make("bike", Transform3D(Basis(Vector3.UP, atan2(g[1].x, g[1].z)), g[0] + Vector3.UP * 0.4)); main.add_child(v); main.vehicles.append(v); await _w(0.3); P.enter_vehicle(v); await _w(0.6); GameInput.virtual = {"forward": 0.3}; await _w(1.0)
		R._side = 1.0; if not R._try(k): R._side = -1.0; if not R._try(k): print("REEL none ", k, " ", R._p, " ", World.surface(R._p, 1.5, 14.0), " ", R.target(), " ", R._tree(R.target(), k == "leaves")); continue
		R.kind = k; R._t = 0.0; R._left = 99.0; R.blind = -99.0; await _w(0.8); i += 1; await shot("d_re%d" % i); print("REEL ", i, " ", k)

func p_banana() -> void:
	await _start("villukuri", 9.0); var best := 1e9; var at := Transform3D(); var n := 0
	for m in get_tree().root.find_children("*", "MultiMeshInstance3D", true, false):
		if m.get_meta("tree", "") != "banana": continue
		for i in m.multimesh.instance_count: var x: Transform3D = m.global_transform * m.multimesh.get_instance_transform(i); n += 1; var d: float = x.origin.distance_to(main.player.global_position); if d < best: best = d; at = x
	print("BANANA ", n, " ", best); if n == 0: return
	_look(at.origin + Vector3(4.2, 1.7, 2.4), at.origin + Vector3.UP * 1.6, 55); await _w(0.5); await shot("d_bn1"); _look(at.origin + Vector3(-9, 2.2, 9), at.origin + Vector3.UP * 1.5, 50); await _w(0.5); await shot("d_bn2")
func p_gate() -> void:
	await _start("nagercoil", 10.0); var t := 0.0; while main.gates._scan.size() > 0 and t < 40.0: await _w(0.5); t += 0.5
	if RailGate.all.is_empty(): print("NOTE no gate"); return
	var g: Dictionary = RailGate.all[0]; var side: Vector3 = g.dir.cross(Vector3.UP); main.player.teleport(World.P.roadside(g.p + g.dir * 20.0) + Vector3.UP * 0.4, 0.0); await _w(2.5); await _look(g.p + g.dir * 17.0 + side * 1.5 + Vector3.UP * 2.4, g.p + Vector3.UP * 1.3, 60.0); await shot("d_gate1")
	var T := Train.make(g.on[0][0], "rail", 1); T.s = maxf(1.0, g.on[0][1] - 110.0); T.speed = 9.0; main.hubs._root.add_child(T); await _w(5.0); await _look(g.p + g.dir * 15.0 - side * 5.0 + Vector3.UP * 3.0, g.p + Vector3.UP * 1.5, 65.0); await shot("d_gate2")
func p_makers() -> void:
	await _start("chennai", 10.0); Settings.v.traffic = 0; Settings.v.npcs = 0; var P := World.P; var at: Vector3 = main.player.global_position; var e: Array = P.nearest(at, 7, 2); var a := P.along(e[0], P.elen[e[0]] * 0.5); var side: Vector3 = a[1].cross(Vector3.UP).normalized()
	var L := [["hoshi_city", Color(0.75, 0.76, 0.78)], ["haneul_creta-vana", Color(0.10, 0.20, 0.42)], ["bergfalk_320", Color(0.06, 0.06, 0.07)], ["thalaivar_nexa-puyal", Color(0.10, 0.42, 0.44)], ["royal_crest_phantasm", Color(0.05, 0.06, 0.16)], ["furioso_huracane", Color(0.85, 0.42, 0.02)], ["maveeran_thaar", Color(0.55, 0.05, 0.05)], ["sternau_g_eckig", Color(0.10, 0.11, 0.11)]]
	for k in 2:
		var all := []; for i in 4:
			var q: Array = L[k * 4 + i]; var kind: String = Motors.CAT[q[0]][2]; var m := Vehicle.model(kind, q[1], false); Makers.wear(m, q[0]); main.add_child(m); all.append(m); m.global_position = a[0] + side * (i - 1.5) * 2.5 + a[1] * (i % 2) * 0.6; m.global_position.y = World.ground(m.global_position + Vector3.UP * 2) + 0.03; m.rotation.y = atan2(a[1].x, a[1].z) + 0.25
		await _look(a[0] + a[1] * 7.2 + side * 1.6 + Vector3.UP * 1.9, a[0] + Vector3.UP * 0.6, 52.0); await shot("d_makers%d" % (k + 1)); for m in all: m.queue_free()
func p_sky() -> void:
	for id in ["mumbai_bkc", "bengaluru"]:
		await _start(id, 17.0 if id == "bengaluru" else 10.5); var P := World.P; var best := [-1, 0.0]; var at: Vector3 = main.player.global_position
		for q in P.bi.size() / 6: if P.bf[q * 4 + 1] > 50.0: var v: Vector2 = P.bv[P.bi[q * 6]]; if v.length() < 700.0 and P.bf[q * 4 + 1] > best[1]: best = [q, P.bf[q * 4 + 1]]
		if best[0] < 0: print("NOTE none"); continue
		var v2: Vector2 = P.bv[P.bi[best[0] * 6]]; var road: Vector3 = P.roadside(Vector3(v2.x, 0, v2.y)); main.player.teleport(road + Vector3.UP * 0.4, 0.0); await _w(6.0); var e: Array = P.nearest(road, 9, 3); var a: Array = P.along(e[0], e[1]); var d: Vector3 = a[1]
		await _look(a[0] - d * 12.0 + Vector3.UP * 2.2, a[0] + d * 40.0 + Vector3.UP * 16.0, 68.0); await shot("d_sky_%s1" % id.left(3)); await _look(a[0] + Vector3(40, 75, 60), a[0] + d * 120.0 + Vector3.UP * 20.0, 62.0); await shot("d_sky_%s2" % id.left(3)); print("NOTE ", at)
func p_page() -> void:
	await _start("nagercoil", 10.0); main.pause(); await _w(1.5); await shot("d_page1"); main.resume() if main.has_method("resume") else null
	for c in main.find_children("*", "", true, false): if c.get_script() and String(c.get_script().resource_path).ends_with("opening.gd"): print("NOTE opening ", c.get_path())
func p_credits() -> void:
	await _start("nagercoil", 10.0); main.show_film(); await _w(3.0); var o: Opening = main.opening; o.set_process(false); var i := 0
	for t in [11.9, 15.1, 18.3, 21.5, 31.0]:
		i += 1; for k in 40: o.t = t - 0.8 + k * 0.02; o._step(0.02)
		await _w(0.6); await shot("d_cred%d" % i)
## Faces at 6, 14 and 24 metres, and the dummies of a clothes shop.
func p_afar() -> void:
	await _start("nagercoil", 11.0); var P: Player = main.player; var f := Vector3(sin(P.heading), 0, cos(P.heading)); var x := Vector3(f.z, 0, -f.x); var o: Vector3 = P.global_position; P.teleport(o - f * 6.0, P.heading); var i := 0
	for d in [5.0, 13.0, 23.0]:
		for k in 3: var q: Vector3 = o + f * d + x * (k - 1) * (0.7 + d * 0.07); q.y = World.ground(q) + 0.05; var c := CharacterRig.make(["man_shirt", "woman_sari", "man_lungi"][k], {"n": i + 3}); main.add_child(c); c.global_position = q; c.rotation.y = P.heading + PI; i += 1
	await _w(3.0)
	for d in [5.0, 13.0, 23.0]: var q: Vector3 = o + f * d; q.y = World.ground(q); await _look(o + Vector3.UP * 1.7, q + Vector3.UP * 1.4, 50.0 / (d / 5.0)); await shot("d_afar%d" % int(d))
func p_hall() -> void:
	await _start("nagercoil", 16.6); Settings.v.npcs = 24; var i := 0; var H: Hubs = main.hubs; for q in H.stations: print("NOTE ", q.p, " ", q.len, " ", q.big)
	for q in H.stations:
		if not q.big or i > 0: continue
		i += 1; main.player.teleport(q.p + Vector3.UP * 0.3, 0.0); await _w(9.0); var c: StationHall = q.crowd[0]; await _look(c._at(-12.0, -0.4) + Vector3.UP * 1.9, c._at(25.0, -1.0) + Vector3.UP * 1.9, 66.0); await shot("d_hall1"); await _look(c._at(-40.0, -9.0) + Vector3.UP * 5.0, c._at(10.0, 0.0) + Vector3.UP * 3.0, 66.0); await shot("d_hall2")
## What the towers cost: triangles and draw calls in one street, with them and without (--nosky).
func p_cost() -> void:
	if "--nosky" in OS.get_cmdline_user_args(): Skyline.off = true
	await _start("chennai_anna", 10.0); await _w(12.0); var P: Player = main.player; var o: Vector3 = P.global_position
	for i in 4:
		await _look(o + Vector3.UP * 2.0, o + Vector3(sin(i * PI / 2), 0, cos(i * PI / 2)) * 30.0 + Vector3.UP * 4.0, 65.0); await _w(1.5)
		print("NOTE cost off=", Skyline.off, " view ", i, " triangles ", Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME), " draws ", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), " MB ", snappedf(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1e6, 1))
## Bengaluru as a big city: the widest road under the metro line, from above and from the seat.
func p_blr() -> void:
	await _start("bengaluru", 16.5); Settings.v.npcs = 24; Settings.v.traffic = 30; var P := World.P; print("NOTE land ", P.head.landmarks.map(func(l): return [l.type, l.get("name", l.get("n", "")), l.p])); print("NOTE fac ", P.head.facilities.map(func(f): return [f.t, f.n]).slice(0, 60))
	var best := [INF, Vector3.ZERO, Vector3.ZERO, 0]; for L in main.hubs.lines:
		if L.k != "metro": continue
		print("NOTE metro ", L.len, " halts ", L.halts.size()); var s := 60.0
		while s < L.len - 60.0:
			var q: Array = Hubs.at(L, s); var n: Array = P.nearest(q[0], 30, 3); s += 40.0; if n[0] < 0: continue
			var k: float = n[2] - P.ewidth(n[0]) * 2.0 + q[0].length() * 0.004; if k < best[0]: best = [k, q[0], q[1], n[0]]
	print("NOTE best ", best, " wide ", P.ewidth(best[3]) if best[0] < INF else 0.0); if best[0] == INF: return
	var e: Array = P.nearest(best[1], 30, 3); var a: Array = P.along(e[0], e[1]); var r: Vector3 = a[1].cross(Vector3.UP); main.player.teleport(a[0] - r * (P.ewidth(e[0]) / 2 + 1.5) + Vector3.UP * 0.4, 0.0); await _w(14.0)
	await _look(a[0] - a[1] * 30.0 - r * 3.0 + Vector3.UP * 2.4, a[0] + a[1] * 40.0 + Vector3.UP * 5.0, 66.0); await shot("d_blr1"); await _look(a[0] - a[1] * 60.0 + r * 45.0 + Vector3.UP * 42.0, a[0] + a[1] * 50.0, 58.0); await shot("d_blr2")
func p_stad() -> void:
	await _start("bengaluru", 15.5); Settings.v.npcs = 24; var C := Stadium.here(main); var P: Player = main.player; var g := func(v: Vector3) -> Vector3: return C.to_global(v + Vector3.UP * C.y0)
	P.teleport(g.call(Vector3(6, 0.4, C.out + 14.0)), C.global_rotation.y + PI); await _w(9.0)
	await _look(g.call(Vector3(12, 1.8, C.out + 34.0)), g.call(Vector3(0, 9, C.out)), 66.0); await shot("d_stad1")
	await _look(g.call(Vector3(70, 62, C.out + 62.0)), g.call(Vector3(0, 0, 0)), 62.0); await shot("d_stad2")
	C.book()["day"] = GameState.day; C._open(); C._sit(); await _w(4.0); C._cheer = 1.5; await _look(g.call(C.seat(TAU * 2.0 / 60.0, 8) - Vector3.UP * C.y0 + Vector3.UP * 1.9), g.call(Vector3(0, 4, -20)), 66.0); C._cheer = 1.5; await shot("d_stad3")
	await _look(g.call(Vector3(-6, 1.7, -15)), g.call(Vector3(0.5, 3.0, 10)), 60.0); await shot("d_stad4"); GameState.hour = 2.5; await _w(4.0); await _look(g.call(Stadium.way(2.2) * (C.out - 1.0) + Vector3.UP * 13.0), g.call(Vector3(0, 2, 0)), 70.0); await shot("d_stad5")
func p_crowd() -> void:
	await _start("bengaluru", 15.5); Settings.v.npcs = 24; var C := Stadium.here(main); var g := func(v: Vector3) -> Vector3: return C.to_global(v + Vector3.UP * C.y0)
	C.book()["day"] = GameState.day; C._open(); C._sit(); await _w(5.0); C._cheer = 1.4; var w := Stadium.way(0.9); await _look(g.call(w * (C.F - 1.0) + Vector3.UP * 2.0), g.call(w * (C.F + 9.0) + Vector3.UP * 4.0), 50.0); C._cheer = 1.4; await shot("d_crowd1"); C._cheer = 0.0; C._wave = -9.0; await _w(0.5); await shot("d_crowd2")
func p_bytrain() -> void:
	await _start("chennai", 17.2); Settings.v["rides"] = true; GameState.arrive = "rail"; main.life.arrive(); var C: TrainCome = main.tales.come; main.player.teleport(GameState.position, 0.0); await _w(6.0); C.start(); await _w(4.0); await shot("d_come1"); var t := 0
	C.T.s += C._left() - 62.0; C.T.speed = 9.5; await _w(1.5)
	await shot("d_come2"); C.T.s += C._left() - 3.0; C.T.speed = 2.0; while C.T.at_halt.is_empty() and t < 60: t += 1; await _w(0.25)
	await shot("d_come3"); main.tales.train.let_go(); await _w(1.5); await shot("d_come4")
func p_lane() -> void:
	await _start("chennai", 0.2); var B: Bazaar = main.fair.find_children("*", "Bazaar", true, false)[0] if main.fair.find_children("*", "Bazaar", true, false).size() > 0 else null
	if B == null: for s in main.fair.sites: for c in s.get_children(): if c is Bazaar: B = c
	main.player.teleport(B.to_global(Vector3(-0.6, 0, B.LONG / 2 - 5.0)) * Vector3(1, 0, 1) + Vector3.UP * (World.ground(B.to_global(Vector3(-0.6, 0, B.LONG / 2 - 5.0)) + Vector3.UP * 2.0) + 0.3), B.global_rotation.y + PI); await _w(4.0)
	for q in [[0.9, 0.0, "1"], [1.72, 0.0, "2"], [3.0, 1.0, "3"]]:
		GameState.hour = q[0]; main.weather.set_rain(q[1] > 0.5, true); main.sky._sky_h = -9; await _w(2.5); GameState.hour = q[0]; await _look(B.to_global(Vector3(0.3, B.main.fair._y(B.get_parent(), 0, 0) + 1.75, B.LONG / 2 - 2.0)), B.to_global(Vector3(-0.2, B.main.fair._y(B.get_parent(), 0, 0) + 1.9, -B.LONG / 2)), 62.0); await shot("d_lane" + q[2]); print("NOTE glow ", B._glow.map(func(l): return [l.visible, l.light_energy, l.global_position.distance_to(main.player.global_position)]), " cut ", main.fair.cut, " night ", World.night)
func p_rideapp() -> void:
	await _start("chennai", 16.5); Settings.v.npcs = 16; var K: Tasks = main.tasks; var e := World.P.nearest(main.spawn_point(), 5, 3); var a := World.P.along(e[0], e[1]); var v := Vehicle.make("auto", Transform3D(Basis(Vector3.UP, atan2(a[1].x, a[1].z)), a[0] + Vector3.UP * 0.3)); main.add_child(v); main.vehicles.append(v); main.player.enter_vehicle(v)
	K.toggle(); K._next = 99.0; await _w(2.0); await shot("d_ride1"); K._next = 0.0; var t := 0
	while main.ride_app.job().is_empty() and t < 60: t += 1; await _w(0.25)
	await _w(1.0); await shot("d_ride2"); var n: Npc = K._body(); v.global_position = n.global_position + Vector3(2.4, 0.3, 0); v.speed = 0.0; await _w(2.0); await shot("d_ride3")
	v.global_position = K.job.to + Vector3.UP * 0.3; v.speed = 0.0; await _w(1.5); await shot("d_ride4")
func p_cars() -> void:
	await _start("chennai", 16.0); var best := Vector3.ZERO; var P := World.P; var yaw := 0.0; var bw := 0.0      # the widest street near
	for i in P.elen.size(): if P.elen[i] > 40.0 and P.ewidth(i) > bw and not P.ebridge(i): var a := P.along(i, P.elen[i] / 2); if a[0].distance_to(main.spawn_point()) < 900.0: bw = P.ewidth(i); best = a[0]; yaw = atan2(a[1].x, a[1].z)
	main.player.teleport(best + Vector3(3, 0.5, 9), 0.0); await _w(7.0); var n := Basis(Vector3.UP, yaw).x; var k := 0
	for q in OS.get_environment("CARS").split(","):
		var v := Vehicle.make(q, Transform3D(Basis(Vector3.UP, yaw), best + Vector3.UP * 0.3), Color(0.10, 0.48, 0.50) if q != "lorry" else Color(0.9, 0.55, 0.12)); main.add_child(v); main.vehicles.append(v); await _w(1.5); var f: Vector3 = v.global_basis.z; var L: float = v.size.z; var h: float = v.size.y * 0.5
		if k == 0: main.player.enter_vehicle(v); await _w(1.0)
		for c in [[0.9, 0.75, "a"], [-0.9, 0.75, "b"], [0.05, 1.0, "c"]]: await _look(v.global_position + (f * c[0] + n * c[1]).normalized() * L * 1.02 + Vector3.UP * (h + 0.9), v.global_position + Vector3.UP * h, 52.0); await shot("d_cars%d%s" % [k, c[2]])
		if k == 0: main.player.leave_vehicle()
		k += 1; main.vehicles.erase(v); v.queue_free(); await _w(0.3)
func p_standeat() -> void:
	await _start("bengaluru", 11.0); var A := StandEat.here(main); main.player.teleport(A.to_global(Vector3(0, A.y + 0.2, 6.0)), 0.0); await _w(5.0)
	var g := func(x: float, y: float, z: float) -> Vector3: return A.to_global(Vector3(x, A.y + y, z))
	await _look(g.call(5.5, 2.1, 9.0), g.call(-0.3, 1.5, 0), 55.0); await shot("d_standeat1"); await _look(g.call(-2.9, 1.9, 3.0), g.call(1.2, 0.9, -1.2), 62.0); await shot("d_standeat2")
	main.sky.set_process(true); GameState.hour = 19.6; main.sky._sky_h = -9; await _w(2.0); await _look(g.call(-4.5, 1.7, 7.5), g.call(0.3, 1.5, 0), 55.0); await shot("d_standeat3")
func p_wide() -> void:
	for id in OS.get_environment("CITY").split(","):
		await _start(id, 16.5); var P := World.P; var o: Vector3 = main.spawn_point(); var w := []; var b := []
		for e in P.elen.size():
			var a := P.along(e, P.elen[e] / 2); var d: float = a[0].distance_to(o)
			if P.ebridge(e) and P.elen[e] > 60.0: b.append([a[0].y - P.height(a[0].x, a[0].z), e, d])
			if not P.ebridge(e) and P.elen[e] > 90.0 and d < 2500.0: w.append([P.ewidth(e), e, d])
		w.sort_custom(func(x, y): return x[0] > y[0]); b.sort_custom(func(x, y): return x[0] > y[0]); print("NOTE ", id, " widest ", w.slice(0, 4), " bridges ", b.size(), " highest ", b.slice(0, 5)); var k := 0
		for q in w.filter(func(z): return P.mid.has(z[1]) and P.mid[z[1]].size() > 12).slice(0, 2):
			var e: int = q[1]; var a := P.along(e, P.elen[e] * 0.35); var n: Vector3 = a[1].cross(Vector3.UP); main.player.teleport(a[0] + n * (P.ewidth(e) / 2 + 1.5) + Vector3.UP * 0.6, 0.0); await _w(7.0); k += 1
			if k < 3: await _look(a[0] - a[1] * 4.0 + Vector3.UP * 5.5, a[0] + a[1] * 40.0 + Vector3.UP * 1.0, 62.0)
			else: var g: Vector3 = a[0] + n * 32.0 - a[1] * 30.0; g.y = World.ground(g) + 3.0; await _look(g, a[0] + a[1] * 12.0, 62.0)
			await shot("d_wide_%s%d" % [id, k])
func p_searoad() -> void:
	await _start("mumbai", 18.2); var P := World.P; var r: Array = P.shore[447][0]; var s := 320.0; var a := P.along(447, s); var t: Vector3 = a[1]; var n: Vector3 = t.cross(Vector3.UP).normalized() * float(r[0]); var w := P.ewidth(447) / 2
	main.player.teleport(a[0] + n * (w + 5.0) + Vector3.UP * 0.8, 0.0); await _w(14.0); var o: Vector3 = a[0] + Vector3.UP * 0.2
	_look(o + n * (w + 4.5) + Vector3.UP * 2.0, o + n * (w + 11.0) + t * 16.0 + Vector3.UP * 0.4, 62); await _w(1.5); await shot("d_sea1")
	_look(o + n * (w + 6.0) + Vector3.UP * 2.4, o + n * (w + 2.0) - t * 30.0 + Vector3.UP * 1.5, 62); await _w(1.5); await shot("d_sea2")
	_look(o + n * (w + 30.0) + Vector3.UP * 6.0, o + t * 30.0 + Vector3.UP * 1.0, 62); await _w(1.5); await shot("d_sea3")
func p_oldterm() -> void:
	await _start("mumbai", 3.0 if OS.get_environment("N") != "" else 17.3); var P := World.P; var c := Vector3(670.7, P.height(658, -869), -869); main.player.teleport(Vector3(617, P.height(617, -850) + 0.6, -850), 0.0); await _w(14.0)
	_look(Vector3(604, c.y + 5.0, -838), c + Vector3(-6, 14, 4), 70); await _w(1.5); await shot("d_term1")
	_look(Vector3(636, c.y + 2.5, -868), c + Vector3(0, 15, 0), 75); await _w(1.5); await shot("d_term2")
	_look(Vector3(560, c.y + 45.0, -800), c, 60); await _w(1.5); await shot("d_term3"); _look(Vector3(648, c.y + 2.0, -872), c + Vector3(0, 5, 0), 75); await _w(1.0)
	GameState.hour = 3.0; await _w(3.0); _look(Vector3(604, c.y + 5.0, -850), c + Vector3(-6, 14, 0), 70); await _w(1.5); await shot("d_term4")
func p_again() -> void:
	await _start("nagercoil", 11.0); var A: Again = main.again; var R: Array = main.traffic.residents.filter(func(b): return Npc.LOOKS.has(b.look) and b.look.begins_with("man") and not b.job in ["police", "traffic police"]); Again.note("hit", R[1]); GameState.day += 1
	for i in 20: if A.water_gate(): break
	var p: Vector3 = A.amma.global_position; var f := Vector3(sin(A.amma.yaw), 0, cos(A.amma.yaw)); main.player.teleport(p + f * 1.6 + Vector3.UP * 0.3, A.amma.yaw + PI); await _w(8.0); A.water(); await _w(1.0); _look(p + f * 2.6 + f.cross(Vector3.UP) * 1.9 + Vector3.UP * 1.7, p + Vector3.UP * 1.1, 55); await _w(1.0); await shot("d_again1"); main.life.close()
	for i in 20: if A.meet(A.due()): break
	p = A.who.global_position; main.player.teleport(p + Vector3(2.2, 0.3, 0.6), 0.0); await _w(6.0); A.talk(); _look(p + Vector3(2.6, 1.7, -1.6), p + Vector3.UP * 1.3, 50); await _w(1.0); await shot("d_again2")

func p_tour() -> void:
	await _start("kochi", 3.0 if OS.get_environment("N") == "1" else 11.0); var p: Vector3 = main.player.global_position; var e: Array = World.P.nearest(p, 7, 3); var a: Array = World.P.along(e[0], World.P.elen[e[0]] * 0.5); main.player.teleport(a[0] + Vector3(0, 1, 0) - a[1] * 16.0, 0.0); await _w(6.0); var sd: Vector3 = a[1].cross(Vector3.UP).normalized(); var n := 0
	for i in 12: if n < 3: var v := Vehicle.model("tourer", Color(0.95, 0.95, 0.94)); main.add_child(v); v.global_position = a[0] + sd * (n - 1) * 3.3; v.global_position.y = World.ground(v.global_position + Vector3.UP * 3.0); v.rotation.y = atan2(a[1].x, a[1].z); n += 1
	main.hud.visible = false; main.player.visible = false; _look(a[0] + a[1] * 12.5 + Vector3(0, 1.7, 0), a[0] + a[1] * 5.0 + Vector3(0, 1.6, 0), 62); await _w(2.0); await shot("d_tour1"); _look(a[0] + a[1] * 9.0 + sd * 9.0 + Vector3(0, 2.4, 0), a[0] + sd * 3.0 + Vector3(0, 1.4, 0), 62); await _w(1.0); await shot("d_tour2")

func p_hillroad() -> void:
	await _start("munnar", 9.5); var H: HillRoad = main.hill_road; var f := Vector3(sin(H._yaw), 0, cos(H._yaw)); print("NOTE site ", H._site); main.player.teleport(H._site + f * 2.5 + Vector3.UP, 0.0); await _w(9.0); H.photo(); await _w(1.2); await shot("d_hill1"); await _w(3.0)
	var P := World.P; var e: Array = []; for i in 90: var n: int = (i * 977) % P.elen.size(); if e.is_empty() and P.ecls(n) <= 6 and P.elen[n] > 40.0: var w := P.along(n, P.elen[n] * 0.5); if w[0].distance_to(main.spawn_point()) < 1400.0: e = H.find(w[0], atan2(w[1].x, w[1].z))
	if e.is_empty(): print("FAIL no road"); return
	main.player.teleport(e[0] - e[1] * 17.0 + Vector3.UP, 0.0); await _w(8.0); H.beast = HillRoad.Tusker.make(e[0] + e[2] * 0.8, e[0], e[0] + e[2] * 15.0); H.beast.st = "stand"; H.add_child(H.beast); H.beast.rotation.y = atan2(-e[1].x, -e[1].z) + 0.5
	var v := Vehicle.make("bike", Transform3D(Basis(Vector3.UP, atan2(e[1].x, e[1].z)), e[0] - e[1] * 9.0 + e[1].cross(Vector3.UP) * -1.0 + Vector3.UP), Color(0.1, 0.3, 0.2)); main.add_child(v); await _w(2.0); main.hud.visible = false
	_look(e[0] - e[1] * 15.0 + Vector3(0, 2.3, 0), e[0] + Vector3(0, 1.4, 0), 55); await _w(1.0); await shot("d_hill2")

func p_bankrail() -> void:
	await _start("nagercoil", 9.5); var B: BankRail = main.bank_rail; var P: Player = main.player; var best := 0; var bl := 0
	for i in range(0, B.rows.size(), 7): 
		var n := 0; for q in B.rows: if q[0].distance_to(B.rows[i][0]) < 30.0: n += 1
		if n > bl and World.P.nearest(B.rows[i][0], 7, 1)[0] >= 0: bl = n; best = i
	var r: Array = B.rows[best]; var f: Vector3 = (r[1] - r[0]).normalized(); P.teleport(r[0] - r[2] * 2.2 + Vector3.UP * 0.3, atan2(f.x, f.z)); await _w(9.0); _look(r[0] - r[2] * 2.6 - f * 7.0 + Vector3.UP * 1.7, r[0] + f * 9.0 + r[2] * 1.0, 62); await _w(1.0); await shot("d_rail1")
	GameState.hour = 3.5; await _w(2.0); var v := Vehicle.make("car", Transform3D(Basis(Vector3.UP, atan2(f.x, f.z)), r[0] - r[2] * 2.6 - f * 3.0 + Vector3.UP * 0.6), Color(0.7, 0.1, 0.1)); main.add_child(v); main.vehicles.append(v); await _w(1.0); P.enter_vehicle(v); await _w(2.0); _look(r[0] - r[2] * 3.4 - f * 9.0 + Vector3.UP * 2.3, r[0] + f * 9.0, 62); await _w(1.0); await shot("d_rail2")

func p_closet() -> void:
	await _start("nagercoil", 9.5); var P: Player = main.player; GameState.wardrobe = HeroChoice.closet() + [1, 3, 9, 14, 20, 22, 30, 36]; Closet.whole(1); Closet.pull(0); Goods.dress(P); await _w(3.0); main.life._wardrobe(); await _w(1.5); await shot("d_closet1")
	Closet.tab = "legs"; Closet.on(3); Closet.pull(20); Goods.dress(P); main.store.fill(); await _w(1.0); await shot("d_closet2")
	Closet.tab = "beard"; GameState.more["beard"] = "short"; GameState.more["beard_c"] = "henna"; Salon._dye("hair_brown"); Goods.dress(P); main.store.fill(); await _w(1.0); await shot("d_closet3"); main.store.close()

func p_lake() -> void:
	await _start("nagercoil", 9.5); var P := World.P; main.hud.visible = false; main.player.teleport(Vector3(-291, 11, 312), 0.0)
	var B: BankRail = main.bank_rail; await _w(5.0); var best := Vector3.INF; var bd := Vector3.ZERO
	for q in B.rows: 
		var n := 0; var dir := Vector3.ZERO; for k in 8: var v := Vector3(sin(k * TAU / 8), 0, cos(k * TAU / 8)); if Sea.depth(q[0] + v * 25.0) > 0.4: n += 1; dir += v
		if n >= 3 and n <= 5 and best == Vector3.INF and dir.length() > 1.5: best = q[0]; bd = dir.normalized()
	if best == Vector3.INF: print("FAIL no lake"); return
	main.player.teleport(best - bd * 1.0 + Vector3.UP, 0.0); await _w(9.0); best.y = Sea.height(best + bd * 20.0); main.player.visible = false
	_look(best + Vector3(0, 2.6, 0) - bd * 2.0, best + bd * 40.0, 62); await _w(1.5); await shot("d_lake1")
	GameState.hour = 18.9; await _w(2.0); await shot("d_lake2"); _look(best + bd * 1.0 + Vector3(0, 1.7, 0), best + bd * 14.0, 62); GameState.hour = 9.5; await _w(1.0); await shot("d_lake6"); _look(best + Vector3(0, 2.6, 0) - bd * 2.0, best + bd * 40.0, 62); GameState.hour = 2.6; await _w(3.0); await shot("d_lake3")
	GameState.hour = 9.5; await _w(1.0); var c := Vehicle.make("car", Transform3D(Basis(Vector3.UP, atan2(bd.x, bd.z)), best + bd * 4.0), Color(0.7, 0.12, 0.08)); main.add_child(c); c.speed = 15.0; _look(best + Vector3(0, 3.0, 0) + bd.cross(Vector3.UP) * 5.0, best + bd * 12.0 - Vector3(0, 0.5, 0), 58)
	var n: int = main.plunge.stats.cars; for i in 200: await get_tree().process_frame; if main.plunge.stats.cars > n: break
	await _w(0.4); await shot("d_lake4"); await _w(5.0); await shot("d_lake5")

func p_gaps() -> void:
	var k := 0
	for q in [["arumanai", "kulam"], ["arumanai", "tharavad"], ["arumanai", "standeat"], ["arumanai", "mist"]]:
		await _start(q[0], 9.5); main.hud.visible = false; var s: Node3D = null; for o in main.fair.sites: if o.kind == q[1]: s = o
		if s == null: print("FAIL none"); continue
		var P := World.P; var low := Vector3.ZERO; var y := INF; for i in 24: var v := Vector3(sin(i * TAU / 24), 0, cos(i * TAU / 24)); var p: Vector3 = s.global_position + v * (s.r + 2.0); if P.height(p.x, p.z) < y: y = P.height(p.x, p.z); low = v
		var c: Vector3 = s.global_position + low * (s.r + 9.0); c.y = P.height(c.x, c.z); main.player.visible = false; main.player.teleport(c + Vector3.UP, 0.0); await _w(7.0); _look(c + Vector3(0, 1.5, 0), s.global_position + Vector3(0, 1.0, 0), 70); await _w(1.0); k += 1; await shot("d_gap%d" % k)

func p_busride() -> void:
	await _start("nagercoil", 9.5); var T: Traffic = main.traffic; var P: Player = main.player; var R := World.P; var e := -1; for i in R.elen.size(): if R.ecls(i) <= 4 and R.ewidth(i) >= 8.0 and R.elen[i] > 110.0 and not R.ebridge(i) and not R.eoneway(i): e = i; break
	P.teleport(R.along(e, R.elen[e] * 0.3)[0] + Vector3.UP * 0.3, 0.0); await _w(6.0); var c := TrafficCar.make("bus", Brain.make(7, R.head.state, "driver")); c.mgr = T; T.add_child(c); c.start(e, 1, 0.3); T.cars.append(c); await _w(0.5); c.halted = 6.0; GameState.coins = 500; main.busride.board(c); await _w(3.0); await shot("d_bus1"); c.halted = 0.0; await _w(4.0); P.cam.yaw = c.rotation.y + PI / 2 + 0.3; P.cam._want = 5.0; await _w(0.8); await shot("d_bus2"); P.cam.view = 2; P.cam.yaw = c.rotation.y + PI + 0.7; await _w(1.0); await shot("d_bus3")

func p_rich() -> void:
	await _start("nagercoil", 11.0); var P: Player = main.player; var L: Life = main.life
	for q in [["grand", "Varadharajan House", [[Vector3(1.6, 1.9, 8.4), Vector3(-1.0, 2.4, -5.0), 84], [Vector3(-5.2, 1.7, 0.2), Vector3(-11.0, 1.0, -3.4), 74], [Vector3(6.9, 1.8, 2.6), Vector3(11.0, 1.0, -4.0), 72], [Vector3(-7.0, 5.3, 0.6), Vector3(3.0, 2.0, 5.5), 75]]], ["heritage", "Old", [[Vector3(7.4, 2.2, 7.2), Vector3(-3.0, 1.0, -2.4), 76], [Vector3(-2.6, 1.7, 5.4), Vector3(-7.6, 1.2, -2.0), 70]]], ["family", "A", [[Vector3(4.6, 2.2, 3.9), Vector3(-2.0, 0.9, -2.4), 78]]], ["family", "Cd", [[Vector3(4.6, 2.2, 3.9), Vector3(-2.0, 0.9, -2.4), 78]]]]:
		L.go_in({"t": "visit", "rk": q[0], "n": q[1], "p": [P.global_position.x, P.global_position.y, P.global_position.z], "yaw": 0.0, "col": {}}); await _w(1.5); main.hud.visible = false; P.rig.hide(); var o: Vector3 = L.room.position; var i := 0
		for v in q[2]: i += 1; _look(o + v[0], o + v[1], v[2]); await _w(0.5); await shot("d_%s%d%s" % [q[0], i, "b" if q[1] == "Cd" else ""])
		L.go_out(); await _w(1.0)

func p_poses() -> void:
	await _start("nagercoil", 9.5); var P: Player = main.player; await _w(4.0); main.hud.visible = false; GameState.worn["cap"] = ""; Goods.dress(P); var h := P.heading; var f := Vector3(sin(h), 0, cos(h)); var n := 0
	for k in ["arms_back", "arms_head", "flex", "squat", "sit_lean", "sit_knee", "sit_boss", "mic"]: P._emote = k; P._act_t = 0.0; await _w(2.0); _look(P.global_position + f.rotated(Vector3.UP, 0.7) * 2.9 + Vector3.UP * 1.25, P.global_position + Vector3.UP * (0.55 if k.begins_with("sit") or k.begins_with("lie") else 0.95), 46); n += 1; await shot("d_pose%d" % n)
	P._emote = ""; var v := Vehicle.make("bike", Transform3D(Basis(Vector3.UP, h), P.global_position + Vector3.UP * 0.1), Color.RED); main.add_child(v); main.vehicles.append(v); P.enter_vehicle(v); await _w(0.5); v.speed = 6.0; main.swagger._want = true; main.swagger.tall = 1.0; for i in 4: v.speed = 5.0; await get_tree().process_frame
	_look(v.global_position + v.basis * Vector3(3.2, 1.6, 3.2), v.global_position + Vector3.UP * 1.1, 50); await shot("d_pose9")

func p_snow() -> void:
	await _start("leh", 10.5); await _w(4.0); main.hud.visible = false; var P: Player = main.player; var p := P.global_position; var h := P.heading; var f := Vector3(sin(h), 0, cos(h)); _look(p - f * 4.5 + Vector3.UP * 2.0, p + f * 12.0 + Vector3.UP * 1.0, 66); await shot("d_snow1")
	var q: Dictionary = main.snow.heaps[0]; var g := Vector3(sin(q.yaw), 0, cos(q.yaw)); _look(q.p + g * 3.2 + g.cross(Vector3.UP) * 1.2 + Vector3.UP * 1.5, q.p + Vector3.UP * 0.8, 52); await _w(0.5); await shot("d_snow2"); _look(p + Vector3.UP * 34.0 - f * 20.0, p + f * 60.0, 64); await _w(1.0); await shot("d_snow3")
	GameState.hour = 19.6; await _w(1.5); _look(p - f * 4.5 + Vector3.UP * 2.0, p + f * 12.0 + Vector3.UP * 1.0, 66); await shot("d_snow4")

func p_digits() -> void: await _start("nagercoil", 17.2); await _w(5.0); GameState.coins = 48250; main.hud.visible = true; await _w(6.0); GameState.coins += 1750; await _w(0.7); await shot("d_digits1")

func p_purdah() -> void:
	await _start("nagercoil", 9.5); var P: Player = main.player; await _w(3.0); main.hud.visible = false; HeroChoice.be("woman", P); var h := P.heading; var f := Vector3(sin(h), 0, cos(h)); var n := 0
	for nm in ["Maroon purdah", "Petrol blue purdah", "Parrot green salwar, pink shawl", "Violet chudidar with gold"]:
		for i in Goods.OUTFITS.size(): if Goods.OUTFITS[i][0] == nm: GameState.outfit = i
		Goods.dress(P); await _w(1.0); n += 1; _look(P.global_position + f.rotated(Vector3.UP, 0.4) * 2.7 + Vector3.UP * 1.3, P.global_position + Vector3.UP * 0.95, 46); await shot("d_purdah%d" % n)

func p_flowers() -> void:
	await _start("nagercoil", 9.5); var P: Player = main.player; await _w(3.0); main.hud.visible = false; P.rig.hide(); var h := P.heading; var f := Vector3(sin(h), 0, cos(h)); var s := f.cross(Vector3.UP); var o := P.global_position; var i := 0
	for k in ["periwinkle", "gazania", "sorrel", "anthurium", "pot_a", "pot_b", "hibiscus"]: var m := MeshInstance3D.new(); m.mesh = Props.mesh(k); main.add_child(m); m.global_position = o + s * (i - 3) * 0.75 + f * 0.4; i += 1
	_look(o - f * 1.9 + Vector3.UP * 1.0, o + f * 0.5 + Vector3.UP * 0.2, 60); await _w(1.0); await shot("d_flowers1")

func p_wet() -> void:
	await _start("chennai", 4.0); main.hud.visible = false; main.weather.set_rain(true, true); await _w(7.0); var P := World.P; var pl: Player = main.player; pl.rig.hide()
	var n := P.nearest(pl.global_position, 60.0, 4); var a := P.along(n[0], n[1], 1); var o: Vector3 = a[0]; var d: Vector3 = a[1]
	_look(o + Vector3.UP * 1.7, o + d * 20.0 + Vector3.UP * 0.6, 60); await _w(1.0); await shot("d_wet1"); _look(o + Vector3.UP * 1.7, o - d * 20.0 + Vector3.UP * 0.6, 60); await _w(0.6); await shot("d_wet2")

func p_newveh() -> void:
	await _start("chennai", 15.5); var best := Vector3.ZERO; var P := World.P; var yaw := 0.0; var bw := 0.0; var q: Array = []
	for i in P.elen.size(): if P.elen[i] > 60.0 and P.ewidth(i) > bw and not P.ebridge(i): var a := P.along(i, P.elen[i] / 2); if a[0].distance_to(main.spawn_point()) < 900.0: bw = P.ewidth(i); best = a[0]; yaw = atan2(a[1].x, a[1].z)
	main.player.teleport(best + Vector3(3, 0.5, 30), 0.0); await _w(7.0); main.hud.visible = false; main.player.hide(); var B := Basis(Vector3.UP, yaw); var o := best; var k := 0
	for n in [["decker", -5.2, 8.0, Color.WHITE], ["schoolbus", -1.8, 9.0, Color.WHITE], ["tanker", 1.6, 9.0, Color(0.93, 0.93, 0.90)], ["mixer", 5.0, 8.5, Color(0.86, 0.44, 0.06)], ["traveller", -3.6, 0.0, Color(0.92, 0.93, 0.94)], ["erick", -0.6, -0.5, Color(0.10, 0.48, 0.34)], ["hyper", 2.4, -0.5, Color(0.90, 0.30, 0.03)]]:
		var v := Vehicle.make(n[0], Transform3D(B, o + B * Vector3(n[1], 0.3, -float(n[2]))), n[3]); main.add_child(v); main.vehicles.append(v); q.append(v)
	await _w(1.5); _look(o + B * Vector3(-3.2, 2.2, 8.5), o + B * Vector3(0.2, 1.0, -4.0), 62); await shot("d_nv1"); _look(o + B * Vector3(6.5, 1.5, 5.0), o + B * Vector3(1.6, 0.6, -0.6), 55); await shot("d_nv2")
	_look(o + B * Vector3(9.5, 3.4, -18.5), o + B * Vector3(0.5, 1.6, -8.0), 62); await shot("d_nv3"); _look(o + B * Vector3(-6.5, 2.0, 5.0), o + B * Vector3(-2.2, 0.9, -0.6), 55); await shot("d_nv4")

func p_dal() -> void:
	await _start("srinagar", 9.0); var q: Array = main.vehicles.filter(func(v): return v is Boat and v.kind == "lakehouse"); var sh: Array = main.vehicles.filter(func(v): return v is Boat and v.kind == "shikara"); print("NOTE houses ", q.size(), " taxis ", sh.size()); if q.is_empty() or sh.is_empty(): print("FAIL no boats"); return
	var b: Boat = q[0]; var o := Sea.out(b.global_position); main.player.teleport(b.global_position - o * 34.0 + Vector3.UP * 3.0, 0.0); await _w(8.0); main.hud.visible = false; var s := o.cross(Vector3.UP); var w := Vector3(0, Sea.height(b.global_position), 0); var c := Vector3(b.global_position.x, w.y, b.global_position.z)
	_look(c + o * 30.0 + s * 16.0 + Vector3.UP * 3.0, c + Vector3.UP * 1.6, 60); await shot("d_dal1"); var n: Boat = sh[0]; for k in sh: if k.global_position.distance_to(c) < n.global_position.distance_to(c): n = k
	_look(n.global_position + n.global_basis.z * 5.5 + n.global_basis.x * 5.0 + Vector3.UP * 1.9, n.global_position + Vector3.UP * 0.8, 52); await shot("d_dal2"); main.player.show(); main.player.enter_vehicle(n); await _w(1.0); _look(n.global_position - n.global_basis.z * 9.0 + n.global_basis.x * 4.0 + Vector3.UP * 3.0, n.global_position + n.global_basis.z * 6.0 + Vector3.UP * 1.0, 62); await shot("d_dal3")
func p_manali() -> void:
	await _start("manali", 10.0); var p: Vector3 = main.player.global_position; var e: Array = World.P.nearest(p, 7, 3); var a: Array = World.P.along(e[0], World.P.elen[e[0]] * 0.5); main.player.teleport(a[0] + Vector3.UP, 0.0); await _w(7.0); main.hud.visible = false
	_look(a[0] + Vector3.UP * 2.0, a[0] + a[1] * 12.0 + Vector3.UP * 2.6, 65); await shot("d_man1"); _look(a[0] + Vector3.UP * 26.0 - a[1] * 30.0, a[0] + a[1] * 40.0 + Vector3.UP * 8.0, 65); await shot("d_man2")

func p_reststop() -> void:
	await _start("munnar", 18.3); var A := RestStop.at(main); main.player.teleport(A.to_global(Vector3(2, A.y + 0.2, 7.0)), 0.0); await _w(7.0); main.hud.visible = false; main.player.hide()
	_look(A.to_global(Vector3(4.5, A.y + 2.0, 9.5)), A.to_global(Vector3(-0.3, A.y + 1.5, 0)), 58); await _w(1.0); await shot("d_rest1"); _look(A.to_global(Vector3(-0.2, A.y + 1.7, 1.5)), A.to_global(Vector3(0.5, A.y + 1.0, -1.2)), 62); await _w(1.0); await shot("d_rest2")

func p_faces() -> void:
	await _start("chennai", 10.5); var P := World.P; var e: Array = P.nearest(main.player.global_position, 7, 3); var a: Array = P.along(e[0], P.elen[e[0]] * 0.5); main.player.teleport(a[0] + a[1] * 14.0 + Vector3.UP, 0.0); await _w(6.0); main.hud.visible = false; main.player.hide(); var s: Vector3 = a[1].cross(Vector3.UP).normalized(); var k := 0
	for job in ["teacher", "doctor", "farmer", "student", "shopkeeper", "priest", "mechanic", "engineer", "nurse", "driver"]:
		var q: Vector3 = a[0] + s * (-2.2 + 1.1 * (k % 5)) - a[1] * (2.6 * (k / 5)); q.y = World.ground(q + Vector3.UP); var n: Npc = main.force.step_out(Brain.make(5000 + k * 37, P.head.state, job), q); n.set_meta("keep", 1); n.process_mode = Node.PROCESS_MODE_DISABLED; n.rotation.y = atan2(a[1].x, a[1].z); k += 1
	await _w(0.5); _look(a[0] + a[1] * 3.6 + Vector3.UP * 1.55, a[0] + Vector3.UP * 1.35, 45); await _w(0.6); await shot("d_crowd1"); _look(a[0] + a[1] * 8.0 + Vector3.UP * 1.8, a[0] + Vector3.UP * 1.1, 45); await _w(0.6); await shot("d_crowd2")

func p_mosaic() -> void:
	await _start("chennai_central", 11.0); var L: Life = main.life; var F: Array = L.facilities("metro"); if F.is_empty(): print("FAIL no metro"); return
	L.go_in(F[0]); await _w(2.5); main.hud.visible = false; main.player.hide(); var o: Vector3 = L.room.global_position; _look(o + Vector3(3.5, 1.9, 3.2), o + Vector3(-8.0, 1.7, -0.6), 68); await _w(1.0); await shot("d_mosaic1")

func p_parkday() -> void:
	await _start("chennai", 16.5); var q: Array = OwnPlaces.list(World.P).filter(func(x): return x.t == "park"); main.player.teleport(Vector3(q[0].p[0], q[0].p[1] + 0.3, q[0].p[2]) + Vector3(sin(q[0].yaw), 0, cos(q[0].yaw)) * 6.0, 0.0); await _w(12.0); var s: Node3D = main.own.at.get("park"); if s == null: print("FAIL no park"); return
	var D: ParkDay = null; for c in s.get_children(): if c is ParkDay: D = c
	main.hud.visible = false; main.player.hide(); _look(s.to_global(D.at + Vector3(1.5, 1.5, 2.1)), s.to_global(D.at + Vector3(-0.15, 0.35, -0.1)), 52); await _w(0.8); await shot("d_park1"); _look(s.to_global(D.mid + Vector3(1.0, 1.7, 6.0)), s.to_global(D.mid + Vector3(0, 0.8, 0)), 60); await _w(0.8); await shot("d_park2")
	main.player.show(); D.begin(); D.mine(); D._wait = 9.0; main.life.close(); await _w(0.5); _look(s.to_global(D.at + Vector3(0.9, 1.25, 1.5)), s.to_global(D.at + Vector3(0, 0.25, 0)), 55); await _w(0.5); await shot("d_park3")

func p_funfair() -> void:
	await _start(OS.get_environment("TOWN") if OS.get_environment("TOWN") != "" else "madurai", 3.0); var A := FunFair.at(main); if A == null: print("FAIL none"); return
	main.player.teleport(A.to_global(Vector3(0, A.y + 0.4, 24)), 0.0); await _w(8.0); main.hud.visible = false; main.player.hide(); A._t = 13.0; A._a = 19.0; var o := A.y
	_look(A.to_global(Vector3(3.5, o + 3.0, 31)), A.to_global(Vector3(0, o + 6.0, 0)), 68); await _w(1.0); await shot("d_fair1"); _look(A.to_global(Vector3(0.6, o + 1.8, 13)), A.to_global(Vector3(-0.6, o + 4.2, -12)), 72); await _w(1.0); await shot("d_fair2")
	A._a = 19.0; _look(A.to_global(Vector3(1.5, o + 2.2, 9.0)), A.to_global(Vector3(13.0, o + 4.5, 2.0)), 72); await _w(0.5); await shot("d_fair3"); GameState.hour = 16.0; await _w(2.0); _look(A.to_global(Vector3(4, o + 11.0, 25)), A.to_global(Vector3(0, o + 3.0, -4)), 68); await _w(1.0); await shot("d_fair4")

func p_elebare() -> void:
	await _start("kochi", 9.0); var a := Animal.make("elephant", 0); main.add_child(a); a.global_position = main.player.global_position + Vector3(0, 0, 4); await _w(1.0); for i in 5: a.animate(0.05)
	for i in a.skel.get_bone_count(): print("BONE ", a.skel.get_bone_name(i), " ", a.skel.get_bone_global_rest(i).origin)
	for m in a.find_children("*", "MeshInstance3D", true, false): print("BOX ", m.name, " ", m.get_aabb())
	main.hud.visible = false; main.player.hide(); var c := a.global_position; _look(c + Vector3(3.2, 2.4, 4.6), c + Vector3(0, 1.4, 0.4), 50); await _w(0.6); await shot("d_ele1"); _look(c + Vector3(5.5, 1.6, 0), c + Vector3(0, 1.4, 0), 50); await _w(0.5); await shot("d_ele2")

func p_pooram() -> void:
	await _start("kochi", 17.0); var A := Pooram.at(main); if A == null: print("FAIL none"); return
	main.player.teleport(A.to_global(Vector3(-8, A.y + 0.4, 8)), 0.0); await _w(8.0); main.hud.visible = false; main.player.hide(); var o := A.y
	_look(A.to_global(Vector3(0.5, o + 2.6, 10.5)), A.to_global(Vector3(0, o + 3.4, -4)), 74); await _w(1.0); await shot("d_poo1"); _look(A.to_global(Vector3(1.2, o + 1.9, 2.6)), A.to_global(Vector3(-0.4, o + 2.6, -2)), 64); await _w(1.0); await shot("d_poo2")
	_look(A.to_global(Vector3(-7.5, o + 2.0, 5.5)), A.to_global(Vector3(0, o + 2.0, 1.0)), 66); await _w(1.0); await shot("d_poo3"); GameState.hour = 3.0; await _w(3.0); _look(A.to_global(Vector3(2.5, o + 2.4, 13.5)), A.to_global(Vector3(0, o + 5.0, -4)), 74); await _w(1.0); await shot("d_poo4")

func p_snowwall() -> void:
	await _start("manali", 10.0); main.hud.visible = false; main.player.hide(); await _w(6.0); var c: Vector3 = main.player.global_position; _look(c + Vector3(0, 16, 0), c + Vector3(20, 2, 34), 70); await _w(1.0); await shot("d_snw")

func p_arms21() -> void:
	await _start("nagercoil", 10.0); var P: Player = main.player; await _w(3.0); main.hud.visible = false; main.player.hide(); var o := P.global_position + Vector3(0, 30, 0); var i := 0
	for n in ["drum", "gilded", "crossbow", "hockey", "staff", "belan"]: var b := MeshBuilder.new(); Arms.shape(b, n); var m := MeshInstance3D.new(); m.mesh = b.commit(); main.add_child(m); m.global_position = o + Vector3(0, 0, 0); var c := m.mesh.get_aabb(); m.rotation.y = 0.35 if i < 3 else 0.0; if i >= 3: m.rotation.x = -PI / 2; await get_tree().process_frame; var w := m.global_transform * c.get_center(); var L := maxf(c.size.z, c.size.y); _look(w + Vector3(L * 1.15 + 0.1, 0.10, 0.0), w, 50); await _w(0.4); await shot("d_arm%d" % i); m.queue_free(); i += 1

func p_seafort() -> void:
	await _start(OS.get_environment("TOWN") if OS.get_environment("TOWN") != "" else "kanyakumari", 1.3); var A := SeaFort.at(main); if A == null: print("FAIL none"); return
	main.player.teleport(A.to_global(Vector3(0, A.y + 0.4, 24)), 0.0); await _w(8.0); main.hud.visible = false; main.player.hide(); var o := A.y; _look(A.to_global(Vector3(17, o + 7.0, 42)), A.to_global(Vector3(-2, o + 7.0, 0)), 66); await _w(1.0); await shot("d_fort1"); _look(A.to_global(Vector3(-13.5, o + 6.6, 6.0)), A.to_global(Vector3(3, o + 3.5, -14)), 72); await _w(1.0); await shot("d_fort2")
	_look(A.to_global(Vector3(-8, o + 25.8, -5.9)), A.to_global(Vector3(6, o + 12.0, 30)), 76); await _w(1.0); await shot("d_fort3"); GameState.hour = 3.0; await _w(2.0); _look(A.to_global(Vector3(16, o + 3.0, 36)), A.to_global(Vector3(-3, o + 11.0, 0)), 72); await _w(1.0); await shot("d_fort4")
func p_clock() -> void:
	await _start("nagercoil", 16.35); var A := ClockTower.at(main); if A == null: print("FAIL none"); return
	main.player.teleport(A.to_global(Vector3(0, A.y + 0.4, 9)), 0.0); await _w(7.0); main.hud.visible = false; main.player.hide(); var o := A.y; _look(A.to_global(Vector3(6.5, o + 1.7, 16)), A.to_global(Vector3(0, o + 7.6, 0)), 66); await _w(1.0); await shot("d_clock1"); GameState.hour = 3.2; await _w(2.0); _look(A.to_global(Vector3(-4, o + 1.7, 11)), A.to_global(Vector3(0, o + 7.0, 0)), 70); await _w(1.0); await shot("d_clock2")
func p_dress21() -> void:
	await _start("nagercoil", 10.0); var P: Player = main.player; await _w(4.0); main.hud.visible = false; var n := Goods.OUTFITS.size(); var k := 0
	for i in range(n - 22, n): HeroChoice.be("woman" if HeroChoice.hers(i) else "", P); GameState.more.erase("legs"); GameState.outfit = i; Goods.dress(P); await _w(0.5); var f := P.global_basis.z; var o := P.global_position; _look(o + Vector3.UP * 1.25 + f.rotated(Vector3.UP, 0.35) * 3.0, o + Vector3.UP * 0.92, 40); await _w(0.3); await shot("d_dr%02d" % k); k += 1

func p_liftbridge() -> void:
	await _start(OS.get_environment("TOWN") if OS.get_environment("TOWN") != "" else "kochi", 1.4); var A := LiftBridge.at(main); if A == null: print("FAIL none"); return
	main.player.teleport(A.to_global(Vector3(0, A.deck + 0.3, 4)), 0.0); await _w(7.0); main.hud.visible = false; main.player.hide(); A.t = LiftBridge.ROUND - 20.0; await _w(0.6); _look(A.to_global(Vector3(-26, A.deck + 4.5, 2)), A.to_global(Vector3(0, A.deck + 5.0, 28)), 62); await _w(0.5); await shot("d_lift1"); A.t = 0.0; await _w(1.0); _look(A.to_global(Vector3(0.5, A.deck + 1.75, 2)), A.to_global(Vector3(0, A.deck + 4.2, 26)), 66); await _w(0.5); await shot("d_lift2")

func p_hillblocks() -> void:
	await _start("munnar", 9.0); var H: HillBlocks = main.hill_blocks; var P := World.P; while H.busy(): await main.get_tree().process_frame
	var best: Vector3 = H.at[0]; var k := 0; for p in H.at: var n := 0; for q in H.at: if p.distance_to(q) < 30.0: n += 1; if n > k: k = n; best = p
	var e := P.nearest(best, 8, 2); var a := P.along(e[0], e[1]); main.player.teleport(a[0] + Vector3.UP * 0.5, 0.0); await _w(7.0); main.hud.visible = false; main.player.hide(); var d: Vector3 = a[1]; _look(a[0] - d * 9.0 + Vector3.UP * 1.7, a[0] + d * 14.0 + Vector3.UP * 0.3, 66); await _w(0.6); await shot("d_blocks1"); _look(a[0] + d * 9.0 + Vector3.UP * 1.7, a[0] - d * 14.0 + Vector3.UP * 0.3, 66); await _w(0.6); await shot("d_blocks2")
	var bs: MeshInstance3D = null; for c in H.get_children(): if c.has_meta("slab") and (bs == null or c.mesh.get_aabb().size.y > bs.mesh.get_aabb().size.y): bs = c
	if bs: var q := P.nearest(bs.position, 8, 2); var z := P.along(q[0], q[1] - 13.0); main.player.teleport(z[0] + Vector3.UP * 0.5, 0.0); await _w(5.0); _look(z[0] + Vector3.UP * 3.2, bs.position, 70); await _w(1.0); await shot("d_blocks4")

func p_snowhall() -> void:
	await _start("chennai", 11.0); var A := SnowHall.at(main); var o := A.y; A.paid = GameState.day; A._gate(); main.player.teleport(A.to_global(Vector3(-3.4, o + 0.3, 13.0)), A.global_rotation.y + PI); await _w(9.0); main.hud.visible = false; main.player.hide()
	for q in [["1", Vector3(-7, 2.6, 24), Vector3(0.5, 3.8, 6)], ["2", Vector3(-3.4, 1.9, 6.4), Vector3(1.5, 2.2, -5)], ["3", Vector3(5.3, 6.1, -9.0), Vector3(-1.5, 0.6, 4)], ["4", Vector3(-3.6, 1.6, 2.8), Vector3(-6.2, 0.9, -4)]]: _look(A.to_global(q[1] + Vector3.UP * o), A.to_global(q[2] + Vector3.UP * o), 72); await _w(1.5); await shot("d_snowh" + q[0])

func p_townhall() -> void:
	await _start("mumbai", 15.0); var l: Dictionary = World.P.head.landmarks.filter(func(q): return q.type == "townhall")[0]; var o := Transform3D(Basis(Vector3.UP, l.yaw), Vector3(l.p[0], l.p[1], l.p[2])); main.player.teleport(o * Vector3(0, 1.0, 30.0), 0.0); await _w(10.0); main.hud.visible = false; main.player.hide()
	_look(o * Vector3(14, 3.0, 68), o * Vector3(0, 25, 0), 66); await _w(1.5); await shot("d_hall1"); var w := o * TownHall.wing(1.0); _look(w * Vector3(4.0, 1.75, -2.2), w * Vector3(40.0, 2.4, -1.9), 66); await _w(1.5); await shot("d_hall2"); _look(w * Vector3(36.0, 2.0, 16.0), w * Vector3(14.0, 9.0, 0.0), 70); await _w(1.0); await shot("d_hall3")

func p_leaves() -> void:
	GameState.day = 1; await _start("bengaluru", 8.6); GameState.day = 1; main.hud.hide(); var W := World.P; var best := Vector3.ZERO; var most := 0; var me: Vector3 = main.player.global_position
	for i in range(0, W.trees.size(), 35):
		if W.trees[i + 4] <= 0.0 or int(W.trees[i + 3]) == 2: continue
		var c := Vector3(W.trees[i], W.trees[i + 1], W.trees[i + 2]); if c.distance_to(me) > 700.0: continue
		var e := W.nearest(c, 8, 3); if e[0] < 0 or e[2] > 9.0: continue
		var n := 0; for j in range(0, W.trees.size(), 5): if W.trees[j + 4] > 0.0 and int(W.trees[j + 3]) != 2 and absf(W.trees[j] - c.x) < 24.0 and absf(W.trees[j + 2] - c.z) < 24.0: n += 1
		if n > most: most = n; best = c
	var e := W.nearest(best, 8, 3); var r: Array = W.along(e[0], e[1]); main.player.teleport(r[0] + Vector3.UP * 0.3, 0.0); await _w(5.0); print("LEAVES ", main.leaf_fall.count, " trees ", most); _look(r[0] - r[1] * 7.0 + Vector3.UP * 1.5, r[0] + r[1] * 9.0 + Vector3.UP * 0.9, 62); await _w(1.5); await shot("d_leaves1"); _look(best + (r[0] - best).normalized() * 3.5 + Vector3.UP * 1.3, best + Vector3.UP * 0.2, 55); await _w(1.0); await shot("d_leaves2")
func p_moon() -> void:
	await _start("chennai", 3.0); GameState.day = 1; main.hud.hide(); var D := DayNight.moon_way(3.0); var e := World.P.nearest(main.player.global_position, 9, 3); var r: Array = World.P.along(e[0], e[1]); main.player.teleport(r[0] + Vector3.UP * 0.3, 0.0); await _w(3.0); _look(r[0] + Vector3.UP * 2.0, r[0] + Vector3.UP * 2.0 + (D + Vector3(0, -0.16, 0)) * 50.0, 42); await _w(1.5); await shot("d_moon1")

func p_guestall() -> void:
	await _start("chennai", 16.2)
	for q in ["marina,family,woman1,man1,woman3,woman4", "euro,afro,asian,citizen,woman2,ivan", "william,college,office,survivor,coat,masked"].slice(0): await _guests(q)
func p_guesta() -> void: await _guests("marina,family,woman1,man1,woman3,woman4")
func p_guestb() -> void: await _guests("euro,afro,asian,citizen,woman2,ivan")
func p_guestc() -> void: await _guests("masked,college,office,survivor,coat,masked")
func _guests(who: String) -> void:
	var tag := who.left(3)
	if main.state != 2: await _start("chennai", 16.2)
	var e: Array = World.P.nearest(GameState.position, 6, 90); var a: Array = World.P.along(e[0], World.P.elen[e[0]] * 0.5, 1); var d: Vector3 = a[1]; var w := d.cross(Vector3.UP); main.traffic.clear_() if main.traffic.has_method("clear_") else null; Settings.v.npcs = 0; Settings.v.traffic = 0
	var ids: Array = who.split(","); var R: Array = []; main.player.teleport(a[0] - d * 14.0 + Vector3.UP * 0.3, 0.0); await _w(1.5)
	for i in ids.size(): var t := {"guest": Guests.wear(ids[i], i * 5 + 2), "who": People.who("man_tee", 3)}; var r := CharacterRig.make("man_tee", t); main.add_child(r); var q: Vector3 = a[0] + w * ((i - ids.size() / 2.0) * 0.95 + 1.2); q.y = World.ground(q); r.global_position = q; r.rotation.y = atan2(-d.x, -d.z); R.append(r); print("NOTE guest ", ids[i], " ", r.mesh.mesh.get_surface_count(), " ", r.mesh.get_aabb().size)
	var to: Vector3 = a[0] + w * 0.8 + Vector3.UP * 1.0
	for k in [["1", "stand"], ["2", "walk"], ["3", "act"], ["4", "sit"]]:
		for i in R.size(): var r: CharacterRig = R[i]; r.speed = 1.4 if k[1] == "walk" else 0.0; r.sit = 1.0 if k[1] == "sit" else 0.0; r.act = ["talk", "call", "argue", "film", "wave"][i % 5] if k[1] == "act" else ""; for f in 24 + i * 3: r.animate(0.03)
		await _look(a[0] + w * 0.8 - d * 5.4 + Vector3.UP * 1.5, to, 52.0); await shot("d_g%s%s" % [tag, k[0]])
	for r: CharacterRig in R: r.sit = 0.0; r.act = ""; for f in 20: r.animate(0.03)
	for i in R.size(): await _look(R[i].global_position - d * 0.85 + Vector3.UP * 1.66 + w * 0.12, R[i].global_position + Vector3.UP * 1.60, 38.0); await shot("d_g%sf%d" % [tag, i])
	for r in R: r.queue_free()

## Every named model on sheets of twelve, and the five cars the owner brought from near by.
func p_owncars() -> void:
	await _start("chennai", 10.0); Settings.v.traffic = 0; Settings.v.npcs = 0; var P := World.P; var at: Vector3 = main.player.global_position; var e: Array = P.nearest(at, 7, 2); var a := P.along(e[0], P.elen[e[0]] * 0.5); var side: Vector3 = a[1].cross(Vector3.UP).normalized(); await _w(1.0)
	var n := 0; for q in [["asura", Color(0.03, 0.09, 0.40)], ["vaanam", Color(0.55, 0.20, 0.03)], ["kuthirai", Color(0.60, 0.03, 0.04)], ["minvetta", Color(0.86, 0.66, 0.04)], ["kaatru", Color(0.80, 0.34, 0.02)]]:
		n += 1; var v := Vehicle.make(q[0], Transform3D(Basis(Vector3.UP, atan2(a[1].x, a[1].z)), a[0] + Vector3.UP * 0.1), q[1]); main.add_child(v); var d := TrafficCar.driver(q[0], n * 7); v.add_child(d); v.set_physics_process(false); v.global_position.y = World.ground(a[0] + Vector3.UP * 2) + 0.03; await _w(0.3)
		await _look(a[0] + a[1] * 5.2 + side * 3.2 + Vector3.UP * 1.5, a[0] + Vector3.UP * 0.5, 46.0); await shot("d_car%da" % n); await _look(a[0] - a[1] * 4.6 - side * 3.4 + Vector3.UP * 1.9, a[0] + Vector3.UP * 0.5, 46.0); await shot("d_car%db" % n); await _look(a[0] - side * 2.3 + a[1] * 0.7 + Vector3.UP * 1.25, a[0] + Vector3.UP * 0.75 - a[1] * 0.2, 60.0); await shot("d_car%dc" % n); v.free()
func p_fleet1() -> void: await _fleet(0)
func p_fleet2() -> void: await _fleet(1)
func _fleet(part: int) -> void:
	await _start("chennai", 10.0); Settings.v.traffic = 0; Settings.v.npcs = 0; main.hud.visible = false; Lite.later = false
	var L := Motors.CAT.keys().filter(func(i): return Motors.CAT[i][2] in Shapes.CARS); var rooms := Vector3(0, 3200, 0); var g := MeshInstance3D.new(); var pl := PlaneMesh.new(); pl.size = Vector2(60, 60); g.mesh = pl; var gm := StandardMaterial3D.new(); gm.albedo_color = Color(0.36, 0.37, 0.39); g.material_override = gm; main.add_child(g); g.global_position = rooms
	var sheets := ceili(L.size() / 12.0); print("NOTE ", L.size(), " models, ", sheets, " sheets")
	for s in range(part, sheets, 2):
		var all := []; for i in 12:
			if s * 12 + i >= L.size(): break
			var id: String = L[s * 12 + i]; var m := Vehicle.model(Motors.CAT[id][2], Tasks.PAINT[(s * 5 + i * 3) % Tasks.PAINT.size()][1], false); Makers.wear(m, id); main.add_child(m); all.append(m); m.global_position = rooms + Vector3((i % 4 - 1.5) * 4.1, 0.0, (i / 4 - 1) * 4.6); m.rotation.y = 0.62
			var l := Label3D.new(); l.text = Motors.CAT[id][0]; l.font_size = 52; l.pixel_size = 0.006; l.position = m.global_position + Vector3(0, 0.25, 2.3); l.rotation.x = -0.9; l.modulate = Color.BLACK; l.outline_size = 0; main.add_child(l); all.append(l)
		await _w(1.2); await _look(rooms + Vector3(0, 9.5, 12.5), rooms + Vector3(0, 0, 0.9), 50.0); await shot("d_fleet%02d" % (s + 1)); for m in all: m.queue_free()
func p_dolls() -> void:
	await _start("chennai", 11.0); main.life.go_in({"t": "clothes", "n": "", "p": [main.player.global_position.x, main.player.global_position.y, main.player.global_position.z], "yaw": 0.0}); await _w(1.0); var o: Vector3 = main.life.room.position; main.player.rig.hide(); main.hud.visible = false
	for n in main.life.room.get_children(): if n is Node3D and n.scene_file_path.contains("dolls"): var p: Vector3 = n.global_position; var z: Vector3 = n.global_basis.z; print("NOTE doll ", n.scene_file_path, " ", p - o); _look(p + z * -2.3 + Vector3(0.6, 1.5, 0), p + Vector3(0.3, 0.9, 0), 55); await _w(0.3); await shot("d_doll_b" + n.scene_file_path.get_file().get_basename()); _look(p + z * 1.5 + Vector3(0.3, 1.4, 0), p + Vector3(0.3, 0.9, 0), 75); await _w(0.3); await shot("d_doll_" + n.scene_file_path.get_file().get_basename())
func _mate_() -> void:
	Kin.book()["mate"] = {"n": "Priya", "look": "woman_kurta", "job": "teacher", "trait": "laughs", "wed": true, "since": 0, "last": -1}; Kin.book().love["Priya"] = 0.6
func p_hug() -> void:
	await _start("chennai", 17.0); _mate_(); var P: Player = main.player; P.teleport(World.P.roadside(main.spawn_point(), 1.0, 0.9) + Vector3.UP * 0.2, 0.0); await _w(3.0); main.buddy.come(); await _w(1.0); _free_cam()
	Couple.hug(main); await _w(0.8); await shot("h_hug0"); await _w(3.4); await shot("h_hug1"); await _w(2.5); await shot("h_hug2"); while TalkScene.on is FilmScene and (TalkScene.on as FilmScene)._bond.is_empty(): await _w(0.2)
	await _w(1.6); await shot("h_hug3"); TalkScene.on.skip(); await _w(0.5); Goods.give("roses"); Couple._given(main, "roses"); await _w(1.0); for k in 3: TalkScene.on.next(); await _w(1.0)
	await shot("h_gift")
func p_evening() -> void:
	await _start("chennai", 17.0); _mate_(); var P: Player = main.player; P.teleport(World.P.roadside(main.spawn_point(), 1.0, 0.9) + Vector3.UP * 0.2, 0.0); await _w(3.0); main.buddy.come(); await _w(1.0); _free_cam()
	GameState.coins = 9000; Couple.evening(main); var last := -1; var n := 0; while TalkScene.on and n < 19:
		if TalkScene.on.i != last: last = TalkScene.on.i; await _w(0.5); await shot("h_eve%d" % n); n += 1; if TalkScene.on: TalkScene.on.next()
		await get_tree().process_frame
func _free_cam() -> void: pass
func _over(id: String, at_: Vector2) -> Array:      # [middle of the bridge, along the road, along the rail, rail line, metres]
	await _start(id, 9.5); var P := World.P; var X := RailOver.crossings(P, _all_bridges(P)); var best: Array = []; var bd := INF
	for e in X: for c in X[e]: if c[2].distance_to(at_) < bd: bd = c[2].distance_to(at_); best = [e, c]
	var a := P.along(best[0], best[1][0]); var m: Vector3 = a[0]; var l: Dictionary = {}; var ld := INF; for q in main.hubs.lines: if q.k == "rail": var d: float = Hubs.project(q, m)[1]; if d < ld: ld = d; l = q
	var s: float = Hubs.project(l, m)[0]; return [m, (a[1] * Vector3(1, 0, 1)).normalized(), Hubs.at(l, s)[1], l, s, best[0]]
func _all_bridges(P: Place) -> Dictionary:
	var w := {}; for e in P.elen.size(): if P.ebridge(e): w[e] = true
	return w
func p_railover() -> void:
	var B := await _over("chennai_tnagar", Vector2(-317, -600)); var m: Vector3 = B[0]; var r: Vector3 = B[2]; var d: Vector3 = B[1]; main.hud.visible = false; main.player.visible = false; main.player.teleport(m + Vector3.UP * 0.5, 0.0); await _w(3.0); while main.world.loading() < 1.0: await _w(0.5)
	var t := Train.make(B[3], "rail", 1); t._done = B[3].halts.duplicate(); t.s = B[4] + 40.0; main.hubs._root.add_child(t); t.s = B[4] + 40.0; t.speed = 14.0
	_look(m - r * 34.0 + d * 10.0 - Vector3.UP * 3.6, m - Vector3.UP * 1.5, 60); await _w(0.5); await shot("g_over1"); _look(m - d * 60.0 + r * 30.0 + Vector3.UP * 6.0, m, 60); await _w(0.5); await shot("g_over2"); _look(m - d * 26.0 + Vector3.UP * 1.9, m + d * 20.0, 66); await _w(0.4); await shot("g_over3"); _look(m - r * 60.0 - d * 45.0 + Vector3.UP * 14.0, m, 55); await _w(0.4); await shot("g_over4")
func p_railwhere() -> void:
	var B := await _over("chennai_tnagar", Vector2(-317, -600)); var m: Vector3 = B[0]; var d: Vector3 = B[1]; var r: Vector3 = (B[2] * Vector3(1, 0, 1)).normalized(); main.player.teleport(m + Vector3.UP * 0.5, 0.0); await _w(6.0); main.hud.visible = false
	var t := Train.make(B[3], "rail", 1); t._done = B[3].halts.duplicate(); main.hubs._root.add_child(t); t.s = B[4] + 30.0; t.speed = 14.0; print("view AT0 ", main.player.global_position, main.world.chunks.keys()); await _w(0.3); print("view AT ", m, d, r, main.player.global_position, main.world.chunks.keys(), World.P.chunk_of(m))
	for q in [["g_w1", m + r * 30.0 + d * 9.0 - Vector3.UP * 4.0, 60], ["g_w2", m - r * 30.0 - d * 9.0 - Vector3.UP * 4.0, 60], ["g_w3", m - r * 24.0 + d * 30.0 + Vector3.UP * 7.0, 66]]: _look(q[1], m - Vector3.UP * 1.5, q[2]); await _w(0.3); await shot(q[0]); print("view CAM ", get_viewport().get_camera_3d().global_position, main.player.global_position, main.world.chunks.size(), main.world.visible)
	await _start("chennai", 9.5); var X := RailOver.crossings(World.P, World.P.sunk); var c: Array = X.values()[0]; m = Vector3(c[0][2].x, c[0][1], c[0][2].y); main.player.teleport(m + Vector3(0, 1, 0), 0.0); await _w(6.0); main.hud.visible = false; var w := World.P.along(X.keys()[0], c[0][0]); d = w[1]; _look(m - d * 20.0 + Vector3.UP * 3.0, m, 64); await _w(0.4); await shot("g_w4")
## Who could play whom in the story: everyone in rows.
func p_cast() -> void:
	await _start("bengaluru", 10.0); main.hud.visible = false; main.player.visible = false; var O := FilmScene.open_spot(main, main.player.global_position, 14.0, 3.5); var rows := [[], [], [], []]
	for g in ["woman1", "woman2", "woman3", "woman4", "marina", "euro", "asian", "office"]: rows[0].append(["woman_tee", {"skin": Color(0.72, 0.50, 0.36), "guest": {"id": g}}])
	for g in ["william", "college", "survivor", "coat", "man1", "ivan", "family", "citizen"]: rows[1].append(["man_tee", {"skin": Color(0.62, 0.42, 0.29), "guest": {"id": g}}])
	for i in 8: var k: String = ["woman_salwar", "woman_kurta", "woman_sari", "woman_elder"][i / 2]; rows[2].append([k, People.wear(k, 300 + i * 7, [21, 21, 22, 22, 46, 46, 60, 60][i], {})])
	for i in 8: var k: String = ["man_shirt", "man_veshti", "man_lungi", "man_formal"][i / 2]; rows[3].append([k, People.wear(k, 500 + i * 7, [52, 52, 54, 54, 55, 55, 45, 38][i], {})])
	var n := 0
	for R in rows:
		var L := []; for i in R.size(): var r := CharacterRig.make(R[i][0], R[i][1]); main.add_child(r); r.global_position = O * Vector3((i - 3.5) * 0.72, 0, 4.0); r.global_position.y = World.ground(r.global_position) + 0.03; r.rotation.y = O.basis.get_euler().y + PI; r.animate(0.1); L.append(r)
		_look(O * Vector3(0, 1.35, 0.6), O * Vector3(0, 0.95, 4.0), 62); await _w(0.8); await shot("g_cast%d" % n); n += 1; for r in L: r.queue_free()
## The scenes of the story: SAGA="1a:1,3,5" and up to N pictures of each.
func p_saga() -> void:
	var a := OS.get_environment("SAGA").split(":"); var most := int(OS.get_environment("N")) if OS.get_environment("N") != "" else 4; var S: Saga = main.saga; S.play(a[0]); while main.state != main.PLAY: await get_tree().process_frame
	for w in a[1].split(","):
		var n := int(w); S._wait = 99.0; if TalkScene.on is FilmScene: TalkScene.on.i = 9999; TalkScene.on._end()
		await _w(0.2); S._wait = 0.0; S.grown(); main.player.rig.hold(""); S.book().step = n; S.at = -1; var t := 0.0
		while not TalkScene.on is FilmScene and t < 25.0: await get_tree().process_frame; t += get_process_delta_time(); if S.now().get("k", "") == "go" and S.at == n and t > 3.0: break
		if not TalkScene.on is FilmScene: await _w(1.5); await shot("sg%s_%02d_play" % [a[0], n]); continue
		var F: FilmScene = TalkScene.on; F.auto = false; var tot := F.lines.size(); var every := maxi(1, int(ceil(float(tot) / most))); var c := 0
		while TalkScene.on == F and c < most + 1 and F.i < F.lines.size():
			if F.opts.size() > 0: await _w(1.3); await shot("sg%s_%02d_%02d" % [a[0], n, F.i]); c += 1; F.choose(0); continue
			if F.i % every == every - 1 or tot < 4: await _w(2.2); await shot("sg%s_%02d_%02d" % [a[0], n, F.i]); c += 1
			else: await _w(0.45)
			F.next()

## The collar of the shirts from behind, in a talk.
func p_collar() -> void:
	await _start("chennai", 11.0); main.hud.visible = false; var P: Player = main.player; var O := FilmScene.open_spot(main, P.global_position, 10.0, 3.0)
	for i in [83, 93, 32]:
		GameState.outfit = i; Goods.dress(P); P.set_physics_process(false); P.set_process(false); P.global_position = O.origin; P.rig.rotation.y = O.basis.get_euler().y; P.rig.act = ""; for k in 20: P.rig.animate(0.05)
		_look(O * Vector3(-0.5, 1.75, -0.75), O * Vector3(0, 1.5, 0), 40); await _w(1.0); await shot("g_col%d" % i)
		_look(O * Vector3(0.35, 1.68, 0.85), O * Vector3(0, 1.48, 0), 40); await _w(0.6); await shot("g_colt%d" % i)
## The screen while a town is built.
func p_loading() -> void:
	await _start("nagercoil", 11.0); main.menu.show_loading(true, {"name": "Nagercoil", "area": "Kanyakumari district", "state": "Tamil Nadu", "lat": 8.177, "lon": 77.433}); main.menu.set_loading(0.62); await _w(0.6); await shot("d_loading")
## Malls, theatres, the middles of parks and beach corners beside one another.
func p_variety() -> void:
	await _start("nagercoil", 11.0); var P: Player = main.player; main.hud.hide(); P.rig.visible = false; var C: Camera3D = Camera3D.new(); main.add_child(C); C.current = true; C.far = 300; C.fov = 70
	for k in ["mall", "cinema"]:
		var had := {}; var i := 0
		while had.size() < (6 if k == "mall" else 5) and i < 90:
			i += 1; var f := {"t": k, "rk": k, "n": "Place %d" % i, "p": [i * 3.0, 0.0, 0.0], "yaw": 0.0}; var M: Dictionary = Variety.mall(f) if k == "mall" else Variety.film(f); var id: String = M.get("mid", M.get("deco", "")); if had.has(id): continue
			had[id] = true; var R: Interior = Interior.make(f); main.add_child(R); R.global_position = P.global_position + Vector3(0, 400, 0); var o := R.global_position; C.global_position = o + (Vector3(15.6, 7.6, 1.0) if k == "mall" else Vector3(5.5, 3.6, 7.2)); C.look_at(o + (Vector3(2.0, 3.0, -0.4) if k == "mall" else Vector3(-1.0, 2.6, -8.0))); await _w(1.2); await shot("d_var_%s_%s" % [k, id])
			if k == "mall": C.global_position = o + Vector3(5.6, 2.3, 0.9); C.look_at(o + Vector3(10.4, 1.5, -0.2)); await _w(0.5); await shot("d_varm_" + id)
			R.queue_free(); await _w(0.3)
	var n := Node3D.new(); main.add_child(n); n.global_position = P.global_position + Vector3(0, 300, 0); var b := MeshBuilder.new(); b.box("lawn", Vector3.ZERO, Vector3(70, 0.05, 40), Color(0.20, 0.36, 0.12), "t"); var x := 0
	var g := MeshInstance3D.new(); g.mesh = b.commit(); n.add_child(g)
	for q in Variety.PARKS: if q[2] != "fountain": var m := MeshBuilder.new(); Variety.green(m, q[2]); var mi := MeshInstance3D.new(); mi.mesh = m.commit(); n.add_child(mi); mi.position = Vector3(-12 + x * 8.0, 0.05, 0); x += 1
	x = 0
	for q in Variety.SHORES: var m := MeshBuilder.new(); Variety.shore(m, q[3], Vector3.ZERO); var mi := MeshInstance3D.new(); mi.mesh = m.commit(); n.add_child(mi); mi.position = Vector3(-14 + x * 7.0, 0.05, 11); x += 1
	C.global_position = n.global_position + Vector3(0, 6.0, 15.0); C.look_at(n.global_position + Vector3(0, 1.0, 0)); await _w(0.8); await shot("d_var_parks"); C.global_position = n.global_position + Vector3(0, 5.0, 27.0); C.look_at(n.global_position + Vector3(0, 1.0, 11)); await _w(0.8); await shot("d_var_shores")
## The same malls as you see them, with the light of the room.
func p_malls() -> void:
	await _start("nagercoil", 11.0); var P: Player = main.player; main.hud.hide(); var had := {}; var i := 0; var h: Dictionary = main.life.homes()[0]
	while had.size() < 4 and i < 90:
		i += 1; var f := {"t": "mall", "rk": "mall", "n": "Place %d" % i, "p": [h.p[0] + i * 3.0, h.p[1], h.p[2]], "yaw": h.yaw}; var id: String = Variety.mall(f).mid; if had.has(id): continue
		had[id] = true; main.life.go_in(f); await _w(1.0); var o: Vector3 = main.life.room.global_position; P.teleport(o + Vector3(13.0, 5.5, 1.0), 0.0); await _w(0.6); P.rig.visible = false; await _look(o + Vector3(7.0, 7.2, 1.2), o + Vector3(-1.5, 7.3, -0.6), 74.0); await shot("d_mallu_" + id); P.teleport(o + Vector3(4.0, 0.1, 1.6), 0.0); await _w(0.6); P.rig.visible = false; await _look(o + Vector3(5.2, 2.0, 1.5), o + Vector3(10.4, 1.5, -0.3), 70.0); await shot("d_mallg_" + id); main.life.go_out(); await _w(0.4)
## The seventeen working vehicles on a street.
func p_work() -> void:
	await _start("chennai", 15.5); var best := Vector3.ZERO; var P := World.P; var yaw := 0.0; var bw := 0.0
	for i in P.elen.size(): if P.elen[i] > 60.0 and P.ewidth(i) > bw and not P.ebridge(i): var a := P.along(i, P.elen[i] / 2); if a[0].distance_to(main.spawn_point()) < 900.0: bw = P.ewidth(i); best = a[0]; yaw = atan2(a[1].x, a[1].z)
	main.player.teleport(best + Vector3(3, 0.5, 30), 0.0); await _w(6.0); main.hud.visible = false; main.player.hide(); var B := Basis(Vector3.UP, yaw); var o := best; var j := 0; Settings.v.traffic = 0; for c in main.traffic.cars.duplicate(): main.traffic.cars.erase(c); c.queue_free()
	for g in [["cargoauto", "shareauto", "icecream", "parcel"], ["container", "garbage", "gaslorry"], ["hydra", "roller", "towtruck", "harvester"], ["foodtruck", "limo", "minibus"], ["ebus", "vajra", "canelorry"]]:
		var q := []; var x := -5.0; for n in g: var z: Vector3 = Vehicle.SPECS[n].size; x += z.x / 2; var v := Vehicle.make(n, Transform3D(B, o + B * Vector3(x, 0.3, -z.z / 2)), Tasks.PAINT[(j * 3 + q.size() * 2) % Tasks.PAINT.size()][1]); main.add_child(v); q.append(v); x += z.x / 2 + 0.9
		await _w(1.2); _look(o + B * Vector3(-4.5, 2.6, 8.5), o + B * Vector3(x / 2 - 2.9, 1.0, -2.0), 60); await shot("d_wk%da" % j); _look(o + B * Vector3(x + 3.0, 3.0, -14.0), o + B * Vector3(x / 2 - 2.9, 1.1, -3.0), 60); await shot("d_wk%db" % j); j += 1; for v in q: v.queue_free()
## The notebook of the story with its album.
func p_album() -> void:
	await _start("chennai", 10.0); var G: Saga = main.saga; G.on = true; var b := G.book(); b.ch = "1b"; b.step = 0; b.erase("far"); G._album(); print("  ok  " if Saga.album(0) == 6 and Saga.album(1) == 0 else "  FAIL  ", "the childhood is in the album after the first part: ", Saga.album(0), " ", Saga.album(1))
	b.ch = "3a"; b.step = 1; G._album(); print("  ok  " if Saga.album(2) == 6 and Saga.album(1) == 10 else "  FAIL  ", "friends at chapter 3: ", Saga.album(1), " ", Saga.album(2), " ", Saga.album(3), " ", Saga.album(4)); for q in Saga.ALBUM: for i in q[4].size(): if not ResourceLoader.exists("res://assets/story/%s_%02d.jpg" % [q[1], i]): print("  FAIL  missing ", q[1], i)
	main.phone.open(); await _w(0.8); main.phone.show_app("book"); await _w(0.8); await shot("d_album1")
	for s in main.phone.find_children("*", "ScrollContainer", true, false): (s as ScrollContainer).scroll_vertical = 620
	await _w(0.5); await shot("d_album2")
## The four of the story side by side, as they are dressed in it.
func p_four() -> void:
	await _start("chennai", 10.0); main.hud.hide(); var P: Player = main.player; P.rig.hide(); var O := FilmScene.open_spot(main, P.global_position, 10.0, 3.0); var i := 0
	main.traffic.set_process(false); for q in main.traffic.people.duplicate(): q.hide()
	for n in ["Yalini", "Arjun", "Surya"]:
		var c := Saga.cast(n); var r := CharacterRig.make(c.look, c.tint); main.add_child(r); r.global_transform = O * Transform3D(Basis(), Vector3(-1.2 + i * 0.8, 0, 0)); for k in 10: r.animate(0.05)
		_look(O * Vector3(-1.2 + i * 0.8 + 0.25, 1.62, 0.95), O * Vector3(-1.2 + i * 0.8, 1.52, 0), 42); await _w(0.8); await shot("d_four%d" % i); _look(O * Vector3(-1.2 + i * 0.8 + 0.35, 1.72, -0.85), O * Vector3(-1.2 + i * 0.8, 1.55, 0), 42); await _w(0.4); await shot("d_back%d" % i); i += 1
	GameState.outfit = 13; Goods.dress(P); P.set_physics_process(false); P.set_process(false); P.rig.show(); P.global_position = O * Vector3(1.2, 0, 0); P.rig.global_rotation.y = O.basis.get_euler().y; for k in 10: P.rig.animate(0.05)
	_look(O * Vector3(1.45, 1.62, 0.95), O * Vector3(1.2, 1.52, 0), 42); await _w(0.6); await shot("d_four3")
	_look(O * Vector3(0, 1.3, 3.6), O * Vector3(0, 0.95, 0), 50); await _w(0.5); await shot("d_four9")
