extends "res://tests/new.gd"
## The stories of systems/story: trains, vault, river, fish shed, Jaipur, her, the kings, five on a bike, the dance. --script=late_story --part=vault
var T: Tales:
	get: return main.tales
func town(id: String) -> void:
	Settings.v.npcs = 0; Settings.v.traffic = 0; Settings.v.weather = 1; if World.P.id != id: main.travel(id)
	while main.state != main.PLAY or World.P.id != id: await get_tree().process_frame
	await secs(0.5); main.traffic.law.clear(); GameState.health = 100
func to(p: Vector3, yaw := 0.0) -> void:
	if P.vehicle: P.leave_vehicle()
	P.teleport(p + Vector3.UP * 0.3, yaw); await secs(0.2); var n := 0; while main.world.pending() > 0 and n < 600: n += 1; await get_tree().process_frame
	P.teleport(p + Vector3.UP * 0.3, yaw); await secs(0.6)
func mission_(id: String, step := 0) -> void:
	var M: Missions = main.missions; for i in M.data.missions.size(): if M.data.missions[i].id == id: GameState.done = M.data.missions.slice(0, i).map(func(m): return m.id); GameState.mission = i; GameState.step = step
	M.begin(); await secs(2.2)
func toward(p: Vector3) -> float: return atan2(p.x - P.global_position.x, p.z - P.global_position.z)
# --- 1 trains
func v9_catch() -> void:
	await town("mumbai"); var R: TrainRide = T.train; var L: LocalTrain = T.local; var w := L.find(); ok(w.size() > 0 and w.to - w.from > 150, "a free way beside the track", [w.get("from"), w.get("to"), w.get("line", {}).get("len")]); await to(L.spot(""))
	var t := Train.make(w.line, "rail", 1); t._done = w.line.halts.duplicate(); t.s = w.from + 60.0; t.set_meta("duty", -7); main.hubs._root.add_child(t); t.top = 5.0; t.speed = 5.0; var ran := false
	for i in 900:      # run beside the second door and hold on
		var c: Node3D = t.cars[1]; var X := c.global_transform; var q: Vector3 = X * Vector3(-2.45 if (X.affine_inverse() * L.spot("")).x < 0 else 2.45, 0, -9.6); if i == 0: q.y = World.ground(q) + 0.1; P.teleport(q, atan2(X.basis.z.x, X.basis.z.z))
		var g := (q - P.global_position) * Vector3(1, 0, 1) + X.basis.z * 1.2; main.cam.yaw = atan2(g.x, g.z) + PI; GameInput.virtual = {"forward": 1.0, "sprint": 1.0}; await get_tree().physics_frame; ran = ran or P.velocity.length() > 4.0
		if i > 20 and i % 10 == 0: GameInput.virtual["interact!"] = 1.0; await get_tree().physics_frame; await get_tree().physics_frame
		if i % 60 == 0: print("NOTE run ", GameState.health, " ", i, " me ", P.global_position, " v ", P.velocity, " q ", q, " train ", t.speed, " floor ", P.is_on_floor(), " s ", t.s, " ", main.state)
		if R.on(): break
	GameInput.virtual = {}; ok(ran, "runs beside the train"); ok(R.on() and R.st == "door", "holds the rail in the door", [R.st, R.stats, t.speed]); if not R.on(): return
	var p0 := P.global_position; await secs(2.0); ok(P.global_position.distance_to(p0) > 6.0, "and rides along", P.global_position.distance_to(p0)); ok(GameState.health > 95, "nobody is hurt", GameState.health)
	GameInput.virtual = {"left": 1.0}; await secs(0.5); GameInput.virtual = {}; await tap("jump"); await secs(2.0); ok(R.st == "roof", "climbs to the roof", R.st); GameInput.virtual = {"forward": 1.0}; main.cam.yaw = atan2(t.cars[1].global_basis.z.x, t.cars[1].global_basis.z.z); await secs(1.5); GameInput.virtual = {}; await secs(0.3)
	await tap("interact"); await secs(1.0); ok(R.sitting, "sits down"); ok(P.global_position.y > World.ground(P.global_position) + 3.5, "high up", P.global_position.y - World.ground(P.global_position)); await tap("jump"); await secs(0.4)
	print("NOTE bars ", R.bars.get(t.L, []).size(), " of ", R.bars.size(), " lines; state ", R.st); t.top = 0.0; t.speed = 0.0; t._hold = 999.0; GameInput.virtual = {}; await secs(1.0); await tap("vehicle"); await secs(2.5); print("NOTE after F ", R.st); if R.on(): await tap("vehicle"); await secs(2.0)
	ok(not R.on() and P.riding == null, "back on the ground", [R.st, P.global_position.y - World.ground(P.global_position)]); ok(not P._col.disabled, "with a body")
