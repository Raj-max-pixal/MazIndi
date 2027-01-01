extends "res://tests/late_story.gd"
## Tests of the delivery rider, the chase, Delhi and the third hero.
func v9_probe() -> void:
	Settings.v.npcs = 0; Settings.v.traffic = 0
	for id in ["nagercoil", "kanyakumari", "chennai", "madurai", "varanasi", "alappuzha", "delhi"]:
		await town(id); var Q := World.P; var c := main.spawn_point() as Vector3
		for l in main.hubs.lines: printerr("LINE ", id, " ", l.k, " ", int(l.len), " halts ", l.halts.map(func(h): return int(Vector2(h.halt.x - c.x, h.halt.z - c.z).length()) if h.has("halt") else h.keys()))
		var best := 1e9; var w := Vector3.ZERO; for r in range(40, int(Q.R), 20): for i in 48: var p := c + Vector3(cos(i * TAU / 48), 0, sin(i * TAU / 48)) * r; if best > 1e8 and absf(p.x) < Q.R - 80 and absf(p.z) < Q.R - 80 and Q.height(p.x, p.z) < -1.4: best = r; w = p
		printerr("WATER ", id, " ", best, " sea ", Q.sea, " kind ", Sea.kind)
func _press_key(e: InputEvent) -> void:
	e.pressed = true; Input.parse_input_event(e); await get_tree().process_frame; await get_tree().process_frame; var f := e.duplicate(); f.pressed = false; Input.parse_input_event(f); await get_tree().process_frame; await get_tree().process_frame
## Every board can be reached with the arrow keys and with the gamepad.
func v9_boards() -> void:
	for pad in [false, true]:
		for p in ["main", "pause"]:
			main.menu.open(p); for i in 5: await get_tree().process_frame
			var all := []; for h in main.menu.root.find_children("*", "Button", true, false): if h.is_visible_in_tree() and h.focus_mode != Control.FOCUS_NONE and not h.disabled and h.get_parent() is Hang: all.append(h)
			var seen := {}; var dirs := ["down", "right", "down", "left", "down", "right", "right"]
			for i in 160:
				var o := get_viewport().gui_get_focus_owner(); if o: seen[o] = 1
				var d: String = ["down", "right", "up", "left"][randi() % 4] if i > 40 else ("down" if i % 14 != 13 else "right"); var e: InputEvent
				if pad: var j := InputEventJoypadButton.new(); j.button_index = {"down": JOY_BUTTON_DPAD_DOWN, "up": JOY_BUTTON_DPAD_UP, "left": JOY_BUTTON_DPAD_LEFT, "right": JOY_BUTTON_DPAD_RIGHT}[d]; e = j
				else: var k := InputEventKey.new(); k.keycode = {"down": KEY_DOWN, "up": KEY_UP, "left": KEY_LEFT, "right": KEY_RIGHT}[d]; k.physical_keycode = k.keycode; e = k
				await _press_key(e); if pad and p == "pause" and i < 30: var z := get_viewport().gui_get_focus_owner(); print("NOTE ", d, " -> ", z.text if z is Button else z, " page ", main.menu.visible)
			var todo := seen.keys().filter(func(b): return is_instance_valid(b) and b is Control and b.is_visible_in_tree()); while not todo.is_empty():      # the rest without chance: where each board leads
				var c: Control = todo.pop_back(); for q in 4: var z := c.find_valid_focus_neighbor([SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM][q]); if z and not seen.has(z): seen[z] = 1; todo.append(z)
			var miss := all.filter(func(b): return not seen.has(b)).map(func(b): return b.text); ok(all.size() > 8 and miss.size() < 1, "%s %s: all boards reached" % ["gamepad" if pad else "keyboard", p], [all.size(), miss])
	main.menu.close()
## The opening film: plays, can be skipped, ends by itself, gives the game back.
func v9_film() -> void:
	main.menu.open("main"); await secs(0.2); var n := [0]; main.show_trailer(func(): n[0] += 1); var T2: Trailer = main.trailer; ok(T2 != null and T2.t >= 0.0, "it runs", T2.t if T2 else -1); await secs(0.4)
	await _press_key(_key(KEY_SPACE)); ok(main.trailer != null and is_instance_valid(main.trailer) and n[0] == 0, "not skipped in the first moment"); await secs(1.2); await _press_key(_key(KEY_SPACE)); await secs(0.6); ok(n[0] == 1, "a key skips it, and the game goes on once", n[0]); ok(not is_instance_valid(main.trailer) or main.trailer == null, "it is gone")
	ok(not get_viewport().disable_3d or main.state != main.PLAY, "the world is drawn again", get_viewport().disable_3d)
	main.show_trailer(func(): n[0] += 1); await secs(3.0); main.trailer.t = 45.6; await secs(1.5); ok(n[0] == 2, "it ends by itself", n[0])
