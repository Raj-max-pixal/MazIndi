extends Node
## Films the trailer: real pictures of the running game, 24 in a second. godot --fixed-fps 24 --path . -- --script=reel --shot=pooram --out=/folder ; tools/trailer.py cuts them.
var main: Node
var P: Player
var C: Camera3D
var dir := ""
var n := 0
var most := 120
func arg(k: String, d: String) -> String:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--" + k + "="): return a.trim_prefix("--" + k + "=")
	return d
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; dark(true); P = main.player; Settings.use_preset(arg("preset", "HIGH")); Settings.v.adaptive = false; Settings.v.vsync = false; Settings.v.show_fps = false; Settings.apply()
	while main.state != 0: await get_tree().process_frame
	say("menu"); most = int(arg("n", "120")); dir = arg("out", "user://reel") + "/" + arg("shot", "pooram"); DirAccess.make_dir_recursive_absolute(dir); await call("r_" + arg("shot", "pooram")); print("REEL ", dir, " ", n); get_tree().quit()
func start(place: String, hour: float, people := true) -> void:
	dark(true); if not people: Settings.v.npcs = 0; Settings.v.traffic = 0
	GameState.reset(); GameState.mission = 99; GameState.place = place; main.new_game(place); while main.state != 2: await get_tree().process_frame
	GameState.more["tips"] = true; GameState.hour = hour; say("in"); await wait(3.0); say("waited"); main.hud.visible = false
func say(t: String) -> void: print("REEL ", Time.get_ticks_msec() / 1000, " s ", t)
func wait(t: float) -> void: await get_tree().create_timer(t).timeout
func dark(on: bool) -> void: RenderingServer.render_loop_enabled = not on
func ready_here() -> void: while main.world.pending() > 0: await get_tree().process_frame
func look(from: Vector3, to: Vector3, fov := 60.0) -> void:
	if C == null: C = Camera3D.new(); C.far = 4000.0; add_child(C)
	C.fov = fov; C.global_position = from; C.look_at(to); C.make_current()
func soft(t: float) -> float: return t * t * (3.0 - 2.0 * t) * 0.6 + t * 0.4
## f gets 0..1 over the shot and sets the camera.
func roll(f: Callable, count := 0) -> void:
	if count == 0: count = most
	say("roll"); f.call(0.0); dark(false); for i in 3: await get_tree().process_frame
	for i in count:
		f.call(float(i) / maxf(1.0, count - 1)); _quiet(); await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s/%04d.jpg" % [dir, n], 0.95); n += 1; await get_tree().process_frame
	dark(true)
## No speech and no marks above the heads in a film.
func _quiet() -> void:
	for l in main.find_children("*", "Label3D", true, false): if l.billboard != BaseMaterial3D.BILLBOARD_DISABLED: l.visible = false
	for l in main.find_children("*", "Sprite3D", true, false): if l.billboard != BaseMaterial3D.BILLBOARD_DISABLED: l.visible = false
func r_pooram() -> void:
	await start("kochi", 16.5, false); var A := Pooram.at(main); var o := A.y; P.teleport(A.to_global(Vector3(-8, o + 0.4, 8)), 0.0); P.hide(); await ready_here(); await wait(6.0); A.turn = 7.4
	await roll(func(t: float): var k := soft(t); look(A.to_global(Vector3(lerpf(-5.5, 2.2, k), o + lerpf(2.5, 3.5, k), lerpf(3.2, 9.5, k))), A.to_global(Vector3(lerpf(-2.0, 0.0, k), o + 3.0, -3.0)), lerpf(62, 70, k)))
func r_fair() -> void:
	await start("chennai", 3.0, false); var A := FunFair.at(main); var o := A.y; P.teleport(A.to_global(Vector3(0, o + 0.4, 24)), 0.0); P.hide(); await ready_here(); await wait(6.0); A._t = 15.0; A._a = 17.0
	await roll(func(t: float): var k := soft(t); look(A.to_global(Vector3(lerpf(0.4, 0.9, k), o + lerpf(1.9, 4.6, k), lerpf(19.0, 7.0, k))), A.to_global(Vector3(lerpf(0.0, 1.0, k), o + lerpf(4.0, 6.5, k), -14.0)), 72))