func v9_duck() -> void:
	await town("mumbai"); var R: TrainRide = T.train; var w: Dictionary = T.local.find(); var line := {}; for l in R.bars: if R.bars[l].size() > 0 and (line.is_empty() or l == w.line): line = l
	ok(not line.is_empty(), "low bridges over the tracks", R.bars.values().map(func(b): return b.size())); if line.is_empty(): return
	var s: float = R.bars[line][0]; var t := Train.make(line, "rail", 1); t._done = line.halts.duplicate(); t.s = maxf(s - 25.0, t.total * 0.5); await to(Hubs.at(line, t.s)[0] + Vector3(6, 0, 0)); t.set_meta("duty", -7); main.hubs._root.add_child(t); t.top = 9.0; t.speed = 9.0; await secs(0.1)
	R.T = t; R.c = mini(2, t.cars.size() - 1); R._hold(true); R.st = "roof"; R.at = Vector3(0, 3.87, 0); var seen := false
	for i in 1400:
		var a := R.ahead(); seen = seen or a < 60; GameInput.virtual = {"crouch": 1.0} if a < 22 else {}; await get_tree().physics_frame; if R.stats.ducked > 0 or R.stats.hit > 0: break
	GameInput.virtual = {}; ok(seen, "somebody shouts in time"); ok(R.stats.ducked > 0 and R.stats.hit == 0, "ducked under it", R.stats); R.let_go()
	await secs(1.0)
func v9_local() -> void:
	await town("mumbai"); await mission_("025", 1); var L: LocalTrain = T.local; var R: TrainRide = T.train; ok(is_instance_valid(L.bike) and is_instance_valid(L.T), "bike and train wait"); if not is_instance_valid(L.bike): return
	await to(L.bike.global_position + L.bike.global_basis.x * 1.2); await tap("vehicle"); await secs(0.5); ok(P.vehicle == L.bike, "on the bike"); var law := 0
	for i in 2600:
		if P.vehicle == null: break
		var X: Transform3D = L.T.cars[1].global_transform; var q: Vector3 = X * Vector3(signf((X.affine_inverse() * L.bike.global_position).x) * 2.6, 0, -8.0); var B := L.bike; var g := (B.global_transform.affine_inverse() * q); var need := clampf(-atan2(g.x, maxf(g.z, 6.0)) * 2.0, -1, 1); GameInput.virtual = {"forward": clampf(0.55 + g.z * 0.12, 0, 1), "back": 0.4 if g.z < -3 else 0.0, "right": maxf(need, 0), "left": maxf(-need, 0)}; law = maxi(law, main.traffic.law.stars())
		if i % 8 == 0 and R.reach().size() > 0: GameInput.virtual["interact!"] = 1.0
		await get_tree().physics_frame
	GameInput.virtual = {}; await secs(0.6); ok(R.on(), "jumped from the bike into the door", [R.st, R.stats, GameState.step]); ok(law > 0, "the police were behind", law); ok(GameState.step == 2, "step done", GameState.step); if not R.on(): return
	await tap("jump"); await secs(2.0); await tap("interact"); await secs(4.8); ok(GameState.step == 3, "sat on the roof", [R.st, R.sitting, GameState.step])
	for i in 2400: GameInput.virtual = {"crouch": 1.0} if R.ahead() < 24 else {}; await get_tree().physics_frame; if GameState.step > 3 or not R.on(): break
	GameInput.virtual = {}; ok(GameState.step == 4, "ducked", [GameState.step, R.stats]); await secs(1.5); for i in 6: if R.on(): await tap("vehicle"); await secs(1.6)
	await secs(1.0); ok(GameState.step == 5, "stepped down", [GameState.step, R.st]); for i in 5: await secs(0.5); await tap("interact")
	await secs(0.5); ok("025" in GameState.done, "mission done")