func _key(k: Key) -> InputEventKey: var e := InputEventKey.new(); e.keycode = k; e.physical_keycode = k; return e
func _said(t := 3.0) -> void: await secs(0.3); var n := 0; while main.missions.talking() and n < 8: n += 1; main.missions.advance(); await secs(0.2)
func _finish(id: String) -> void:
	for i in 60:
		await secs(0.25); if id in GameState.done: break
		if main.missions.talking(): main.missions.advance()
	print("NOTE end step ", GameState.step, " ", main.missions.step().get("type", ""), " stars ", main.traffic.law.stars())
func _at_step(i: int, n: String) -> void: ok(GameState.step == i, n, "step %d" % GameState.step)
func v9_box() -> void:
	await town("mumbai"); var M: Missions = main.missions; var B: BoxRider = T.box; ok(M.people.has("Marudhu"), "the angry cook is there"); ok(B.spot("sea") != Vector3.INF, "water to swim in", [B._sea, B._land, Sea.depth(B._sea), B._sea.distance_to(B._land)]); ok(M.data.missions.size() == 36, "missions", M.data.missions.size())
	await to(B.spot("bike")); await mission_("031", 1); ok(is_instance_valid(B.bike) and P.global_position.distance_to(B.bike.global_position) < 8.0, "the yellow motorbike stands there", P.global_position.distance_to(B.bike.global_position)); await secs(0.6); ok(is_instance_valid(B._bag) and B._bag.get_parent() == P.rig.skel, "the box is on the back")
	P.enter_vehicle(B.bike); GameInput.virtual = {"forward": 1.0, "stance": 1.0}; for i in 40: await secs(0.5); if GameState.step != 1: break
	GameInput.virtual = {}; _at_step(2, "rode standing"); print("NOTE ", B.stood); await secs(1.0)
	var L: LocalTrain = T.local; var R: TrainRide = T.train; ok(is_instance_valid(L.T), "a train waits"); await to(L.spot("")); L.T._hold = 0.0; L._go = true; R.catch_([L.T, 1, 1.0, 9.5]); await secs(1.0); _at_step(3, "in the door of the train")
	await tap("jump"); await secs(2.4); ok(R.st == "roof", "on the roof", R.st); await tap("emote"); await secs(0.5); ok(R.dance.begins_with("dance"), "dances on the roof", R.dance); ok(P.rig.act == R.dance, "you see it", P.rig.act); GameState.health = 100; for i in 16: await secs(0.5); if R.dance == "" and R._lay <= 0: await tap("emote")
	_at_step(4, "danced long enough"); R.let_go(); await secs(1.5); _at_step(5, "off the train"); await to(B._land); await secs(1.0); ok(is_instance_valid(B.boat), "the boat is there"); var c := B.boat.global_position; ok(Sea.depth(c) > 1.5, "in deep water", Sea.depth(c))
	var d0 := P.global_position.distance_to(c); P.velocity = Vector3.ZERO; main.cam.yaw = toward(c) + PI
	for i in 200: main.cam.yaw = toward(c) + PI; GameInput.virtual = {"forward": 1.0, "sprint": 1.0}; await secs(0.5); if P.global_position.distance_to(c) < 4.0: break
	GameInput.virtual = {}; ok(P._swim > 0.5, "you swim", [P._swim, d0]); ok(P.global_position.distance_to(c) < 4.6, "reached the boat", P.global_position.distance_to(c)); var had := GameState.coins; await tap("interact"); await secs(0.6); _at_step(6, "the food is there"); await _said(); await secs(0.5); await _said(); ok("031" in GameState.done, "mission done"); ok(GameState.coins >= had + 1600, "paid", GameState.coins - had); await secs(0.8); ok(not is_instance_valid(B._bag), "the box is off")