func r_dal() -> void:
	await start("srinagar", 9.0, false); var L: Array = main.vehicles.filter(func(v): return v is Boat); var q: Array = L.filter(func(v): return v.kind == "lakehouse"); var sh: Array = L.filter(func(v): return v.kind == "shikara"); var b: Boat = q[0]; var o := Sea.out(b.global_position); P.teleport(b.global_position - o * 34.0 + Vector3.UP * 3.0, 0.0); await ready_here(); await wait(6.0)
	var bn: Boat = sh[0]; for k in sh: if k.global_position.distance_to(b.global_position) < bn.global_position.distance_to(b.global_position): bn = k
	P.enter_vehicle(bn); await wait(1.0); GameInput.virtual = {"forward": 1.0}; await wait(1.5); await roll(func(t: float): var k := soft(t); var c := bn.global_position; var f := bn.global_basis.z; var r := bn.global_basis.x; look(c + f * lerpf(6.5, 2.0, k) + r * lerpf(5.0, 8.0, k) + Vector3.UP * lerpf(1.3, 3.2, k), c + Vector3.UP * 1.0 - f * 1.0, 58)); GameInput.virtual = {}
func r_manali() -> void:
	await start("manali", 10.0); var e: Array = World.P.nearest(P.global_position, 7, 3); var a: Array = World.P.along(e[0], World.P.elen[e[0]] * 0.5); P.teleport(a[0] + Vector3.UP, 0.0); await ready_here(); await wait(5.0)
	await roll(func(t: float): var k := soft(t); look(a[0] + Vector3.UP * lerpf(2.2, 30.0, k) - a[1] * lerpf(4.0, 34.0, k), a[0] + a[1] * 40.0 + Vector3.UP * lerpf(4.0, 9.0, k), 66))
func r_wet() -> void:
	dark(true); Settings.v.traffic = 0; await start("chennai", 4.0); main.weather.set_rain(true, true); var R := World.P; var e := -1
	for i in R.elen.size(): if R.ecls(i) <= 5 and R.elen[i] > 95.0 and not R.ebridge(i) and R.ewidth(i) >= 7.0 and R.along(i, 10.0)[0].distance_to(main.spawn_point()) < 900.0 and (e < 0 or R.elen[i] * minf(R.ewidth(i), 12.0) > R.elen[e] * minf(R.ewidth(e), 12.0)) and R.along(i, 20.0)[1].dot(R.along(i, 80.0)[1]) > 0.97: e = i
	P.teleport(R.along(e, 20.0)[0] + Vector3.UP, 0.0); await wait(4.0); var v := Vehicle.make("bike", Transform3D(Basis(), P.global_position + Vector3(2, 0.3, 0)), Color(0.72, 0.05, 0.05)); main.add_child(v); main.vehicles.append(v)
	await _ride(v, e, 1, 20.0, 11.0, func(t: float): var c := v.global_position; var f := v.global_basis.z; var r := v.global_basis.x; look(c - f * lerpf(5.0, 4.2, t) + r * lerpf(1.6, -0.8, t) + Vector3.UP * lerpf(1.1, 1.7, t), c + f * 6.0 + Vector3.UP * 0.9, 66))