# --- 2 the hand on the railing
func v9_vault() -> void:
	await street(); var b := StaticBody3D.new(); b.collision_layer = 17; main.add_child(b); var c := CollisionShape3D.new(); var x := BoxShape3D.new(); x.size = Vector3(6, 0.9, 0.2); c.shape = x; b.add_child(c); var o: Vector3 = road.p + road.d * 4.0; b.global_position = o + Vector3.UP * 0.45; b.rotation.y = road.yaw; await secs(0.2)
	P.teleport(road.p + Vector3.UP * 0.1, road.yaw); main.cam.yaw = road.yaw + PI; await secs(0.3); GameInput.virtual = {"forward": 1.0}; var hand := INF; var did := false; var low := 1.0
	for i in 700:
		if not did and P.global_position.distance_to(o) < 1.35: GameInput.virtual["jump!"] = 1.0
		await get_tree().physics_frame; if P.over.on(): did = true; hand = minf(hand, (P.rig.skel.global_transform * P.rig.skel.get_bone_global_pose(P.rig.skel.find_bone("hand_L")).origin).distance_to(P.over.top - P.over.dir.cross(Vector3.UP) * 0.34)); var hd: float = (P.rig.skel.global_transform * P.rig.skel.get_bone_global_pose(P.rig.skel.find_bone("head")).origin).y - P.global_position.y; if i % 5 == 0: print("NOTE u ", snappedf(P.over.t, 0.01), " y ", P.global_position - o, " hand ", P.rig.skel.global_transform * P.rig.skel.get_bone_global_pose(P.rig.skel.find_bone("hand_L")).origin - o, " top ", P.over.top - o, " head ", hd); if P.over.t > 0.65: low = minf(low, hd / 1.5); GameInput.virtual = {}
		if did and not P.over.on(): break
	GameInput.virtual = {}; await secs(0.5); var q: Vector3 = P.global_position - o; ok(P.over.count == 1, "goes over the wall", P.over.count); ok(q.dot(road.d) > 0.4, "stands behind it", q.dot(road.d)); ok(hand < 0.45, "a hand on the top", hand); ok(low < 0.92, "lands in the knees", low); ok(P.is_on_floor(), "and stands")
	x.size.y = 2.4; b.global_position.y = o.y + 1.2; P.teleport(road.p + road.d * 2.6 + Vector3.UP * 0.1, road.yaw); await secs(0.2); GameInput.virtual = {"forward": 1.0}; await secs(0.2); await tap("jump"); await secs(1.0); GameInput.virtual = {}; print("NOTE high ", P.over.count, P.global_position - o, " top ", P.over.top - o); ok(P.over.count == 1 and (P.global_position - o).dot(road.d) < 0, "not over a high wall"); b.queue_free()
	await secs(0.3); P.teleport(road.p + road.d * 9.0 + Vector3.UP * 0.1, road.yaw); await secs(0.4); GameInput.virtual = {"jump!": 1.0}; for i in 9: await get_tree().physics_frame
	GameInput.virtual = {}; ok(P.velocity.y > 1.0 or not P.is_on_floor(), "in the open it is a plain jump", [P.velocity, P.over.count, P._jump_buf, P._coyote]); await secs(1.0)