func v9_red() -> void:
	await town("chennai"); var C: RedChase = T.red; var p := C.spot(""); ok(p != Vector3.INF and C.len_ > 350.0, "a long way", C.len_); await to(p + Vector3(3, 0, 0)); await mission_("032", 1); ok(is_instance_valid(C.car) and C.jeeps.size() == 2, "a red car and two jeeps"); ok(C.things.size() > 12, "a market", C.things.size()); var t0 := C.things.size()
	P.enter_vehicle(C.car); await secs(0.2); ok(C.st == "run", "it starts"); var worst := 0.0; var s := 12.0; var a := 0.0; var stuck := 0; var back := 0
	for i in 4600:      # an own driver: along the middle of the way
		if C.st != "run" or GameState.step != 1 or not is_instance_valid(C.car): break
		var h := C.car.global_position; while s < C.len_ - 1.0 and (C.at(s)[0] - h).length() < 9.0: s += 1.0
		var g: Vector3 = C.at(s)[0] - h; var f: Vector3 = C.car.global_basis.z; var e := angle_difference(atan2(f.x, f.z), atan2(g.x, g.z)); GameInput.virtual = {"forward": 1.0 if C.car.speed < (15.0 if absf(e) < 0.3 else 6.0) else 0.0, "left": clampf(e * 2.2, 0, 1), "right": clampf(-e * 2.2, 0, 1)}; if C.car.speed > 9.0 and absf(e) > 0.6: GameInput.virtual["back"] = 1.0
		stuck = stuck + 1 if absf(C.car.speed) < 0.8 and i > 120 else 0; if stuck > 40: stuck = 0; back = 75; print("NOTE stuck at ", h, " ", C.car.get_slide_collision_count(), " ", C.car.get_last_slide_collision().get_collider() if C.car.get_last_slide_collision() else "", " ", what_(C.car))
		if back > 0: back -= 1; GameInput.virtual = {"back": 1.0, "left": clampf(-e * 2.2, 0, 1), "right": clampf(e * 2.2, 0, 1)}
		await get_tree().physics_frame; if not is_instance_valid(C.car): break
		a += C.car.speed / 60.0; if i % 240 == 0: print("NOTE car ", h, " v ", C.car.speed, " goal ", int(h.distance_to(C.goal)), " jeep ", C.jeeps[0].global_position.distance_to(h), " s ", s, " left ", int(C.left), " held ", C.held)
		if i > 300: worst = maxf(worst, C.jeeps[0].global_position.distance_to(h))
	GameInput.virtual = {}; ok(C.stats.done == 1, "driven to the end", C.stats); ok(a > 300, "metres", a); ok(worst < 70.0, "the jeeps keep up", worst); ok(C.stats.boxes > 0, "boxes flew", C.stats.boxes); ok(C.st == "film" and C._lens and C._lens.current, "the director shows the take", [C.st, C.track.size()]); var seen := []; for i in 120:
		await secs(0.1); if C.st != "film" or C._lens == null: break
		if i % 29 == 12: var q := C._lens.global_position; seen.append([snappedf(q.distance_to(C.car.global_position), 0.1), q.y > World.ground(q) + 0.2, C._lens.is_position_in_frustum(C.car.global_position + Vector3.UP * 0.6)]); print("NOTE film ", seen[-1])
	ok(seen.size() == 3 and seen.all(func(q): return q[1]) and C._lens == null and main.cam.cam.current and GameInput.enabled and P.vehicle, "three cameras, then you drive on", seen)
	_at_step(2, "next step"); for i in 60: await secs(0.1); if main.missions.talking() or not P.vehicle or i > 55: break
	GameInput.virtual = {}; await secs(1.8); await _said(); await secs(1.0); _at_step(3, "now the real police"); ok(main.traffic.law.stars() == 2, "two stars", main.traffic.law.stars()); main.traffic.law.clear(); await secs(1.5); await _finish("032"); ok("032" in GameState.done, "mission done")
	await mission_("032", 1); await to(C.spot("")); P.enter_vehicle(C.car); await secs(0.3); for i in 16: await secs(0.5); if C.stats.caught > 0: break
	ok(C.stats.caught == 1 and P.vehicle == null and GameState.step == 1, "standing still: they catch you, once more", [C.stats, GameState.step])
	C.arrive(); C.spot(""); ok(C.len_ > 350.0, "the second visit has the long way too", C.len_)
func what_(v: Vehicle) -> String:
	var q := v.get_last_slide_collision(); if q == null or not is_instance_valid(q.get_collider()): return ""
	var o: Node = q.get_collider(); var t := ""; var u := o; while u and t.count("<") < 3: t += "<%s %s" % [u.name, u.get_script().resource_path.get_file() if u.get_script() else u.get_class()]; u = u.get_parent()
	return t + " %s kind %s speed %s at %s" % [q.get_position(), o.get("kind"), o.get("speed"), o.global_position]