## The player really drives along a street of the map; the camera goes with it.
func _ride(v: Vehicle, e: int, dirn: int, s0: float, speed: float, f: Callable) -> void:
	var R := World.P; var at := func(s: float) -> Array: return R.along(e, clampf(s, 0.5, R.elen[e] - 0.5), dirn) if dirn > 0 else R.along(e, clampf(s, 0.5, R.elen[e] - 0.5), dirn)
	var a: Array = at.call(s0); var side: Vector3 = (a[1] as Vector3).cross(Vector3.UP) * -minf(2.4, R.ewidth(e) * 0.25); v.global_position = a[0] + side + Vector3.UP * 0.35; v.rotation.y = atan2(a[1].x, a[1].z); await wait(0.5); P.enter_vehicle(v); await ready_here(); await wait(1.5); var go := [true]
	var steer := func() -> void:
		var p := R.nearest(v.global_position, 60.0, 4); var s: float = p[1] if p.size() > 1 and p[0] == e else s0; var w: Array = at.call(s + 9.0 * dirn); var to: Vector3 = w[0] + (w[1] as Vector3).cross(Vector3.UP) * -minf(2.4, R.ewidth(e) * 0.25) - v.global_position; var d := wrapf(atan2(to.x, to.z) - v.rotation.y, -PI, PI)
		GameInput.virtual = {"left": clampf(d * 3, 0, 1), "right": clampf(-d * 3, 0, 1), "forward": 1.0 if v.speed < speed else 0.0, "back": 0.0}
	for i in 30: steer.call(); await get_tree().process_frame
	await roll(func(t: float): steer.call(); f.call(t)); GameInput.virtual = {}; go[0] = false
func r_searoad() -> void:
	await start("mumbai", 1.45); var R := World.P; var q: Array = R.shore[447][0]; var a := R.along(447, 320.0); var t_: Vector3 = a[1]; var nn: Vector3 = t_.cross(Vector3.UP).normalized() * float(q[0]); var w := R.ewidth(447) / 2; P.teleport(a[0] + nn * (w + 5.0) + Vector3.UP * 0.8, 0.0); P.hide(); await ready_here(); await wait(8.0); var o: Vector3 = a[0] + Vector3.UP * 0.2
	await roll(func(t: float): var k := soft(t); look(o + nn * lerpf(w + 5.0, w + 24.0, k) - t_ * lerpf(10.0, -6.0, k) + Vector3.UP * lerpf(1.8, 9.0, k), o + nn * lerpf(w + 8.0, 0.0, k) + t_ * 44.0 + Vector3.UP * lerpf(1.0, 5.0, k), 64))
func r_drive() -> void:
	await start("mumbai_bkc", 17.0); var R := World.P; var best := -1; for i in R.elen.size(): if R.ecls(i) <= 4 and R.elen[i] > 130.0 and not R.ebridge(i) and R.ewidth(i) >= 8.0 and R.along(i, 10.0)[0].distance_to(main.spawn_point()) < 1200.0 and (best < 0 or R.ewidth(i) > R.ewidth(best)): best = i
	var a: Array = R.along(best, 20.0); P.teleport(a[0] + Vector3.UP, 0.0); await wait(3.0); var v := Vehicle.make("hyper", Transform3D(Basis(), a[0] + Vector3.UP * 0.4), Color(0.90, 0.30, 0.03)); main.add_child(v); main.vehicles.append(v)
	await _ride(v, best, 1, 20.0, 17.0, func(t: float): var c := v.global_position; var f := v.global_basis.z; var r := v.global_basis.x; var k := soft(t); var g := lerpf(0.5, 2.7, k); look(c + (f * cos(g) + r * sin(g)) * lerpf(5.6, 6.6, k) + Vector3.UP * lerpf(0.7, 1.7, k), c + Vector3.UP * 0.7, 62))
func r_hall() -> void:
	await start("nagercoil", 11.0, false); main.life.go_in({"t": "visit", "rk": "grand", "n": "Varadharajan House", "p": [P.global_position.x, P.global_position.y, P.global_position.z], "yaw": 0.0, "col": {}}); await wait(2.0); main.hud.visible = false; P.rig.hide(); var o: Vector3 = main.life.room.position
	await roll(func(t: float): var k := soft(t); look(o + Vector3(lerpf(2.6, -3.4, k), lerpf(1.5, 2.6, k), lerpf(9.2, 5.0, k)), o + Vector3(lerpf(-1.5, 1.0, k), lerpf(2.0, 2.4, k), -4.5), 80))