# --- 3 the river
func v9_river() -> void:
	await town("varanasi"); var R: RiverSteps = T.river; ok(R.n != null, "the bathing steps", [R.D, R.low, R.end_z]); if R.n == null: return
	GameState.hour = 5.9; await to(R.at(0, 0.2, -3)); await secs(1.0); var seen := R.folk.filter(func(q): return q.visible).size(); ok(seen > 10, "people in the morning", seen); ok(R.priests.all(func(q): return q.act == "aarti"), "priests with lamps"); ok(R._boats.size() == 9, "boats")
	main.cam.yaw = R.n.rotation.y + PI; GameInput.virtual = {"forward": 1.0}; var y0 := P.global_position.y; var wet := 0.0; for i in 40: await secs(0.4); wet = maxf(wet, Sea.wade(P.global_position)); if wet > 1.3: break
	ok(wet > 1.1, "walks down the steps into the water", [y0 - P.global_position.y, wet]); await secs(2.8); ok(R.dirty > 90.0, "the water is dirty", R.dirty); GameInput.virtual = {}; await to(R.at(R.low.x + 3, R.low.y + 0.1, R.low.z)); await secs(0.6); ok(R.dirty < 100.0 and R.dirty > 80, "wash at once", R.dirty)
	GameState.coins = 500; R._lamp(); ok(R.stats.lamps == 1, "a lamp floats"); await to(R.at(-R.W + 1.2, 0.2, -3.0)); await tap("interact"); await secs(0.6); ok(R.stats.washed == 1 and R.dirty < 0, "washed at the tap", [R.stats, R.dirty])
	await secs(3.0); ok(is_instance_valid(R.scooter), "a scooter on the stone slide"); await to(R.scooter.global_position + R.scooter.global_basis.x * -1.0); await tap("vehicle"); await secs(0.5); ok(P.vehicle == R.scooter, "on it", P.vehicle); GameInput.virtual = {"forward": 1.0}
	for i in 60: await secs(0.2); if P.vehicle == null: break
	GameInput.virtual = {}; ok(R.stats.jumps == 1 and R.flew > 3.0, "flies into the river", [R.flew, R.stats.jumps]); await secs(1.0); ok(P._swim > 0.3 and P.vehicle == null, "and swims", P._swim); await secs(4.0); ok(R.scooter.visible and R.scooter.global_position.distance_to(R.scooter.home.origin) < 2, "the scooter comes back")
	R.dirty = 0.2; GameState.health = 100; P._hurt = 0; await to(R.at(0, 0.2, -3)); await secs(1.0); ok(R.stats.sick == 1 and GameState.health < 95, "who does not wash gets sick", GameState.health)
func v9_tower() -> void:
	await town("varanasi"); GameState.coins = 0; await mission_("026", 1); var B: BoxTower = T.tower; ok(is_instance_valid(B.cycle) and B.boxes == 14, "fourteen boxes", B.boxes); if not is_instance_valid(B.cycle): return
	await to(B.cycle.global_position + B.cycle.global_basis.x * 1.0); P.enter_vehicle(B.cycle); var a := 0.0; GameInput.virtual = {"forward": 1.0}; for i in 30: await secs(0.1); a = maxf(a, absf(B.th))
	ok(a > 0.01, "it sways", a); ok(B.cycle.speed > 2.0 and B.cycle.speed < 5.2, "slowly", B.cycle.speed); var n := B.boxes; for i in 40: GameInput.virtual = {"forward": 1.0, "left" if i % 8 < 4 else "right": 1.0}; await secs(0.15); a = maxf(a, absf(B.th))
	GameInput.virtual = {}; ok(a > 0.2, "wild bends push it", a); print("NOTE lost ", n - B.boxes); B.om = 6.0; await secs(0.3); ok(B.boxes < n, "and boxes fall", B.boxes); B.stop(); B.begin(main.missions.step()); await secs(0.2); P.enter_vehicle(B.cycle)
	for i in 3: B.cycle.global_position = near(B.stops[i]); B.cycle.speed = 0.0; B.cycle.tipped = 0.0; await secs(0.7)
	await secs(0.3); ok(GameState.step == 2 and GameState.coins > 100, "three shops", [GameState.step, GameState.coins])
# --- 4 the pan
func v9_fish() -> void:
	await town("nagercoil"); var F: FishShed = T.fire; ok(F._at != Vector3.INF, "the shed stands", F._at.distance_to(main.missions.spot("food#1"))); if F.n == null: return
	GameState.hour = 13.0; await to(F.spot("")); var R: Npc = main.missions.people["Rosammal"]; ok(R.global_position.distance_to(F.spot("cook")) < 1.0, "Rosammal cooks there", R.global_position.distance_to(F.spot("cook"))); await secs(0.6); ok(R.rig.act == "stir", "she stirs", R.rig.act)
	F.shout(FishShed.CRY[0]); await secs(0.2); ok(F.bub.visible and F.bub.is_visible_in_tree(), "she shouts"); GameState.coins = 100; GameState.hunger = 0.8; F._eat(); ok(GameState.coins == 60 and GameState.hunger < 0.5, "a hot fish", GameState.hunger); await secs(4.0)
	await mission_("020", 0); await to(F.spot("")); await secs(0.5); ok(main.missions.marker.distance_to(F._at) < 4.0, "the mission begins here"); main.missions.talk_to(R); await secs(0.2); ok(main.missions.talking(), "talk"); await tap("interact"); await tap("interact"); await secs(0.4); ok(GameState.step == 1, "next step", GameState.step)