func v9_scam() -> void:
	await town("delhi"); var D: DelhiDays = T.days; var M: Missions = main.missions; await to(D.spot("cart") + Vector3(0, 0, 1)); await mission_("033", 1); ok(is_instance_valid(D.cart), "a food cart"); var c := GameState.coins; D._eat(); await secs(6.0); ok(P._emote == "doubled", "stomach pain", P._emote); await secs(4.5); ok(main.life.room != null and main.life.room.f.t == "hospital", "wakes up in hospital"); ok(Weather.rain > 0.6, "it rains", Weather.rain); await secs(4.5); main.life.go_out(); await secs(1.0); _at_step(2, "outside again")
	await secs(1.0); ok(is_instance_valid(D.lift), "the white car"); await to(D.spot("door")); for i in 20: await secs(0.5); if D.lift.is_physics_processing(): break
	ok(D._s >= D._path.size() - 1.5 and D.lift.is_physics_processing(), "it has come", [D._s, D._path.size()]); ok(P.global_position.distance_to(D.lift.global_position) < 12.0, "near you", P.global_position.distance_to(D.lift.global_position)); P.enter_vehicle(D.lift); await secs(7.0); ok(D._i > 0, "he talks", D._i); ok(is_instance_valid(D.rider) and D.rider.get_parent() == D.lift, "and sits inside")
	var q := M.spot("hotel#0"); D.lift.global_position = World.P.roadside(q, 1.0, -1.5) + Vector3.UP * 0.4; D.lift.speed = 0.0; await secs(1.0); _at_step(3, "at the restaurant"); await to(M.marker); await secs(0.6); ok(main.life.asking(), "the bill"); if main.life.asking(): M._chosen(M.step(), M.step().options[0]); await secs(0.4)
	_at_step(4, "after the bill"); M.finish_step(); await secs(1.2); ok(main.traffic.law.stars() == 2, "police", main.traffic.law.stars()); main.traffic.law.clear(); await secs(1.5); await _finish("033"); ok("033" in GameState.done, "mission done")
func v9_lights() -> void:
	await town("delhi"); GameState.hour = 21.0; var D: DelhiDays = T.days; var M: Missions = main.missions; var p := D.spot("room"); await to(p); await mission_("034", 1); await tap("interact"); await secs(0.8); var L: Life = main.life; ok(L.room != null and L.room.kind == "rented", "in the rented room", L.room.kind if L.room else ""); if L.room == null: return
	await _use("delhi_tea"); ok(not D.tea, "no tea before the sleep"); await _use("delhi_sleep"); await secs(6.0); ok(D.slept and absf(GameState.hour - 6.6) < 0.5, "slept until morning", GameState.hour); await _use("delhi_tea"); await secs(5.5); ok(D.tea, "tea and flat bread"); L.go_out(); await secs(1.0); _at_step(2, "out into the morning"); ok(main.missions.people.has("Farida"), "Farida")
	GameState.step = 5; M.begin(); await secs(1.0); var y := D.spot("yard"); ok(y != Vector3.INF, "a square", y); await to(y + Vector3(0, 0, 2)); await secs(1.5); ok(DayNight.dark(), "it is night", GameState.hour); ok(is_instance_valid(D.party) and D._dancers.size() > 5, "people dance", D._dancers.size())
	for i in 7: var l: Vector3 = D.party.global_position + D._lights[i][0]; P.teleport(l + Vector3(0.5, 0.2, 0), toward(l)); await secs(0.5); await tap("interact"); await secs(0.3); if i == 0: ok(D.lit == 1, "a lamp burns after [E]", D.lit)
	for i in 7: D._light_(i)
	ok(D.lit == 7, "all lamps", D.lit); P.teleport(y + Vector3(0, 0.2, 1), 0.0); await secs(1.2); await tap("emote"); await secs(7.5); _at_step(6, "danced"); await _finish("034"); ok("034" in GameState.done, "mission done"); ok(main.save() != false, "saved")
func v9_cloth() -> void:
	for k in ["woman_tee", "woman_kurta", "woman_salwar", "hero_jacket", "man_shirt"]:
		var B := Wardrobe.body(k); print("NOTE joints ", k, " chest ", B.joints[2], " neck ", B.joints[3], " sh ", B.joints[6], " el ", B.joints[7], " hand ", B.joints[8])
		for n in B.at:
			var a: Array = B.mesh.surface_get_arrays(B.at[n]); var v: PackedVector3Array = a[0]; var lo := Vector3.ONE * 9; var hi := -lo; for p in v: lo = lo.min(p); hi = hi.max(p)
			print("NOTE   ", n, " ", v.size(), " lo ", lo, " hi ", hi)