func r_stadium() -> void:
	await start("bengaluru", 2.5, false); var D := Stadium.here(main); var g := func(v: Vector3) -> Vector3: return D.to_global(v + Vector3.UP * D.y0)
	D.book()["day"] = GameState.day; P.teleport(g.call(Vector3(6, 0.4, D.out + 14.0)), D.global_rotation.y + PI); await ready_here(); await wait(8.0); P.hide(); D._open(); await wait(3.0); D._cheer = 6.0
	await roll(func(t: float): var k := soft(t); var a := lerpf(0.25, 1.15, k); look(g.call(Vector3(sin(a), 0, cos(a)) * lerpf(D.out + 46.0, D.out * 0.55, k) + Vector3.UP * lerpf(52.0, 15.0, k)), g.call(Vector3(0, 3, 0)), 66))
func r_crowd() -> void:      # where most people are together
	Settings.v.npcs = 90; await start("madurai", 17.0); await ready_here(); await wait(16.0); P.hide(); var L: Array = main.traffic.people.filter(func(q): return is_instance_valid(q) and q.visible).map(func(q): return q.global_position); var best := P.global_position; var most_ := -1
	for p in L: var k := 0; for q in L: if p.distance_to(q) < 9.0: k += 1; if k > most_: most_ = k; best = p
	var fw := Vector3.BACK; var far := 0.0; for i in 16: var d := Vector3(sin(i * TAU / 16), 0, cos(i * TAU / 16)); var q := PhysicsRayQueryParameters3D.create(best + Vector3.UP * 1.6, best + Vector3.UP * 1.6 + d * 14.0, 17); var h := P.get_world_3d().direct_space_state.intersect_ray(q); var l: float = 14.0 if h.is_empty() else best.distance_to(h.position); var see := 0; for p in L: if d.dot((best - p).normalized()) > 0.3: see += 1; if l + see > far: far = l + see; fw = d
	print("NOTE people ", L.size(), " together ", most_); var c := best + fw * 7.5; var r := fw.cross(Vector3.UP); await roll(func(t: float): var k := soft(t); look(c + r * lerpf(-1.6, 1.4, k) + Vector3.UP * lerpf(1.5, 1.9, k) - fw * 1.5 * k, best + Vector3.UP * 1.2, 58))
func r_city() -> void:
	await start("chennai", 5.9); await ready_here(); await wait(6.0); var c: Vector3 = main.spawn_point(); await roll(func(t: float): var k := soft(t); GameState.hour = lerpf(6.0, 6.9, k); main.sky.update(); look(c + Vector3(lerpf(-90.0, 40.0, k), lerpf(26.0, 62.0, k), lerpf(-110.0, -150.0, k)), c + Vector3(20, lerpf(18.0, 10.0, k), 60), 66))
func r_goa() -> void:
	await start("kanyakumari", 1.2, false); await ready_here(); P.hide(); await wait(4.0); var L: Array = main.vehicles.filter(func(v): return v is Boat and v.kind in ["speedboat", "speed", "jetski", "fastboat"]); print("NOTE boats ", main.vehicles.filter(func(v): return v is Boat).map(func(v): return v.kind)); if L.is_empty(): return
	var b: Boat = L[0]; var o := Sea.out(b.global_position); b.rotation.y = atan2(o.x, o.z); P.show(); P.enter_vehicle(b); GameInput.virtual = {"forward": 1.0}; await wait(3.0); await roll(func(t: float): GameInput.virtual = {"forward": 1.0, "left": 0.5 if t > 0.4 else 0.0}; var q := b.global_position; var f := b.global_basis.z; var r := b.global_basis.x; var k := soft(t); look(q + f * lerpf(7.5, -6.0, k) + r * lerpf(4.0, 5.0, k) + Vector3.UP * lerpf(1.2, 2.4, k), q + Vector3.UP * 0.6, 60)); GameInput.virtual = {}
func r_logo() -> void: dark(false); await wait(2.0); await roll(func(_t: float): pass, 60)