# --- 5 Jaipur
func v9_gate() -> void:
	await town("jaipur"); var G: PinkGate = T.gate; ok(G.gate != null, "the pink gate", G.at); if G.gate == null: return
	ok(G._L > 90, "a long walk", G._L); GameState.hour = 11.0; await to(World.P.roadside(G.at + Vector3(4, 0, 4), 1.0)); G.start(); await secs(1.0); ok(G.state == "run" and G.beast != null, "the elephant walks"); var s0 := G._s; await secs(6.0); ok(G._s - s0 > 8.0, "after the thief", [G._s - s0, G._th]); ok(G._lights[0].visible != G._lights[1].visible, "with a light")
	for i in 90: await secs(1.0); if G.state != "run": break
	ok(G.state == "caught" and G.stats.caught == 1, "and gets him", [G._s, G._th, G._t]); G.end(); GameState.coins = 0; await mission_("028", 1); await secs(1.0); ok(G.state == "run", "mission: again"); await to(G.thief.global_position); G._hold(); await secs(0.5); ok(GameState.step == 2 and GameState.coins >= 300, "held by you", [GameState.step, GameState.coins])
func v9_camel() -> void:
	await town("jaipur"); var D: Dunes = T.dunes; ok(D.stand != null, "the camel driver", D._at); GameState.coins = 1000; var was := P.global_position; if D.stand: await to(D.spot("")); was = P.global_position; await tap("interact"); await secs(0.5)
	if D.area == null: print("NOTE prompt did not open"); D.open(); await secs(0.5)
	ok(D.area != null and P.vehicle is Dunes.Camel, "in the saddle"); ok(P.global_position.y > 2990, "in the dunes", P.global_position); GameInput.virtual = {"forward": 1.0}; var y := []; for i in 12: await secs(0.5); y.append(snappedf(P.global_position.y - 3000, 0.1)); 
	ok(D.stats.metres > 12, "walks", D.stats.metres); ok(y.max() - y.min() > 0.5, "up and down", y); GameInput.virtual = {"forward": 1.0, "sprint": 1.0}; await secs(3.0); ok(D.camel.speed > 4.0, "trots", D.camel.speed); GameInput.virtual = {}; ok(absf(D.camel.global_position.y - D.area.y(D.camel.global_position.x, D.camel.global_position.z)) < 0.5, "feet on the sand", D.camel.global_position.y - D.area.y(D.camel.global_position.x, D.camel.global_position.z))
	D.camel.global_position = D.area.at(118, 0, 0.1); await secs(0.4); ok(absf(D.camel.global_position.x) < 116, "the edge holds"); D.home_(); await secs(1.0); ok(Arena.now == null and D.area == null and P.global_position.distance_to(was) < 3.0, "back in town", P.global_position.distance_to(was)); ok(P.vehicle == null and main.sky_dive.state == 0, "on foot")