## Rayan, Arjun, Yazhini: each keeps face, hair and clothes; old saves keep theirs.
func v9_three() -> void:
	await street(); var o0 := GameState.outfit; GameState.more["cut"] = "afro01"; GameState.more["beard"] = "goatee"; Goods.dress(P); ok(HeroChoice.title() == "Rayan", "Rayan first", HeroChoice.title())
	HeroChoice.be("arjun", P); await secs(0.3); ok(P.look.begins_with("hero") and GameState.more.cut == "short03" and GameState.more.beard == "stubble", "Arjun has a face of his own", [P.look, GameState.more.cut]); ok(GameState.outfit == HeroChoice.arjuns(), "and his hoodie", Goods.OUTFITS[GameState.outfit][0])
	HeroChoice.be("woman", P); await secs(0.3); ok(P.look == "woman_tee" and GameState.outfit == HeroChoice.jacket(), "Yazhini in the black jacket", Goods.OUTFITS[GameState.outfit][0]); var W := P.rig.skel.get_children().filter(func(c): return c.has_meta("worn")).size(); ok(W >= 7, "jacket, peacock, tail, band, bangles, earrings", W)
	main.life.wear(HeroChoice.first() + 1); await secs(0.2); ok(P.look == "woman_kurta" and P.rig.skel.get_children().filter(func(c): return c.has_meta("worn")).size() < W, "other clothes: no jacket"); main.life.wear(HeroChoice.jacket()); await hold({"forward": 1.0, "sprint": 1.0}, 1.5); ok(P.velocity.length() > 2.0, "runs")
	ok(main.save(), "saved"); GameState.more["hero"] = ""; GameState.load_game(); ok(HeroChoice.now() == "woman" and GameState.outfit == HeroChoice.jacket(), "kept in the save"); HeroChoice.be("", P); await secs(0.3); ok(GameState.more.cut == "afro01" and GameState.more.beard == "goatee" and GameState.outfit == o0, "Rayan looks as before", [GameState.more.cut, GameState.outfit])
	ok(HeroChoice.first() == Goods.FIRST.size() + Wardrobe.more().size(), "old numbers of clothes stay", HeroChoice.first()); ok(not HeroChoice.hers(HeroChoice.jacket() - 1), "the hoodies keep their place")
## The vehicle under you is taken away: you stand beside it, and the game goes on.
func v9_taken() -> void:
	await town("chennai"); var o := P.global_position; for k in ["bike", "car", "bus"]:
		var v: Vehicle = Vehicle.make(k, Transform3D(Basis.IDENTITY, o + Vector3(2, 0.2, 0))); main.add_child(v); main.vehicles.append(v); await secs(0.3); P.enter_vehicle(v); await secs(0.5); ok(P.vehicle == v, k + ": you sit on it"); v.speed = 8.0; await secs(0.2); main.vehicles.erase(v); v.queue_free(); await secs(0.6)
		ok(P.vehicle == null and P.rig.visible and P.is_on_floor(), k + ": taken away, you stand", [P.vehicle, P.rig.visible, P.is_on_floor()])