## A wide straight street near the start.
func _wide(w := 9.0, l := 110.0) -> int:
	var R := World.P; var best := -1; for i in R.elen.size(): if R.ecls(i) <= 6 and R.elen[i] > l and not R.ebridge(i) and R.ewidth(i) >= w and R.along(i, 10.0)[0].distance_to(main.spawn_point()) < 1500.0 and R.along(i, 10.0)[1].dot(R.along(i, l - 8.0)[1]) > 0.985 and (best < 0 or R.ewidth(i) > R.ewidth(best)): best = i
	return best
func _model(id: String, at: Vector3, yaw: float, col: Color) -> Node3D:
	var k: String = Motors.CAT[id][2]; var m := Vehicle.model(k, col); Makers.wear(m, id); main.add_child(m); m.global_position = Vector3(at.x, World.ground(at + Vector3.UP * 2.0) + 0.02, at.z); m.rotation.y = yaw; return m
## The showroom street: models on both sides, the camera walks between them.
func r_fleet() -> void:
	Settings.v.traffic = 0; Settings.v.npcs = 0; await start("chennai", 17.1, false); Lite.later = false; var e := _wide(); var R := World.P; var a: Array = R.along(e, 12.0); P.teleport(a[0] + Vector3.UP, 0.0); P.hide(); await ready_here(); await wait(3.0); var t_: Vector3 = a[1]; var r := t_.cross(Vector3.UP).normalized(); var yaw := atan2(t_.x, t_.z)
	for v in main.vehicles: if is_instance_valid(v) and v.global_position.distance_to(a[0]) < 160.0: v.hide()
	var L := ["hinode_asura_r", "bavani_vaanam_turbo", "royal_crest_ghostly", "maveeran_thaar", "tomoe_suprana", "kuruvi_jimna", "iron_canyon_kuthirai_500", "bergfalk_x_five", "puli_gt", "begum_1957", "iron_canyon_minvetta", "hoshi_civica", "thalaivar_sumo_classic", "wingham_continent", "furioso_kaatru", "kuruvi_brezza-kaatru", "bergfalk_m_four", "raja", "volta_why", "maveeran_scorpia_n", "tomoe_corola", "volta_ess"]
	var keys := Motors.CAT.keys(); L = L.filter(func(q): return q in keys); var more := keys.filter(func(q): return Motors.CAT[q][2] in Shapes.CARS and not q in L); while L.size() < 24: L.append(more[(L.size() * 7) % more.size()])
	print("NOTE fleet ", L); var w := minf(R.ewidth(e) * 0.5, 6.4); var cols := [Color(0.05, 0.16, 0.55), Color(0.62, 0.05, 0.04), Color(0.90, 0.90, 0.92), Color(0.85, 0.48, 0.03), Color(0.04, 0.05, 0.06), Color(0.05, 0.34, 0.20), Color(0.55, 0.57, 0.60), Color(0.80, 0.68, 0.10)]
	for i in L.size(): var sd := 1.0 if i % 2 == 0 else -1.0; var q: Array = R.along(e, 14.0 + (i / 2) * 5.2); _model(L[i], q[0] + r * sd * w * 0.80, yaw + PI - sd * 0.72, cols[(i * 3) % cols.size()])
	await wait(1.0); await roll(func(t: float): var k := lerpf(t, soft(t), 0.5); var q: Array = R.along(e, 5.0 + 50.0 * k); var z: Array = R.along(e, 16.0 + 50.0 * k); look(q[0] + Vector3.UP * lerpf(1.15, 2.3, k) + r * sin(k * 5.0) * 0.6, z[0] + Vector3.UP * 0.55 + r * sin(k * 6.0) * 1.5, 64))