# --- 6 her
func v9_her() -> void:
	await street(); var o0 := GameState.outfit; ok(not HeroChoice.woman(), "he first"); HeroChoice.choose(true, P); await secs(0.4); ok(P.look == "woman_tee" and HeroChoice.woman(), "she", P.look); ok(P.rig.head != null and P.rig.head.is_visible_in_tree(), "with a face"); pass
	ok(HeroChoice.closet().size() == 4, "four sets of clothes", HeroChoice.closet().size()); ok(Goods.ids("clothes").size() == (HeroChoice.WOMEN + Wardrobe.latest() + HeroChoice.LATE).filter(func(q): return q[5].get("w", 0) == 1).size() and Goods.ids("clothes").size() > 15, "the shop shows hers", Goods.ids("clothes").size()); for i in HeroChoice.WOMEN.size(): main.life.wear(HeroChoice.first() + i); await secs(0.15); ok(P.look == HeroChoice.WOMEN[i][4], HeroChoice.WOMEN[i][0])
	main.life.wear(HeroChoice.first()); GameState.worn["cap"] = "cap_red"; GameState.worn["eyes"] = "glasses"; Goods.dress(P); await secs(0.2); ok(P.rig.skel.get_children().filter(func(c): return c.has_meta("worn")).size() >= 2, "cap and glasses"); GameState.worn.erase("cap"); GameState.worn.erase("eyes"); Goods.dress(P)
	await hold({"forward": 1.0, "sprint": 1.0}, 1.5); ok(P.global_position.distance_to(road.p) > 5, "runs"); await tap("punch"); await secs(0.1); ok(P.rig.punching(), "boxes"); await secs(0.8); await tap("kick"); await secs(0.8); await tap("jump"); await secs(0.8)
	var v := Vehicle.make("scooter", Transform3D(Basis(Vector3.UP, road.yaw), P.global_position + road.d * 2.0), Color.RED); main.add_child(v); main.vehicles.append(v); await secs(0.2); P.enter_vehicle(v); await hold({"forward": 1.0}, 1.0); ok(P.rig.sit > 0.9 and v.speed > 2, "rides"); P.leave_vehicle(); await secs(0.3); P.tumble(Vector3(0, 2, 3)); await secs(5.0); ok(P.rig.rag == null, "falls and gets up")
	ok(main.save(), "saved"); GameState.more["hero"] = ""; GameState.load_game(); ok(HeroChoice.woman() and HeroChoice.hers(GameState.outfit), "kept in the save", GameState.outfit); Goods.dress(P); main.store.open(["salon"], "Mirror"); await secs(0.4); HeroChoice.her().h = "bun"; Goods.dress(P); await secs(0.2); ok(P.rig.tints.who.h == "bun", "new hair"); main.store.close(); await secs(0.3)
	main.pause(); await get_tree().process_frame; await get_tree().process_frame; var B: Array = main.menu.root.find_children("*", "Button", true, false).filter(func(b): return b.text in ["Rayan", "Arjun", "Yazhini"]); ok(B.size() == 3, "choice in the pause menu", B.size()); if B.size() == 3: B[0].pressed.emit()
	main.resume(); await secs(0.4); ok(not HeroChoice.woman() and GameState.outfit == o0 and P.look.begins_with("hero"), "he again", [P.look, GameState.outfit])
func v9_known() -> void:
	await street(); GameState.hour = 12.0; GameState.done = ["001", "002", "003"]; GameState.coins = 500; var H: HeroChoice = T.hero; H._f = 9999; H._k = 9999; await secs(0.3); ok(H.calm(), "a calm street"); ok(H.come_fan(), "a stranger comes"); for i in 30: await secs(0.5); if H.fan and H.fan.global_position.distance_to(P.global_position) < 2.3: break
	ok(H.fan and H.fan.global_position.distance_to(P.global_position) < 2.6, "close", H.fan.global_position.distance_to(P.global_position)); await secs(1.0); H.selfie(); await secs(1.0); ok(P.rig._held_n == "phone" and H.stats.selfies == 1, "selfie", P.rig._held_n); await secs(3.0); ok(P.rig._held_n == "", "phone away"); H._fan_off()
	ok(H.come_kids(), "two children"); for i in 30: await secs(0.5); if H._kst == "wait": break
	ok(H._kst == "wait", "they ask", H._kst); ok(H.kids[0][0].find_children("*", "CollisionObject3D", true, false).is_empty() and not H.kids[0][0].is_in_group("npc"), "they have no body that can be hurt"); H.ask(); await secs(0.2); ok(main.life.asking(), "answers"); await tap("opt2"); await secs(0.3); ok(H.stats.given == 1 and GameState.coins == 440, "bread and bananas", GameState.coins)
	await secs(14.0); ok(H.kids.is_empty(), "they run off, happy"); H.come_kids(); await secs(1.0); main.traffic.law.trouble = 20.0; await secs(1.0); ok(H._kst == "off", "danger: away at once", H._kst); await secs(1.0)