## The River Run: bikes on both sides, the woman with the fruit, over the steps into the water.
func v9_riverrun() -> void:
	await town("varanasi"); var C: RiverRun = T.run; var p := C.spot(""); ok(p != Vector3.INF and C.len_ > 250.0, "a way to the river", C.len_); if p == Vector3.INF: return
	await to(p + Vector3(2, 0, 0)); await mission_("035", 1); ok(is_instance_valid(C.scooter) and C.bikes.size() == 2, "a scooter and two bikes"); ok(C.bikes.all(func(b): return b.has_node("driver") and b.has_node("second")), "two riders on each")
	P.enter_vehicle(C.scooter); await secs(0.2); ok(C.st == "run", "it starts"); var R: RiverSteps = T.river; var s := 8.0; var stuck := 0; var back := 0; var worst := 0.0; var slow := 0
	for i in 7000:
		if C.st != "run" or P.vehicle != C.scooter: break
		var v := C.scooter; var h := v.global_position; var g: Vector3; while s < C.len_ - 1.0 and (C.at(s)[0] - h).length() < 7.0: s += 1.0
		var q := R.n.to_local(h); var top := R.at(R.W - 2.0, 0, -4.5); g = C.at(s)[0] - h
		if s >= C.len_ - 2.0 or absf(q.x) < R.W + 3.0 and q.z > -9.0 and q.z < 40.0: g = (top if Vector2(q.x - R.W + 2.0, q.z + 4.5).length() > 2.5 and q.z < -2.5 else R.at(R.W - 2.0, 0, 60.0)) - h
		var e := angle_difference(atan2(v.global_basis.z.x, v.global_basis.z.z), atan2(g.x, g.z)); GameInput.virtual = {"forward": 1.0 if v.speed < (11.0 if absf(e) < 0.3 else 4.0) else 0.0, "left": clampf(e * 2.4, 0, 1), "right": clampf(-e * 2.4, 0, 1)}; if v.speed > 7.0 and absf(e) > 0.6: GameInput.virtual["back"] = 1.0
		stuck = stuck + 1 if absf(v.speed) < 0.8 and i > 120 else 0; if stuck > 40: stuck = 0; back = 75; print("NOTE stuck at ", h, " local ", q, " ", what_(v))
		if back > 0: back -= 1; GameInput.virtual = {"back": 1.0, "left": clampf(-e * 2.2, 0, 1), "right": clampf(e * 2.2, 0, 1)}
		await get_tree().physics_frame; slow += int(Engine.time_scale < 0.5); if C.st != "run": break
		if i % 240 == 0: print("NOTE ", h, " v ", v.speed, " s ", s, "/", int(C.len_), " local ", q, " bikes ", C.bikes.map(func(b): return snappedf(b.global_position.distance_to(h), 0.1)), " off ", C.bikes.map(func(b): return snappedf(b.get_meta("off"), 0.1)))
		if i > 300 and q.z < -12.0: worst = maxf(worst, C.bikes[0].global_position.distance_to(h))
	GameInput.virtual = {}; ok(C.stats.both > 120, "one on each side", C.stats.both); ok(worst < 45.0, "they keep up", worst); ok(C.stats.passed == 1, "the woman with the fruit", C.stats); ok(slow > 5 and Engine.time_scale == 1.0 and main.cam.cam.current, "a slow look back, then you drive on", slow)
	await secs(2.5); ok(C.stats.crashed == 2, "both bikes fall", C.stats); ok(C.st == "swim" and C.stats.jumped == 1, "in the river", [C.st, R.stats, R.flew])
	for b in C.bikes: var r: CharacterRig = b.get_node("driver"); ok(r.rag != null and r.rag.pelvis().y < World.surface(r.rag.pelvis() + Vector3.UP * 0.5, 0.8, 6.0) + 0.7, "the riders lie on the ground", r.rag.pelvis() if r.rag else null)
	await to(R.at(R.low.x + 3, R.low.y + 0.1, R.low.z)); await secs(1.0); _at_step(2, "out of the water"); await _said(); await secs(1.0); await _finish("035"); ok("035" in GameState.done, "mission done")
	await mission_("035", 1); await to(C.spot("")); P.enter_vehicle(C.scooter); await secs(0.3); for i in 20: await secs(0.5); if C.stats.caught > 0: break
	ok(C.stats.caught == 1 and P.vehicle == null and GameState.step == 1, "standing still: they have you", [C.stats, GameState.step])

## The ride to Agra: the river and the white monument come, and go again before the train arrives.
func v9_monument() -> void:
	await town("delhi"); var L: Life = main.life; var J: Journey = main.journey; J._begin("coach", "Agra", 100, 90.0, "GEN", true, func(): pass); J.checked = true; J._call = 999.0; J._halted = true; await secs(0.6); L.close(); ok(J._riv == 0.0 and J._mon < -90.0, "no river at the start"); J.speed = 1.4; J.t = 90.0 * 0.72; await secs(4.0)
	ok(J._riv > 0.95 and "monument" in J.log_, "the river lies outside", J._riv); var a := J._mon; await secs(2.0); ok(J._mon < a - 0.05, "the monument passes by", a - J._mon); var sides := 0
	for m in (L.room as RoomsMore).view: if float(m.get_shader_parameter("mon")) > -90.0: sides += 1
	ok(sides == 1, "on one side only", sides); J.t = 90.0 * 0.975; J.length = 200.0; J.t = 198.0 * 0.985; await secs(3.5); ok(J._riv < 0.2, "the river is gone before the station", J._riv); J.stop()
	var T := Train.make({"len": 900.0, "halts": [], "k": "rail"}, "rail", 1); ok(Train.long_(T.L, "rail") >= 3, "a train has an engine and coaches"); T._snd.free(); T.free()