## The five of the owner, side by side along the coast.
func r_five() -> void:
	Settings.v.traffic = 0; Settings.v.npcs = 0; await start("chennai", 17.2, false); var e := _wide(9.0, 190.0); if e < 0: e = _wide(8.0, 130.0)
	var R := World.P; var a: Array = R.along(e, 20.0); P.teleport(a[0] + Vector3.UP, 0.0); P.hide(); await ready_here(); await wait(3.0); var t_: Vector3 = a[1]; var r := t_.cross(Vector3.UP).normalized(); var yaw := atan2(t_.x, t_.z); var M := []
	for v in main.vehicles: if is_instance_valid(v) and v.global_position.distance_to(a[0]) < 220.0: v.hide()
	var Q := [["hinode_asura_r", 0.0, 9.0, Color(0.03, 0.10, 0.48)], ["iron_canyon_kuthirai_500", -2.6, 3.0, Color(0.62, 0.03, 0.03)], ["furioso_kaatru", 2.6, 3.5, Color(0.88, 0.36, 0.02)], ["iron_canyon_minvetta", -2.4, -4.5, Color(0.88, 0.68, 0.05)], ["bavani_vaanam_turbo", 2.5, -3.5, Color(0.80, 0.82, 0.84)]]
	for i in Q.size(): var m := _model(Q[i][0], a[0], yaw, Q[i][3]); var d := TrafficCar.driver(Motors.CAT[Q[i][0]][2], i * 7 + 3); m.add_child(d); M.append([m, m.find_children("wheel*", "MeshInstance3D", true, false)])
	await wait(1.0); var len: float = R.elen[e]; await roll(func(t: float):
		var s := 16.0 + (len - 50.0) * t * 0.8; for i in Q.size():
			var q: Array = R.along(e, clampf(s + Q[i][2] + sin(t * 5.0 + i) * 1.2, 1.0, len - 1.0)); var m: Node3D = M[i][0]; var p: Vector3 = q[0] + r * Q[i][1]; m.global_position = Vector3(p.x, World.ground(p + Vector3.UP * 2.0) + 0.01, p.z); m.rotation.y = atan2(q[1].x, q[1].z); for w in M[i][1]: w.rotation.x = s / 0.34
		var c: Vector3 = R.along(e, s + 2.0)[0]; var k := soft(t); var g := lerpf(0.35, 1.25, k); look(c + (t_ * cos(g) + r * sin(g)) * lerpf(17.0, 10.5, k) + Vector3.UP * lerpf(0.9, 2.4, k), c + t_ * 1.5 + Vector3.UP * 0.7, 50))
## Faces: one short look at each of them, with the sun on the face and the street behind out of focus.
func r_faces() -> void:
	await start("chennai", 8.2); var e := _wide(7.0, 60.0); var R := World.P; var a: Array = R.along(e, 24.0); P.teleport(a[0] + Vector3.UP, 0.0); P.hide(); await ready_here(); await wait(8.0)
	var sun := Vector3(0.5, 0, 0.8); for l: DirectionalLight3D in main.find_children("*", "DirectionalLight3D", true, false): if l.visible and l.light_energy > 0.2: sun = l.global_basis.z * Vector3(1, 0, 1); break
	sun = sun.normalized(); var t_: Vector3 = a[1]; var f := t_ if t_.dot(sun) > 0 else -t_; f = (f + sun * 0.35).normalized(); var r := f.cross(Vector3.UP).normalized(); var yaw := atan2(f.x, f.z)
	var L := ["college", "euro", "william", "afro", "survivor", "asian", "coat", "masked"]; var A := ["laugh", "talk", "", "laugh", "talk", "", "fold", "fold"]; var cuts := most / L.size()
	C = Camera3D.new(); C.far = 4000.0; add_child(C); var at := CameraAttributesPractical.new(); at.dof_blur_far_enabled = true; at.dof_blur_far_distance = 3.4; at.dof_blur_far_transition = 9.0; at.dof_blur_amount = 0.09; C.attributes = at
	for i in L.size():
		var fem: bool = "woman_tee" in Guests.ALL[L[i]].looks or "woman_kurta" in Guests.ALL[L[i]].looks; var look_ := "woman_tee" if fem else "man_tee"; var g := CharacterRig.make(look_, {"guest": Guests.wear(L[i], i * 5 + 2), "who": People.who(look_, 3)}); main.add_child(g); var p: Vector3 = a[0]; p.y = World.ground(p + Vector3.UP * 2.0); g.global_position = p; g.rotation.y = yaw + (0.25 if i % 2 else -0.2); g.act = A[i]
		for k in 40: g.animate(0.03)
		await get_tree().process_frame; var eye := p + Vector3.UP * (1.50 if fem else 1.60); var sd := 1.0 if i % 2 else -1.0
		await roll(func(t: float): g.animate(1.0 / 24.0); look(eye + f * lerpf(1.75, 1.45, t) + r * sd * lerpf(0.55, 0.35, t) + Vector3.UP * 0.04, eye + r * sd * 0.16 - Vector3.UP * 0.05, 31), cuts)
		g.queue_free()