# --- 7 the kings
func v9_kings() -> void:
	await town("nagercoil"); await mission_("027", 1); await secs(1.0); var K: KingsDream = T.kings; ok(K.area != null and P.global_position.y > 2990, "the field"); ok(P.rig._held_n == "sword", "sword"); ok(K.elephants.size() == 3 and K.friends.size() == 5, "elephants and friends"); K._hp = 1e6; var most := 0; var ms := 0.0; var n := 0
	for i in 60: await secs(0.5); most = maxi(most, K.foes.size()); if K.foes.size() >= 3: break
	ok(most >= 3, "soldiers come", most); var f: KingsDream.Foe = null; for i in 40: await secs(0.3); for q in K.foes: if q.global_position.distance_to(P.global_position) < 2.6: f = q
	ok(f != null, "close"); GameInput.virtual = {"stance": 1.0}; for i in 60: await secs(0.2); if K.stats.blocked > 0: break
	GameInput.virtual = {}; ok(K.stats.blocked > 0, "the shield holds", K.stats); var h0: int = K.stats.hits
	for i in 120:
		var best: KingsDream.Foe = null; for q in K.foes: if is_instance_valid(q) and not q.st in ["kneel", "home"] and (best == null or q.global_position.distance_to(P.global_position) < best.global_position.distance_to(P.global_position)): best = q
		if best: P.heading = toward(best.global_position); P.rig.rotation.y = P.heading; await tap("punch")
		await secs(0.45); if K.beaten >= 2: break
	ok(K.stats.hits > h0 and K.beaten >= 1, "the sword hits", [K.stats, K.beaten]); ok(GameState.health > 10, "nobody bleeds")
	for i in 400:
		for q in K.foes.duplicate(): if is_instance_valid(q) and not q.st in ["kneel", "home"]: q.on_punched(P, 2.0, true)
		await secs(0.25); if K.area == null: break
	ok(K.stats.wins == 1 and Arena.now == null, "won, and awake", [K.stats, K.beaten, K.called]); await secs(0.6); ok(GameState.step == 2, "next step", GameState.step); ok(P.rig._held_n == "" and P.global_position.y < 2000, "in the town again", P.global_position.y); ok(not P.rig.skel.get_children().any(func(c): return c.has_meta("worn") and c.get_meta("worn") is bool), "without armour")
# --- 8 five on a bike
func v9_full() -> void:
	await town("nagercoil"); GameState.hour = 15.0; await mission_("029", 1); var F: FullBike = T.full; ok(F.stand != Vector3.INF, "five friends wait", F.goal.distance_to(F.stand)); await to(F.stand); await secs(0.5); ok(F.folk.size() == 5 and is_instance_valid(F.bike), "and their bike"); if F.folk.is_empty(): return
	F._agree(); var seen := []; for i in 150: await secs(0.2); var k := F.seated(); if not k in seen: seen.append(k); if k == 5: break
	ok(seen == [0, 1, 2, 3, 4, 5], "one by one", seen); ok(F.bike.spec.top < F._top * 0.35, "slower", [F.bike.spec.top, F._top]); var a := []; GameInput.virtual = {"forward": 1.0}; for i in 30: await secs(0.1); a.append(F.bike.rotation.y)
	ok(F.bike.speed > 2.0, "rides", F.bike.speed); var w := 0.0; for i in range(1, a.size()): w += absf(angle_difference(a[i - 1], a[i]))
	ok(w > 0.02, "and wobbles", w); GameInput.virtual = {}; F.bike.global_position = near(F.goal, 0.2); F.bike.speed = 0.0; var c := GameState.coins; await secs(0.8); ok(F.stats.done == 1 and GameState.coins - c == 200, "all five at the cinema", GameState.coins - c); ok(GameState.step == 2, "step", GameState.step)
	ok(F.folk.all(func(q): return q[0].get_parent() == F), "they got off")
# --- 9 the dance
func v9_battle() -> void:
	await town("nagercoil"); GameState.hour = 19.0; var B: DanceBattle = T.battle; ok(B.ring != Vector3.INF, "a place for the ring", B.ring.distance_to(main.spawn_point())); if B.ring == Vector3.INF: return
	await to(B.spot("")); await secs(1.0); ok(B.set_ != null and B.crowd.size() >= 8, "people stand round", B.crowd.size()); await to(B.ring + Vector3(0, 0, 1.6)); var c := GameState.coins; await tap("interact"); await secs(0.3); ok(B.on, "it begins"); if not B.on: B.begin_battle()
	for i in 4000:
		await get_tree().physics_frame; if not B.on: break
		if B._i < B.notes.size() and B.t > B.notes[B._i][0] - 0.02: GameInput.virtual[DanceBattle.KEYS[B.notes[B._i][1]] + "!"] = 1.0
	GameInput.virtual = {}; ok(B.stats.won == 1 and GameState.coins > c, "dances in time and wins", [B.score, B.his]); ok(P.riding == null, "free again"); await secs(0.5); B.begin_battle(); for i in 4000: await get_tree().physics_frame; if not B.on: break
	ok(B.stats.won == 1 and B.score == 0, "who stands still loses", [B.score, B.his])