## Selvi's cart: two men push it into the sea; both are beaten, one lies on sand or in the water, and the cart comes out again.
func v9_seafight() -> void:
	await town("chennai"); var F: SeaFight = main.tales.surf; var a := F.spot(""); ok(a != Vector3.INF and F.p != Vector3.INF, "a place at the water", F.p); ok(SeaFight.still(F.p) > 0.15 and SeaFight.still(F.land(F.ROLL)) < 0.0, "from dry sand into the sea", [SeaFight.still(F.p), SeaFight.still(F.land(F.ROLL))])
	var M: Missions = main.missions; await at(F.land(F.ROLL + 14.0), atan2(F.out.x, F.out.z)); F.begin({"scene": "seafight_go"}); var t := 0.0; var was := F.gone
	for i in 240: F.step({}, 1.0 / 60.0); await get_tree().physics_frame
	ok(F.st == "push" and F.gone > was + 2.0, "they push the cart", F.gone); ok(F.men.size() == 2 and F.men[0].rig.act == "haul", "with their hands on it")
	P.teleport(F.cart.global_position + F.out.cross(Vector3.UP) * 3.0, 0.0); GameState.health = 100.0; var big := 0
	while F.st != "pull" and t < 60.0:
		t += 1.0 / 60.0; F.step({}, 1.0 / 60.0); GameState.health = 100.0; await get_tree().physics_frame
		if int(t * 60) % 40 == 0: for n in F.men: if is_instance_valid(n) and n.state == "fight" and n.global_position.distance_to(P.global_position) < 9.0: n.brain.health -= 25.0; var w: Vector3 = ((n.global_position - P.global_position) * Vector3(1, 0, 1)).normalized(); main.fight._down(n, w * 3.4 + Vector3.UP * 1.6, 2.0, P); break
	ok(F.st == "pull" and F.stats.down == 2, "both are beaten", [F.st, F.stats, t]); for i in 300: F.step({}, 1.0 / 60.0); await get_tree().physics_frame
	ok(F.stats.wet + F.stats.sand == 2, "sand or water flies up", F.stats); ok(F.men.all(func(n): return is_instance_valid(n) and n.state == "act" and n.action == "sit_ground"), "they sit and hold themselves", F.men.map(func(n): return [n.state, n.action]))
	P.teleport(F.cart.global_position + F.out * -1.8, 0.0); await secs(0.2); ok(F.tick(), "the cart can be taken"); var g := F.gone; var r := 0; GameInput.virtual = {"interact": 1.0}
	for i in 900: r = F.step({}, 1.0 / 60.0); await get_tree().physics_frame; if r != 0: break
	GameInput.virtual = {}; ok(r == 1 and F.gone <= 0.0 and F.stats.saved == 1, "the cart stands on dry sand again", [g, F.gone]); F.stop(); ok(F.men.is_empty() and F.cart == null, "and everything is put away")