## One man and his program: the rules stand beside him while he walks.
func r_ways() -> void:
	Settings.v.npcs = 50; await start("madurai", 16.0); await ready_here(); await wait(6.0); P.hide(); var who: Npc = null; var bd := 1e9
	for q: Npc in main.traffic.people: if is_instance_valid(q) and q.named == "" and q.e >= 0 and q.state in ["act", "commute"] and q.rig.speed > 0.5 and World.P.ewidth(q.e) > 6.0 and not Ways.ROADS.is_empty():
		var o := q.global_position + Vector3.UP * 1.5; var b0 := Basis(Vector3.UP, q.rotation.y); var sp := P.get_world_3d().direct_space_state; if not [Vector3(1.4, 0.2, 3.2), Vector3(0, 6, 0), Vector3(-2, 0, 3), Vector3(0, 0, 8), Vector3(-0.3, -0.9, 7), Vector3(1.0, -0.9, 6), Vector3(1.8, -0.6, 5)].all(func(z): return sp.intersect_ray(PhysicsRayQueryParameters3D.create(o, o + b0 * z, 25)).is_empty()): continue
		var d := q.global_position.distance_to(P.global_position); if d < bd: bd = d; who = q
	if who == null: print("NOTE nobody walks"); return
	var W := who.brain.ways; var cl := CanvasLayer.new(); main.add_child(cl); var box := PanelContainer.new(); var sb := StyleBoxFlat.new(); sb.bg_color = Color(0.02, 0.03, 0.05, 0.78); sb.border_color = Color(1.0, 0.72, 0.15); sb.border_width_left = 5; sb.set_content_margin_all(22); box.add_theme_stylebox_override("panel", sb); cl.add_child(box); box.position = Vector2(700, 110); box.scale = Vector2.ONE * 0.9; var l := Label.new(); l.add_theme_font_size_override("font_size", 23); l.add_theme_constant_override("line_spacing", 7); box.add_child(l)
	var T := "%s, %s
his own program no. %d

" % [who.brain.name, who.brain.job, who.brain.id] if not who.brain.look.begins_with("woman") else "%s, %s
her own program no. %d

" % [who.brain.name, who.brain.job, who.brain.id]
	for q in W.rules: T += "WHEN %s
    DO %s
" % [Ways.WHEN[q[0]], Ways.DO[q[1]][2]]
	T += "AT A CORNER: %s" % Ways.ROADS[W.road]; l.text = T; P.teleport(who.global_position - Basis(Vector3.UP, who.rotation.y).z * 16.0 + Vector3(0, 0.5, 0), 0.0); P.hide(); var yaw := [who.rotation.y]; var cp := [Vector3.ZERO]
	await roll(func(t: float):
		l.visible_ratio = clampf(t * 1.9, 0.0, 1.0); yaw[0] = lerp_angle(yaw[0], who.rotation.y, 0.05); var c := who.global_position; if cp[0] == Vector3.ZERO: cp[0] = c
		cp[0] = (cp[0] as Vector3).lerp(c, 0.4); var b := Basis(Vector3.UP, yaw[0]); look(cp[0] + b * Vector3(lerpf(1.0, 1.7, t), 1.65, 3.0), cp[0] + b * Vector3(0.72, 1.12, 0.0), 46))