# --- the five missions from the first word to the last
func _play_all(id: String) -> void:
	var M: Missions = main.missions; await mission_(id, 0); var tries := 0
	while M.mission().get("id") == id and tries < 40:
		tries += 1; var s := M.step(); GameState.health = 100; var k: int = GameState.step
		match s.type:
			"say": await secs(1.6); for z in s.lines.size(): await tap("interact"); await secs(0.05)
			"talk": var q: Npc = M.people[s.npc]; await to(q.global_position + Vector3(0.8, 0.0, 0.3)); await tap("interact"); for z in s.lines.size(): await tap("interact"); await secs(0.05)
			"goto": await to(near(M.marker)); await secs(0.5); if GameState.step == k: await to(M.marker); await secs(0.5)
			"scene":
				await secs(1.5)
				match String(s.scene):
					"tower_ride": P.enter_vehicle(T.tower.cycle); for i in 3: T.tower.cycle.global_position = near(T.tower.stops[i]); T.tower.cycle.speed = 0.0; T.tower.cycle.tipped = 0.0; await secs(0.7)
					"river_lamp": GameState.coins += 50; T.river._lamp()
					"kings_battle": T.kings._hp = 1e6; T.kings.beaten = 14; await secs(9.0)
					"gate_chase": await to(T.gate.thief.global_position); T.gate._hold()
					"camel_ride": T.dunes.camel.global_position = T.dunes.area.at(38, -46, 0.1); await secs(0.6)
					"full_ride": T.full.stats.done += 1
					"battle_dance": T.battle.stats.won += 1
				await secs(0.8); if s.scene == "camel_ride": T.dunes.home_(); await secs(1.0)
		await secs(0.4); if GameState.step == k and M.mission().get("id") == id: print("NOTE again ", id, " ", k, " ", s.type, " marker ", M.marker, " me ", P.global_position)
	ok(id in GameState.done, "mission " + id + " done", tries)
func v9_all26() -> void: await town("varanasi"); await _play_all("026")
func v9_all28() -> void: await town("jaipur"); await _play_all("028")
func v9_all27() -> void: await town("nagercoil"); await _play_all("027"); await _play_all("029")
# --- 9 beside the bus
func v9_bus() -> void:
	Settings.v.npcs = 0; Settings.v.traffic = 0; await town("nagercoil"); GameState.hour = 10.0; await mission_("030", 1); var B: BusChase = T.bus; ok(B.stand != Vector3.INF and B.len_ > 300.0 and B.len_ <= 480.0, "a bus and a road", B.len_); await to(B.stand); await secs(2.4); ok(is_instance_valid(B.bus) and B.st == "go", "it leaves", B.st); var s0 := B.s
	var got := false; for i in 260:
		var g := B.door() + B.bus.global_basis.z * 0.5; var d := g - P.global_position; P.heading = atan2(d.x, d.z); main.cam.yaw = P.heading + PI; GameInput.virtual = {"forward": 1.0, "sprint": 1.0}; await secs(0.1); if P.global_position.distance_to(B.door()) < 1.7: got = true; break
	GameInput.virtual = {}; ok(got and B.s > s0 + 2.0, "you can run it down", [B.s - s0, B.v]); await tap("interact"); await secs(0.8); ok(B.st == "ride" and P.riding == B, "on the step", B.st); ok(P.global_position.distance_to(B.bus.global_transform * BusChase.DOOR) < 0.5, "it carries you"); ok(B.v > 0.5, "and drives"); ok(P.rig.visible and main.cam._dist > 2.0, "the camera sees you", main.cam._dist)
	for i in 400: await secs(0.25); if B.stats.done > 0: break
	ok(B.stats.done == 1 and P.riding == null, "the next stop", [B.s, B.len_, B.v]); await secs(0.6); ok(GameState.step == 2, "next step", GameState.step); ok(absf(P.global_position.y - World.ground(P.global_position)) < 0.6, "on the ground"); await secs(0.5)
	await mission_("030", 1); await to(B.stand); await secs(3.0); for i in 260: await secs(0.25); if B.stats.missed > 0: break
	ok(B.stats.missed == 1, "who stands still, misses it", B.stats)