## Delhi: the auto with a police bike on each side, then on foot through the market lane and under the blue cover.
func v9_bluemarket() -> void:
	await town("delhi"); var C: BlueMarket = main.tales.blue; var p := C.spot(""); ok(p != Vector3.INF and C.len_ > 150.0, "a way to the market", [C.len_, C.way[-1].distance_to(C.gate()) if C.way.size() else 0]); if p == Vector3.INF: return
	await to(p + Vector3(2, 0, 0)); await mission_("037", 1); ok(is_instance_valid(C.scooter) and C.bikes.size() == 2, "an auto and two bikes"); ok(C.cloths.size() == 12 and C.towers.size() == 3 and is_instance_valid(C.cart), "the lane is dressed")
	P.enter_vehicle(C.scooter); await secs(0.2); ok(C.st == "run", "it starts"); var s := 8.0; var stuck := 0; var back := 0
	for i in 7000:
		if C.st != "run" or P.vehicle != C.scooter: break
		var v := C.scooter; var h := v.global_position; if Vector2(h.x - C.way[-1].x, h.z - C.way[-1].z).length() < 16.0: break
		while s < C.len_ - 1.0 and (C.at(s)[0] - h).length() < 7.0: s += 1.0
		var g: Vector3 = (C.at(s)[0] if s < C.len_ - 2.0 else C.way[-1]) - h
		var e := angle_difference(atan2(v.global_basis.z.x, v.global_basis.z.z), atan2(g.x, g.z)); GameInput.virtual = {"forward": 1.0 if v.speed < (10.0 if absf(e) < 0.3 else 4.0) else 0.0, "left": clampf(e * 2.4, 0, 1), "right": clampf(-e * 2.4, 0, 1)}; if v.speed > 7.0 and absf(e) > 0.6: GameInput.virtual["back"] = 1.0
		stuck = stuck + 1 if absf(v.speed) < 0.8 and i > 120 else 0; if stuck > 40: stuck = 0; back = 75; print("NOTE stuck at ", h, " ", what_(v))
		if back > 0: back -= 1; GameInput.virtual = {"back": 1.0, "left": clampf(-e * 2.2, 0, 1), "right": clampf(e * 2.2, 0, 1)}
		await get_tree().physics_frame
		if i % 240 == 0: print("NOTE ", h, " v ", v.speed, " s ", s, "/", int(C.len_), " bikes ", C.bikes.map(func(b): return snappedf(b.global_position.distance_to(h), 0.1)))
	GameInput.virtual = {"back": 1.0}; await secs(0.8); GameInput.virtual = {}; ok(C.st == "run" and C.stats.both > 120, "one on each side", [C.st, C.stats]); var from := P.global_position
	P.leave_vehicle(); await secs(0.3); ok(C.st == "foot" and C.men.size() == 2, "two run after you", C.st); ok(C.bikes.all(func(b): return not b.get_node("driver").visible and b.get_node("second").visible), "the drivers left their bikes")
	var L: float = C.B.LONG; var goals := [C.gate(), C.lane(0.0, 0.42), C.lane(-0.25, 0.21), C.lane(0.3, 0.0), C.lane(-0.25, -0.20), C.lane(0.0, -0.44), C.cart.to_global(Vector3(-1.5, 0, 0.9))]; print("NOTE from ", from, " to ", goals); var t := 0.0; var hang := 0
	while goals.size() > 0 and t < 40.0 and C.st == "foot" and C.stats.caught == 0:
		var d: Vector3 = (goals[0] - P.global_position) * Vector3(1, 0, 1); if d.length() < 0.5: goals.pop_front(); hang = 0; continue
		main.cam.yaw = atan2(d.x, d.z) + PI; GameInput.virtual = {"forward": 1.0, "run": 1.0, "sprint": 1.0}; await get_tree().physics_frame; t += 1.0 / 60; hang = hang + 1 if P.pace() < 0.4 else 0; if hang > 40: print("NOTE hangs at ", C.B.to_local(P.global_position), " goal ", C.B.to_local(goals[0])); P.teleport(P.global_position + d.normalized() * 1.5 + Vector3.UP * 0.2, P.heading); hang = 0
	GameInput.virtual = {}; ok(goals.is_empty() and C.st == "foot", "through the lane", [goals.size(), C.st, t, C.stats]); ok(C.stats.cloths >= 3, "the cloths swing", C.stats.cloths); ok(C.stats.towers == 3, "three towers fall", C.stats.towers)
	for i in 60: if C.stats.tripped == 0 and C.men.all(func(m): return m[0].global_position.distance_to(P.global_position) > 7.0): await secs(0.1)
	print("NOTE men ", C.men.map(func(m): return [m[1], C.foot.size(), m[0].global_position.distance_to(P.global_position)]))
	ok(C.stats.tripped >= 1, "somebody falls over the baskets", C.stats.tripped); ok(C._near_cart, "at the cart", C.cart.to_local(P.global_position)); C.duck(); await secs(0.5); ok(C.st == "hide" and not P.visible, "under the cover", [C.st, C.men.map(func(m): return m[0].global_position.distance_to(P.global_position))])
	await secs(5.6); ok(P.visible and C.stats.hid == 1 and C.men.all(func(m): return not is_instance_valid(m[0]) or m[0].global_position.distance_to(P.global_position) > 5.0), "they ran past", C.stats); await secs(1.0); await _said(); await secs(1.0); await _finish("037"); ok("037" in GameState.done, "mission done")
	await mission_("037", 1); await to(C.spot("")); P.enter_vehicle(C.scooter); await secs(0.3); for i in 20: await secs(0.5); if C.stats.caught > 0: break
	ok(C.stats.caught == 1 and P.vehicle == null and GameState.step == 1, "standing still: they have you", [C.stats, GameState.step])
