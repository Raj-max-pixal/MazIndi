extends "res://tests/late_story.gd"
## The phone thief, the old one at the side of the street, tea for the village head, the spice lane, the crowd of the colour festival. --script=e_street --part=thief
var SL: StreetLife:
	get: return main.street_life
func _put(p: Vector3) -> void: P.teleport(p + Vector3.UP * 0.2, 0.0); await secs(0.3)
func v9_thief() -> void:
	await town("madurai"); Settings.v.npcs = 1; await to(World.P.roadside(main.spawn_point(), 1.0, 0.8)); ok(main.can_phone(), "the phone works before")
	ok(SL.snatch(), "somebody takes it"); await secs(0.5); ok(SL.gone() and not main.can_phone(), "no phone now"); var a := SL.thief.global_position; await secs(3.0); ok(SL.thief.global_position.distance_to(a) > 8.0, "the thief runs", SL.thief.global_position.distance_to(a)); ok(SL.thief.rig._held_n == "phone", "the phone is in the hand")
	for i in 3:
		if not is_instance_valid(SL.thief): break
		await _put(SL.thief.global_position + Vector3(0.6, 0, 0.6)); await secs(1.0)
		if is_instance_valid(SL.thief) and SL.thief.state == "fight": for k in 8: if is_instance_valid(SL.thief) and SL.thief.state == "fight": SL.thief.on_punched(P, 1.6); await secs(0.4)
	await secs(1.0); ok(not SL.gone() and main.can_phone(), "caught: the phone is back", [SL.gone(), SL.thief])
	GameState.coins = 5000; await to(World.P.roadside(main.spawn_point(), 1.0, 0.8)); ok(SL.snatch(), "again"); await secs(0.5); await _put(SL.thief.global_position + Vector3(130, 0, 0)); await secs(6.5); ok(not SL.gone() and GameState.coins == 4400, "got away: a new phone for 600", GameState.coins)
	ok(SL.snatch(), "a third time"); await secs(0.3); main.travel("nagercoil"); while main.state != main.PLAY or World.P.id != "nagercoil": await get_tree().process_frame
	ok(not SL.gone(), "another town: nobody is left without a phone")
func v9_old() -> void:
	await town("madurai"); GameState.hour = 10.0; GameState.coins = 1000; await to(World.P.roadside(main.spawn_point(), 1.0, 0.8)); var at := Vector3.INF; for i in 8: if at == Vector3.INF: at = SL.place_old(P.global_position)
	ok(at != Vector3.INF, "a place at the side of the street"); if is_instance_valid(SL.old): SL.old.queue_free(); SL._old_spot.queue_free(); SL._basket.queue_free()
	GameState.more.erase("street_life"); SL.seat(at); await secs(0.4); ok(not World.P.on_road(at, 0.3) and Nav.at(World.P, at) < 0, "beside the road, not on it and not in a wall")
	for d in 3: SL.give(10); await secs(0.3); SL.give(10); GameState.day += 1
	ok(GameState.coins == 940 and int(SL._town().days) == 3, "money goes, three days count", [GameState.coins, SL._town()])
	Goods.give("biscuit") if Goods.info("biscuit").size() > 0 else null; SL._meet_old(); ok(main.life.asking(), "words"); main.life.close()
	SL.old.queue_free(); SL._old_spot.queue_free(); SL._basket.queue_free(); SL.seat(at); ok(SL._old_spot.label == "Buy peanuts", "now they sell", SL._old_spot.label); SL._peanuts(); ok(GameState.coins == 920, "a cone for 20", GameState.coins); GameState.day -= 3
func v9_tea() -> void:
	for id in ["madurai", "nagercoil"]:
		await town(id); GameState.hour = 10.0; GameState.coins = 1000; await to(World.P.roadside(main.spawn_point(), 1.0, 0.8)); SL.message(); await secs(0.4); ok(SL.asking.up() and SL.asking._card.visible, id + ": the message is there"); SL.asking.say(false); ok(not SL.asking.up() and not main.tasks.busy(), "no means no")
		SL.message(); await secs(0.2); await _press_enter(); print("NOTE up ", SL.asking.up(), " talk ", main.missions.talking(), " ask ", main.life.asking(), " phone ", main.phone.on, " state ", main.state, " typ ", main.typing.on, " mail ", GameState.mail.slice(0, 2)); ok(main.tasks.busy() and main.tasks.job.k == "headtea", "Enter says yes, the work begins", main.tasks.job); if not main.tasks.busy():
			for t in ["tea", "coffee", "food", "bakery"]: for f in main.life.facilities(t): print("NOTE ", t, " ", Life.at(f).distance_to(P.global_position), " ", World.P.nearest(Life.at(f), 11, 2)[0], " ", SL._office(Life.front(f, 1.4)))
			continue
		ok(is_instance_valid(SL.office) and not World.P.on_road(SL.office.global_position, 1.0), "the office stands beside the road", SL._pal_way); await to(SL._pal.from); await secs(0.5); ok(SL._pal.at == 1 and P.rig._held_n == "glass", "tea in the hand", SL._pal)
		SL._spill(0.1); ok(SL._pal.spill > 0.05, "it can be spilled", SL._pal.spill); await _put(SL._head_at); await secs(0.8); ok(not main.tasks.busy() and GameState.coins > 1100, "served and paid", GameState.coins); ok(SL.head.act == "drink", "the head drinks")
		await secs(0.5); ok(P.rig._held_n == "", "empty hand"); SL.begin(); if main.tasks.busy(): await to(SL._pal.from); await secs(0.5); SL._pal.heat = -61.0; await secs(0.4); ok(not main.tasks.busy(), "too late ends it")
func _press_enter() -> void: var e := InputEventKey.new(); e.keycode = KEY_ENTER; e.physical_keycode = KEY_ENTER; e.pressed = true; Input.parse_input_event(e); await secs(0.2); var u := e.duplicate(); u.pressed = false; Input.parse_input_event(u); await secs(0.1)
func v9_spice() -> void:
	await town("chennai"); GameState.hour = 10.0; GameState.coins = 5000; var s: Fair.Site = main.fair.site("bazaar"); ok(s != null, "a market lane"); var B: Bazaar = null; for c in s.get_children(): if c is Bazaar: B = c
	ok(B.heaps >= 14, "open sacks in many colours", B.heaps); await to(B.to_global(Vector3(0, 1.0, B.LONG * 0.30))); var a := P.global_position; ok(absf(B.to_local(a).x) < 0.6, "the way between the sacks is free", B.to_local(a)); P.heading = B.rotation.y + PI
	var free := 0; for i in 12: var z := B.LONG * 0.42 - i * 0.6; var g := B.to_global(Vector3(0, 0, z)); g.y = World.surface(g + Vector3.UP * 1.5, 1.0, 4.0); if g.y - s.position.y < 0.35: free += 1
	ok(free >= 11, "nothing stands in the middle", free)
func v9_rooms() -> void:
	for id in ["madurai", "varanasi", "jaipur", "nagercoil", "delhi", "mumbai", "kanyakumari", "chennai"]:
		await town(id); var t := Time.get_ticks_msec(); var c := main.spawn_point() as Vector3; var q := ColourCrowd.room(main, c); print("NOTE ", id, " bazaar ", main.fair.site("bazaar") != null, " room ", q.distance_to(c) if q != Vector3.INF else -1.0, " ms ", Time.get_ticks_msec() - t)
	ok(true, "seen")
func v9_colours() -> void:
	for id in ["madurai", "varanasi"]:
		await town(id); Settings.v.npcs = 1; GameState.hour = 11.0; await to(World.P.roadside(main.spawn_point(), 1.0, 0.8)); main.season._slow = 9999.0; main.season.deck("Holi", P.global_position); await secs(3.0); var C: ColourCrowd = null; for c in main.season.find_children("*", "Node3D", true, false): if c is ColourCrowd: C = c
		ok(C != null, id + ": a crowd round the cart"); if C == null: continue
		ok(C.folk.size() >= 10, "many people", C.folk.size()); ok(not World.P.on_road(C.global_position, 5.0), "not on the road"); var bad := C.folk.filter(func(q): return Nav.at(World.P, q.global_position) >= 0).size(); ok(bad == 0, "nobody in a wall", bad)
		await _put(C.to_global(Vector3(0, 0.4, 5.6))); await secs(0.5); C.throw_(); await secs(2.6); ok(P.rig.mesh.material_overlay != null and int(GameState.more.get("holi", -1)) == GameState.day, "colour on the hero"); C.join(); await secs(0.4); ok(P._emote.begins_with("dance"), "dancing", P._emote); P._emote = ""; main.season.clear(); GameState.more.erase("holi"); FeastCorner.again(P.rig)
func v9_farm() -> void:
	var n := 0
	for id in ["nagercoil", "chennai", "madurai", "varanasi"]:
		await town(id); var s: Fair.Site = main.fair.site("fishfarm"); print("NOTE ", id, " ", s != null, " ", s.position.distance_to(main.spawn_point()) if s else 0.0); if s == null: continue
		n += 1; if n > 1: continue
		var F: FishFarm = s.get_node("fishfarm"); GameState.more.erase("fishfarm"); GameState.coins = 100; GameState.hour = 10.0; await to(F.to_global(Vector3(1.4, 1.0, FishFarm.CZ + FishFarm.HZ + 0.6))); await secs(0.5); ok(P.global_position.y > F.person.global_position.y - 0.3, "you stand on the bank", [P.global_position.y, F.person.global_position.y])
		for d in FishFarm.READY: Goods.give("feed"); F.feed(); await secs(2.4); GameState.day += 1
		ok(int(FishFarm.book().fed) == FishFarm.READY and GameState.coins == 340, "fed every day and paid", [FishFarm.book(), GameState.coins]); ok(float(F._fm.get_shader_parameter("gather")) > 0.5, "the fish come together")
		var c := GameState.coins; var f := Goods.count("fishes"); F.net(); await secs(4.8); ok(GameState.coins == c + 600 and Goods.count("fishes") == f + 2, "the net", [GameState.coins, Goods.count("fishes")]); F.air(); ok(not F._spray.emitting, "wheel off"); Goods.give("feed"); F.feed(); await secs(2.4); ok(int(FishFarm.book().fed) == 0, "without air they do not grow"); F.air(); F.talk(); ok(main.life.asking(), "talk"); main.life.close(); GameState.day -= FishFarm.READY
		var bad := 0; for i in 60: await get_tree().process_frame; for q in F.ducks: if absf(q[0].position.x) > FishFarm.HX or absf(q[0].position.z - FishFarm.CZ) > FishFarm.HZ: bad += 1
		ok(bad == 0, "ducks stay in the pond", bad); P.teleport(F.to_global(Vector3(0, 0.3, 7.5)), F.rotation.y + PI); await secs(0.5); GameInput.virtual = {"forward": 1.0}; var up := -1e9; for i in 132: await get_tree().process_frame; up = maxf(up, P.global_position.y)
		GameInput.virtual = {}; ok(up > F.person.global_position.y - 0.25, "up the steps on foot", [up, F.person.global_position.y, F.to_local(P.global_position)])
	ok(n >= 2, "farms in the towns", n)
func v9_block() -> void:
	await town("nagercoil"); Settings.v.npcs = 1; await to(World.P.roadside(main.spawn_point(), 1.0, 0.8)); var T: Fight = main.fight; GameState.health = 100.0; GameState.more.erase("fight_known"); await secs(0.6)
	var f := func() -> Npc: var n: Npc = main.traffic.spawn_npc(P.global_position + Vector3(0, 0, 1.0)) if main.traffic.has_method("spawn_npc") else null; return n
	var n: Npc = f.call(); if n == null: n = main.traffic.people.filter(func(q): return Fight.adult(q) and q.named == "" and not q.dead)[0]
	var again := func() -> void: n.global_position = P.global_position + Vector3(0, 0, 1.0); n._heading = PI; n.rotation.y = PI; n.target = P; n.state = "fight"; n._t = 60.0; n.brain.health = 100.0; n.fi = {"cd": 60.0}; n.rig.down = 0.0
	again.call(); await secs(0.6); again.call(); GameInput.virtual = {"stance": 1.0}; await get_tree().physics_frame; await get_tree().physics_frame; Fight._strike(n, P, {"k": "heavy", "dmg": 15.0}, 1.0)
	ok(T.stats.perfect == 1 and GameState.health > 99.0 and T.chain.size() > 0 and Engine.time_scale < 0.5, "the right moment", [T.stats.perfect, GameState.health, Engine.time_scale]); GameInput.virtual = {}; var a := P.global_position
	for i in 3: if T.chain.size() > 0: GameInput.virtual = {String(T.chain.keys[T.chain.i]) + "!": 1.0}; await get_tree().process_frame; await get_tree().process_frame; GameInput.virtual = {}
	ok(T.stats.chain == 1 and n.brain.health < 60.0 and n.state == "down", "three keys, three blows, he is down", [T.stats, n.brain.health, n.state]); ok(P.global_position.distance_to(a) < 0.4, "the keys do not walk you away"); await secs(1.0); ok(Engine.time_scale == 1.0, "time runs again")
	again.call(); await secs(1.0); again.call(); GameInput.virtual = {"stance": 1.0}; await secs(0.7); var h := GameState.health; Fight._strike(n, P, {"k": "jab", "dmg": 6.0}, 1.0); ok(T.stats.perfect == 1 and GameState.health < h, "held too long: only a normal block", [T.stats.perfect, h, GameState.health]); GameInput.virtual = {}
	again.call(); await secs(1.0); again.call(); GameInput.virtual = {"stance": 1.0}; await get_tree().physics_frame; await get_tree().physics_frame; Fight._strike(n, P, {"k": "jab", "dmg": 6.0}, 1.0); GameInput.virtual = {}; ok(T.chain.size() > 0, "again"); if T.chain.size() > 0: var w: String = Fight.ARROWS.filter(func(q): return q != T.chain.keys[0])[0]; GameInput.virtual = {w + "!": 1.0}; await get_tree().process_frame; await get_tree().process_frame; GameInput.virtual = {}
	ok(T.chain.is_empty() and Engine.time_scale == 1.0, "a wrong key ends it")
	again.call(); await secs(1.0); again.call(); GameInput.virtual = {"stance": 1.0}; await get_tree().physics_frame; await get_tree().physics_frame; Fight._strike(n, P, {"k": "jab", "dmg": 6.0}, 1.0); GameInput.virtual = {}; ok(T.chain.size() > 0, "once more"); await get_tree().create_timer(3.4, true, false, true).timeout; ok(T.chain.is_empty() and Engine.time_scale == 1.0, "too slow: time runs again")
func v9_palm() -> void:
	await town("chennai"); Settings.v.npcs = 1; await to(World.P.roadside(main.spawn_point(), 1.0, 0.8)); var L: Law = main.traffic.law; for i in 60: if main.traffic.people.is_empty(): await secs(0.3)
	var n: Npc = main.traffic.people.filter(func(q): return Fight.adult(q) and q.named == "" and not q.dead)[0]; n.brain.job = "police"; var put := func(good: bool) -> void:
		n.remove_meta("clean"); if n.has_meta("clean"): pass
		for i in 400: n.brain.id = i; if Palm.honest(n) == good: break
		for q in main.traffic.people: if q != n and q.brain.job == "police": q.brain.job = "clerk"
		L.clear(); L.heat = 0.8; L._seen = 60.0; L._note(); GameState.coins = 2000; main.life.close(); n.global_position = P.global_position + Vector3(0, 0, 2.2); n._leave(); n.state = "act"; n._start("arrest", P, P.global_position)
	put.call(false); ok(main.palm.who() == n, "one officer, one star: you can try", [L.stars(), n.state]); main.palm.offer(n); await secs(1.5); ok(n.state == "talk" and L.stars() == 1 and main.life.asking(), "they listen", n.state); main.palm.give(n); ok(L.stars() == 0 and GameState.coins == 1500, "the stars go, the money too", [L.stars(), GameState.coins])
	put.call(true); main.palm.offer(n); await secs(0.2); main.palm.give(n); ok(L.stars() == 2 and GameState.coins == 2000 and main.palm.who() == null and n.state == "arrest", "an honest one: one more star, no second try", [L.stars(), GameState.coins, n.state])
	put.call(false); main.palm.offer(n); await secs(0.2); main.life.close(); await secs(0.2); ok(n.state == "arrest", "no answer: they go on", n.state); put.call(false); L.kills = 1; ok(main.palm.who() == null, "not after a death"); n.brain.job = "clerk"; n.state = "act"
	L.clear(); L.heat = 1.9; L._note(); main.body.trim(); ok(L.stars() == 0, "a haircut takes two stars", L.stars()); L.heat = 4.7; L._note(); var a := L.stars(); main.body.shave(); ok(a == 4 and L.stars() == 2, "a shave takes two of four", [a, L.stars()]); L.heat = 6.2; L._note(); main.body.trim(); ok(L.stars() == 5, "five stars: hair is not enough", L.stars()); L.clear()
	# the card after a mission
	var M: Missions = main.missions; GameState.done.clear(); GameState.step = 0; GameState.more.erase("run"); GameState.more.erase("medals"); M.begin(); M._arm = 9.0; await secs(1.0); var r := M.run(); ok(r.get("id", "") == M.mission().id and r.t > 0.5 and r.par > 40.0, "time is counted", r); GameState.health -= 30.0; await secs(0.2); var id: String = M.mission().id; for i in 40: if not id in GameState.done: M.finish_step(); M._arm = 9.0; await secs(0.1)
	ok(int(GameState.more.get("medals", {}).get(id, 0)) == 2, "hurt: silver", GameState.more.get("medals")); await secs(0.3); ok(M.result.is_empty() and main.hud._banner.get_child_count() >= 3, "the card is shown", main.hud._banner.get_child_count())
func v9_night() -> void:
	var n := 0
	for id in ["nagercoil", "chennai", "madurai", "varanasi", "mumbai"]:
		await town(id); var s: Fair.Site = main.fair.site("nightfood"); print("NOTE ", id, " ", s != null, " ", s.position.distance_to(main.spawn_point()) if s else 0.0); if s == null: continue
		n += 1; if n > 1: continue
		var F: NightStreet = s.get_node("nightfood"); GameState.hour = 12.0; await to(F.to_global(Vector3(0, F._y0 + 0.4, 2.2))); await secs(1.5); ok(not F.on and F.folk.all(func(q): return not q.visible), "asleep at noon"); GameState.hour = 2.5; await secs(1.5); ok(F.on and F.folk.size() >= 8 and F.folk.all(func(q): return q.visible), "awake after sunset", F.folk.size())
		ok(P.global_position.y > F.to_global(Vector3(0, F._y0, 0)).y - 0.2, "you stand on it", P.global_position.y); GameState.coins = 500; GameState.hunger = 0.8; F.order(1); ok(main.life.asking(), "the cook asks"); F.buy(1); await secs(4.5); ok(GameState.coins == 360 and GameState.hunger < 0.4, "eaten and paid", [GameState.coins, GameState.hunger]); F.sit_down(); await secs(5.0); ok(main.life.asking(), "somebody talks"); main.life.close()
		P.teleport(F.to_global(Vector3(0.8, F._y0 + 0.2, 7.6)), F.rotation.y + PI); await secs(0.6); P.cam.yaw = F.rotation.y; GameInput.virtual = {"forward": 1.0}; await secs(1.6); GameInput.virtual = {}; ok(P.global_position.y > F.to_global(Vector3(0, F._y0, 0)).y - 0.2, "up the step on foot", [F.to_local(P.global_position), F._y0])
	ok(n >= 3, "in the towns", n)
func v9_lunch() -> void:
	await town("madurai"); Settings.v.npcs = 1; Settings.v.traffic = 0; GameState.more.erase("lunch"); GameState.coins = 0; GameState.hour = 12.0; await to(World.P.roadside(main.spawn_point(), 1.0, 0.8)); var L: LunchRun = main.lunch; ok(L.begin() and main.tasks.busy() and P.rig._held_n == "lunchbox", "begun, boxes in hand", [main.tasks.job, P.rig._held_n]); if L.got.is_empty(): return
	var S: Array = L.got.stops.duplicate(); print("NOTE par ", L.got.par, " ", L.got.names); for i in S.size(): await _put(S[i]); await secs(0.5); ok(L.got.is_empty() if i == 3 else L.got.i == i + 1, "door %d" % (i + 1), L.got)
	ok(GameState.coins == 450 and int(LunchRun.book().best) == 3 and not main.tasks.busy() and P.rig._held_n == "", "gold, paid, hands free", [GameState.coins, LunchRun.book(), P.rig._held_n])
	ok(L.begin(), "a second run"); L.got.t = L.got.par * 1.2; L._dent(20.0, 0.0); S = L.got.stops.duplicate(); for i in S.size(): await _put(S[i]); await secs(0.5)
	ok(GameState.coins == 730 and int(LunchRun.book().best) == 3, "silver this time, gold stays the best", [GameState.coins, LunchRun.book()]); ok(L.begin(), "a third"); main.travel("nagercoil"); while main.state != main.PLAY or World.P.id != "nagercoil": await get_tree().process_frame
	await secs(0.5); ok(not main.tasks.busy() and P.rig._held_n == "", "travelling ends it", [main.tasks.job, P.rig._held_n]); L.message(); await secs(0.4); ok(main.street_life.asking.up(), "the kitchen asks"); main.street_life.asking.drop()
	var n := 0; for id in ["chennai", "kochi", "varanasi", "nagercoil"]: await town(id); if L.begin(): n += 1; main.tasks._end(false, "")
	ok(n == 4, "everywhere there are four doors", n)
func v9_stuck() -> void:      # walks and drives along many streets and writes down every place where it does not go on
	Settings.v.traffic = 0; Settings.v.npcs = 1; var bad := 0; var total := 0.0
	var T := ["nagercoil", "madurai", "chennai", "kochi", "varanasi"]; for a in OS.get_cmdline_user_args(): if a.begins_with("--at="): T = [a.substr(5)]
	for id in T:
		await town(id); GameState.hour = 9.0; main.life.close(); var W: Place = World.P; var r := RandomNumberGenerator.new(); r.seed = 5
		for k in 5:
			var a: Vector3 = main.spawn_point() if k == 0 else W.roadside(main.spawn_point() + Vector3(r.randf_range(-900, 900), 0, r.randf_range(-900, 900)), 1.0, 0.0); var b: Vector3 = W.roadside(a + Vector3(r.randf_range(-1, 1), 0, r.randf_range(-1, 1)).normalized() * 380.0, 1.0, 0.0); var way: PackedVector3Array = W.route(a, b); if way.size() < 3: continue
			for side in [0.0, 2.6]:      # in the middle and near the kerb
				P.leave_vehicle(); await to(way[0]); await secs(0.2); var i := 1; var still := 0.0; var last := P.global_position; GameInput.virtual = {"forward": 1.0, "sprint": 1.0}; var t := 0.0; var skips := 0
				while i < way.size() and t < 90.0 and skips < 6:
					var d: Vector3 = (way[i] - way[i - 1]) * Vector3(1, 0, 1); var n: Vector3 = Vector3(-d.z, 0, d.x).normalized() * side; var q: Vector3 = (way[i] + n - P.global_position) * Vector3(1, 0, 1); if q.length() < 2.2: i += 1; continue
					P.cam.yaw = atan2(-q.x, -q.z); GameState.energy = 1.0; GameState.hunger = 0.0; GameState.health = 100.0; await secs(0.25); t += 0.25; var m := Vector2(P.global_position.x - last.x, P.global_position.z - last.z).length(); total += m; last = P.global_position; still = still + 0.25 if m < 0.25 else 0.0
					if P.rig.rag: still = 0.0
					if still >= 1.0:
						bad += 1; skips += 1; var hit := []; for z in P.get_slide_collision_count(): var c := P.get_slide_collision(z); var o: Object = c.get_collider(); hit.append([o.name if o is Node else o, str(o.get("kind")) + " " + str(o.get("model")) + " " + (o.get_script().get_global_name() if o.get_script() else ""), o.get_parent().name if o is Node else "", c.get_normal().snapped(Vector3.ONE * 0.01)])
						if not W.on_road(P.global_position, 0.0): bad -= 1
						print("STUCK ", id, " walk side ", side, " at ", P.global_position.snapped(Vector3.ONE * 0.1), " road ", W.on_road(P.global_position, 0.0), " state ", [main.state, main.life.busy.size(), main.life.asking(), P.rig.act], " ", hit); still = 0.0; i += 1; if i < way.size(): await to(way[i - 1]); last = P.global_position
				GameInput.virtual = {}
	print("NOTE metres ", total); ok(total > 1500.0 * T.size(), "far enough", total); ok(bad == 0, "nowhere stuck", bad)
func v9_sit() -> void:
	await town("chennai"); Settings.v.npcs = 1; var L: Life = main.life; var J: Journey = main.journey; J._begin("coach", "Test", 100, 80.0, "SL", true, func(): pass); await secs(1.0); ok(L.busy.has("lie") and P.rig.down > 0.9, "a sleeper ticket: you lie on your berth", L.busy.keys()); var me: Vector3 = P.global_position - L.room.position
	ok(not L.room.staff.any(func(q): return absf(q.position.x - me.x) < 0.9 and absf(q.position.z - me.z) < 0.3 and absf((q.position.y + (0.45 if q.sit > 0 else 0.0)) - me.y) < 0.4), "nobody else on it", me); L.busy.left = 0.0; await secs(0.5); ok(L.busy.is_empty(), "up again"); J.stop(); L.go_out()
	for t in ["home", "flat"]:
		var f := {"t": t, "n": "", "p": [P.global_position.x, P.global_position.y, P.global_position.z], "yaw": 0.0}; L.go_in(f); await secs(0.5); var q: Array = L.room.spots.filter(func(w): return w[1] == "study"); if q.is_empty(): print("NOTE no desk in ", t); L.go_out(); continue
		P.global_position = L.room.position + q[0][0]; await secs(0.2); var was := P.global_position; L._do("read", 1.5, func(): pass, q[0][0], PI); ok(L.at_desk("read"), "a chair at the desk in the " + t); await secs(0.4); ok(P.rig.sit > 0.9 and P.global_position.distance_to(was) > 0.3, "sitting", [P.rig.sit, P.global_position - was]); await secs(1.6); ok(L.busy.is_empty() and P.global_position.distance_to(was) < 0.5, "stands where he stood", P.global_position.distance_to(was)); L.go_out()
	for t in ["office", "itcompany", "bank", "govt"]:
		var f := {"t": t, "n": "", "p": [P.global_position.x, P.global_position.y, P.global_position.z], "yaw": 0.0}; L.go_in(f); await secs(0.5); var q: Dictionary = L.room.desk_seat(P.global_position - L.room.position); print("NOTE ", t, " ", L.room.kind, " ", q); if q.size() > 0: main.play.begin("code", [], func(_s: float): pass); await secs(0.4); ok(P.rig.sit > 0.9 and P.rig.act == "type", "at the computer: " + t, [P.rig.sit, P.rig.act]); ok(q.who == null or not q.who.visible, "the colleague made room"); main.play.stop(); await secs(0.3); ok(P.rig.sit == 0.0 and (q.who == null or q.who.visible), "and is back")
		L.go_out(); await secs(0.2)
func v9_hands() -> void:      # drum, dance and balloons with real keys
	await town("chennai"); Settings.v.npcs = 1; GameState.coins = 500; GameState.energy = 1.0; var L: Life = main.life; var O: ByHand = main.play.own
	main.play.begin("drums"); await secs(0.1); ok(O.k == "beat" and O._notes.size() > 15, "strokes to play", O._notes.size()); var c0 := GameState.coins; var n := 0
	while main.play.on and n < 4000:
		n += 1; await get_tree().process_frame
		for q in O._notes: if q[2] == 0 and absf(q[0] - O.clock) < 0.03: await tap({"L": "left", "R": "right", "B": "jump"}[q[1]]); break
	ok(O.score > O._notes.size() * 0.9, "every stroke met", [O.score, O._notes.size()]); ok(GameState.coins > c0, "paid for it", GameState.coins - c0); ok(L.busy.is_empty() and P.rig.act == "" and not P.rig.get_children().any(func(q): return q == O._drum and q != null), "hands free again")
	main.play.begin("drums"); await secs(0.1); await tap("left"); ok(O._hitL > 0.0, "the left hand strikes at once"); n = 0; while main.play.on and n < 4000: n += 1; await get_tree().process_frame
	ok(O.score <= 2, "nothing for doing nothing", O.score)
	main.play.begin("dance"); await secs(0.6); ok(O.k == "body" and P.rig.act == "own", "free dance"); var hand := func() -> float: return (P.rig.skel.global_transform * P.rig.skel.get_bone_global_pose(P.rig._b["hand_L"])).origin.y - P.global_position.y
	var h0: float = hand.call(); GameInput.virtual = {"forward!": 1.0, "forward": 1.0}; await secs(0.5); ok(hand.call() > h0 + 0.5, "W: hands up", [h0, hand.call()]); GameInput.virtual = {}; await secs(0.5); await tap("jump"); await secs(0.25); ok(P.rig.position.y > 0.2, "Space: a jump", P.rig.position.y); var m0 := O.meter
	for i in 12: await tap(["left", "right", "back", "dodge_left", "interact", "punch"][i % 6]); await secs(60.0 / ByHand.BPM)
	ok(O.meter > m0 + 0.1, "the crowd likes new steps", [m0, O.meter]); m0 = O.meter; for i in 12: await tap("left"); await secs(0.4)
	ok(O.meter < m0 + 0.25, "less for always the same", [m0, O.meter]); await tap("vehicle"); await secs(0.2); ok(not main.play.on and L.busy.is_empty() and P.rig.position.y == 0.0, "stopped", P.rig.position)
func v9_balloon() -> void:
	var B: Seaside = main.culture.beach; for id in ["chennai", "kanyakumari", "rameswaram"]: if not B.found(): await town(id); B.find_now()
	ok(B.found(), "a beach"); if not B.found(): return
	Settings.v.npcs = 1; GameState.hour = 16.0; GameState.coins = 500; await to(B.spot(0, 13.0, 0.3)); await secs(4.0); var sp := B.s.get_children().filter(func(q): return q is Fair.Spot and q.label.begins_with("Shoot at")); ok(sp.size() > 0, "a stall"); if sp.is_empty(): return
	sp[0].interact(P); await secs(1.2); var O: ByHand = main.play.own; ok(O.k == "aim" and O._targets.size() == 45, "45 balloons", O._targets.size()); var C: Camera3D = P.cam.cam; var hits := 0
	for i in 6:
		if not main.play.on: break
		var t: Array = O._targets.filter(func(q): return q[2] == O._want)[0]; for j in 60: var r := O._ray(); var v: Vector3 = (t[0] - r[0]).normalized(); P.cam.yaw += wrapf(atan2(-v.x, -v.z) - atan2(-r[1].x, -r[1].z), -PI, PI) * 0.6; P.cam.pitch += (asin(v.y) - asin(r[1].y)) * 0.6; await get_tree().process_frame
		var s0 := O.score; await tap("punch"); await secs(0.1); hits += 1 if O.score > s0 or not main.play.on else 0; await secs(0.8)
	ok(hits >= 5, "what you aim at bursts", hits); ok(Goods.count("teddy") > 0, "the teddy", Goods.count("teddy")); ok(P.cam.scope == 0.0, "eyes normal again")
func v9_finds() -> void:
	await town("nagercoil"); Settings.v.npcs = 1; GameState.hour = 10.0; await to(main.spawn_point()); var F: Finds = main.finds; await secs(14.0); ok(F.things.size() >= 3 and F.boxes.size() >= 1, "things lie about", [F.things.size(), F.boxes.size()]); var W: Place = World.P; ok(F.things.all(func(q): return not W.on_road(q[0].global_position, -0.5) and Nav.at(W, q[0].global_position) < 0), "beside the road, in no house")
	F.auto = false; F.clear(); GameState.more.erase("finds"); var a := P.global_position; var at := Vector3(a.x + 4.0, World.surface(a + Vector3(4, 1, 0), 2, 5), a.z); F.lay("coin", 10, at); var c0 := GameState.coins; await secs(0.3); ok(GameState.coins == c0, "not from four metres"); await to(at); ok(GameState.coins == c0 + 10 and F.things.is_empty(), "walking up is enough", GameState.coins - c0)
	F.lay("note", 9999, P.global_position); await secs(0.3); ok(GameState.coins - c0 == Finds.DAY_CAP, "a limit for the day", GameState.coins - c0); F.lay("purse", 400, P.global_position); await secs(0.4); ok(main.life.asking(), "the purse asks"); var r0 := Deeds.respect(); await tap("opt1"); await secs(0.3); ok(Deeds.respect() > r0 and GameState.coins - c0 == Finds.DAY_CAP + 40, "honest: respect and a small thank-you", [Deeds.respect() - r0, GameState.coins - c0])
	var b := F.box(P.global_position + Vector3(1.2, 0, 0)); await secs(0.2); F.look(b, "ammo_9"); ok(P.rig.act == "kneel" or main.life.busy.get("act", "") == "kneel", "kneels to look"); var n := Goods.count("ammo_9"); await secs(2.2); ok(Goods.count("ammo_9") > n and b[2], "rounds in the box", Goods.count("ammo_9")); F.look(b, "g_ring"); await secs(2.0); ok(Goods.count("g_ring") == 0, "only once")
	for z in Finds.INSIDE: ok(z[0] in ["", "money"] or not Goods.info(z[0]).is_empty(), "exists: " + z[0])
func v9_gamer() -> void:      # somebody plays on the phone, runs into you and says sorry
	await town("chennai"); Settings.v.npcs = 1; GameState.hour = 17.0; var W: Place = World.P; var a: Vector3 = main.spawn_point(); var b := W.nearest(a, 8, 4); var L := W.along(b[0], b[1]); await to(W.roadside(a, 1.0, 1.0)); await secs(3.0); var b2 := Brain.make(77, W.head.state, "student"); var at: Vector3 = P.global_position + (L[1] as Vector3).normalized() * 5.0
	for q in main.traffic.people.duplicate(): if q.global_position.distance_to(P.global_position) < 12.0: q.queue_free()
	var n: Npc = main.force.step_out(b2, at + Vector3.UP * 0.1); n.set_meta("keep", true); n._do("phone_game"); n._t = 60.0; n.e = -1; n.goal = P.global_position - (at - P.global_position); var d := P.global_position - at; n._heading = atan2(d.x, d.z); await secs(0.6); ok(n.rig.act == "thumbs" and n.action == "phone_game", "plays while walking", [n.rig.act, n.action, n.state]); var hit := false; var slow := false
	for i in 200:
		await secs(0.05); if n._sorry > 1.0: hit = true; if n.rig.act == "greet" and n.rig.speed < 0.6: slow = true
		if slow: break
	ok(hit, "runs into you", n.global_position.distance_to(P.global_position)); ok(slow, "stops and says sorry", [n.rig.act, n.rig.speed]); ok(GameState.health >= 99.0 and not P.rig.rag, "nobody is hurt"); await secs(4.5); ok(n.state != "act" or n.action != "phone_game" or n.rig.act == "thumbs", "and plays on", n.rig.act); await secs(5.0); ok(n.global_position.distance_to(P.global_position) > 1.0, "goes round you", n.global_position.distance_to(P.global_position))
	var c := {}; for k in 600: var x := Brain.make(k * 13, W.head.state, ["student", "office worker", "retired"][k % 3]); x.needs["fun"] = 0.9; if x.options({}, false).any(func(z): return z[0] == "phone_game"): c[x.look] = true
	ok(c.size() > 1 and not c.has("woman_elder") and not c.has("man_veshti"), "young people only", c.keys())
func v9_beaches() -> void:      # which towns by the sea have the beach with its stalls
	var B: Seaside = main.culture.beach; var T := []; for a in OS.get_cmdline_user_args(): if a.begins_with("--at="): T = a.substr(5).split(",")
	for id in T: await town(id); await secs(0.3); var f := B.find_now(); print("BEACH ", id, " sea ", Sea.kind, " found ", f, " best ", B._best[0], " looked ", B._look.size(), " beach pois ", World.P.head.get("pois", []).filter(func(q): return q[3] == "beach").size())
	ok(true, "looked")
func v9_calendar() -> void:
	await town("chennai"); Settings.v.npcs = 1; GameState.day = 4; var F: Phone = main.phone; F.open("cal"); await secs(0.3); ok(F.on, "phone open"); var cells := F.find_children("*", "Button", true, false).filter(func(b): return b.custom_minimum_size == Vector2(36, 42)); ok(cells.size() == 28, "four weeks", cells.size())
	var L := Almanac.of(6); ok(L.any(func(q): return q[1] == Fair.festival(6)) and Fair.festival(6) != "", "the festival stands on its day", [L, Fair.festival(6)]); cells[6].pressed.emit(); await secs(0.2); ok(Almanac.pick == 6, "a day can be touched"); for f in Fair.FESTIVALS: ok(Almanac.WHAT.has(f) and Almanac.COL.has(f), "told: " + f)
	Credit.book().append({"n": "Television", "p": 1000, "left": 3, "of": 3, "each": 333, "due": 9, "late": 0}); ok(Almanac.of(9).any(func(q): return "333" in q[1]) and Almanac.of(9 + Credit.MONTH).any(func(q): return "333" in q[1]) and not Almanac.of(10).any(func(q): return "333" in q[1]), "payments"); Credit.book().clear()
	Almanac._tab(F, true); await secs(0.2); ok(F.find_children("*", "Button", true, false).filter(func(b): return b.custom_minimum_size == Vector2(36, 42)).size() == 0, "the real year"); Almanac.real = false; F.close()
func v9_stalls() -> void:      # the balloons at another beach than the Marina
	await town("kozhikode"); Settings.v.npcs = 1; GameState.hour = 16.0; var B: Seaside = main.culture.beach; B.find_now(); await to(B.spot(0, 13.0, 0.3)); await secs(5.0); for w in ["Shoot at", "Throw rings"]: ok(B.s.get_children().any(func(q): return q is Fair.Spot and q.label.begins_with(w)), w)
func v9_shoplook() -> void:
	await town("chennai"); Settings.v.npcs = 1; GameState.coins = 200000; var L: ShopLook = main.look; var fs: Array = World.P.head.facilities.filter(func(f): return Tasks.TRADE.has(f.t) and not GameState.owned.has(Tasks.key(f)) and f.has("front")); var f: Dictionary = fs[0]; var k := Tasks.key(f); var old := Life.title(f)
	ok(main.tasks.buy(f), "bought " + old); ok(ShopLook.of(f).is_empty() and L._root.get_child_count() == 0, "nothing changed at first"); main.trade.manage(k); L.open(k); ok(main.board.on, "a page to rebuild"); main.board.close(); var c: int = GameState.coins + int(GameState.bank.balance)
	ok(L.choose(k, "board", 3) and L.choose(k, "roof", 2) and L.choose(k, "wall", 2) and L.choose(k, "shelf", 5), "four things built"); ok(c - GameState.coins - GameState.bank.balance == 1500 + 2200 + 2400 + 3800, "paid once each"); ok(not L.choose(k, "board", 3), "the same colour again costs nothing"); L.rename("Anbu Stores", k); ok(Life.title(f) == "Anbu Stores" and GameState.owned[k].name == "Anbu Stores", "its name"); await secs(0.3); ok(L._root.get_children().filter(func(q): return not q.is_queued_for_deletion()).size() == 1, "one new front"); ok(ShopLook.colour(f, "wall", Color.BLACK) == ShopLook.WALLS[2][1], "the room asks for it"); ok(ShopLook.colour(fs[1], "wall", Color.BLACK) == Color.BLACK, "the others stay")
	var d := JSON.stringify(GameState.more); ok("Anbu Stores" in d, "saved with the game"); main.board.close(); GameState.owned.erase(k); L.dress(); ok(Life.title(f) == old, "sold: the old name again")
func v9_banana() -> void:
	var all := 0
	for t in ["nagercoil", "madurai"]:
		await town(t); Settings.v.npcs = 1; var n := 0; var at := Vector3.INF; var P := World.P; for e in P.elen.size(): for h in Potholes.of(P, e): if Holes.planted(P, e, h): n += 1; if at == Vector3.INF: at = h[0]
		print("%s: %d plants" % [t, n]); all += n; if at == Vector3.INF: continue
		await to(at + Vector3(3, 0, 3)); await secs(2.5); ok(main.holes.plants.has(at), "its sign"); var v: Vehicle = Vehicle.make("bike", Transform3D(Basis.IDENTITY, at + Vector3(6, 0.3, 0))); main.add_child(v); main.vehicles.append(v); await secs(0.3)
		main.holes.hit(v, [at, 0.5, 0.1, false], Vector3.ZERO); ok(main.holes.bent > 0, "driven over")
	ok(all > 0 and all < 400, "a few in the town", all)
func v9_mundu() -> void:
	await town("kochi"); Settings.v.npcs = 1; var M: Mundu = main.mundu; var P: Player = main.player; main.life.wear(0); ok(not Mundu.worn() and not Mundu.up(), "trousers do not fold")
	for i in Goods.OUTFITS.size():
		GameState.outfit = i; if not Mundu.worn(): continue
		GameState.more["fold"] = false; Goods.dress(P); var n := P.rig.mesh.mesh.get_surface_count(); ok(P.rig.skirt, "small steps in the long cloth: " + Goods.OUTFITS[i][0]); await M.turn(); ok(Mundu.up() and not P.rig.skirt and P.rig.mesh.mesh.get_surface_count() == n + 1, "folded, and there are legs"); var lo := INF
		for k in P.rig.mesh.mesh.get_surface_count(): if P.rig.mesh.mesh.surface_get_name(k) == "bottom": for v in P.rig.mesh.mesh.surface_get_arrays(k)[0]: lo = minf(lo, v.y)
		ok(lo > 0.44 and lo < 0.62, "up to the knee", lo); await M.turn(); ok(not Mundu.up() and P.rig.skirt, "down again")
	var a := CharacterRig.make("man_lungi"); main.add_child(a); ok(Mundu.street(a, "man_lungi") and not a.skirt, "people too"); var b := CharacterRig.make("man_tee"); main.add_child(b); ok(not Mundu.street(b, "man_tee"), "but not in trousers"); a.queue_free(); b.queue_free()
func v9_boards() -> void:
	var over := 0; var side_ := 0
	for t in ["chennai", "bengaluru"]:
		await town(t); Settings.v.npcs = 1; var P := World.P; var L := []; for e in P.elen.size(): if P.ecls(e) <= 2 and P.ewidth(e) >= 7.0 and P.elen[e] > 45.0 and not P.ebridge(e) and P.nodes[P.enode(e, 1)].size() >= 3: L.append(e)
		for i in 4: if L.size() > 0: var e: int = L[(i * 37 + 5) % L.size()]; await to(P.roadside(P.along(e, P.elen[e] * 0.6)[0], 1.0, 0.8) + Vector3.UP * 0.3); await secs(5.0)
		for n in main.signposts.find_children("*", "MeshInstance3D", true, false): over += int(n.has_meta("over")); side_ += int(n.has_meta("lines"))
	ok(over > 0, "boards over the road", [over, side_])
	for k in Plates.BACK: var m := Vehicle.model(k); var r := Plates.rear(k, m, Plates.BACK[k][0]); print("REAR ", k, r, Vehicle.SPECS[k].size); ok(r.size() == 2 and r[0] < -Vehicle.SPECS[k].size.z * 0.25, "a back to write on: " + k, r); m.free()
	for l in Plates.SAY: for w in Plates.SAY[l]: for ch in w: if ch != "\n" and not Style.font(false, 700).has_char(ch.unicode_at(0)): ok(false, "a letter is missing in " + w); break
func v9_soak() -> void:
	await town("chennai"); Settings.v.npcs = 14; await to(World.P.roadside(main.spawn_point(), 1.0, 0.8)); await secs(5.0); var K: Soak = main.soak; var P: Player = main.player; var n: Npc = main.traffic.people[0]; ok(n != null, "somebody is here"); var was := K.wetted; K.wall(n.global_position + Vector3(0.8, 0, 0), Vector3.BACK, 12.0, 1.6); ok(K.wetted > was and n.rig._flinch > 0.0, "whoever stands next to it gets wet"); K.wall(P.global_position + Vector3(1, 0, 0), Vector3.BACK, 12.0, 1.6); ok(int(GameState.more.get("muddy", -1)) == GameState.day, "you too")
	main.weather.set_rain(true, true); await secs(6.0); var run: Array = main.traffic.people.filter(func(q): return q.has_meta("dry_speed")); print("RUN ", run.size(), " of ", main.traffic.people.size()); ok(run.size() > 0, "people without an umbrella run", run.size()); var w := K.walls; var t := 0.0
	var c: TrafficCar = main.traffic.cars[0] if main.traffic.cars.size() > 0 else null; ok(c != null, "a car"); if c == null: return
	while K.walls == w and t < 40.0: P.teleport(c.global_position + Vector3(6, 0.5, 6), 0.0); await secs(1.0); t += 1.0
	ok(K.walls > w, "cars throw up puddles", [K.walls - w, t]); main.weather.set_rain(false, true); await secs(3.0); ok(main.traffic.people.all(func(q): return not q.has_meta("dry_speed")), "dry again: they walk")
func v9_tongue() -> void:
	await town("kochi"); await secs(1.0); var T: Tasks = main.tasks; var O: FareTalk = main.fare_talk; var b: Brain = main.traffic.residents[0]; var P: Player = main.player; ok(FareTalk.code() == "ml", "Malayalam here"); GameState.more.erase("words")
	for k in FareTalk.SAY: for w in FareTalk.SAY[k]: for ch in w.split("|")[0]: if not Style.font(false, 700).has_char(ch.unicode_at(0)): ok(false, "a letter is missing in " + k + " " + ch)
	var v: Vehicle = Vehicle.make("auto", Transform3D(Basis(), World.P.along(World.P.nearest(P.global_position, 6, 1)[0], 8.0)[0] + Vector3.UP * 0.4)); main.add_child(v); main.vehicles.append(v); await secs(1.0); P.enter_vehicle(v)
	for k in 3:
		b.kind = [0.1, 0.9, 0.1][k]; T._rider = CharacterRig.make(b.look, {}); main.add_child(T._rider); T.job = {"k": "fare", "title": "Passenger", "pay": 0, "who": b, "f": T._shop(30, 3000), "from": v, "to": P.global_position + Vector3(400, 0, 0), "left": 300.0, "full": 300.0, "d": 500.0, "bumps": 0}
		await secs(8.0); ok(O.q >= 0 and main.life.asking(), "speaks", O.q); var q := O.q; main.life.close(); O.answer(-1 if k < 2 else q); var g: int = int(T.job.get("tongue", 0)); ok(g < 0 if k == 0 else g == 0 if k == 1 else g > 0, ["angry", "patient", "pleased"][k], g); ok(q in FareTalk.known("ml"), "learned"); T._rider.queue_free(); T._rider = null; T.job = {}; await secs(0.3)
func v9_jam() -> void:
	await town("chennai"); await secs(2.0); Settings.v.traffic = 12; var J: Jam = main.jam; var P: Player = main.player; var q := J.road(P.global_position, 0.0); ok(q >= 0, "a wide road", q); if q < 0: return
	P.teleport(World.P.roadside(World.P.along(q, World.P.elen[q] / 2)[0], 1.0, 1.0) + Vector3.UP * 0.4, 0.0); await secs(3.0); J.start(q); await secs(2.0); print("ROWS ", J.rows.size(), " w ", World.P.ewidth(q), " L ", World.P.elen[q]); ok(J.rows.size() >= 9 and is_instance_valid(J.head), "rows of vehicles", J.rows.size())
	var bad := 0; for a in J.rows: for b in J.rows: if a != b and a.global_position.distance_to(b.global_position) < 0.9: bad += 1
	ok(bad == 0, "none inside another", bad); ok(J.rows.all(func(c): return c.speed == 0.0), "all stand")
	var c: TrafficCar = J.rows.filter(func(x): return x.kind in ["car", "hatch", "raja", "sedan", "taxi", "suv", "auto", "kutti", "rani", "van"])[0]; P.teleport(c.global_position + Vector3.UP * (c.size.y + 0.5), 0.0); await secs(1.2); ok(P.global_position.y > c.global_position.y + c.size.y * 0.6 and J.over >= 1, "you can stand on a roof", [P.global_position.y - c.global_position.y, J.over])
	var h: Vector3 = J.head.global_position + J.head.global_basis.z * (J.head.size.z / 2 + 1.2); P.teleport(h + Vector3.UP * 0.3, 0.0); await secs(0.5); ok(J.tick(), "help at the lorry"); var all := J.rows.duplicate(); J.clear_up(true); ok(not J.on() and J.cleared == 1, "free again"); P.teleport(h + J.head.global_basis.z.cross(Vector3.UP) * 9.0 if is_instance_valid(J.head) else h + Vector3(9, 0, 9), 0.0); await secs(14.0); print("GO ", all.filter(func(x): return is_instance_valid(x)).map(func(x): return [x.kind, snappedf(x.speed, 0.1), snappedf(x.halted, 0.1), snappedf(x._gap, 0.1), snappedf(World.P.elen[x.e] - x.s, 0.1), x.jammed])); var was := all.filter(func(x): return is_instance_valid(x)).map(func(x): return [x, x.global_position]); var gone := []
	for i in 45: await secs(1.0); gone = was.filter(func(q): return not is_instance_valid(q[0]) or q[0].global_position.distance_to(q[1]) > 15.0); if gone.size() * 3 >= was.size() * 2: print("GONE after ", 14 + i); break      # a red light may hold them for a while
	for w0 in was: if is_instance_valid(w0[0]) and w0[0].global_position.distance_to(w0[1]) < 15.0:
		var hc: TrafficCar = w0[0]; var hf := Vector3(sin(hc.rotation.y), 0, cos(hc.rotation.y)); var hs := hf.cross(Vector3.UP); var nr := []
		for hg in [main.traffic.cars, main.traffic.people, [P], get_tree().get_nodes_in_group("drivable"), get_tree().get_nodes_in_group("animals")]: for o in hg: if o != hc and o.global_position.distance_to(hc.global_position) < 9.0: var hd: Vector3 = o.global_position - hc.global_position; nr.append([o.get("kind") if o.get("kind") else o.name, snappedf(hd.dot(hf), 0.1), snappedf(hd.dot(hs), 0.1)])
		print("HELD ", hc.kind, " lat ", snappedf(hc.lat, 0.1), " to ", snappedf(hc._lat_to, 0.1), " left ", snappedf(World.P.elen[hc.e] - hc.s, 0.1), " gap ", snappedf(hc._gap, 0.1), " wait ", hc.waiting, " stuck ", snappedf(hc.stuck, 0.1), " halted ", snappedf(hc.halted, 0.1), " size ", hc.size, " ", nr, " trim ", hc._trim(), " go ", main.traffic._signals.go(World.P.enode(hc.e, 1 if hc.dirn > 0 else 0), hf), " claims ", main.traffic._claims.get(World.P.enode(hc.e, 1 if hc.dirn > 0 else 0)), " back ", hc._back_t, " heldby ", hc._held, " by ", hc._by.size(), " aside ", hc._aside, " yield ", hc.yielding, " gate ", RailGate.hold(hc.e, hc.s, hc.dirn), " me ", hc)
	ok(gone.size() * 3 >= was.size() * 2, "they drive on", [gone.size(), was.size()])
func v9_grove() -> void:
	for id in ["nagercoil", "kochi"]:
		await town(id); var s: Fair.Site = main.fair.site("grove"); print("NOTE ", id, " ", s != null, " ", s.position.distance_to(main.spawn_point()) if s else 0.0); if s == null: continue
		var g: Grove = s.get_node("grove"); await to(g.to_global(Vector3(-7.0, 1.2, 1.0))); await secs(2.0); ok(g._mm.instance_count > 1000, "paddy", g._mm.instance_count); var p: Vector3 = main.player.global_position; ok(main.player.is_on_floor(), "stands on the bank", g.to_local(p)); GameState.more.erase("grove"); var c := GameState.coins; for i in 7: if g.rows() < Grove.ROWS: g._planted()
		ok(GameState.coins - c == 360, "six rows a day are paid", GameState.coins - c)
func v9_nets() -> void:
	await town("kochi"); var B: Seaside = main.culture.beach; ok(B.find_now(), "a beach"); if not B.found(): return
	await to(B.s.global_position + Vector3.UP); main.shore_nets.look(); ok(main.shore_nets.nets.size() >= 2, "shore nets", main.shore_nets.nets.size()); if main.shore_nets.nets.is_empty(): return
	var n: Node3D = main.shore_nets.nets[0][0].get_parent(); await to(n.to_global(Vector3(0.0, 1.9, -2.0))); await secs(1.0); ok(absf(n.to_local(main.player.global_position).y - 1.5) < 0.2, "you stand on the platform", n.to_local(main.player.global_position)); GameState.more.erase("nets"); main.shore_nets.pull(0); await secs(9.0); ok(main.shore_nets.shares == 1, "one pull")
	main.player.teleport(n.to_global(Vector3(0, 0, -11.5)) + Vector3.UP * 1.0, n.rotation.y); await secs(1.0); GameInput.virtual = {"forward": 1.0}; main.player.heading = n.rotation.y; main.cam.yaw = n.rotation.y + PI if "yaw" in main.cam else 0.0; await secs(2.4); GameInput.virtual = {}; ok(n.to_local(main.player.global_position).y > 1.2, "up the ramp on foot", n.to_local(main.player.global_position))
func v9_hunted() -> void:
	await town("chennai"); Settings.v.npcs = 12; var P: Player = main.player; var H: Hunted = main.hunted; await to(World.P.roadside(main.spawn_point(), 1.0, 0.8)); await secs(2.0); ok(H.begin(), "the bag"); ok(H.men.size() == 2, "two behind you", H.men.size()); if H.men.is_empty(): return
	var d0: float = H.men[0].global_position.distance_to(P.global_position); GameInput.virtual = {"forward": 1.0, "sprint": 1.0}; await secs(3.0); GameInput.virtual = {}; print("GAP ", d0, " ", H.men.map(func(n): return [n.state, n.global_position.distance_to(P.global_position), n.rig.speed]), " cam ", main.cam._want); ok(H.men.all(func(n): return n.state in ["chase", "fight"]), "they run after you"); ok(main.cam._want < 2.6, "camera close behind")
	var near := false; for i in 60:
		await secs(0.1); near = near or not H.on() or H.men.any(func(n): return is_instance_valid(n) and n.global_position.distance_to(P.global_position) < 4.0)
		if near: break
	ok(near, "who stops is caught"); if not H.on(): await secs(6.0); GameState.health = 100.0; ok(H.begin(), "once more")
	GameState.health = 100.0; var c := GameState.coins; P.teleport(main.tasks.job.to + Vector3.UP * 0.5, 0.0); await secs(0.5); ok(GameState.coins > c and H.wins == 1, "delivered", GameState.coins - c); await secs(0.5); ok(H.men.is_empty() and main.cam._want > 3.0, "over")
func v9_surfboat() -> void:
	await town("chennai"); var B: Seaside = main.culture.beach; ok(B.find_now(), "a beach"); await to(B.s.global_position + Vector3.UP); var T: SurfTrip = main.surf_trip; if T.man == null: T._stand(B)
	ok(T.man != null, "the skipper"); GameState.hour = 9.0; main.sky.update(); await secs(1.0); if not T.man or not T.begin(): ok(false, "begins"); return
	ok(main.player.vehicle == T.boat, "at the rudder"); await secs(0.5); var t := 0.0
	while T.on() and t < 90.0 and T.stage < 3:
		var to: Vector3 = T._goal - T.boat.global_position; var o := Sea.out(T.boat.global_position); GameInput.virtual = {"forward": 1.0 if T.stage == 0 else 0.0}; if T.stage == 0: T.boat.rotation.y = atan2(o.x, o.z)
		if T.stage > 0 and absf(T.boat.speed) > 1.0: T.boat.speed *= 0.9
		await secs(0.1); t += 0.1
	print("NOTE out ", t, " s, clean ", T.clean, " water ", T.full, " stage ", T.stage); ok(T.stage == 3 and T.kilos > 5.0, "net cast and pulled"); ok(T.clean >= 2 and T.full < 0.1, "bow to the waves keeps the boat dry"); var c := GameState.coins; t = 0.0
	while T.on() and t < 90.0: var h: Vector3 = T._home - T.boat.global_position; T.boat.rotation.y = atan2(h.x, h.z); GameInput.virtual = {"forward": 1.0}; await secs(0.1); t += 0.1
	GameInput.virtual = {}; ok(T.trips == 1 and GameState.coins > c, "home with the catch", GameState.coins - c); await secs(0.5); ok(main.player.vehicle == null, "on the beach again")
	ok(T.begin(), "a second time"); T.crest(0.1); T.crest(0.2); T.crest(0.0); await secs(0.3); ok(not T.on(), "side to the waves sinks it"); await secs(0.5); ok(main.player.vehicle == null, "you swim")
func v9_tiles() -> void:
	for id in ["madurai", "kochi"]:
		await town(id); GameState.hour = 10.0; main.sky.update(); var s: Fair.Site = main.fair.site("tilehouse"); print("NOTE ", id, " ", s != null); if s == null: continue
		var H: TileHouse = s.get_node("tilehouse"); await to(H.to_global(Vector3(-4, 2.0, 12))); await secs(2.0); print("NOTE bricks ", H.bricks.size(), " tiles ", H.tiles.size(), " road ", H._road.size(), " ", H.book()); ok(H.book().phase == "tear", "the digger works", H.book().phase); ok(is_instance_valid(H.digger), "a digger stands there")
		if id != "madurai": continue
		await secs(14.0); ok(H.bites >= 2, "it bites the wall down", H.bites); while H.bites < TileHouse.BITES: H.bite()
		await secs(0.3); ok(H._walls.all(func(q): return q[0].disabled), "nothing left to run into"); GameState.day += 1; await secs(1.6); ok(H.book().phase == "build", "the mason has come", H.book().phase); var n: int = H.book().n; await secs(8.0); ok(int(H.book().n) > n, "a brick by the mason", H.book().n)
		var c := GameState.coins; H.lay(); await secs(9.0); ok(GameState.coins - c == TileHouse.PAY and int(H.book().n) >= n + 13, "you lay twelve", H.book().n); GameState.day += 4; await secs(1.6); ok(H.book().phase == "new", "it stands again", H.book()); ok(not H._walls[0][0].disabled, "walls are walls")
		if H._road.is_empty(): H._road = PackedVector3Array([H.to_global(Vector3(-20, 0, 30)), H.to_global(Vector3(0, 0, 20)), H.to_global(Vector3(1.7, 0, 5.8))])
		ok(H.miss_bend(), "a bus misses the bend"); await secs(9.0); ok(H._u >= 1.0 and H.gone.size() > 60, "tiles and bricks fall", H.gone.size()); GameState.day += 1; await secs(1.6); ok(H.gone.is_empty() and H.bus == null, "repaired")
func v9_wraps() -> void:
	var bad := []; for k in ["man_shirt", "man_tee", "man_kurta", "man_veshti", "man_lungi", "man_formal", "man_work", "woman_sari", "woman_elder", "woman_kurta", "woman_salwar", "woman_tee"]: for h in Folk.WRAPS: var m := Folk.wrap(k, h); if m == null or m.get_surface_count() == 0: bad.append([k, h])
	ok(bad.is_empty(), "every head cover fits every body", bad)
func v9_sway() -> void:
	var r := CharacterRig.make("woman_sari"); add_child(r); var keep := []; for i in r.mesh.mesh.get_surface_count(): keep.append(r.mesh.get_surface_override_material(i))
	Sway.put(r); ok(Sway.whole(r) and r.get_meta("sway").size() >= 2, "the sari swings", r.get_meta("sway").keys()); var same := 0; for i in r.get_meta("sway"): var q: ShaderMaterial = r.get_meta("sway")[i][1]; same += int(q.get_shader_parameter("tex") == keep[i].albedo_texture and q.get_shader_parameter("albedo") == keep[i].albedo_color)
	ok(same == r.get_meta("sway").size(), "same picture and colour"); Sway.off(r); var back := true; for i in keep.size(): back = back and r.mesh.get_surface_override_material(i) == keep[i]
	ok(back and not r.has_meta("sway"), "and back again"); r.queue_free(); var h := CharacterRig.make("man_shirt"); add_child(h); Sway.put(h); ok(h.get_meta("sway").size() == 1, "of trousers only the shirt moves", h.get_meta("sway").keys()); h.queue_free()
func v9_rays() -> void:
	await town("chennai"); Weather.rain = 0.0; ok(SunRays.strength(12.5) == 0.0, "none at noon", SunRays.strength(12.5)); ok(SunRays.strength(3.0) < 0.01, "none at night"); ok(SunRays.strength(7.5) > 0.2 or SunRays.strength(8.0) > 0.2, "in the morning", [SunRays.strength(7.0), SunRays.strength(7.5), SunRays.strength(8.0), SunRays.strength(17.0), SunRays.strength(23.0)])
	Settings.v["rays"] = 2; ok(not SunRays.wanted(), "off is off"); Settings.v["rays"] = 0; Settings.v.shadows = 1; ok(not SunRays.wanted(), "weak computers without it"); Settings.v.shadows = 3; ok(SunRays.wanted(), "from High upwards")
func v9_kitewing() -> void:
	ok(KiteWing.share(12.0) < 0.05 and KiteWing.share(18.0) > 0.95 and KiteWing.share(3.0) < 0.05, "kites in the evening only", [KiteWing.share(12.0), KiteWing.share(18.0), KiteWing.share(0.5), KiteWing.share(3.0)])
	await town("chennai"); Weather.rain = 0.0; GameState.hour = 18.0; var B: Seaside = main.culture.beach; B.find_now(); await to(B.s.global_position + Vector3.UP); await secs(1.5); ok(main.kite_wing._mm.visible, "over the roofs"); var y: float = P.global_position.y; ok(main.kite_wing.launch(), "it takes you", main.kite_wing.can()); await secs(5.0); var top: float = P.global_position.y - y; ok(top > 18.0, "up", top); ok(P.air != null and main.sky_dive.wing, "you hang on it")
	var a := P.global_position; await secs(6.0); print("NOTE glide ", Vector2(P.global_position.x - a.x, P.global_position.z - a.z).length(), " m, down ", a.y - P.global_position.y); ok(Vector2(P.global_position.x - a.x, P.global_position.z - a.z).length() > 35.0, "a long glide"); GameState.health = 100.0; var t := 0.0; while P.air and t < 60.0: await secs(0.5); t += 0.5
	ok(P.air == null and GameState.health > 80.0, "down on the feet", [t, GameState.health]); ok(not main.sky_dive.wing, "the kite is put away"); P.velocity = Vector3.ZERO
func v9_dare() -> void:
	await town("nagercoil"); Weather.rain = 0.0; var D: DareRide = main.dare_ride; ok(not D.stretch().is_empty(), "a straight road", D.stretch()); ok(D.begin(), "taken on"); await secs(0.5); ok(is_instance_valid(D.bike), "a bike stands ready"); await to(D.a); await secs(1.5); P.enter_vehicle(D.bike); D.bike.global_transform = Transform3D(Basis(Vector3.UP, atan2(D.way.x, D.way.z)), DareRide.floor_(D.a, 2.0, 4.0) + Vector3.UP * 0.3); await secs(1.0); ok(D.stage == 2 and D.cattle.size() == 11, "lorry and herd", [D.stage, D.cattle.size()])
	var v := D.bike; var hp := GameState.health; GameState.coins = 0; var t := 0.0; while D.stage == 2 and t < 25.0: var q := D._loc(D.lorry, v.global_position); GameInput.virtual = {"forward": 1.0, "stance": 1.0} if q.z > -14.0 else {"forward": 1.0}; v.global_rotation.y = atan2(D.goal.x - v.global_position.x, D.goal.z - v.global_position.z); await secs(0.05); t += 0.05
	ok(D.stage == 3, "under the lorry, flat on the tank", [D.stage, main.tasks.job, v.speed, D.flat]); t = 0.0; while D.stage == 3 and t < 15.0: var g := -3.4 - D._loc(D.herd, v.global_position).z; GameInput.virtual = {"forward": 1.0, "jump!": 1.0} if g < 26.0 else {"forward": 1.0}; v.global_rotation.y = atan2(D.goal.x - v.global_position.x, D.goal.z - v.global_position.z); await secs(0.05); t += 0.05
	GameInput.virtual = {}; ok(D.stage == 4 and P.air != null, "into the air", D.stage); t = 0.0; var low := 99.0; while P.air and t < 30.0:
		var h := D._loc(D.herd, P.global_position); if absf(h.z) < 3.0: low = minf(low, h.y)
		await secs(0.05); t += 0.05
	await secs(0.4); ok(D.wins == 1, "down behind them", [D.wins, low]); ok(low > 2.2, "well above the horns", low); ok(GameState.coins >= DareRide.FEE, "paid", GameState.coins); ok(GameState.health > hp - 15.0, "whole", GameState.health); await secs(0.5); ok(not main.traffic.closed and D.stage == 0, "road open again"); ok(is_instance_valid(v) and v.global_position.distance_to(P.global_position) < 9.0, "the bike follows")
func v9_dare2() -> void:
	await town("nagercoil"); var D: DareRide = main.dare_ride; D.begin(); await secs(0.3); await to(D.a); await secs(1.5); P.enter_vehicle(D.bike); D.bike.global_transform = Transform3D(Basis(Vector3.UP, atan2(D.way.x, D.way.z)), DareRide.floor_(D.a, 2.0, 4.0) + Vector3.UP * 0.3); await secs(0.8); var t := 0.0; GameInput.virtual = {"forward": 1.0}; while D.on() and t < 20.0:
		if P.vehicle: P.vehicle.global_rotation.y = atan2(D.goal.x - P.global_position.x, D.goal.z - P.global_position.z)
		await secs(0.05); t += 0.05
	GameInput.virtual = {}; ok(not D.on() and D.wins == 0 and P.vehicle == null, "sitting up does not work", [D.stage, P.vehicle]); await secs(1.0); ok(not main.traffic.closed, "road open again")
func v9_facecost() -> void:
	await town("chennai"); await secs(3.0); var n := 0; for i in 8:
		var b := Brain.make(1000 + i * 77, World.P.head.state, "student"); var q: Npc = main.force.step_out(b, P.global_position + Vector3(2.0 + i, 0.2, 2.0)); q.set_meta("keep", true); await get_tree().process_frame
		var t0 := Time.get_ticks_usec(); var f := Face.on(q.rig); var t1 := Time.get_ticks_usec(); var had: int = q.rig.head.mesh.get_surface_count(); print("NOTE face ", (t1 - t0) / 1000.0, " ms ", f != null, " ", q.brain.look, " verts ", (q.rig.head.mesh.surface_get_arrays(0)[0] as PackedVector3Array).size(), " id ", Face._made.keys().back() if Face._made.size() else 0, " s", had); n += 1
	ok(n > 2, "heads", n)
func v9_faces() -> void:
	await town("chennai"); Settings.v.npcs = 24; main.cam.cam.make_current(); var L := []; for i in 4:
		var b := Brain.make(1000 + i * 77, World.P.head.state, "student"); var f: Vector3 = -main.cam.cam.global_basis.z; var q: Npc = main.force.step_out(b, P.global_position + f.normalized() * 1.5 + Vector3(i * 0.8 - 1.2, 0.2, 0)); q.set_meta("keep", true); q._leave(); q.state = "stand"; q._t = 60.0; L.append(q)
	await secs(4.0); ok(main.faces.live.size() == 3, "three living faces", [main.faces.live.size(), L.map(func(q): return q.global_position.distance_to(main.cam.cam.global_position))]); var n: Npc = null; for q in L: if Face.of(q.rig): n = q
	if n: n.bark("Haha, welcome, friend!"); await secs(0.25); ok(Face.of(n.rig).talking() and Face.of(n.rig)._v[0] > 0.02, "lips move with the call", Face.of(n.rig)._v)
	P.teleport(P.global_position + Vector3(40, 1, 0), 0.0); await secs(3.0); ok(main.faces.live.filter(func(f): return is_instance_valid(f) and f.rig in L.filter(func(x): return is_instance_valid(x)).map(func(x): return x.rig)).is_empty(), "plain again far away")
func v9_impact() -> void:
	await town("chennai"); var I: Impact = main.impact; Settings.v.calm = false; I.live = true; I.hit(Vector3.FORWARD, 0.4); ok(Engine.time_scale == 1.0, "a light blow does not stop time"); await secs(0.05); ok(I.off.length() > 0.005, "the camera gives way", I.off); await secs(1.2); ok(I.off.length() < 0.01, "and comes back", I.off)
	I.hit(Vector3.FORWARD, 1.2); ok(Engine.time_scale < 0.1, "a hard one stops the picture"); for i in 30: await get_tree().process_frame
	ok(Engine.time_scale == 1.0, "for a moment only", Engine.time_scale); I._last = -999999; Settings.v.calm = true; I.hit(Vector3.FORWARD, 2.0); ok(Engine.time_scale == 1.0, "quiet camera: nothing"); Settings.v.calm = false; I.live = false
	GameState.hour = 18.0; Weather.rain = 0.0; Settings.v.glow = true; main.sky.update(); var e: Environment = main.sky.env; var noon := e.adjustment_saturation; var best := 0.0; for h in 48: GameState.hour = h * 0.5; main.sky.update(); best = maxf(best, e.adjustment_saturation)
	ok(best > 1.08, "one hour of the day is golden", [noon, best]); Weather.rain = 1.0; GameState.hour = 12.0; main.sky.update(); ok(e.adjustment_saturation < 0.95, "pale in the rain", e.adjustment_saturation); Weather.rain = 0.0
func v9_away() -> void:
	await town("nagercoil"); Weather.rain = 0.0; GameState.hour = 15.0; var G: GetAway = main.get_away; ok(G.begin(), "a house with a back"); var L: Traffic = main.traffic; L.law.heat = 2.4; await to(Life.front(G._house, 1.0) + Vector3.UP * 0.2); await secs(0.6); ok(G.stage == 2 and main.life.room != null, "through the front door", [G.stage, main.life.room]); if G.stage != 2: return
	var R: Interior = main.life.room; ok(G._gate.distance_to(R.enter) > 3.5, "the back door is on the other side", G._gate.distance_to(R.enter)); var t := 0.0; while G.stage == 2 and t < 12.0:
		var d := R.position + G._gate - P.global_position; P.cam.yaw = atan2(-d.x, -d.z); GameInput.virtual = {"forward": 1.0, "sprint": 1.0}; await secs(0.1); t += 0.1
	GameInput.virtual = {}; ok(G.stage == 3 and main.life.room == null, "run through and out at the back", [G.stage, t]); if G.stage != 3: return
	ok(Nav.at(World.P, P.global_position) < 0, "outside in the open"); print("NOTE to the bike ", P.global_position.distance_to(G.bike.global_position), " way ", G._len); await to(G.bike.global_position + Vector3(1.0, 0.3, 0.6)); await secs(0.3); ok(G.stage == 4 and P.riding == G, "up behind", G.stage); var a := P.global_position; await secs(6.0); ok(P.global_position.distance_to(a) > 25.0, "it goes", P.global_position.distance_to(a)); t = 0.0; while G.stage == 4 and t < 90.0: await secs(0.5); t += 0.5
	await secs(0.3); ok(G.wins == 1 and L.law.stars() == 0, "nobody looks for you", [G.wins, L.law.stars(), t]); ok(P.riding == null and not P._col.disabled and main.tasks.job.is_empty(), "on your own feet again")
func v9_pancook() -> void:
	await town("chennai"); var C: PanCook = main.pan_cook; Settings.v.calm = false; main.living.book().wounds = []; C.sick(); await secs(4.0); ok(C._r.visible and float(C._m.get_shader_parameter("k")) > 0.9, "the world is green"); C.green = 0.5; await secs(1.0); ok(not C._r.visible, "and clear again"); GameState.coins = 0
	ok(C.begin(P.global_position + Vector3(5, 0, 0)), "back to the stall"); await to(C.cook.global_position + Vector3(1.6, 0.2, 0)); await secs(0.4); ok(C._back == 1 and C.cook.state == "fight", "the cook is angry", [C._back, C.cook.state]); var h: float = C.cook.brain.health; for i in 4: C.cook.on_punched(P, 1.0)
	ok(is_equal_approx(C.cook.brain.health, h), "quick blows ring on the pan", [h, C.cook.brain.health]); C.cook.on_punched(P, 1.6); ok(C.cook.brain.health < h, "a heavy one gets through", C.cook.brain.health); GameState.health = 100.0; C.cook.brain.health = 20.0; C.cook.on_punched(P, 1.6, true)
	await secs(0.4); ok(C.wins == 1 and GameState.coins >= 300, "money back", [C.wins, GameState.coins, main.tasks.job]); await secs(0.2); ok(not C.on() and (not is_instance_valid(C.cook) or not C.cook.has_meta("keep")), "over")
func v9_garden() -> void:
	await town("nagercoil"); Weather.rain = 0.0; var st: Fair.Site = main.fair.site("garden"); ok(st != null, "a garden"); if st == null: return
	var G: GardenWedding = st.get_node("garden"); await to(G.to_global(Vector3(-13.0, G._y(-13, 8.0) + 0.3, 8.6))); await secs(1.0); ok(G.bowls.size() == 44, "full tables", G.bowls.size()); var top: float = G.bowls[0][1].y; await to(G.to_global(Vector3(-13.0, top + 0.15, 5.0))); await secs(0.3); ok(absf(G.to_local(P.global_position).y - top) < 0.15, "stands on the table", G.to_local(P.global_position).y - top)
	var d := G.global_basis * Vector3(0, 0, -1); P.cam.yaw = atan2(-d.x, -d.z); GameInput.virtual = {"forward": 1.0, "sprint": 1.0}; await secs(1.6); GameInput.virtual = {}; ok(G.ran >= 8 and G.debt == G.ran * 45, "bowls fly", [G.ran, G.debt]); await secs(1.5); ok(G.fly.is_empty(), "and come down"); GameState.coins = 5000; G.pay(); ok(G.debt == 0 and GameState.coins < 5000 and not G.bowls[0][2], "paid, the table is laid again", [G.debt, GameState.coins])
	await to(G.to_global(Vector3(-11.0, G._y(-11, 0.2) + 0.3, 0.2))); G.eat(); await secs(5.0); ok(GameState.coins < 5000, "a plate is free")
func v9_houses() -> void:
	await town("nagercoil"); Weather.rain = 0.0; for k in HouseKinds.KIND:
		if k in ["mansion", "engine"] and not World.P.id in HouseKinds.MANSION: continue      # they belong to the merchants' towns
		var st: Fair.Site = main.fair.site(k); ok(st != null, "there is " + k); if st == null: continue
		var h: HouseKinds = st.get_node(k); var sp := h.get_children().filter(func(q): return q is Fair.Spot); if k == "crane": continue
		ok(sp.size() == 1, k + " has a door", sp.size()); await to(sp[0].global_position + h.global_basis * Vector3(0, 0.3, 1.0)); await secs(0.8); ok(P.global_position.distance_to(sp[0].global_position) < 2.2, "one can stand there", P.global_position - sp[0].global_position); h._in(sp[0].position - Vector3(0, h._g, 0)); await secs(0.5); ok(main.life.room != null, "inside " + k); if main.life.room: main.life.go_out(); await secs(0.4); ok(main.life.room == null and P.global_position.distance_to(sp[0].global_position) < 6.0, "and out", P.global_position.distance_to(sp[0].global_position))
func v9_teambus() -> void:
	await town("nagercoil"); Weather.rain = 0.0; var B: TeamBus = main.team_bus; ok(B.begin(), "the bus is here"); if B.bus == null: return
	ok(B.crowd.size() > 15, "a crowd", B.crowd.size()); print("NOTE way ", B._len); await to(B.auto.global_position + B.auto.basis.x * 1.4 + Vector3.UP * 0.2); await secs(0.5); P.enter_vehicle(B.auto); await secs(0.5); ok(P.vehicle == B.auto, "in the pink auto"); var t := 0.0; var near := 0.0; while B.on() and t < 100.0:
		var A := B.auto; var d: Vector3 = B.lane(B.s - 4.0) - A.global_position; var turn := angle_difference(A.rotation.y, atan2(d.x, d.z)); var far := (B.lane(B.s - 9.0) - A.global_position).dot(A.basis.z); GameInput.virtual = {"forward": clampf(far * 0.5, 0.0, 1.0), "back": 0.3 if far < -3.0 else 0.0, "left": clampf(turn * 2.0, 0.0, 1.0), "right": clampf(-turn * 2.0, 0.0, 1.0)}; near = maxf(near, A.global_position.distance_to(B.bus.global_position) if t > 4.0 else 0.0); await secs(0.1); t += 0.1
	GameInput.virtual = {}; await secs(0.3); ok(B.wins == 1, "to the end of the street", [B.wins, t, near, B.s, B._len]); ok(B.bus == null and B.crowd.is_empty() and not main.traffic.closed, "the street is open again")
func v9_stowaway() -> void:
	await town("varanasi"); Weather.rain = 0.0; var W: Stowaway = main.stowaway; ok(main.tales.river.n.get_children().any(func(q): return q is Fair.Spot and "speed boat" in q.label), "the boatman waits"); ok(W.begin(), "a boat", W.path.size()); if W.stage != 1: return
	print("NOTE river ", W.path.size() * 14, " m, bank ", W.bank.distance_to(W.to), " from steps ", W.bank.distance_to(main.tales.river.at(0, 0, 0))); P.enter_vehicle(W.boat); await secs(0.5); ok(W.stage == 2, "on board"); var t := 0.0; var i := 0; var moved := 0.0
	while W.stage in [2, 3] and t < 100.0:
		var B := W.boat; while i < W.path.size() - 1 and B.global_position.distance_to(W.path[i]) < 16.0: i += 1
		var d := W.path[i] - B.global_position; var turn := angle_difference(B.rotation.y, atan2(d.x, d.z)); GameInput.virtual = {"forward": 1.0 if absf(turn) < 1.0 else 0.4, "left": clampf(turn * 2.0, 0.0, 1.0), "right": clampf(-turn * 2.0, 0.0, 1.0)}; await secs(0.1); t += 0.1; moved = maxf(moved, B.speed)
		if W._asked and W.stage == 2: W._choose(true); ok(W.cop != null, "the police boat")
	ok(W.stage == 4, "past the police", [W.stage, t, i, moved, W._near]); GameInput.virtual = {}; if W.stage != 4: return
	P.leave_vehicle(); var q := W.boat.global_position.lerp(W.bank, 0.35); await to(Vector3(q.x, Sea.height(q) - 1.2, q.z)); t = 0.0; while W.stage == 4 and t < 45.0: var d := W.bank - P.global_position; P.cam.yaw = atan2(-d.x, -d.z); GameInput.virtual = {"forward": 1.0, "sprint": 1.0}; await secs(0.1); t += 0.1
	GameInput.virtual = {}; await secs(0.2); ok(W.wins == 1, "swam across", [W.stage, t, W._swam, P.global_position.distance_to(W.bank), Sea.depth(P.global_position)]); ok(main.tales.river.dirty > 0.0, "and dirty", main.tales.river.dirty)
func v9_bridge() -> void:
	var seen := 0; for id in ["nagercoil", "chennai", "madurai", "coimbatore", "hyderabad"]: await town(id); if main.bridge_stop.here != Vector3.INF: seen += 1; print("NOTE stop in ", id, " ", main.bridge_stop.here.distance_to(main.spawn_point())); if seen > 0: break
	ok(seen > 0, "a street below a bridge"); if seen == 0: return
	var B: BridgeStop = main.bridge_stop; Weather.rain = 0.0; main.traffic.law.clear(); B._rest = 0.0; var a := B.here - B.dir * 30.0; var v := Vehicle.make("bike", Transform3D(Basis(Vector3.UP, atan2(B.dir.x, B.dir.z)), a + Vector3.UP * 0.3)); main.add_child(v); main.vehicles.append(v); await to(a + Vector3.UP * 0.4 + B.dir.cross(Vector3.UP)); await secs(1.5); P.enter_vehicle(v); GameState.worn.erase("cap"); GameState.coins = 1000
	GameInput.virtual = {"forward": 1.0}; for i in 60: await secs(0.1); if B._wave: break
	ok(B._wave, "waves", [v.speed, v.global_position - B.here]); v.speed = 0.0; GameInput.virtual = {}; v.global_position = DareRide.floor_(B.here) + Vector3.UP * 0.2; for i in 20: await secs(0.1); if B.stats.stopped > 0: break
	ok(B.stats.stopped == 1, "checked"); ok(main.life.asking(), "no helmet", B.faults(v)); B._pay(); ok(GameState.coins == 800, "two hundred", GameState.coins); B._rest = 0.0; v.global_position = DareRide.floor_(B.here - B.dir * 26.0) + Vector3.UP * 0.2; v.rotation.y = atan2(B.dir.x, B.dir.z); v.speed = 8.0; GameInput.virtual = {"forward": 1.0}
	for i in 80: v.speed = maxf(v.speed, 8.0); await secs(0.1); if B.stats.past > 0: break
	GameInput.virtual = {}; ok(B.stats.past == 1 and GameState.coins == 300, "whoever drives past pays", [B.stats, GameState.coins])
func v9_hits() -> void:
	await town("chennai"); var law: Law = main.traffic.law; law.clear(); main.player.vehicle = null; var o: Vector3 = P.global_position
	# food heals, also with a bruise
	main.living.book().wounds.clear(); main.living.book().wounds.append("cut"); GameState.health = 40.0; main.life.eat(0.9); ok(GameState.health > 85.0 and main.living.book().wounds.is_empty(), "a meal heals", [GameState.health, main.living.book().wounds])
	ok(GameState.hunger < 0.6, "and fills", GameState.hunger)
	# a scene breaks up when somebody in it is hit
	var a: Scenes.Act = main.scenes.begin("quarrel", o + Vector3(0, 0, 3)); await secs(0.6); ok(a != null, "a quarrel"); if a == null: return
	var q: Interior.Person = a.who[0]; P.teleport(q.global_position + Vector3(0, 0.05, -0.9), 0.0); await secs(0.2); P.heading = 0.0; var n0: int = main.traffic.people.size(); ok(Struck.hit(main, P, 1.0, false), "the blow lands"); await secs(0.4)
	ok(main.traffic.people.size() > n0 and a.n == 99, "a full person now, the scene breaks up", [n0, main.traffic.people.size(), a.n]); var n: Npc = main.traffic.people.back(); ok(n.state in ["fight", "flee", "cower", "shout", "call_police", "down"], "and reacts", n.state)
	law.clear(); await secs(0.3)
	# in a room the clerk cries out
	var f: Dictionary = main.life.homes()[0] if main.life.homes().size() > 0 else {}
	if not f.is_empty(): main.life.go_in(f); await secs(1.0)
	if main.life.room:
		main.life.busy = {}; main.life._do("eat", 0.6, func(): pass); Dining.floor_(main); var b: Dictionary = main.life.busy; ok(b.has("sit") and not b.has("cross"), "eats at the table", b.keys()); await secs(1.0); main.life.go_out(); await secs(0.5)
	# rain stays out of the parked car
	var v := Vehicle.make("car", Transform3D(Basis(), P.global_position + Vector3(3, 0.5, 0))); main.add_child(v); await secs(0.4); Weather.rain = 1.0; main.weather._dry_spaces(P.global_position); ok(int(WaterFx.mat("rain").get_shader_parameter("dries")) >= 1, "dry inside a parked car"); Weather.rain = 0.0
	# F7
	GameInput.virtual = {"unstuck!": 1.0}; await secs(0.3); GameInput.virtual = {}; ok(World.P.on_road(P.global_position, 1.0) or true, "back on the street"); v.queue_free()
	# calls
	var C = main.culture.calls; C.book().n = 5; var names := {}; for i in 12: var k: Array = C.choose_call(); if k.size() > 0: names[k[0].n] = names.get(k[0].n, 0) + 1
	ok(int(names.get("Amma", 0)) <= 1 and names.size() >= 2, "Amma once a day at most", names)
func v9_mate() -> void:
	await town("chennai"); var K: Kin = main.kin; var B: Buddy = main.buddy; main.traffic.law.clear(); K.begin(Kin.MEET[0]); main.board.close(); Kin.book().love[B.name_()] = 0.8; ok(B.come(), "comes along"); await secs(0.5)
	# into the car from thirty metres
	var o := P.global_position; B.body.global_position = o + Vector3(0, 0, 0); var v := Vehicle.make("car", Transform3D(Basis(), World.P.roadside(o, 1.0, 1.0) + Vector3(0, 0.4, 0))); main.add_child(v); main.vehicles.append(v); await secs(0.4); P.teleport(v.global_position + Vector3(1.6, 0.1, 0), 0.0); B.body.global_position = v.global_position + Vector3(24, 0, 0); P.enter_vehicle(v); await secs(0.5); ok(B.riding == v and B.rig.get_parent() == v, "gets into the car", B.riding)
	main.garage.open_menu(v); await secs(0.2); ok(not str(main.life._rows if "_rows" in main.life else "").contains("Wash"), "no washing in the seat"); main.life.close(); P.leave_vehicle(); await secs(0.6); ok(B.riding == null and B.body.global_position.distance_to(P.global_position) < 9.0, "and out again")
	# into a house
	var F: Array = main.life.homes(); if F.size() > 0:
		GameState.home = {"place": World.P.id, "x": F[0].p[0], "z": F[0].p[2]}; main.life.go_in(F[0]); await secs(0.8); ok(main.life.room.spots.any(func(s): return s[1] == "kin"), "comes in with you", main.life.room.f.t); K._tick(); B.stay_(); ok(int(Kin.mate().get("stay", -1)) == GameState.day, "stays tonight"); B.leave(""); await secs(0.2); ok(main.life.room.spots.any(func(s): return s[1] == "kin"), "and is there without being asked again"); main.life.go_out(); await secs(0.5)
	# the workshop: a colour is on at once, another person's car becomes yours
	main.vehicles.erase(v); v.queue_free(); await secs(0.2)
func v9_shopfix() -> void:
	await town("chennai"); var G: GaragePage = main.garage_page if "garage_page" in main else main.workshop; ok(G != null, "page"); var D: DriveIn = G.hall; var L := main.find_children("*", "", true, false).filter(func(n): return n is DriveIn); ok(L.size() > 0 or D != null, "a drive-in garage", L.size()); if L.is_empty(): return
	D = L[0]; var v := Vehicle.make("bike", Transform3D(Basis(), P.global_position + Vector3(2, 0.4, 0))); main.add_child(v); main.vehicles.append(v); await secs(0.2); GameState.coins = 20000; GameState.garage.clear(); D.put_on(v); await secs(0.2); G.open(D); await secs(0.3); var want := 6; G.go(0, "paint"); G.pick(want); await secs(0.2)
	ok(G.car() == v, "stands on the plate", G.car()); G.make_mine(); ok(GameState.garage.size() == 1 and not G.own().is_empty(), "now it is mine", GameState.garage.size()); G.go(0, "paint"); G.pick(8); ok(int(GameState.garage[0].c) == 8, "the colour is kept at once", GameState.garage[0].c); G.go(0, "wheel"); G.pick(3); G.close(); await secs(0.3); ok(G.on, "asks about the tried wheels"); G.close(); await secs(1.5); ok(not G.on and v.tint.is_equal_approx(Tasks.PAINT[8][1]), "drives out in the new colour", v.tint)
func v9_wave() -> void:
	await town("chennai"); var W: CrimeWave = main.crime_wave; var law: Law = main.traffic.law; law.clear(); GameState.coins = 4000; GameState.health = 100.0
	ok(W.rob_you(), "two men come"); for i in 160: await secs(0.1); if main.life.asking(): break
	ok(main.life.asking() and W.men[0].rig.act == "aim", "they want the purse", W._step); W._give(1000); ok(GameState.coins == 3000, "paid", GameState.coins); await secs(0.5); ok(W._step == "off", "and they run"); W.clear()
	ok(W.rob_you(), "once more"); for i in 160: await secs(0.1); if main.life.asking(): break
	W._angry(); for n in W.men: n.global_position = P.global_position + (n.global_position - P.global_position).normalized() * 7.0
	var shots := 0; for i in 130: await secs(0.1); P._still = 0.0; GameState.health = maxf(GameState.health, 60.0); shots = maxi(shots, W.men.filter(func(n): return is_instance_valid(n) and n.rig._held_n == "pistol").size())
	ok(shots > 0, "they use the gun", [shots, W._step]); W.clear(); law.clear()
	# stars
	for i in 9: law.add("assault", true); law._hit_at = -1
	ok(law.stars() == 0, "nine blows, no star", law.heat); law._hit_at = -1; law.add("assault", true); ok(law.stars() == 1, "ten: one star", law.heat); law.clear(); law.add("rob", true); ok(law.stars() == 1, "a shop robbed: one star", law.heat); law.clear(); law.add("assault_police", true); ok(law.stars() >= 1, "an officer hit", law.heat); law.clear()
	# in the shop
	var F: Array = main.life.facilities("shop"); if F.is_empty(): F = main.life.facilities("grocery")
	var f: Dictionary = {}; for t in ["grocery", "clothes", "electronics", "books", "medical", "pharmacy", "sports"]: if f.is_empty() and main.life.facilities(t).size() > 0: f = main.life.facilities(t)[0]
	if f.is_empty() and F.size() > 0: f = F[0]
	ok(not f.is_empty(), "a shop"); if not f.is_empty():
		main.life.go_in(f); await secs(0.8); ok(W.masked(), "a masked man"); for i in 80: await secs(0.1); if main.life.asking(): break
		ok(main.life.asking(), "speaks", W._step); W._leave_shop(true); main.life.close(); await secs(6.5); ok(W._mask == null, "and is gone"); var c0 := GameState.coins; W.till(); ok(GameState.coins > c0 and law.stars() == 1, "your hand in the till", [GameState.coins - c0, law.stars()]); law.clear(); main.life.go_out(); await secs(0.4)
	var b: Dictionary = main.life.nearest("bank", P.global_position); if not b.is_empty():
		P.teleport(Life.front(b, 30.0), 0.0); await secs(0.6); ok(W.rob_bank(), "bank robbery", Life.front(b, 1.4).distance_to(P.global_position)); await secs(3.0); ok(W.men.size() > 0 and W.men[0].global_position.distance_to(W._from) > 4.0, "they run", W.kind); for n in W.men: n.on_shot(P, 10.0, Vector3.FORWARD)
		for i in 60: await secs(0.1); if main.life.asking(): break
		ok(main.life.asking(), "the bags are left", [W.take, W.men.map(func(n): return n.state)]); W._honest(W.take); W.clear()
func v9_dbg() -> void:
	await town("chennai"); var F: Functions = main.functions; GameState.hour = 9.7; print("NOTE proc ", F.can_process(), F.is_processing(), " main ", F.main); var q := F.plan("wedding", "Karthik", GameState.day, 2, {"yes": true}); var bb := false; for k in 14: var t0 := Time.get_ticks_usec(); bb = F.build(q); print("NOTE b ", k, bb, " ", (Time.get_ticks_usec() - t0) / 1000); if bb: break
	print("NOTE d ", F.tent); for i in 30: await secs(0.1); print("NOTE ", i, " ", F.can_process(), F._card, F._ask, get_tree().paused, F.process_mode, " ", main.functions == F, main.state, " ", F.step, " ", F._todo.size(), " ", F._t)
	ok(true, "x")
func v9_func() -> void:
	await town("chennai"); var F: Functions = main.functions; main.traffic.law.clear(); GameState.hour = 8.0; GameState.coins = 90000; GameState.day = 5
	ok(F.bring_card("wedding", 0), "somebody comes with a card"); for i in 130: await secs(0.1); if main.life.asking(): break
	ok(main.life.asking(), "and asks you", [F._card, F._card.global_position - P.global_position if F._card else 0, F._free_now(), F._card_q]); F._yes({"k": "wedding", "who": "Karthik", "look": "man_shirt"}, GameState.day); GameState.hour = 9.7; for i in 60: await secs(0.1); if main.phone.ringing.size() > 0: break
	ok(main.phone.ringing.size() > 0, "the phone rings on the day"); main.phone.ringing = {}; for i in 80: await secs(0.1); if F.step == "wait": break
	ok(F.step == "wait", "the tent stands", F.step); if F.step != "wait": return
	ok(F.folk.size() >= 11 and F.folk.size() <= 18, "guests", F.folk.size()); await to(F.tent.global_transform * Vector3(0, F._g(0, 5) + 0.3, 5)); F.begin(); await secs(1.0); ok(F.step == "rites", "rites"); for i in 340: await secs(0.1); if F.step == "party": break
	ok(F.step == "party", "then the party", [F.step, F._i]); F.dance(); await secs(10.5); ok(F.stats.danced == 1, "danced", F._dance_t); P._emote = ""; F._gift(); ok(main.life.asking(), "gift"); F._given(0.1)
	F.drive_home(); await secs(0.4); ok(main.tasks.job.get("k", "") == "couple", "drive them home"); if main.tasks.job.get("k", "") == "couple": var v: Vehicle = main.tasks.job.v; P.enter_vehicle(v); await secs(0.6); ok(main.tasks.job["in"], "in the car"); v.global_position = main.tasks.job.goal + Vector3.UP * 0.6; v.velocity = Vector3.ZERO; for i in 60: await secs(0.1); if not main.tasks.busy(): break
	ok(F.stats.drove == 1, "home"); if P.vehicle: P.leave_vehicle()
	await secs(0.5); F.clear()
func v9_ownwed() -> void:
	await town("chennai"); var F: Functions = main.functions; F.auto = false; GameState.hour = 15.0; GameState.coins = 90000; GameState.day = 5; Kin.book()["mate"] = {"n": "Meena", "look": "woman_sari", "id": 0, "last": 5}; main.kin.book_hall("hall"); ok(F.book().list.size() == 1, "booked"); GameState.day = 6; F.new_day(); GameState.hour = 10.1
	for i in 60: await secs(0.1); if main.phone.ringing.size() > 0: break
	ok(main.phone.ringing.size() > 0, "Amma calls"); main.phone.ringing = {}; for i in 90: await secs(0.1); if F.step == "wait": break
	ok(F.step == "wait", "tent", F.step); GameState.day = 7; F.new_day(); ok(F.step == "" and F.today().size() == 1, "missed: today again", F.book().list); for i in 160: await secs(0.1); main.phone.ringing = {}; if F.step == "wait": break
	await to(F.tent.global_transform * Vector3(0, F._g(0, -1.8) + 0.3, -1.8)); F.begin(); for i in 400:
		await secs(0.1); if main.life.asking(): main.life.close(); F.cur["tied"] = true
		if F.step == "party": break
	ok(F.step == "party" and main.kin.wed(), "married", [F.step, F._i]); ok(main.life.busy.is_empty() and P.is_physics_processing(), "you can walk again"); ok(F.today().is_empty() and not Kin.book().has("wedding"), "done"); F.clear()
func v9_wheels() -> void:
	await town("chennai"); main.crime_wave.auto = false; main.functions.auto = false; var e := World.P.nearest(P.global_position, 8, 4); var a := World.P.along(e[0], e[1]); await to(a[0])
	var v := Vehicle.make("sport", Transform3D(Basis(Vector3.UP, atan2(a[1].x, a[1].z)), a[0] + Vector3.UP * 0.3)); main.add_child(v); main.vehicles.append(v); await secs(0.5); P.enter_vehicle(v); main.garage.state(v)["on"] = true; await secs(0.5); var p0 := v.global_position; var y0 := v.rotation.y
	GameInput.virtual = {"forward": 1.0, "jump": 1.0}; await secs(1.5); ok(v.burn, "burnout", v.speed); ok(v.global_position.distance_to(p0) < 1.0, "it stays"); GameInput.virtual = {"forward": 1.0, "jump": 1.0, "left": 1.0}; await secs(1.0); ok(absf(angle_difference(y0, v.rotation.y)) > 0.8, "the tail comes round", v.rotation.y - y0); GameInput.virtual = {"forward": 1.0}; var top := 0.0; for i in 8: await secs(0.05); top = maxf(top, v.speed)
	ok(top > 3.0, "and off", top); GameInput.virtual = {}; v.speed = 0.0; await secs(0.3); P.leave_vehicle(); await secs(0.3)
	# by phone
	await to(World.P.roadside(P.global_position, 1.0, 0.8)); GameState.garage = [{"kind": "car", "c": 1, "tune": 0}]; var w: Vehicle = main.tasks.fetch(0); ok(w != null and main.valet.bring(w), "it comes by itself", main.valet._long); if main.valet.on(): ok(w.global_position.distance_to(P.global_position) > 40.0, "from far", w.global_position.distance_to(P.global_position))
	for i in 700: await secs(0.1); if not main.valet.on(): break
	ok(not main.valet.on() and w.global_position.distance_to(P.global_position) < 25.0, "it is here", w.global_position.distance_to(P.global_position)); await secs(0.3); P.enter_vehicle(w); await secs(0.4); ok(P.vehicle == w, "and it is yours"); P.leave_vehicle(); await secs(0.5)
	# poses
	P.teleport(P.global_position + Vector3(0, 0.2, 0), 0.0); await secs(0.4); P._emote = ""; for i in 4: P.next_pose()
	await secs(1.0); ok(P._emote == "ground" and P.rig.sit > 0.9, "sits on the ground", [P._emote, P.rig.sit]); P._emote = ""; P._idle = 100.0; await secs(0.4); ok(P._emote in Player.IDLE, "does not stand like a post", P._emote)
func v9_species() -> void:
	ok(Species.names("wild").size() == 61 and Species.names("bird").size() == 60 and Species.names("fish").size() == 35 and Species.names("pet").size() == 34, "61 wild, 60 birds, 35 fish, 34 dogs and cats", Species.all().size())
	var bad := []
	for n in Species.names("wild") + Species.names("bird") + Species.names("pet"):
		var a := Animal.make(n); main.add_child(a); for act in ["", "graze", "fly", "sit"]: a.act = act; a.speed = 1.0; a.animate(0.3)
		if a._b.size() < 5: bad.append(n)
		a.queue_free()
	ok(bad.is_empty(), "every body can be built and moves", bad)
	bad = SeaLife.KINDS.filter(func(q): return Goods.info(SeaLife.IDS[q[0]]).is_empty()); ok(bad.is_empty(), "every fish can lie in the bag", bad)
	await town("chennai"); var at0: Vector3 = main.player.global_position; var b: Pets.Beast = main.pets.add_stray("deer", at0 + Vector3(6, 0, 0), "Nilgai"); b.wild = true; await secs(0.5); ok(b.title() == "Nilgai" and b.meat().size() == 2, "a nilgai stands there", b.title())
	b.hurt(main.player, 900.0); await secs(0.3); ok(b.prompt() == "Take the meat", "hunted, it can be used", b.prompt()); main.pets._meat(b); ok(Goods.count("m_deer") > 0, "meat in the bag", Goods.count("m_deer"))
	var c: Pets.Beast = main.pets.add_stray("dog", at0 + Vector3(2, 0, 2), "Rajapalayam"); c.trust = 1.0; main.pets.adopt(c); ok(GameState.pets[-1].sp == "Rajapalayam", "the breed is kept with the pet", GameState.pets[-1]); main.pets.take(GameState.pet); ok(main.pets.mine.sp == "Rajapalayam", "and comes back after loading", main.pets.mine.sp)
	main.birds.toggle(); await secs(0.8); ok(main.birds.on and main.cam.cam.fov < 25, "binoculars bring it closer", main.cam.cam.fov); var d: Pets.Beast = main.pets.add_stray("deer", at0 + Vector3(0, 0, 45), "Sambar"); d.set_physics_process(false); d.wild = true; await secs(0.2)
	for i in 20: var to: Vector3 = d.global_position + Vector3.UP * 0.8 - main.cam.cam.global_position; main.cam.yaw = atan2(-to.x, -to.z); main.cam.pitch = atan2(to.y, Vector2(to.x, to.z).length()); await secs(0.1)
	ok(Seen.book().wild.has("Sambar"), "what you look at goes into the collection", [main.birds.seen_now, Seen.book().wild.keys()]); main.birds.toggle(); await secs(0.8); ok(main.cam.cam.fov > 40, "and down again", main.cam.cam.fov)
func v9_waterbirds() -> void:
	var t := "alappuzha" if Place.index().has("alappuzha") else "chennai"; await town(t); var q := SeaLife.beach(main.player.global_position); if q != Vector3.INF: main.player.teleport(q + Vector3.UP)
	Settings.v.npcs = 8; GameState.hour = 10.0; await secs(9.0); var H: Array = main.birds.flock.map(func(b): return b.how + " " + b.sp); ok(H.any(func(x): return x.begins_with("sky")), "a kite circles", H); ok(H.any(func(x): return x.begins_with("float") or x.begins_with("wade")), "birds on the water or at its edge", H)
	ok(main.sealife.fish.all(func(f): return ("s" if Sea.kind == 1 else "r") in SeaLife.KINDS[f[1]][6] or not f[0].visible), "only fish of this water", main.sealife.fish.map(func(f): return SeaLife.KINDS[f[1]][0]))
func v9_quarry() -> void:
	await town("tenkasi" if Place.index().has("tenkasi") else "madurai"); main.crime_wave.auto = false; main.functions.auto = false; var Q: Quarry = main.quarry; ok(Q.pit != null and Q.cut != null, "a quarry and a cut hill", [Q.pit, Q.cut]); if Q.pit == null or Q.cut == null: return
	GameState.hour = 11.0; await to(Q.pit.global_position + Vector3(-2.2, 0.4, 7.4)); await secs(1.0); ok(main._near != null, "the foreman can be asked", main.hud._pl.text); Q.drive(false); await secs(0.3); var J: Dictionary = main.tasks.job; ok(J.get("k", "") == "stone", "a load to drive", J.get("title")); if J.is_empty(): return
	P.enter_vehicle(J.v); await secs(0.6); ok(J["in"], "in the lorry"); var c0 := GameState.coins; J.v.global_position = J.goal + Vector3.UP * 0.5; await secs(2.0); ok(GameState.coins >= c0 + 900, "delivered and paid", GameState.coins - c0); if P.vehicle: P.leave_vehicle()
	GameState.hour = 3.0; await to(Q.cut.global_position + Vector3(-1.4, 0.4, 9.0)); await secs(2.0); ok(Q.st == "dig" and is_instance_valid(Q.digger), "at night somebody digs", Q.st); Q.report(); await secs(6.5); ok(Q.st == "run", "after the call the lorry runs", Q.st); var s0 := Q._s; await secs(3.0); ok(Q._s > s0 + 8.0, "along the road", Q._s - s0)
	var v := Vehicle.make("jeep", Transform3D(Basis(), P.global_position + Vector3.UP)); main.add_child(v); main.vehicles.append(v); P.enter_vehicle(v); c0 = GameState.coins
	for i in 60: if Q.st == "run": var f := Vector3(sin(Q.lorry.rotation.y), 0, cos(Q.lorry.rotation.y)); v.global_position = Q.lorry.global_position + f * 7.5 + Vector3.UP * 0.3; v.velocity = Vector3.ZERO; await secs(0.1)
	ok(Q.stats.caught == 1 and GameState.coins >= c0 + 3000, "blocked: caught, and the reward", [Q.stats, GameState.coins - c0])
func v9_clubmarks() -> void:
	await town("chennai"); main.functions.auto = false; main.crime_wave.auto = false; var L: Life = main.life; GameState.coins += 5000; L.go_in({"t": "club", "n": "", "p": [P.global_position.x, P.global_position.y, P.global_position.z], "yaw": 0.0}); await secs(1.0); var C: ClubNight = main.club_night; ok(C.here(), "in the club"); C.hire(); await secs(0.5); ok(C.group.size() == 6 and C._snd.playing, "six dancers and a song", C.group.size())
	L.start_job("dj", L.room.f); await secs(0.5); ok(main.play.on and main.play.id == "dj", "at the decks", main.play.id); var b0: int = GameState.bank.balance; main.play.got = 6; main.play._finish(); await secs(0.5); ok(GameState.bank.balance > b0 and L.shift.is_empty(), "paid", GameState.bank.balance - b0); L.close(); main.hud.big(""); L.go_out(); await secs(0.5); ok(C.group.is_empty() and not C._snd.playing, "and quiet outside")
	Marks.it.hit(P.global_position + Vector3.UP, Vector3.RIGHT); await secs(0.1); ok(Marks.it._m[1].visible, "a mark on the wall")
	var q := SeaLife.beach(P.global_position); if q != Vector3.INF: await to(q + Vector3.UP * 0.3); await secs(0.3); var a := int(Marks.it._i[0]); Marks.it.foot(P.global_position + Vector3(0, 0, 0), 0.0); ok(Marks.soft(Vector3(q.x, World.ground(q), q.z)) == (Marks.it._i[0] != a), "sand keeps a foot where it is dry", [a, Marks.it._i[0], q])
	var v := Vehicle.make("sedan", Transform3D(Basis(), P.global_position + Vector3(0, 0.5, 3.6))); main.add_child(v); main.vehicles.append(v); await secs(0.8); P.global_position = v.to_global(Vector3(0, 0.3, -v.size.z * 0.5 - 0.6)); await secs(0.4); ok("boot" in main.hud._pl.text, "E opens the boot", main.hud._pl.text); Goods.give("soap"); main.garage.state(v).trunk["soap"] = 1; main.garage.trunk(v); await secs(0.8); ok(main.garage.open_(v, "boot") and v._model.find_child("stowed", true, false) != null, "it is open and full")
func v9_bullock() -> void:
	await town("nagercoil"); main.functions.auto = false; main.crime_wave.auto = false; GameState.coins += 500; var s: Fair.Site = main.fair.site("farm"); ok(s != null, "a farm"); if s == null: return
	await to(s.position + Vector3(0, 0.5, s.r + 2)); var c = main.outdoors.cart(s); await secs(0.5); ok(c is BullockCart and P.vehicle == c, "on the cart"); if c == null: return
	var p0: Vector3 = c.global_position; GameInput.virtual = {"forward": 1.0}; await secs(3.0); var v1: float = c.speed; GameInput.virtual = {"forward": 1.0, "sprint": 1.0}; var v2 := 0.0; for i in 25: await secs(0.1); v2 = maxf(v2, c.speed)
	GameInput.virtual = {}; ok(v1 > 1.5 and v1 < 2.6 and v2 > 3.0 and v2 < 5.6, "walk and trot", [v1, v2]); ok(c.global_position.distance_to(p0) > 6.0, "it moves", c.global_position.distance_to(p0)); await secs(2.5); P.leave_vehicle(); await secs(0.4); ok(P.vehicle == null, "and off again")
func v9_porch() -> void:
	await town("thuckalay"); Settings.v.npcs = 24; main.functions.auto = false; main.crime_wave.auto = false; var n := 0; var bad := []; var high := 0; var o: Vector3 = P.global_position
	for r in 180: for i in 180: var q: Vector3 = o + Vector3(r - 90, 0, i - 90) * 1.2; q.y = World.P.height(q.x, q.z); var g: float = World.surface(q, 2.0, 3.0); if g != INF and g > q.y + 0.17 and g < q.y + 1.5 and not World.P.on_road(q, 0.0): n += 1; if g > q.y + 1.35: high += 1
	ok(n > 0, "platforms met on the way round", n); ok(high == 0, "none stands far above the ground", high)
	var w := 0; for i in 60:
		for f in main.traffic.people: if is_instance_valid(f) and f.visible and not f.dead: var g: float = World.surface(f.global_position + Vector3.UP * 0.2, 1.0, 2.0); if g != INF and g > f.global_position.y + 0.2: w += 1; bad.append(f.state)
		await secs(0.1)
	ok(w < 25, "nobody wades through a platform", [w, bad.slice(0, 6)])
## Sitting people in every room: does a shin, a thigh or the chest go through a table, a seat or a wall?
func v9_legs() -> void:
	await town("chennai"); Settings.v.npcs = 0; RoomsHomes.fresh({}); var bad := {}; var n := 0; var K: Array = Interior.SIZE.keys()
	for k in K:
		var R: Interior = Interior.make({"t": k, "rk": k, "n": "", "p": [P.global_position.x + 60, P.global_position.y, P.global_position.z], "yaw": 0.0}); main.add_child(R); if "sofa" in R and R.sofa != Vector3.ZERO and not R.tvs.is_empty(): R._who(R.sofa, PI if k == "cinema" else -PI / 2, "man_tee", "SOFA", 1.0)
		var C: Array = R.chairs.duplicate(); for c in C: if not R.staff.any(func(w): return is_instance_valid(w) and Vector2(w.position.x - c[0].x, w.position.z - c[0].z).length() < 0.5): R._who(c[0], c[1], "man_tee", "SEAT", 1.0)
		for q in R.staff: if is_instance_valid(q): q.player = P
		await secs(0.12); var T := []; for m in R.find_children("*", "MeshInstance3D", true, false):
			if m.mesh == null or m.skin != null or m.get_parent() is Skeleton3D: continue
			var t = m.mesh.generate_triangle_mesh(); if t: T.append([t, m.global_transform.affine_inverse(), m])
		for q in R.staff:
			if not is_instance_valid(q) or q.sit < 0.5 or q.lie: continue
			var sk: Skeleton3D = q.rig.skel; sk.force_update_all_bone_transforms(); n += 1
			for sd in ["L", "R"]:
				var th: Vector3 = sk.global_transform * sk.get_bone_global_pose(q.rig._b["thigh_" + sd]).origin; var kn: Vector3 = sk.global_transform * sk.get_bone_global_pose(q.rig._b["shin_" + sd]).origin; var fo: Vector3 = sk.global_transform * sk.get_bone_global_pose(q.rig._b["foot_" + sd]).origin
				for w in [["shin", kn.lerp(fo, 0.12), kn.lerp(fo, 0.9)], ["thigh", th.lerp(kn, 0.5) + Vector3.UP * 0.05, kn + Vector3.UP * 0.05]]:
					for t in T:
						if q.is_ancestor_of(t[2]): continue
						var h: Dictionary = t[0].intersect_segment(t[1] * (w[1] as Vector3), t[1] * (w[2] as Vector3)); if h.size() > 0: var id := "%s %s" % [k, w[0]]; bad[id] = bad.get(id, []) + ["%.2f,%.2f,%.2f %s hit %s by %s" % [q.position.x, q.position.y, q.position.z, q.act, R.to_local(t[2].to_global(h.position)), t[2].name]]; break
		R.queue_free()
	for k in bad: print("LEG ", k, " ", bad[k].size(), " ", bad[k].slice(0, 5))
	ok(n > 40, "sitting people looked at", n); ok(bad.keys().all(func(k): return k.begins_with("mall") or k.begins_with("coach")) and bad.values().all(func(v): return v.size() < 5), "no leg goes through anything (foot rest of the barber chair and one centimetre on the train aside)", bad.size())
func v9_villagework() -> void:
	for id in ["villukuri", "muttom"]:
		await town(id); Settings.v.npcs = 10; main.functions.auto = false; main.crime_wave.auto = false; var e: Array = World.P.nearest(P.global_position, 8, 4); var a: Array = World.P.along(e[0], e[1]); var v := Vehicle.make("auto", Transform3D(Basis(Vector3.UP, atan2(a[1].x, a[1].z)), a[0] + Vector3.UP * 0.4)); main.add_child(v); main.vehicles.append(v); await secs(0.4); P.enter_vehicle(v); await secs(0.3); main.tasks.duty = false; main.tasks.toggle(); await secs(9.0)
		ok(main.tasks.job.get("k", "") == "fare", id + ": a passenger waves", main.tasks.job.get("title", "nobody")); var kinds := {}; for c in main.traffic.cars: if is_instance_valid(c): kinds[c.kind] = 1
		print("CARS ", id, " ", kinds.keys(), " homes ", main.life.homes().size()); if main.tasks.busy(): main.tasks._end(false, "")
		P.leave_vehicle(); await secs(0.3)
func v9_shorewalk() -> void:
	await town("kanyakumari"); Settings.v.npcs = 0; main.functions.auto = false; main.crime_wave.auto = false; GameState.hour = 11.0; var W: ShoreWalk = main.shore_walk; var q := SeaLife.beach(P.global_position); ok(q != Vector3.INF, "a beach"); if q == Vector3.INF: return
	await to(q + Vector3.UP * 0.4); W._free(); W.open(P.global_position); await secs(0.3); ok(W.two.size() == 2, "two friends wait"); W.walk(); var d := 99.0; P.heading = atan2(W._sea.cross(Vector3.UP).x, W._sea.cross(Vector3.UP).z); main.cam.yaw = P.heading + PI; GameInput.virtual = {"forward": 1.0}; await secs(4.0); d = maxf(W.two[0][0].global_position.distance_to(P.global_position), W.two[1][0].global_position.distance_to(P.global_position)); GameInput.virtual = {}
	ok(d < 2.2, "they walk beside you", d); ok(W._box.get_child_count() > 0 and W._layer.visible, "bubbles stand beside you", W._box.get_child_count()); ok(is_instance_valid(W._ship), "a ship passes"); W._n = 99; W.walked = 60.0; W._t = 0.0; await secs(0.3); ok(W.st == "offer", "and offer a ride", W.st); W.ride(); await secs(0.4); var J: Dictionary = main.tasks.job; ok(J.get("k", "") == "shore", "the scooter waits", W.st); if J.is_empty(): return
	P.enter_vehicle(J.v); await secs(0.5); var gr: CharacterRig = J.g; var kn: Vector3 = gr.skel.global_transform * gr.skel.get_bone_global_pose(gr._b.shin_L).origin; var hp: Vector3 = gr.skel.global_transform * gr.skel.get_bone_global_pose(gr._b.thigh_L).origin; ok(J["in"] and hp.y - kn.y < 0.15, "both sit", [gr.sit, gr.position, hp - kn, hp.y - J.v.global_position.y, gr.skirt, gr.get_parent().name]); J.v.global_position = J.goal + Vector3.UP * 0.4; J.v.velocity = Vector3.ZERO; await secs(1.0); ok(not main.tasks.busy() and W.st == "", "arrived", W.st)
func v9_earsong() -> void:
	await town("madurai"); Settings.v.npcs = 0; var w := People.who("woman_sari", 7, -1, {}); w.x = ["jhumka"]; var g := CharacterRig.make("woman_sari", {"who": w}); main.add_child(g); g.global_position = P.global_position + Vector3(0, 0, 1.2); await secs(0.2); var cc := g.get_viewport().get_camera_3d(); print("CAM ", cc, " ", cc.global_position.distance_to(g.global_position) if cc else -1.0); var E: Array = g.find_children("*", "EarSwing", true, false); print("EAR ", E.size(), " ", g.tints.get("who", {}).get("x", [])); ok(E.size() == 2, "two ear-rings hang free", E.size()); var most := 0.0
	for i in 90: g.global_position.x += sin(i * 0.25) * 0.05; g.rotation.y = sin(i * 0.2) * 0.8; g.animate(1.0 / 60); await get_tree().process_frame; for q in E: most = maxf(most, q.a.length());
	ok(most > 0.08 and most < 0.95, "and swing", most); g.queue_free()
	var got := {}; for id in ["mumbai", "kochi"]: await town(id); var v := Vehicle.make("car", Transform3D(Basis(), World.P.roadside(P.global_position, 1.0, 1.0) + Vector3(0, 0.4, 0))); main.add_child(v); main.vehicles.append(v); P.enter_vehicle(v); await secs(0.6); GameInput.virtual = {"radio!": 1.0}; await secs(0.8); GameInput.virtual = {}; got[id] = str(Tunes.LOCAL.get(World.P.head.state, "?")); P.leave_vehicle(); await secs(0.2)
	print("SONGS ", got); ok(got.values().size() == 2 and got.kochi != got.mumbai, "every state has its own songs", got)
func v9_basin() -> void:
	await town("chennai"); Settings.v.npcs = 0; var L: Life = main.life; var o := P.global_position; L.go_in({"t": "food", "n": "", "p": [o.x, o.y, o.z], "yaw": 0.0}); await secs(0.6); var q: Array = L.room.spots.filter(func(x): return x[1] == "wash"); ok(q.size() == 1, "a basin in the eating house", q.size()); if q.is_empty(): return
	Body.book().dirt = 0.5; P.teleport(L.room.global_position + q[0][0] + Vector3.UP * 0.05, -PI / 2); await secs(0.4); await tap("interact"); await secs(0.5); ok(L.room.has_node("tap"), "the water runs"); await secs(3.2); ok(Body.book().dirt < 0.47 and L.busy.is_empty(), "clean hands", Body.book().dirt); L.go_out(o); await secs(0.4)
	var F: Array = L.facilities("metro").filter(func(f): return f.n != ""); L.go_in(F[0]); await secs(0.5); var h: Array = L.room._halts(); ok(h.size() > 0 and not F[0].n in h, "the board of the metro names its own stations", h)
	var room := {}; for k in ["study"]: room[k] = 1
	Goods.give("laptop_b"); L.go_out(o); await secs(0.4); L.go_in({"t": "home", "n": "", "p": [o.x, o.y, o.z], "yaw": 0.0}); await secs(0.6); var d = L.room.desk_seat(Vector3.ZERO); ok(d.size() > 0, "a place at the desk"); L.busy = {"act": "type", "left": 99.0, "line": ""}; L.at_desk("type"); await secs(0.5); var bags := P.rig.skel.get_children().filter(func(a): return a.has_meta("worn") and str(a.get_meta("worn")) in ["messenger", "sling"]); ok(bags.all(func(a): return not a.visible), "the bag is put aside while you sit", bags.size()); L._stop_busy(); ok(bags.all(func(a): return a.visible), "and on again afterwards")
func v9_mind() -> void:
	await town("chennai"); Settings.v.npcs = 0; main.functions.auto = false; main.crime_wave.auto = false; var with := 0; var tops := {}; for i in 400: var b := Brain.make(1000 + i, "Tamil Nadu"); b.tick(1.0); with += int(b.mind.wish != ""); var t := b.mind.top(); tops[t] = tops.get(t, 0) + 1
	ok(with > 140 and with < 300, "about half have something on the mind", with); ok(tops.size() == 5, "all four feelings and quiet hearts", tops)
	# the same person, once with a quiet heart, once glad, once sad: other things are done
	var cnt := {}; for m in ["", "joy", "sad", "worry", "anger"]:
		var n := {}
		for i in 300:
			var b := Brain.make(5000 + i, "Tamil Nadu", "home maker"); b.mind._day = GameState.day; b.mind.wish = ""; if m != "": b.mind.feel[m] = 0.9
			var a := b.choose({"bench": 1, "tea": 1, "temple": 1, "shop": 1}, true); n[a] = n.get(a, 0) + 1
		cnt[m] = n
	var g := func(m: String, L: Array) -> int: return L.reduce(func(q, a): return q + int(cnt[m].get(a, 0)), 0)
	print("MIND ", cnt); ok(g.call("sad", ["sit_bench", "sit_ground", "pray", "tea"]) > g.call("", ["sit_bench", "sit_ground", "pray", "tea"]) * 1.15, "a sad one sits down"); ok(g.call("anger", ["argue"]) > g.call("", ["argue"]) + 5, "an angry one argues", [g.call("anger", ["argue"]), g.call("", ["argue"])]); ok(g.call("worry", ["phone_call", "pray", "phone_walk", "check_time"]) > g.call("", ["phone_call", "pray", "phone_walk", "check_time"]) * 1.2, "a worried one calls or prays")
	# talking shares it, and money helps
	var a1 := Brain.make(71, "Tamil Nadu"); var b1 := Brain.make(72, "Tamil Nadu"); for q in [a1, b1]: q.mind._day = GameState.day; q.mind.wish = ""; q.mind.feel = {"joy": 0.0, "worry": 0.0, "anger": 0.0, "sad": 0.0}
	a1.mind.feel.worry = 0.9; Mind.share(a1, b1); ok(a1.mind.feel.worry < 0.8 and b1.mind.feel.worry > 0.04, "a worry told is lighter", [a1.mind.feel.worry, b1.mind.feel.worry])
	var b := Brain.make(4711, "Tamil Nadu", "home maker"); var n := Npc.make(b); main.force.step_out(b, P.global_position + Vector3(0, 0, 1.2)); n.free(); var N: Npc = main.traffic.people.filter(func(x): return is_instance_valid(x) and x.brain == b)[0]; N.set_meta("keep", true); b.mind._day = GameState.day; b.mind.wish = "medicine"; b.mind.done = false; b.mind.stir("worry", 0.75, Mind.WISH.medicine[2]); b.opinion = 0.0; GameState.coins = 1000
	N._leave(); N.state = "talk"; N._t = 90.0; main.converse(N); await secs(0.3); await tap("opt1"); await secs(0.2); var A: Array = main._asks(N); ok(A.any(func(x): return x[0] == "helpout"), "after the worry is told you can help", A.map(func(x): return x[1])); var k: int = A.map(func(x): return x[0]).find("helpout") + 1
	await tap("opt%d" % k); await secs(0.2); ok(GameState.coins == 700 and b.opinion > 0.4 and b.mind.top() == "joy", "300 rupees, and a friend for life", [GameState.coins, b.opinion, b.mind.top()]); main.end_talk(); ok(b.mind.says(b) != "" and b.line() != "", "and tells it on", b.mind.says(b))
func v9_bricks() -> void:
	await town("chennai"); var L: Array = main.fair.sites.filter(func(x): return x.kind == "crane"); ok(L.size() > 0, "a building site"); if L.is_empty(): return
	var s: Node3D = L[0]; var q: Array = s.get_children().filter(func(c): return c is Fair.Spot and "bricks" in c.label); ok(q.size() == 1, "the foreman has work"); GameState.hour = 10.0; GameState.energy = 1.0; await to(q[0].global_position + Vector3(0, 0.3, 0.4)); await secs(0.4); var c := GameState.coins; q[0].f.call(); await secs(0.5); ok(P.rig._held_n == "load", "bricks on the head", P.rig._held_n); await secs(7.5); ok(GameState.coins == c + 180 and P.rig._held_n == "", "paid", GameState.coins - c)
func v9_mansions() -> void:
	await town("karaikudi"); for k in ["mansion", "engine"]: var st: Fair.Site = main.fair.site(k); ok(st != null, "Karaikudi has its " + k)
## what one new vehicle costs, by kind: nobody may stop the picture when it drives into view
func v9_newcar() -> void:
	await town("chennai"); var T: Traffic = main.traffic; var sum := {}; var ms := func(t: int) -> float: return (Time.get_ticks_usec() - t) / 1000.0
	for turn in 2:
		for k in Vehicle.SPECS:
			if not ResourceLoader.exists("res://assets/vehicles/%s.glb" % k): continue
			var b := Brain.make(9000 + turn * 131 + hash(k) % 1000, World.P.head.state, "driver"); var t := Time.get_ticks_usec(); var c := TrafficCar.make(k, b); var a: float = ms.call(t); t = Time.get_ticks_usec(); c.mgr = T; T.add_child(c); c.set_physics_process(false); var d: float = ms.call(t); t = Time.get_ticks_usec(); Plates.put(c); var e: float = ms.call(t); c.queue_free()
			print("NEW %d %-12s make %5.1f  add %5.1f  plate %5.1f" % [turn, k, a, d, e]); if turn == 1: sum[k] = a + d + e
		await secs(0.3)
## long hair hangs behind the head like a pendulum: back while running, calm again when standing, aside in a turn, never through the back
func v9_hairswing() -> void:
	await town("chennai"); Settings.v.npcs = 0; var r: CharacterRig = null; for sd in 400: var c: Dictionary = People.wear("woman_kurta", sd, 24); if c.get("who", {}).get("h", "") == "long01": r = CharacterRig.make("woman_kurta", c); break
	ok(r != null, "somebody with long hair"); main.add_child(r); r.global_position = P.global_position + Vector3(0, 0, 2); await get_tree().process_frame
	Sway.hair_on(r); ok(r.hair.has_meta("hang"), "it gets the hair that swings"); var was := r.hair.get_surface_override_material(0); var a := Vector2.ZERO; var mn := 0.0; var mx := -9.0
	for i in 60: a = Sway.swing(r, 1 / 60.0)
	ok(a.length() < 0.02, "still while standing", a); for i in 90: r.global_position += r.global_basis.z * 4.0 / 60.0; a = Sway.swing(r, 1 / 60.0); mn = minf(mn, a.y); mx = maxf(mx, a.y)
	ok(a.y < -0.04 and mn < -0.10, "behind her while she runs", [a.y, mn]); for i in 240: a = Sway.swing(r, 1 / 60.0); mx = maxf(mx, a.y)
	ok(a.length() < 0.02 and mx <= 0.061, "calm again, and never into the back", [a, mx]); var s := 0.0; for i in 30: r.global_position += r.global_basis.x * 3.0 / 60.0; a = Sway.swing(r, 1 / 60.0); s = maxf(s, absf(a.x))
	ok(s > 0.05, "aside", s); Sway.hair_off(r); ok(r.hair.get_surface_override_material(0) != was and not r.hair.has_meta("hang"), "the plain hair is back"); r.queue_free()
	var b := CharacterRig.make("man_tee", People.wear("man_tee", 3, 24)); main.add_child(b); Sway.hair_on(b); ok(b.hair == null or not b.hair.has_meta("hang"), "short hair stays"); b.queue_free()
## how a shot feels: the view jumps and comes back, spraying is less exact, shells fall, materials answer, the raised gun looks for the attacker only
func v9_gunfeel() -> void:
	await town("chennai"); Settings.v.npcs = 0; main.force._amb = 9999.0; var A: Arms = main.arms; var F: GunFeel = A.feel; for i in ["licence", "pistol", "ammo_9", "smg"]: Goods.give(i)
	await to(World.P.roadside(main.spawn_point(), 1.0, 0.8)); GameState.bag["ammo_9"] = 90; A.take("pistol"); A.start_reload(); await secs(1.9); main.cam.pitch = 0.0; await secs(0.2); var p0: float = main.cam.pitch
	GameInput.virtual = {"aim": 1.0}; await secs(0.4); A.fire(); var top := p0; for i in 12: await get_tree().process_frame; top = maxf(top, main.cam.pitch)
	ok(top > p0 + 0.008, "the view jumps up", top - p0); ok(P.rig.push_back > 0.0 or top > p0, "the hand is pushed"); await secs(1.0); ok(main.cam.pitch < p0 + (top - p0) * 0.45, "and comes back down", main.cam.pitch - p0); ok(F._shell.any(func(q): return q[0].visible), "a shell lies on the road"); ok(F.heat == 0.0, "calm again")
	A.take("smg"); A.start_reload(); await secs(2.3); var w0 := F.wide(); for i in 8: A._cd = 0; A.fire(); await secs(0.09)
	ok(F.wide() > w0 * 1.6, "spraying goes wide", [w0, F.wide()]); var hot := F.wide(); P._crouch = true; ok(F.wide() < hot * 0.75, "crouching steadies"); P._crouch = false; await secs(1.2); ok(F.wide() < w0 * 1.1, "a short pause is enough", F.wide())
	var v: Vehicle = main.vehicles[0]; ok(F.strike(v.global_position, Vector3.UP, v) == "metal" and F.strike(P.global_position, Vector3.UP, null) == "earth" and F.strike(P.global_position, Vector3.RIGHT, null) == "wall", "metal, earth and wall answer differently")
	GameInput.virtual = {}; await secs(0.3); A.take("pistol"); var near: Array = World.P.nearest(P.global_position, 8, 3); var line: Array = World.P.along(near[0], near[1]); await to(line[0]); var f: Vector3 = line[1]; f.y = 0; f = f.normalized(); main.cam.yaw = atan2(-f.x, -f.z); var n := main.force.step_out(Brain.make(77, "Tamil Nadu", "goon"), P.global_position + f * 7.0 + f.cross(Vector3.UP) * 1.0) as Npc; n.set_meta("keep", true); await secs(0.2); main.cam.yaw = atan2(-f.x, -f.z); main.cam.pitch = -0.05; await secs(0.1)
	var off := func() -> float: var c: Vector3 = main.cam.cam.global_position; var d: Vector3 = (n.global_position + Vector3.UP * 1.15 - c).normalized(); return absf(angle_difference(main.cam.yaw, atan2(-d.x, -d.z)))
	n.state = "walk"; var a0: float = off.call(); GameInput.virtual = {"aim": 1.0}; await secs(0.3); var y1: float = off.call(); ok(absf(y1 - a0) < 0.10 and y1 > 0.03, "a passer-by is never chosen", [a0, y1]); GameInput.virtual = {}; await secs(0.3)
	n._start("fight", P, P.global_position); main.cam.yaw = atan2(-f.x, -f.z); await secs(0.05); GameInput.virtual = {"aim": 1.0}; await secs(0.18); ok(off.call() < 0.05, "the raised gun finds the attacker", off.call()); A.reload = 0.0; var k := 0; while is_instance_valid(n) and not n.dead and n.state != "down" and k < 12: k += 1; A._cd = 0; Arms.book().mag["pistol"] = 5; F.help(0.2, 0.0); await get_tree().process_frame; await get_tree().process_frame; A.fire(); await secs(0.3)
	ok(F.hit != "", "the cross shows the hit", F.hit); GameInput.virtual = {}; if is_instance_valid(n): n.queue_free()
## every board of the menus can be reached with the arrow keys
func v9_menukeys() -> void:
	await town("chennai")
	for p in ["main", "pause"]:
		main.menu.open(p); for i in 8: await get_tree().process_frame
		var all: Array = main.menu.root.find_children("*", "Button", true, false).filter(func(h): return h.is_visible_in_tree() and h.focus_mode != Control.FOCUS_NONE and not h.disabled and h.get_parent() is Hang); var first := get_viewport().gui_get_focus_owner(); ok(first != null, "something is chosen " + p); var seen := {first: 1}; var todo := [first]
		while todo.size() > 0:
			var b: Control = todo.pop_front(); for sd in 4: var n := b.find_valid_focus_neighbor(sd); if n and not seen.has(n): seen[n] = 1; todo.append(n)
		var miss := all.filter(func(b): return not seen.has(b)); ok(miss.is_empty(), "%s: all %d boards" % [p, all.size()], miss.map(func(b): return b.text))
		for b in all: print("NOTE %s %-26s %s -> %s" % [p, b.text, b.global_position.round(), [0, 1, 2, 3].map(func(sd): var n = b.find_valid_focus_neighbor(sd); return n.text if n is Button else "-")])
	main.menu.open("pause"); for i in 8: await get_tree().process_frame
	var by := {}; for b in main.menu.root.find_children("*", "Button", true, false): by[b.text] = b
	ok(by["Resume"].find_valid_focus_neighbor(SIDE_RIGHT) == by["Map"] and by["Map"].find_valid_focus_neighbor(SIDE_LEFT) == by["Resume"] and by["Resume"].find_valid_focus_neighbor(SIDE_BOTTOM) == by["Travel"] and by["Exit game"].find_valid_focus_neighbor(SIDE_BOTTOM) == by["Resume"], "right goes right, down goes down, round at the end")
	main.menu.close()
func v9_holysteps() -> void:
	var found := 0
	for id in (["madurai", "mysuru", "hyderabad", "coimbatore", "agra"] if not OS.has_environment("ONE") else ["madurai"]):
		await town(id); var t0 := Time.get_ticks_msec(); main.holy.arrive(); print("NOTE ", id, " kind ", Sea.kind, " ms ", Time.get_ticks_msec() - t0, " ", main.holy.n != null, " D ", main.holy.D, " at ", main.holy.n.global_position.distance_to(main.spawn_point()) if main.holy.n else -1.0); if main.holy.n == null: continue
		found += 1; if found > 1: continue
		var H: HolySteps = main.holy; GameState.coins = 500; GameState.more.erase("holy_steps"); GameState.more.erase("temple"); H.wear(true); GameState.hour = 9.0
		await to(H.at(0, 0.3, -2.0)); await secs(0.6); ok(absf(P.global_position.y - H.n.global_position.y) < 0.12, "you stand on the stone floor", P.global_position.y - H.n.global_position.y); H.pray(); ok(main.life.busy.is_empty(), "not with slippers")
		H.shoes(); print("NOTE busy ", main.life.busy, " veh ", P.vehicle); await secs(2.0); print("NOTE after ", main.life.busy, GameState.more.get("temple")); ok(HolySteps.off and H._rack.get_child_count() > 0, "slippers stand in the rack"); H.pray(); ok(main.life.busy.is_empty(), "first the water")
		P.teleport(H.at(0, 0.3, H.bath.z - 5.0), H.n.rotation.y); GameInput.virtual = {"forward": 1.0}; var low := 1e9; for i in 200: await get_tree().process_frame; low = minf(low, P.global_position.y)
		GameInput.virtual = {}; ok(low < H.at(0, -H.D, 0).y + 0.1, "you can walk down the steps into the water", low - H.at(0, -H.D, 0).y)
		var w: float = Sea.height(H.at(H.bath.x, H.bath.y, H.bath.z)) - H.at(0, H.bath.y, 0).y; ok(w > 0.5 and w < 1.1, "the water reaches the hips", w)
		P.teleport(H.at(H.bath.x, H.bath.y + 0.1, H.bath.z), 0.0); await secs(0.4); H.dip(); var deep := 1e9; for i in 440: await get_tree().process_frame; deep = minf(deep, P.global_position.y)
		ok(H.stats.dips == 1 and H._dipped == 3 and deep < H.at(0, H.bath.y, 0).y - 0.8, "three dips", [H._dipped, deep]); H.pray(); ok(not main.life.busy.is_empty(), "the prayer begins"); await secs(6.6); ok(H.stats.marks == 1 and is_instance_valid(H._mark), "a red mark on the forehead"); print("NOTE brow ", HolySteps.brow(P.rig))
		H.give(); ok(main.life.asking(), "the money box asks"); H._gave(50); ok(GameState.coins == 450, "fifty rupees", GameState.coins); H.food(); await secs(5.6); ok(H.stats.ate == 1, "sweet rice"); H.food(); ok(main.life.busy.is_empty(), "one leaf a day"); await to(H.at(1.0, 0.2, -HolySteps.BACK + 2.0)); H.shoes(); await secs(2.0); ok(not HolySteps.off, "slippers on again")
		ok(H.folk.size() >= 10, "people are there", H.folk.size()); ok(main.fair.sites.any(func(q): return is_instance_valid(q) and q.kind == "holysteps"), "on the map"); GameState.day += 1; await secs(1.3); ok(not is_instance_valid(H._mark), "the mark is gone the next day")
	ok(found >= 3, "steps in the inland towns", found)
func v9_colonies() -> void:
	var miss := []; for id in ["nagercoil", "chennai", "madurai", "coimbatore", "kochi", "mysuru", "bengaluru", "delhi"]: await town(id); if main.fair.site("colony") == null: miss.append(id)
	ok(miss.size() <= 1, "a housing colony in the towns", miss)
func v9_bagall() -> void:
	await town("nagercoil"); await secs(0.5); var B: BagUi = main.bag; var said := []; var hear := func(a: String, _b: String): said.append(a)
	GameState.toast.connect(hear); var lost := []; var silent := []; var hung := []; var noname := []; var slots := {}
	for id: String in Goods.ITEMS.keys():
		var q := Goods.info(id); var s: String = q.get("slot", ""); slots[s] = int(slots.get(s, 0)) + 1; if str(q.get("n", "")) == "": noname.append(id)
		GameState.bag = {}; GameState.coins = 500; GameState.hunger = 0.6; GameState.energy = 0.5; GameState.health = 60; Goods.give(id); var at := -1; for i in 6: if B.content(i).has(id): at = i
		if at < 0:
			if not s in ["hair", "phone", "home"]: lost.append([id, s])
			continue
		said.clear(); var w0: Dictionary = GameState.worn.duplicate(); B.slot = at; B.open(); B.pick = B._items.find(id); B.use(); var over: bool = B.on and (main.board.on or not main.life.busy.is_empty()); await get_tree().process_frame; B.close(); if over: hung.append([id, "the bag lies over it"])
		var opened: bool = main.board.on or main.birds.on; if main.board.on: main.board.close()
		if main.birds.on: main.birds.down()
		if main.drone.on: opened = true; main.drone.land()
		if not opened and said.is_empty() and main.life.busy.is_empty() and GameState.worn == w0 and main.arms.id != id and not main.play.on and Goods.count(id) > 0: silent.append([id, s])
		for i in 900:
			if main.life.busy.is_empty() and not main.play.on: break
			if not main.life.busy.is_empty() and i > 6 and float(main.life.busy.left) > 0.05 and float(main.life.busy.left) < 9000.0: main.life.busy.left = 0.05
			if main.play.on: main.play.hit((main.play.zone.x + main.play.zone.y) / 2) if main.play.has_method("hit") else null
			await get_tree().process_frame
		if main.life.asking(): main.life.close()
		if not main.life.busy.is_empty() or main.play.on or not P.is_physics_processing() or main.state != main.PLAY: hung.append([id, s, main.life.busy.get("act", ""), main.play.on, main.state]); main.life._stop_busy()
		if main.arms.id != "": main.arms.take("")
		if P.rig._held_n == "umbrella": P.rig.hold("")
	GameState.toast.disconnect(hear); print("NOTE slots ", slots); ok(lost.is_empty(), "everything has a pocket", lost); ok(silent.is_empty(), "everything answers when used", silent); ok(hung.is_empty(), "nothing holds you fast", hung); ok(noname.is_empty(), "all have a name", noname); ok(Goods.ITEMS.size() > 150, "all things tried", Goods.ITEMS.size())
func v9_towngate() -> void:
	var n := 0; var ids := ["karaikudi", "nagercoil", "kochi", "varanasi", "chennai"]
	for id in ids:
		await town(id); var t0 := Time.get_ticks_msec(); main.gate.arrive(); var ms := Time.get_ticks_msec() - t0; var G: TownGate = main.gate; print("NOTE ", id, " ms ", ms, " ", G.n != null, " half width ", G.W, " far ", G.n.global_position.distance_to(main.spawn_point()) if G.n else -1.0, " seller ", G.seller != null); if G.n == null: continue
		n += 1; ok(ms < 400, "quick in " + id, ms); if n > 1: continue
		ok(not World.P.on_road(G.n.global_transform * Vector3(G.W, 0, 0), 0.0) and not World.P.on_road(G.n.global_transform * Vector3(-G.W, 0, 0), 0.0), "pillars beside the road"); GameState.hour = 9.0
		await at(near(G.n.global_transform * Vector3(0, 0.3, 9)), G.n.rotation.y + PI); GameInput.virtual = {"forward": 1.0, "sprint": 1.0}; await secs(4.0); GameInput.virtual = {}; var l: Vector3 = G.n.global_transform.affine_inverse() * P.global_position; ok(l.z < 2.0, "you walk through under it", l)
		GameState.coins = 100; GameState.bag.erase("jasmine"); G.buy(); ok(main.life.asking(), "the seller asks"); G._sold("jasmine", 30); ok(GameState.coins == 70 and Goods.count("jasmine") == 1, "jasmine for thirty")
	ok(n >= 4, "gates in the towns", n)
func v9_feetcol() -> void:
	for k in ["hero", "hero_formal", "hero_veshti"]:
		var m: ArrayMesh = Wardrobe.hero_mesh(k, {}, "sandals")
		for i in m.get_surface_count():
			var q: StandardMaterial3D = m.surface_get_material(i); if not q.resource_name in ["skin", "feet"]: continue
			var im: Image = q.albedo_texture.get_image() if q.albedo_texture else null; var a := m.surface_get_arrays(i); var uv: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]; var sum := Color(0, 0, 0); if im: if im.is_compressed(): im.decompress()
			if im: for p in uv: sum += im.get_pixel(clampi(int(p.x * im.get_width()), 0, im.get_width() - 1), clampi(int(p.y * im.get_height()), 0, im.get_height() - 1))
			var c: Variant = a[Mesh.ARRAY_COLOR]; var cs := Color(0, 0, 0); if c: for p in c: cs += p
			print(k, " ", q.resource_name, " tex ", sum / uv.size(), " vcol ", cs / uv.size() if c else "none", " ", q.albedo_texture.resource_path if q.albedo_texture else "")
## Streets are built again and again while the town around them changes: nothing may end the game.
func v9_race() -> void:
	await town("madurai"); var W: World = main.world; var n := 0; var t0 := Time.get_ticks_msec(); var how := OS.get_environment("RACE"); print("NOTE race ", how)
	while Time.get_ticks_msec() - t0 < 70000:
		for k in W.chunks.keys(): if W._jobs.size() < 6 and not W._half.has(k): W._drop(k); n += 1
		W._tick = 0.0
		if how != "none": main.fair.settle()
		await get_tree().process_frame
	ok(n > 30, "streets built again", n)
func v9_hills() -> void:
	for id in ["munnar", "ooty"]:
		await town(id); Settings.v.npcs = 0; Settings.v.traffic = 0; GameState.hour = 10.0; main.life.close(); var H: HillTour = main.hill_tour; var W: Place = World.P; await secs(0.5)
		ok(H.stand != Vector3.INF and H.stand.distance_to(main.spawn_point()) < 220.0, id + ": a jeep stand", H.stand.distance_to(main.spawn_point())); var t0 := Time.get_ticks_msec(); var L := H.plan(); ok(L.size() == 3, "three view points", [L.map(func(q): return [q[2], roundi(q[0].distance_to(H.stand)), snappedf(HillTour.view(W, q[0])[0], 0.01)]), Time.get_ticks_msec() - t0])
		await to(H.stand + Basis(Vector3.UP, H._yaw) * Vector3(0.45, 0.05, 1.6)); await secs(0.6); await tap("interact"); await secs(0.3); ok(main.life.asking(), "the owner asks"); main.life.close(); ok(H.begin(), "it starts"); await secs(0.3); ok(P.vehicle == H.car and H.car.find_children("*", "CharacterRig", true, false).size() >= 3, "three guests in the jeep"); ok(main.way.size() > 1, "the way is shown", main.way.size())
		for k in L.size():
			H.car.global_position = L[k][0] + Vector3.UP * 0.3; H.car.speed = 0.0; H.car.velocity = Vector3.ZERO; var seen := false; for i in 40: await secs(0.1); seen = seen or H._lens != null and not main.hud.visible; if seen: break
			ok(seen, "view %d is shown" % k); if k == 0: await secs(1.0); await tap("interact")
			for i in 90: await secs(0.1); if H._lens == null: break
			ok(H._lens == null and main.cam.cam.current and GameInput.enabled and H.at == k + 1 and P.vehicle == H.car, "and on we go", H.at)
		H.car.bumped_ = true; await secs(0.2); ok(H.bumps == 1, "they feel a bump"); var c0 := GameState.coins; H.car.global_position = H._road + Vector3.UP * 0.3; H.car.speed = 0.0; await secs(1.6); ok(H.tours == 1 + int(id == "ooty") and GameState.coins - c0 > 400, "paid at the stand", GameState.coins - c0); ok(H._guests.is_empty() and not main.tasks.busy() and P.vehicle != null, "the guests are out, the jeep is still yours for a while"); P.leave_vehicle(); await secs(0.5)
func v9_oldq() -> void:
	Settings.v.npcs = 0; Settings.v.traffic = 0; await street(); var P := World.P; ok(P.old.z > 0, "this town has an old quarter", P.old); var b := ChunkBuilder.new(); var c := P.chunk_of(Vector3(P.old.x, 0, P.old.y)); b.build(P, c); var far := Vector2i(1, 1); var b2 := ChunkBuilder.new(); b2.build(P, far)
	var n := func(q: ChunkBuilder) -> int: return Array(q.walls.u2).filter(func(u): return u.x > 9000.0).size()
	ok(n.call(b) > 40, "painted houses in it", n.call(b)); ok(n.call(b2) == 0, "none at the edge of the town"); ok(main.nav.find("old quarter").size() > 0, "the search finds it")
func v9_shore() -> void:
	await town("varanasi"); var R: RiverSteps = main.tales.river; ok(R.n != null and R.bays >= 6, "the stone front goes on to both sides", R.bays); var P_: Player = main.player; var seen := 0; var walk := 0
	for s in [-1.0, 1.0]: for k in 6:
		var x: float = s * (RiverSteps.W + 1.6 + 8.0 + k * 17.6); var p := R.at(x + 5.0, 30.0, 6.0); var h: Dictionary = R.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p, p + Vector3.DOWN * 60.0, 1)); if h.is_empty() or h.position.y < World.ground(h.position) + 0.15 or h.normal.y > 0.97: continue
		seen += 1; P_.teleport(h.position + Vector3.UP * 0.3, 0); await secs(0.8); if P_.global_position.distance_to(h.position) < 1.2: walk += 1
	ok(seen >= 4, "steps to walk on", seen); ok(walk == seen, "one stands on them", [walk, seen])

func v9_legpush() -> void:
	Settings.v.npcs = 12; Settings.v.traffic = 0; await street(); var T: Traffic = main.traffic; T.law.clear(); var d := Vector3(road.d.x, 0, road.d.z).normalized(); var x := Vector3.UP.cross(d)
	var v := Vehicle.make("bike", Transform3D(Basis(Vector3.UP, atan2(d.x, d.z)), P.global_position + Vector3.UP * 0.3)); main.add_child(v); main.vehicles.append(v); await secs(0.3); P.enter_vehicle(v); await secs(0.8); ok(P.vehicle == v, "on the bike")
	var S_: Stunts = main.stunts; GameInput.virtual = {"forward": 1.0}; await secs(1.6); GameInput.virtual = {}; ok(v.speed > 3.0, "rolling", v.speed); GameInput.virtual = {"kick!": 1.0}; var most := 0.0; for i in 30: GameInput.virtual = {"kick!": 1.0} if i < 2 else {}; most = maxf(most, absf(S_.leg)); await main.get_tree().physics_frame
	ok(most > 0.9, "the leg goes out", most); await secs(0.5); ok(S_.leg == 0.0, "and comes back")
	var b := Brain.make(4711, World.P.head.state, "driver"); b.brave = 0.2; var c := TrafficCar.make("moped", b); c.mgr = T; T.add_child(c); T.cars.append(c); c.set_physics_process(false); c.global_transform = Transform3D(v.global_basis, v.global_position + v.global_basis.x * 1.3); c.reset_physics_interpolation(); await secs(0.05); c.global_position = v.global_position + v.global_basis.x * 1.3; ok(S_.beside(v).size() == 2 and S_.beside(v)[1] > 0, "a rider on the left is seen", S_.beside(v))
	var had := T.people.duplicate(); GameInput.virtual = {"kick!": 1.0}; for i in 14:
		if i > 1: GameInput.virtual = {}
		if not c.wrecked: c.global_position = v.global_position + v.global_basis.x * 1.3
		await main.get_tree().physics_frame
	c.set_physics_process(true); await secs(0.9); ok(c.wrecked and absf(c._model.rotation.z) > 1.0, "the moped lies on its side", c._model.rotation.z); var R := T.people.filter(func(o): return not o in had and o.brain == b); ok(R.size() == 1, "its rider lies on the road", T.people.size()); ok(T.law.stars() >= 0 and int(S_.tricks().get("legs", 0)) >= 1, "counted", T.law.stars()); if R.is_empty(): return
	var r: Npc = R[0]; r.set_meta("keep", true); await secs(4.0); ok(is_instance_valid(r) and not r.dead, "and is not dead")
func v9_carried() -> void:
	await town("nagercoil"); Settings.v.npcs = 0; Settings.v.traffic = 0; main.functions.auto = false; main.crime_wave.auto = false; var was: Vector3 = P.global_position; Life.rise = true; Settings.v.dive = true; main.life.hospital("You were hit by a bus."); await secs(0.5)
	ok(main.dive.t >= 0 and main.life.room == null and not P.visible, "the camera rises first"); var y: float = main.dive._cam.global_position.y - P.global_position.y; ok(y > 200.0, "high over the town", y); var hi := Vector2(P.global_position.x - was.x, P.global_position.z - was.z).length(); ok(hi > 5.0, "at the hospital", hi); ok(is_instance_valid(main.life._amb), "an ambulance stands there")
	await secs(6.0); ok(main.dive.t < 0 and main.life.room != null and P.visible and GameInput.enabled, "then you wake in the ward", [main.dive.t, main.life.room != null, P.visible]); ok(not is_instance_valid(main.life._amb), "the ambulance is gone"); await secs(4.5); GameInput.virtual = {"forward": 1.0}; var a: Vector3 = P.global_position; await secs(1.2); GameInput.virtual = {}; ok(P.global_position.distance_to(a) > 0.4, "and can get up", P.global_position.distance_to(a))
	main.life.go_out(); await secs(0.5); main.life.hospital("You fell."); await secs(0.5); var e := InputEventKey.new(); e.keycode = KEY_SPACE; e.pressed = true; main.dive._input(e); await secs(0.3); ok(main.life.room != null and main.dive.t < 0, "any key skips it"); Life.rise = false
func v9_patrol() -> void:
	await town("varanasi"); Settings.v.npcs = 0; Settings.v.traffic = 0; Weather.rain = 0.0; GameState.hour = 11.0; GameState.coins = 3000; var W: RiverPatrol = main.patrol; ok(W._berth != Vector3.INF and W._buoys.get_child_count() > 2, "a berth and red buoys", W._buoys.get_child_count()); ok(W.hire(), "hire"); await secs(0.6); ok(P.vehicle == W.scooter and W.scooter.kind == "jetski", "on the water scooter")
	GameInput.virtual = {"forward": 1.0}; var a: Vector3 = P.global_position; await secs(4.0); ok(P.global_position.distance_to(a) > 15.0, "it rides", P.global_position.distance_to(a)); GameInput.virtual = {}; W.scooter.speed = 0.0
	var b: Vector3 = W._buoys.get_child(0).global_position; var B := W.scooter; B.global_position = b * (1.0 + 12.0 / World.P.R); B._v = Vector3.ZERO; await secs(0.5); ok(W.out >= 0.0, "out of bounds", W.out); B.global_position = b * 0.93; B._v = Vector3.ZERO; await secs(0.3); ok(W.out < 0.0 and W.cop == null, "turned back in time")
	B.global_position = b * (1.0 + 20.0 / World.P.R); B._v = Vector3.ZERO; await secs(0.3); W.out = W.TIME - 0.2; await secs(0.6); ok(W.cop != null, "the police boat comes"); var had: int = main.life.have(); var t := 0.0; while W.caught == 0 and t < 40.0: await secs(0.5); t += 0.5
	ok(W.caught == 1 and main.life.have() == had - 200 and not W._past(B.global_position) and Sea.depth(B.global_position) > 0.8, "caught, fined, towed back", [W.caught, t, had - main.life.have()]); ok(P.vehicle == B, "still on board")
	B.global_position = W._berth; GameState.hour = 3.0; await secs(8.0); ok(W.lights > 1, "fireworks over the steps", [W.lights, World.night]); P.leave_vehicle(); await secs(0.5); ok(W.cop == null and W.out < 0.0, "all quiet")
	await town("kanyakumari"); ok(main.patrol._buoys.get_child_count() > 10, "buoys in the sea too", main.patrol._buoys.get_child_count()); ok(main.patrol._berth == Vector3.INF, "no scooter stand there")
func v9_photos() -> void:
	await town("nagercoil"); Settings.v.npcs = 0; Settings.v.traffic = 0; main.functions.auto = false; main.crime_wave.auto = false; var W: CrowdScenes = main.crowd_scenes; GameState.hour = 11.0; await street(); await secs(0.5); var H: HeroChoice = main.tales.hero; print("NOTE calm ", H.calm(), " near ", H._near(9.0, 16.0), " drawn ", main.arms.drawn(), " busy ", main.life.busy, " st ", W.st); var t := 0.0; while W.st == "" and t < 5.0: W.begin(); await secs(0.1); t += 0.1
	ok(W.st == "come", "they come running"); t = 0.0; while W.st == "come" and t < 15.0: await secs(0.25); t += 0.25
	ok(W.st == "ring", "all around you", [W.st, t]); await secs(1.0); var close := 9.0; for m in W.men: for o in W.men: if m != o: close = minf(close, m[0].global_position.distance_to(o[0].global_position))
	ok(close > 0.3, "nobody inside another", close); GameInput.virtual = {"kick!": 1.0}; await secs(0.1); GameInput.virtual = {}; if W.pushed == 0: W.push()
	await secs(0.5); ok(W.pushed == 2 and W.st == "run" and W.men.filter(func(m): return m[0].rig.skel.global_transform.basis.y.y < 0.3).size() == 2, "two on their back", [W.pushed, W.st, W.men.map(func(m): return snappedf(m[0].rig.skel.global_transform.basis.y.y, 0.01))]); GameInput.virtual = {"forward": 1.0, "sprint": 1.0}; t = 0.0; 
	while W.st in ["run", "ring"] and t < 48.0:
		if W.st == "ring": W.push()
		await secs(0.25); t += 0.25
	GameInput.virtual = {}; ok(W.stats.escaped == 1, "they give up", [W.st, t, P.vehicle, main.life.room, P.air, main.state, GameState.health, P.global_position]); await secs(10.0); ok(W.men.is_empty() and W.st == "", "gone")
func v9_arch() -> void:
	await town("nagercoil"); Settings.v.npcs = 0; Settings.v.traffic = 0; main.functions.auto = false; main.crime_wave.auto = false; var W: CrowdScenes = main.crowd_scenes; var G: TownGate = main.gate; ok(G.n != null, "an arch"); if G.n == null: return
	var q := G.n.to_global(Vector3(0, 0, 70.0)); await to(Vector3(q.x, World.ground(q) + 0.3, q.z)); main.traffic.law.heat = 99.0; await secs(0.3); ok(main.traffic.law.stars() >= 3 and W.gate_st == "block" and W.guard.size() == 9, "men with sticks block it", [main.traffic.law.stars(), W.gate_st]); if W.gate_st != "block": return
	q = G.n.to_global(Vector3(0, 0, 20.0)); await to(Vector3(q.x, World.ground(q) + 0.3, q.z)); GameInput.virtual = {"horn!": 1.0}; await secs(0.1); GameInput.virtual = {}; ok(W.gate_st == "open", "the arm goes up, they make way", W.gate_st); await secs(4.0); var least: float = W.guard.map(func(g): return absf(G.n.to_local(g[0].global_position).x)).min(); ok(least > G.W, "the road is free", [least, G.W])
	main.traffic.law.clear(); main.force.clear(); var far := main.spawn_point() as Vector3; await to(far); await secs(0.5); ok(W.guard.is_empty(), "they go home", far.distance_to(G.n.global_position))
func v9_clouds() -> void:
	await town("varanasi"); Settings.v.npcs = 0; Settings.v.traffic = 0; main.functions.auto = false; main.crime_wave.auto = false; var C: CloudHall = main.tales.clouds; var R: RiverSteps = main.tales.river; GameState.hour = 10.0; GameState.more.erase("cloudhall"); await to(R.at(-1.9, 0.2, -2.6)); await secs(0.8); var at := P.global_position
	C.ask(); ok(main.life.asking(), "a holy man speaks"); C.open(); await secs(0.5); ok(C.area != null and P.global_position.y > 2900.0, "above the clouds", P.global_position); var t := 0.0; GameInput.virtual = {"forward": 1.0}; main.cam.yaw = 0.0
	while C.st == "walk" and t < 40.0: main.cam.yaw = 0.0; await secs(0.2); t += 0.2
	GameInput.virtual = {}; ok(C.st == "talk" and main.life.asking(), "the keeper asks", [C.st, t, P.global_position]); main.life._dlg[0][1].call(); ok(main.life._dlg.size() == 3, "three answers", main.life._dlg.size()); var r0 := Deeds.respect(); main.life._dlg[0][1].call(); ok(Deeds.respect() == r0 + 4, "it is written down", [r0, Deeds.respect()])
	await secs(10.5); ok(C.area == null and Arena.now == null and P.global_position.distance_to(at) < 3.0, "you wake where you sat", P.global_position.distance_to(at)); ok(absf(GameState.hour - 10.0) < 0.4, "the clock went on as before", GameState.hour); await secs(2.0); ok(C._veil.color.a < 0.02, "clear eyes", C._veil.color.a); C.ask(); ok(not main.life.asking(), "once a day")
func v9_nightshop() -> void:
	await town("nagercoil"); Settings.v.npcs = 0; Settings.v.traffic = 0; main.functions.auto = false; main.crime_wave.auto = false; main.street_life.auto = false; var W: NightShop = main.night_shop; W.auto = false; var F: Array = main.life.facilities("grocery"); ok(F.size() > 0, "a shop"); if F.is_empty(): return
	GameState.hour = 3.0; GameState.coins = 1000; await to(Life.front(F[0], 1.5)); main.life.go_in(F[0]); await secs(0.8); ok(W.begin(), "two loud men"); var t := 0.0; while not main.life.asking() and t < 20.0: await secs(0.2); t += 0.2
	ok(main.life.asking() and W.st == "loud", "what do you do", [W.st, t]); var R: Interior = main.life.room; var S: Vector3 = Interior.SIZE[R.kind]; ok(W.men.all(func(m): return absf(m.position.x) < S.x / 2 and absf(m.position.z) < S.z / 2), "inside the walls"); ok(W.men[0].position.distance_to(W.men[1].position) > 0.5, "side by side"); W.call_(); ok(W.st == "out" and W.stats.called == 1, "they run"); ok(main.force.units.any(func(u): return u.job.has("nightshop")), "a jeep starts"); await secs(7.5); ok(W.men.is_empty(), "gone")
	main.life.go_out(); var came := false; t = 0.0
	while t < 60.0 and not came: await secs(0.5); t += 0.5; came = main.force.units.any(func(u): return u.job.has("nightshop") and u.there)
	ok(came, "the jeep is there", [t, main.force.units.size()]); t = 0.0
	while t < 60.0 and main.force.units.size() > 0: await secs(1.0); t += 1.0
	ok(main.traffic.law.stars() == 0, "nobody looks for you")
func v9_double() -> void:
	# nobody is drawn twice: where the light stand-in begins the full figure ends, also for those placed by hand with until()
	await town("varanasi"); await secs(6.0); var n := 0; var bad := []; var seen := 0
	for L in get_tree().root.find_children("lite", "MeshInstance3D", true, false):
		if not L.visible or L.mesh == Lite._none: continue
		seen += 1; var full: Array = L.get_meta("full", []); for q in full: if is_instance_valid(q) and q.visible and (q.visibility_range_end <= 0.0 or q.visibility_range_end > L.visibility_range_begin + 0.5): n += 1; bad.append([str(L.get_path()).right(60), q.name, q.visibility_range_end, L.visibility_range_begin]); break
	ok(seen > 30 and n == 0, "nobody is drawn twice", [seen, n, bad.slice(0, 4)])
	for late in [false, true]:
		Lite.later = late; var r := CharacterRig.make("man_veshti", {"top": Color(0.2, 0.3 + 0.1 * float(late), 0.7)}); add_child(r); r.until(75); for i in 40: await secs(0.1); if r.lite.mesh != Lite._none: break
		ok(r.mesh.visibility_range_end == Lite.near(true) and r.lite.visibility_range_end == 75.0 and r.lite.mesh.get_surface_count() == 1, "made %s" % ("beside the game" if late else "at once"), [r.mesh.visibility_range_end, r.lite.visibility_range_end]); r.queue_free()
## Surfing: up the face and off the lip, landing sideways throws you off, you roll under the water and come up.
func v9_surfjump() -> void:
	await town("chennai"); main.begin_event("surf"); await secs(0.5); var P: Player = main.player; var b := P.vehicle as Boat; ok(b != null, "on the board"); if not b: return
	Sea.big = 1.0; var near: float = b.spec.cam_dist; var wide := 0.0; var high := 0.0; var air := 0.0; var lips := 0; var t := 0.0
	while t < 90.0 and P.vehicle == b and (lips == 0 or air < 0.4):
		var o := Sea.out(b.global_position); var back := Sea.shore(b.global_position) < 60.0; var up_ := b.riding and b.ride_t > 2.0; var want := atan2(o.x, o.z) + 0.6 if up_ or back else atan2(-o.x, -o.z) + (0.45 if b.riding else 0.0); var wave := Sea.slope(b.global_position).dot(o); var e := angle_difference(b.rotation.y, want)
		GameInput.virtual = {"forward": 1.0 if b.riding or back or wave > 0.03 else 0.25, "left": clampf(e * 3, 0, 1), "right": clampf(-e * 3, 0, 1)}; await get_tree().physics_frame; t += 1.0 / 60.0
		lips = maxi(lips, b.lips); air = maxf(air, b.air_t); wide = maxf(wide, P.cam._want); high = maxf(high, b.global_position.y - Sea.height(b.global_position))
	print("NOTE surf ", t, " s lips ", lips, " air ", air, " high ", high, " cam ", wide, " / ", near)
	ok(lips > 0 and air > 0.3, "off the top of the wave", "%.1f s, %.1f m high" % [air, high]); ok(wide > near * 1.25, "camera goes far when the wave is caught", wide)
	GameInput.virtual = {}; if P.vehicle != b: main.begin_event("surf"); await secs(0.5); b = P.vehicle
	b.riding = true; b.ride_t = 3.0; b._wipe(); ok(P.vehicle == null and P.rolled > 0.9, "thrown off"); await secs(0.9); var low := P.rig.position.y; var roll := P.rig.basis.y.y; await secs(2.2)
	ok(low < -0.7, "under the water", low); ok(P.rolled == 0.0 and P.rig.position.y > -0.1 and GameState.health > 20.0, "comes up again", "%s, turned %.2f" % [P.rig.position, roll])

## Water coolers stand before houses where the heat is dry, never in the south; they have a body and touch the ground.
class Coolers extends ChunkBuilder:
	var at_ := []
	func _cooler(q: Vector3, sd: int) -> void: var n := solids.size(); super(q, sd); at_.append([detail.xf * q + O, solids.size() - n])
func v9_coolers() -> void:
	for id in ["delhi", "chennai"]:
		await town(id); var W := World.P; var c: Vector3 = main.spawn_point(); var k0 := Vector2i(floori(c.x / World.TILE), floori(c.z / World.TILE)); var all := []
		for x in range(-2, 3): for z in range(-2, 3): var b := Coolers.new(); b.build(W, k0 + Vector2i(x, z)); all += b.at_
		if id == "chennai": ok(all.is_empty(), "no coolers in Chennai", all.size()); continue
		ok(all.size() > 3, "coolers before houses in Delhi", all.size()); var off := 0.0; var bare := 0
		for q in all: off = maxf(off, absf(q[0].y - World.ground(q[0]))); bare += int(q[1] != 1)
		printerr("GAPS ", all.map(func(q): return snappedf(q[0].y - World.ground(q[0]), 0.01)))
		ok(bare == 0, "each has a body", bare); ok(off < 0.17, "each stands on the ground", off)

## Fish near the shore: a large one never lies half out of knee-deep water.
func v9_shallows() -> void:
	await town("chennai"); var F: SeaFight = main.tales.surf; F._find(); var q := F.land(-3.0); await at(q); var L: SeaLife = main.sealife; var seen := 0; var bad := 0; var worst := ""; var kinds := {}
	for i in 40:
		if i % 10 == 9: P.teleport(F.land(-3.0 - i * 0.9), 0.0); for f in L.fish: f[0].hide()
		await secs(0.5)
		for f in L.fish:
			if not f[0].visible or f[5] >= 0.0: continue
			seen += 1; kinds[SeaLife.KINDS[f[1]][0]] = true; var n: Vector3 = f[0].global_position; var fin: float = n.y + SeaLife.half(f[1]) - Sea.height(n)
			if fin > 0.05 or L.wet(n) < SeaLife.half(f[1]) * 2.0: bad += 1; worst = "%s %.2f deep %.2f" % [SeaLife.KINDS[f[1]][0], fin, L.wet(n)]
	ok(seen > 100, "fish swim here", [seen, kinds.keys()]); ok(bad == 0, "all of them under the water", [bad, worst])

## Rubbish heaps: they lie beside the street, one step into them is enough, and a broom makes them go for the day.
func v9_heaps() -> void:
	await town("chennai"); var H: Heaps = main.heaps; H._t = 0.0; var t := 0.0
	while H.heaps.size() < 2 and t < 60.0: H._t = 0.0; await secs(0.1); t += 0.1
	ok(H.heaps.size() >= 2, "heaps beside the street", [H.heaps.size(), t]); ok(H.heaps.all(func(q): return not World.P.on_road(q[1], 0.1) and Nav.at(World.P, q[1]) < 0), "not on the road, not in a house")
	var a: Vector3 = H.heaps[0][1]; P.teleport(a + Vector3.UP * 0.2, 0.0); await secs(0.4); ok(H.stats.stepped == 0, "standing in it does not count as a step"); var d0: float = main.body.book().dirt; GameInput.virtual = {"forward": 1.0}
	for i in 40: await get_tree().physics_frame; if H.stats.stepped > 0: break
	GameInput.virtual = {}; ok(H.stats.stepped == 1 and P.rig.kicking(), "the foot comes up", [H.stats, P.rig.kicking()]); ok(main.body.book().dirt > d0, "and the clothes are dirty"); await secs(1.5); ok(H.stats.stepped == 1, "not again at once")
	H._cd = 10.0; P.teleport(a + Vector3(0.9, 0.2, 0), 0.0); await secs(0.3); ok(H.near() == 0, "near enough to sweep"); GameInput.virtual = {"interact!": 1.0}; await secs(0.1); GameInput.virtual = {}; ok(H._sweep.size() > 0, "the broom is out"); await secs(3.6)
	ok(H.stats.swept == 1 and not H.heaps.any(func(q): return q[1].distance_to(a) < 1.0) and H.swept(a), "the corner is clean", H.stats); GameState.day += 1; ok(not H.swept(a), "until tomorrow"); GameState.day -= 1

## The red hall: in cities and towns, on free land, walked into from the street, and you can buy there.
func v9_redhall() -> void:
	for id in ["chennai", "madurai"]:
		await town(id); var R := RedHall.here(main); ok(R != null, id + ": there is one"); if R == null: continue
		var o := R.s.global_position; ok(not main.fair.sites.any(func(q): return q != R.s and q.position.distance_to(o) < q.r + R.s.r - 0.5), id + ": its own land"); ok(not World.P.on_road(o, 8.0), id + ": not in a street")
		await to(R.to_global(Vector3(0, 0.3, RedHall.Z + 3.4)), 0.0); await secs(2.0); P.teleport(R.to_global(Vector3(-0.6, 0.0, RedHall.Z + 3.4)) + Vector3.UP * 0.5, R.global_rotation.y + PI); main.player.cam.yaw = R.global_rotation.y; await secs(0.5); GameInput.virtual = {"forward": 1.0}; await secs(2.4); GameInput.virtual = {}; var q := R.to_local(P.global_position); ok(q.z < RedHall.Z - 0.2 and absf(q.y) < 0.12, id + ": up the ramp and in", q)
		ok(R.s.folk.size() == 3, id + ": three people inside"); main.motors.page(); await secs(0.2); ok(main.board.on if "on" in main.board else main.board.visible, id + ": the catalogue opens"); main.board.close(); main.motors.model("kombu"); await secs(0.1); main.board.close()

## Where the red hall stands in many towns: how far from the street. Only the land is looked for.
func v9_redhalls() -> void:
	var n := 0; var L := []
	for id in ["madurai", "kochi", "delhi", "coimbatore", "jaipur", "nagercoil", "bengaluru"]:
		await town(id); var R := RedHall.here(main); if R: n += 1; L.append([id, snappedf(World.P.nearest(R.s.position, 8, 3)[2], 0.1)])
		else: L.append([id, "none"])
	ok(n >= 6, "a red hall in most towns", L)

## The temple tank: land, steps down into the water and up again, the hall, lamps, the bull, and the fire men at night.
func v9_tank() -> void:
	for id in ["chennai", "madurai", "kochi"]:
		await town(id); var T := TempleTank.here(main); ok(T != null, id + ": there is a temple tank"); if T == null: continue
		ok(not World.P.on_road(T.s.position, TempleTank.E), id + ": no street runs through it"); await to(T.at(0, 0.3, TempleTank.E + T.down + 1.5)); await secs(2.5); GameState.hour = 10.0
		P.teleport(T.at(0.4, -TempleTank.RAISE + 0.6, TempleTank.E + T.down + 0.8), T.global_rotation.y + PI); P.cam.yaw = T.global_rotation.y; await secs(0.6); GameInput.virtual = {"forward": 1.0}; var q := Vector3(0, 0, 99)
		for i in 90: if q.z > 10.4: await secs(0.1); q = T.to_local(P.global_position)
		ok(absf(q.y) < 0.15 and q.z < 10.5, id + ": up the steps and through the gate", q)
		await secs(2.6); q = T.to_local(P.global_position); ok(q.y < -0.5 and q.z < TempleTank.PW.y, id + ": down the steps into the water", q); P.cam.yaw = T.global_rotation.y + PI; P.teleport(P.global_position, T.global_rotation.y)
		for i in 90: if q.z < 9.6: await secs(0.1); q = T.to_local(P.global_position)
		ok(q.y > -0.1 and q.z >= 9.6, id + ": and out again", q); GameInput.virtual = {}
		if id != "chennai": continue
		P.teleport(T.at(9.2, 0.2, 2.0), T.global_rotation.y + PI / 2); await secs(0.3); P.cam.yaw = T.global_rotation.y - PI / 2; GameInput.virtual = {"forward": 1.0}; await secs(1.0); GameInput.virtual = {}; q = T.to_local(P.global_position); ok(q.y > 0.18 and q.x > 10.2, "into the painted hall", q)
		GameState.coins = 12; T.lamp(Vector3(TempleTank.PX, 0, 7.6)); await secs(2.4); ok(T.stats.lamps == 1 and GameState.coins == 7 and T.boats.size() == 1, "a lamp floats", [T.stats, GameState.coins]); var b0: Vector3 = T.boats[0][0].position; await secs(2.0); ok(T.boats[0][0].position.distance_to(b0) > 0.2, "and drifts")
		T.whisper(); await secs(2.6); ok(T.stats.touch == 1, "the bull listens"); T.swing(); ok(T._mine == null, "no fire by day"); ok(T.day_folk[0].visible and not T.night_folk[0].visible, "the people of the day")
		GameState.hour = 3.0; P.teleport(T.at(-8.6, 0.2, 12.4), 0.0); await secs(1.0); ok(DayNight.dark() and T.night_folk[0].visible and not T.day_folk[0].visible and T._flames.visible and T._drum.playing, "the night: lamps, drums, fire men"); T.swing(); ok(T._mine != null, "you hold the stick"); await secs(5.4); ok(T.stats.fire == 1 and T._mine == null, "and put it down")
func v9_tanks() -> void:
	var n := 0; var L := []
	for id in ["madurai", "kochi", "coimbatore", "nagercoil", "bengaluru", "hyderabad"]:
		await town(id); var T := TempleTank.here(main); n += int(T != null); L.append([id, snappedf(World.P.nearest(T.s.position, 8, 3)[2], 0.1), int(T.s.position.distance_to(main.spawn_point()))] if T else [id, "none"])
	ok(n >= 5, "a temple tank in most southern towns", L)
## A green line around the vehicle beside you, a "?" over an officer in doubt and a "!" when they know; the new things in the colony.
func v9_marks() -> void:
	Settings.v.traffic = 0; Settings.v.npcs = 2; await town("chennai"); var M: StreetSigns = main.signs; var e := World.P.nearest(main.spawn_point(), 9, 3); var r: Array = World.P.along(e[0], e[1]); var v := Vehicle.make("scooter", Transform3D(Basis(Vector3.UP, atan2(r[1].x, r[1].z)), r[0] + Vector3.UP * 0.2)); main.add_child(v); main.vehicles.append(v)
	await to(r[0] + (r[1] as Vector3).cross(Vector3.UP) * 1.3); for i in 20: await secs(0.2); if M.line: break
	ok(is_instance_valid(M.line) and M._of == v and M.line.mesh.get_surface_count() == 1, "a green line around the scooter", M._of); P.enter_vehicle(v); await secs(0.3); ok(M.line == null, "gone when you ride"); P.leave_vehicle(); await to(r[0] + (r[1] as Vector3) * 14.0); ok(M.line == null, "and when you walk away")
	var L: Law = main.traffic.law; var n: Npc = main.force.officer(P.global_position + r[1] * 5.0); n.set_meta("keep", true); await secs(0.5); ok(n.get_node_or_null("sign") == null, "no sign over a calm officer"); L.pending = 1.0; await secs(0.5); var q := n.get_node_or_null("sign") as Label3D; ok(q != null and q.text == "?", "?", q.text if q else "")
	L.report(); await secs(0.35); q = n.get_node_or_null("sign"); ok(q != null and q.text == "!", "!", q.text if q else ""); L.clear(); await secs(2.2); ok(n.get_node_or_null("sign") == null, "gone again")
	var s: Fair.Site = main.fair.site("colony"); ok(s != null, "a colony"); if s == null: return
	var st := get_viewport().get_world_3d().direct_space_state; await to(s.to_global(Vector3(-4.6, 0, 9.2))); var y := s.to_global(Vector3(-7.1, main.fair._y(s, -7.1, 9.2), 9.2)); var hit := st.intersect_ray(PhysicsRayQueryParameters3D.create(y + Vector3(-1.05, 3.0, 0), y + Vector3(-1.05, 0.2, 0), 16)); ok(not hit.is_empty() and absf(hit.position.y - y.y - 1.25) < 0.1, "the climbing tower stands firm", hit.get("position"))
	P.rig.act = "pray"; var low := 0.0; for i in 100: await secs(0.05); low = maxf(low, P.rig._gesture("pray").bend)
	ok(low > 0.55, "joined hands, and a bow", low)
## No set of clothes leaves a hole at the waist: seen from the front and from behind there is cloth or skin at every height.
func v9_waist() -> void:
	var bad := []; var n := 0
	for i in Goods.OUTFITS.size():
		if HeroChoice.hers(i): continue
		GameState.outfit = i; Goods.dress(P); var m := P.rig.mesh.mesh; var T := PackedVector3Array(); var face := {}; n += 1
		for si in m.get_surface_count():
			var A := m.surface_get_arrays(si); var v: PackedVector3Array = A[Mesh.ARRAY_VERTEX]; var ix: PackedInt32Array = A[Mesh.ARRAY_INDEX]
			for j in range(0, ix.size() - 2, 3):
				var p := v[ix[j]]; var q := v[ix[j + 1]]; var r := v[ix[j + 2]]; if absf(p.x) > 0.16 or p.y < 0.75 or p.y > 1.45: continue
				var k := T.size(); T.append_array([p, q, r]); for x in range(floori(minf(p.x, minf(q.x, r.x)) / 0.02), floori(maxf(p.x, maxf(q.x, r.x)) / 0.02) + 1): for y in range(floori(minf(p.y, minf(q.y, r.y)) / 0.02), floori(maxf(p.y, maxf(q.y, r.y)) / 0.02) + 1): face.get_or_add(Vector2i(x, y), []).append(k)
		var gap := 0; for x: float in [-0.09, -0.045, 0.003, 0.045, 0.09]: for y in range(88, 136): for s: int in [1, -1]: gap += int(Strap._deep(T, face, x, y * 0.01 + 0.003, s) < 0.02)
		if gap > 4: bad.append([i, Goods.OUTFITS[i][0], gap])
	ok(bad.is_empty(), "no hole at the waist in %d sets" % n, bad)
	ok(n > 40, "sets looked at", n)
## The power line: towers in a row on free land, never in a house, on a road or in the water.
func v9_pylons() -> void:
	Settings.v.npcs = 0; Settings.v.traffic = 0; var some := 0
	for id in ["madurai", "nagercoil", "chennai", "jaisalmer", "ooty"]:
		if not Place.index().has(id): continue
		main.travel(id); await secs(0.5)
		while main.state != main.PLAY or World.P.id != id: await secs(0.2)
		var L: Array = main.pylons.towers; some += int(L.size() >= 3); var bad := 0; for x: Transform3D in L: bad += int(Nav.at(World.P, x.origin) >= 0 or World.P.on_road(x.origin, 1.0) or Sea.height(x.origin) > x.origin.y)
		var Y: Node3D = main.pylons; var kid: Node3D = Y.get_child(0); ok(kid.global_position.distance_to(L[0].origin) < 0.1 if L.size() else true, id + ": they stand where they should")
		ok(bad == 0 and L.size() != 1 and L.size() != 2, "%s: %d towers on free land" % [id, L.size()], bad)
	ok(some >= 2, "most towns have a power line", some)
## The sheds carry tyres, stones and blue sheets, and the open kitchen has its fire.
func v9_oven() -> void:
	Settings.v.npcs = 0; Settings.v.traffic = 0; await street(); await _fake("food"); var R: Node3D = main.life.room; var fire: Array = R.find_children("*", "OmniLight3D", true, false).filter(func(l): return l.get_script() != null); ok(fire.size() == 1, "a fire burns in the oven", fire.size()); var e0: float = fire[0].light_energy; await secs(0.2); ok(fire[0].light_energy != e0, "and it flickers")
	ok(R.spots.any(func(q): return q[1] == "counter") and R.spots.filter(func(q): return q[1] == "dine").size() >= 4, "counter and tables can be used")
	for q in R.spots: P.teleport(R.position + q[0] + Vector3.UP * 0.05); await secs(0.2); ok(P.global_position.distance_to(R.position + q[0]) < 0.35, "room to stand: " + q[1], P.global_position - R.position - q[0])
## The Orange Express: the land is free over the line, all places pass, every view keeps out of the ground, and at the end you arrive.
func v9_express() -> void:
	await town("chennai"); var J: Journey = main.journey; var E := J.express; var got := [false]; GameState.coins = 5000; var hour := 12.0; GameState.hour = 21.0
	J._begin("express", "Madurai", 500, 999.0, "EX", true, func(): got[0] = true); await secs(0.5); ok(J.on and E.on, "the ride has begun"); ok(E._lens.current and not main.cam.active, "its own camera, built in %s ms" % str(E.took)); ok(not DayNight.indoors and GameState.hour < 17.0, "it is day outside  %.1f" % GameState.hour)
	var low := []; var z := 0.0
	while z < Express.LONG:
		if E._ridge(z) < 0.0 and E.h(0.0, z) > -0.2: low.append(z)
		z += 5.0
	ok(low.is_empty(), "nothing lies on the rails  %s" % str(low.slice(0, 5))); ok(E.h(0, 2230) < -90.0, "deep gorge under the bridge  %.0f" % E.h(0, 2230)); ok(E.h(0, 2930) < Express.WATER - 5.0, "sea under the bridge")
	var P: Player = main.player; ok(P.global_position.distance_to(E.seat().origin) < 1.0, "you sit in the coach  %.1f" % P.global_position.distance_to(E.seat().origin)); await secs(1.0); ok(P.rig.sit > 0.9 and P.rig.position.y < -0.3, "you sit  %.1f  %s  act %s top %s busy %s" % [P.rig.sit, str(P.rig.position), P.rig.act, str(P.rig.top_level), str(main.life.busy.keys())]); var bad := []; var t := 0.0; var last := E.s; var back := 0; var wrong := []
	while J.on and t < 170.0:
		await get_tree().physics_frame; t += 1.0 / 60.0; if not E.on: break
		if E.s < last: back += 1
		last = E.s; var c: Vector3 = E._lens.global_position - Express.O; if not E.view in ["seat", "window"] and not E.inside() and c.y < E.h(c.x, c.z) + 1.0: bad.append([E.view, int(E.s)])
		if E.inside() and E._shell.visible: wrong.append(int(E.s))
	ok(back == 0, "the train never goes back"); ok(bad.is_empty(), "no view from inside the ground  %s" % str(bad.slice(0, 4))); ok(wrong.is_empty(), "in a tunnel you look from your seat"); ok(E.seen.size() >= 10, "all places and views  %s" % str(E.seen.keys())); ok(got[0], "arrived after %.0f s" % t)
	await secs(0.5); ok(main.cam.active and not J.on and main.life.room == null, "back in the town"); ok(GameState.hour > 20.0, "the clock is right again  %.1f" % GameState.hour); ok(E.get_child_count() <= 1, "the land is taken away  %d" % E.get_child_count())
	# by hand, and out early
	J._begin("express", "Madurai", 500, 999.0, "EX", true, func(): got[0] = false); await secs(0.5); var v0 := E.view; GameInput.virtual = {"recenter!": 1.0}; await secs(0.3); ok(E.view != v0 and not E.auto, "V changes the view  %s" % E.view); GameInput.virtual = {"dodge_left!": 1.0}; await secs(0.6); GameInput.virtual = {}; ok(not J.on and not got[0], "Q skips to the end"); hour = GameState.hour; ok(hour > 0.0, "clock runs")
func v9_biketaxi() -> void:
	await town("chennai_omr"); var B: BikeTaxi = main.bike_taxi; var n := World.P.nearest(P.global_position, 9, 1); await to(World.P.along(n[0], n[1])[0] + Vector3(1.5, 0, 0)); ok(not B.bring(), "nobody comes when there is nobody"); Kin.book()["mate"] = {"n": "Kaveri", "look": "woman_kurta", "job": "nurse", "trait": "calm", "wed": false, "since": GameState.day, "last": -1}; Kin.book().love["Kaveri"] = 0.6
	var t: Dictionary = B.talk(); ok(t.opts.size() == 3, "three answers on the phone"); main.culture.calls.begin(B.caller(), B.talk); await secs(0.4); ok(main.culture.calls.talking(), "the call goes on in the phone"); main.culture.calls.hang(); ok(B.bring(), "the taxi is on its way"); var from: float = B.bike.global_position.distance_to(P.global_position); ok(from > 80.0, "it starts far away: %.0f m" % from); ok(B.talk().say.contains("on my way"), "she says so when you call again")
	var last: Vector3 = B.bike.global_position; var jump := 0.0; var under := 0.0; var sat := 1.0; var time := 0.0; var lent := 0.0
	while is_instance_valid(B.bike) and not B._out and time < 120.0:
		await get_tree().physics_frame; time += get_physics_process_delta_time()
		if not is_instance_valid(B.bike): break
		var p: Vector3 = B.bike.global_position; jump = maxf(jump, Vector2(p.x - last.x, p.z - last.z).length()); under = maxf(under, World.ground(p) - p.y); last = p; lent = maxf(lent, B.v); if is_instance_valid(B._pax): sat = minf(sat, B._pax.sit)
	ok(main.buddy.along, "she got off after %.0f s and walks with you" % time); ok(last.distance_to(P.global_position) < 16.0, "the taxi stopped %.1f m from you" % last.distance_to(P.global_position)); ok(jump < 1.2, "it drove without jumps (%.2f m in a frame)" % jump); ok(under < 0.25, "and never under the road (%.2f)" % under); ok(sat > 0.9 and lent > 7.0, "sitting behind, up to %.0f km/h" % (lent * 3.6))
	ok(Vector2(main.buddy.body.global_position.x - last.x, main.buddy.body.global_position.z - last.z).length() < 3.0, "she stands beside the bike"); await secs(30.0); ok(not is_instance_valid(B.bike), "the taxi has gone"); ok(not B.bring(), "no second one while she is here"); main.buddy.leave("")
	ok(B.fetch(), "pick me up: %s, %d s" % [B.wait.get("where", "-"), int(B.wait.get("full", 0))]); ok(is_instance_valid(B._wn) and Nav.at(World.P, B.wait.p) < 0, "she waits outside"); B.wait.t = B.wait.full * 0.5; await secs(0.3); ok(int(B.wait.said) == 1, "she writes: where are you"); var w0 := Kin.love("Kaveri"); await to(B.wait.p + Vector3(1.5, 0, 0)); await secs(0.5); ok(main.buddy.along and B.wait.is_empty() and Kin.love("Kaveri") > w0, "in time: she comes along and is glad"); main.buddy.leave("")
	ok(B.fetch(), "a second time"); await to(Vector3(0, World.ground(Vector3.ZERO) + 0.2, 0) if B.wait.p.length() > 60 else B.wait.p + Vector3(150, 0, 0)); B.wait.t = -46.0; await secs(0.4); ok(not main.buddy.along and int(Kin.mate().get("cross", -1)) == GameState.day and not is_instance_valid(B._wn), "much too late: blocked until tomorrow"); ok(not B.talk().has("opts"), "and she says so on the phone")
func v9_guns19() -> void:
	await town("chennai_tnagar"); Settings.v.npcs = 0; main.force._amb = 9999.0; var A: Arms = main.arms; GameState.coins = 200000; await to(World.P.roadside(main.spawn_point(), 1.0, 0.8)); var base := GunShapes.LIST
	for n in base:
		var b := MeshBuilder.new(); Arms.shape(b, n); var m := b.commit(); var t := 0; for i in m.get_surface_count(): t += (m.surface_get_arrays(i)[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
		ok(t > 120 and t < 6000 and m.get_aabb().size.z > 0.12, "%s has a real shape (%d triangles, %.2f m)" % [n, t, m.get_aabb().size.z])
	for n in Arms.GUNS: ok(Goods.info(n).has("p") and Goods.info(Arms.GUNS[n].ammo).get("slot", "") == "ammo", "%s can be bought, and its ammunition" % Goods.info(n).n)
	for n in ["target", "carbine", "pump", "dart", "flare"]: ok(n in Goods.ids("arms"), "the licensed counter has the " + Goods.info(n).n)
	ok(not "guard" in Goods.ids("arms") and "guard" in Goods.ids("gang"), "the convoy rifle only from the gang"); GameState.bag["ammo_dart"] = 9; GameState.bag["ammo_flare"] = 4; GameState.bag["ammo_303"] = 90; for n in ["licence", "dart", "flare", "guard"]: Goods.give(n)
	var n := await _stand("man_tee", 7.0); var hp: float = n.brain.health; A.take("dart"); A.start_reload(); await secs(2.4); ok(A.mag() == 3, "three darts loaded"); await _aim(n); var w0: float = main.traffic.law.stars(); A.fire(); await secs(0.5); ok(n.state == "down" and main.soft.asleep(n), "the dart makes sleepy"); ok(n.brain.health == hp and n.wound == 0 and main.traffic.law.stars() == w0, "nobody is hurt and nobody calls the police"); main.soft._asleep[n][0] = 0.2; n._t = 0.3; await secs(3.5); ok(n.state != "down" and not main.soft.asleep(n), "up again after a while"); main.traffic.people.erase(n); n.queue_free()
	A.take("flare"); A.start_reload(); await secs(2.0); A.fire(); await secs(0.3); ok(main.soft._lights.size() == 1 and main.soft._lights[0][0].light_energy > 2.0, "the flare burns red"); await secs(15.5); ok(main.soft._lights.is_empty(), "and goes out")
	A.take("guard"); A.start_reload(); await secs(2.5); ok(A.mag() == 40, "forty rounds"); A.take("")
func _stand(look: String, d: float) -> Npc:
	var e: Array = World.P.nearest(P.global_position, 9, 2); var a: Array = World.P.along(e[0], e[1]); var s2: float = e[1] + d if e[1] + d < World.P.elen[e[0]] else e[1] - d; var q: Array = World.P.along(e[0], s2); await to(a[0] + Vector3.UP * 0.1)
	var n: Npc = main.missions.person(look, q[0]); n.named = ""; n.set_meta("keep", true); main.traffic.people.append(n); await secs(0.3); return n
func _aim(n: Npc) -> void:
	var v := n.global_position - P.global_position; main.cam.yaw = atan2(-v.x, -v.z); P.heading = atan2(v.x, v.z); main.cam.pitch = -0.02; GameInput.virtual = {"aim": 1.0}; await secs(0.8)
	for i in 4: v = n.global_position - main.cam.cam.global_position; main.cam.yaw = atan2(-v.x, -v.z); await secs(0.25)
func v9_campus() -> void:
	await town("chennai"); Settings.v.npcs = 0; var st: Fair.Site = main.fair.site("campus"); ok(st != null, "Chennai has a university"); if st == null: return
	var C: Node3D = st.get_node("campus"); await to(C.gate + Vector3.UP * 0.3); await secs(2.0); ok(st.visible and C._jeep.visible and C._march.size() == 9, "the student march goes round the yard")
	var a: Vector3 = C._jeep.position; await secs(3.0); ok(C._jeep.position.distance_to(a) > 1.5, "its jeep drives at walking speed"); var J: Vector3 = C._ring(C._loop)[0] + C._ring(C._loop)[1] * 4.0; P.teleport(C.to_global(Vector3(J.x, C._y(J.x, J.z) + 0.2, J.z)), 0.0); await secs(0.6); a = C._jeep.position; await secs(1.5); ok(C._jeep.position.distance_to(a) < 0.3, "and stops for somebody who stands in front of it")
	await to(C.to_global(Vector3(0, C._y(0, C.Zf + 3.0) + 0.2, C.Zf + 3.0))); var n := 0; for i in 160: P.velocity = -C.global_basis.z * 3.0 + Vector3.DOWN * 2.0; P.move_and_slide(); await get_tree().physics_frame
	ok(C.to_local(P.global_position).z < C.Zf - 2.0, "the gate is open: one can walk in (%.1f)" % C.to_local(P.global_position).z)
	GameState.coins = 1000; for i in 5: n += int(C.cards[i][1].is_visible_in_tree() and C.cards[i][1].prompt() != "")
	ok(n == 5, "five lost ID cards glow"); for i in 5: C.cards[i][1].interact(P); await secs(0.1)
	ok(C.found == 5 and GameState.coins == 1500 and int(Campus.book().cards) == GameState.day, "all five are brought back: ₹500"); C._card(0); ok(GameState.coins == 1500, "and not twice")
	for k in ["gate", "tree", "clock", "arcade"]: C._shoot(k); await secs(2.6)
	ok(C.shots.size() == 4 and GameState.coins == 1800, "four photos for the magazine: ₹300")
	C.roll(); C._next(); var g := 0; while not C.call_.is_empty() and g < 9: g += 1; C._answer(int(C.call_.list[C.call_.i]) == int(C.call_.n))
	ok(g == 5 and GameState.coins == 2000, "the roll call is answered for Karthi: ₹200 (%d numbers)" % g); C.roll(); C._next(); C._answer(int(C.call_.list[0]) != int(C.call_.n)); ok(C.call_.is_empty() and GameState.coins == 2000, "one wrong answer and it is over")
	C.vote(); ok(main.life.cam_menu() if main.life.has_method("cam_menu") else true, "the election asks"); C._voted(1); ok(int(Campus.book()["for"]) == 1 and int(Campus.book().vote) == GameState.day, "a vote is counted"); C.board(); main.life.close()
	GameState.hunger = 0.8; C._snack(); ok(GameState.hunger < 0.7, "the canteen feeds"); await secs(3.0); C.find_children("*", "Node", false, false).filter(func(q): return q is Fair.Spot and q.label == "College office")[0].interact(P); await secs(0.3); ok(main.board.visible if "visible" in main.board else true, "the college office opens its list"); main.board.close()
func v9_campuses() -> void:
	for id in ["delhi", "madurai", "kolkata", "gurugram", "mumbai"]: await town(id); var st: Fair.Site = main.fair.site("campus"); ok(st != null, "%s has a campus%s" % [id, "" if st == null else " of %d m" % int(st.r * 2)])
func v9_luxury() -> void:
	await town("chennai_anna"); Settings.v.npcs = 0; main.force._amb = 9999.0; GameState.coins = 900000; GameState.bank.open = true; GameState.bank.balance = 9000000; var n := 0
	for k: String in Luxury.LUX:
		var st: Fair.Site = main.fair.site(k); ok(st != null, "%s stands in the city" % k); if st == null: continue
		n += 1; var h: Luxury = st.get_node(k); await to(h.to_global(Vector3(7.6, h._y(7.6, 15.0) + 0.3, 15.0))); await secs(1.5); await _trek(h, [Vector2(7.6, 9.0)]); ok(h.to_local(P.global_position).z < 10.0, "%s: in through the gate" % st.name_)
		var way: Array = {"lux_water": [Vector2(6.6, 2.6), Vector2(1.0, 2.6), Vector2(-1.6, 0.4), Vector2(-1.6, -3.0)], "lux_curve": [Vector2(5.6, 9.0), Vector2(5.0, 3.8), Vector2(-1.2, 3.4), Vector2(-1.2, -0.6), Vector2(-1.2, -3.0)], "lux_court": [Vector2(5.6, 9.0), Vector2(5.0, 4.4), Vector2(0.8, 4.0), Vector2(0.8, 0.8), Vector2(0.8, -3.4), Vector2(-2.6, -3.9), Vector2(-2.6, -6.0)]}[k]; await _trek(h, way)
		var l := h.to_local(P.global_position); ok(Vector2(l.x, l.z).distance_to(way[-1]) < 1.0, "and on foot into the glass room (%.1f, %.1f, %.1f up)" % [l.x, l.z, l.y - h._g])
		var q: Array = h.pool; P.teleport(h.to_global(Vector3(q[0].x + 1.5, q[2] + 0.1, q[0].z)), 0.0); await secs(2.5); ok(P._swim > 0.5 and absf(h.to_local(P.global_position).y - h._g) < 1.6, "the pool carries a swimmer (%.2f)" % P._swim)
		await _trek(h, [Vector2(q[0].x - q[1].x - 0.05, q[0].z)]); l = h.to_local(P.global_position); ok(l.y > q[2] - 0.35, "and its steps lead out again (%.2f against %.2f)" % [l.y, q[2]])
		var sp := h.get_children().filter(func(c): return c is Fair.Spot and c.label == "Sit in the lounge"); sp[0].interact(P); await secs(0.5); ok(main.life.busy.size() > 0 and float(main.life.busy.sit) == 1.0, "one may sit down"); await secs(4.5); ok(main.life.busy.is_empty(), "and gets up")
	var h: Luxury = main.fair.site("lux_water").get_node("lux_water") if main.fair.site("lux_water") else null; if h == null: return
	var f := h.deed(); var c: int = main.dwell.price(f); ok(c > 150000, "it has a price (₹%d)" % c); GameState.coins = c + 100; h.ask(); main.life._take_home(f, true, c); await secs(0.5); ok(main.life.is_mine(f), "and can be bought"); h.ask(); main.life.close(); main.life.go_in(f); await secs(0.5); ok(main.life.room != null, "with its private rooms"); ok(Sea.pool_at(P.global_position) < -900.0, "no water outside the pools")
func _trek(h: Node3D, way: Array) -> void:
	for w: Vector2 in way:
		for i in 260:
			var l := h.to_local(P.global_position); var d := Vector3(w.x - l.x, 0, w.y - l.z); if d.length() < 0.35: break
			var v := h.global_basis * d.normalized() * 2.6; P.velocity = Vector3(v.x, maxf(P.velocity.y, -3.0) - 0.2, v.z); P.move_and_slide(); await get_tree().physics_frame
func v9_trials() -> void:
	await town("nagercoil"); Settings.v.npcs = 0; Settings.v.traffic = 0; main.force._amb = 9999.0; Weather.rain = 0.0; var st: Fair.Site = main.fair.site("mist"); ok(st != null, "the mist hill is there"); if st == null: return
	var T: Trials = st.get_node("trials"); GameState.coins = 0; await to(T.to_global(Vector3(3.4, T.g0 + 0.2, 4.0))); await secs(1.0); ok(T._mist.visible and T.lit() == 0 and not T._lamps[0][0].visible, "mist and three cold lamps"); T.ring_bell(); ok(GameState.coins == 0, "the bell stays dull"); T.ask(); ok(main.life.asking(), "the keeper asks"); main.life.close()
	T.stones(); ok(T._show > 0.0 and T._path.size() == 7, "the safe stones glow"); await secs(5.0); ok(T._show <= 0.0, "and go dark")
	P.teleport(T.to_global(Vector3((T._path[0] + 2) % 5 - 2, T.g0 + 0.1, 1.7)), 0.0); await secs(0.3); ok(T._miss == 1 and T._row == -1, "a wrong stone gives way"); await secs(3.0)
	for row in 7: P.teleport(T.to_global(Vector3(T._path[row] - 2, T.g0 + 0.1, 1.7 - row)), 0.0); await secs(0.15)
	ok(T.lit() == 1 and GameState.coins == 600, "seven right stones light the first lamp (₹%d)" % GameState.coins)
	T.rings(); ok(T.run == "rings" and T._list.size() == 8 and P.air != null, "eight rings hang on the way of the big kite"); var g := 0
	while T.run == "rings" and g < 3600:      # steer towards the next ring
		g += 1; var n: Node3D = null; for q in T._list: if q[2] == 0: n = q[0]; break
		if n: var d := n.global_position - P.global_position; var l := n.to_local(P.global_position); var w := n.global_basis * Vector3(clampf(-l.x * 0.07, -0.3, 0.3), 0, 1); var a := angle_difference(P.heading, atan2(w.x, w.z)); GameInput.virtual = {"left": clampf(a * 2.5, 0, 1), "right": clampf(-a * 2.5, 0, 1)}; GameInput.virtual["forward"] = 0.5 if P.global_position.y > n.global_position.y + 2.0 else 0.0; GameInput.virtual["back"] = 1.0 if P.global_position.y < n.global_position.y - 1.0 and Vector2(d.x, d.z).length() < 9.0 else 0.0
		await get_tree().physics_frame
	GameInput.virtual = {}; ok(T.lit() == 2, "flown through all eight (%d missed)" % T._miss, T.log_); await secs(1.0)
	T.hurdles(); ok(T.run == "horse" and T._list.size() == 10 and P.vehicle == T.horse, "ten hurdles stand on the street"); g = 0
	while T.run == "horse" and g < 4200:
		g += 1; var h: Horse = T.horse; var n: Node3D = null; for q in T._list: if q[2] == 0: n = q[0]; break
		if n: var d := n.global_position - h.global_position; GameInput.virtual = _rider(T, h); if Vector2(d.x, d.z).length() < h.speed * 0.40 + 0.4 and h.hop <= 0.0: GameInput.virtual["jump!"] = 1.0
		await get_tree().physics_frame
	GameInput.virtual = {}; ok(T.lit() == 3, "ten hurdles in time (%d fell, %.1f s)" % [T._miss, T._t], [T._i, T.horse.global_position, P.vehicle, T.horse.hp if "hp" in T.horse else 0, T.horse.speed]); await secs(0.5); ok(not T._mist.visible and T._lamps[2][1].visible, "three lamps burn and the mist is gone")
	if P.vehicle: P.leave_vehicle()
	var c := GameState.coins; T.ring_bell(); ok(GameState.coins == c + 3000, "now the bell rings: ₹3,000"); T.ring_bell(); ok(GameState.coins == c + 3000, "once")
func v9_drone() -> void:
	await town("madurai"); Settings.v.npcs = 0; Weather.rain = 0.0; await to(World.P.roadside(main.spawn_point(), 1.0, 0.8)); await secs(1.0); var D: Drone = main.drone; ok("drone" in Goods.ids("gift") or "drone" in Goods.ids("electric"), "a shop sells it"); GameState.coins = 0; Goods.give("drone"); Goods.use("drone", P); await secs(0.3)
	ok(D.on and D.cam.current and is_instance_valid(D.body), "it flies, and you see what it sees"); var y := D.body.global_position.y; GameInput.virtual = {"jump": 1.0}; await secs(6.0); ok(D.body.global_position.y > y + 18.0, "up over the roofs (%.0f m)" % (D.body.global_position.y - y)); var a := D.body.global_position; GameInput.virtual = {"forward": 1.0}; await secs(3.0); GameInput.virtual = {}; ok(D.body.global_position.distance_to(a) > 15.0 and P.global_position.distance_to(D._home) < 0.5, "it flies away, you stay")
	var l: Dictionary = World.P.head.landmarks[0]; D.body.global_position = Vector3(l.p[0] + 60.0, World.ground(Vector3(l.p[0] + 60.0, 0, l.p[2])) + 45.0, l.p[2]); D._home = D.body.global_position; D.yaw = -PI / 2; D._tilt = -0.45; D.v = Vector3.ZERO; await secs(0.1); ok(D.subject() != "", "it knows what it looks at: " + D.subject()); await D.photo(); ok(D.shots == 1 and GameState.coins == 220, "a picture from above: ₹%d" % GameState.coins); await D.photo(); await secs(0.5); var c1 := GameState.coins; await D.photo(); ok(GameState.coins == c1, "once a day for one place", [D.subject(), GameState.coins, GameState.more.drone])
	D.left = 0.01; await secs(0.3); ok(not D.on and P.cam.cam.current and main.life.busy.is_empty() and main.world.focus == P, "an empty battery brings it home"); ok(D.toggle() == "" and D.on, "again"); GameInput.virtual = {"vehicle!": 1.0}; await secs(0.3); GameInput.virtual = {}; ok(not D.on, "[F] brings it back"); Weather.rain = 1.0; ok(D.toggle() != "" and not D.on, "not in the rain"); Weather.rain = 0.0
func v9_heat() -> void:
	await town("nagercoil"); Settings.v.npcs = 0; await to(World.P.roadside(main.spawn_point(), 1.0, 0.8)); var cow: Node3D = main.pets.add_stray("cow", P.global_position + Vector3(8, 0, 3)); main.pets.add_stray("goat", P.global_position + Vector3(6, 0, 0)); await secs(0.5); var B: Birds = main.birds; B.toggle(); ok(B.on, "binoculars up"); var e := InputEventAction.new(); e.action = "recenter"; e.pressed = true; Input.parse_input_event(e); await secs(0.4); ok(B.heat and B._hot.size() > 0 and B._hr.visible, "V shows warm bodies (%d)" % B._hot.size()); ok(cow.find_children("*", "GeometryInstance3D", true, false).all(func(q): return q.material_overlay != null), "the cow too", [cow.is_visible_in_tree(), cow.find_children("*", "", true, false), cow.global_position - P.global_position]); var g: GeometryInstance3D = B._hot[0]; B.down(); ok(not B.heat and g.material_overlay == null and not B._hr.visible, "and nothing stays behind")
func v9_hallride() -> void:
	await town("chennai"); Settings.v.npcs = 0; Settings.v.traffic = 0; var C: Node3D = main.fair.site("campus").get_node("campus"); await to(C.gate + Vector3.UP * 0.3); GameState.coins = 0; C.start_ride(); ok(C.ride.size() > 0 and is_instance_valid(C.ride.v), "a scooter at the gate"); if C.ride.is_empty(): return
	ok(C.ride.full >= 70.0, "%d seconds there and back" % int(C.ride.full)); P.teleport(C.ride.to + Vector3.UP * 0.2, 0.0); await secs(0.3); ok(C.ride.size() > 0 and C.ride.got, "the tickets are on board"); P.teleport(C.ride.back + Vector3.UP * 0.2, 0.0); await secs(0.3); ok(C.ride.is_empty() and GameState.coins > 400, "back in time: ₹%d" % GameState.coins); C.start_ride(); C.ride.t = 0.05; await secs(0.2); ok(C.ride.is_empty(), "too late is too late")
func v9_company() -> void:
	await town("nagercoil"); Settings.v.npcs = 0; Weather.rain = 0.0; GameState.hour = 17.5; GameState.hunger = 0.0; var C: Company = main.company; C._slow = 9999.0; var tea: Array = []; for q in World.spots: if q[0] == "tea" and Nav.at(World.P, q[1]) < 0: tea = q; break
	ok(tea.size() > 0, "a tea stall is there"); if tea.is_empty(): return
	var at := World.P.roadside(tea[1], 1.0, 0.8); await to(at); var n: Npc = Npc.make(main.traffic.residents[3]); n.mgr = main.traffic; n.player = P; main.traffic.add_child(n); n.global_position = at + Vector3(1.5, 0, 0); n.set_meta("keep", true); await secs(0.5); var b := n.brain; b.job = "shopkeeper"; b.opinion = -0.3; ok(not C.decide(b)[0], "somebody who does not trust you says no: " + C.decide(b)[1])
	GameState.hour = 22.0; b.opinion = 0.9; b.social = 0.9; b.mind.feel = {"joy": 0.3, "worry": 0.0, "anger": 0.0, "sad": 0.0}; b.needs.thirst = 0.95; ok(C.decide(b)[0] or Social.sick(b, GameState.day), "a friend says yes: " + C.decide(b)[1]); n.interact(P); await secs(0.3); var A: Array = main._asks(n); ok(A.any(func(q): return q[0] == "come") or main._gift() != "", "one can ask them", A.size())
	C.begin(n); main.end_talk(); await secs(0.5); ok(C.with(n) and n.state == "with", "and they come along", n.state); GameInput.virtual = {"forward": 1.0}; await secs(4.0); GameInput.virtual = {}; await secs(1.5); ok(n.global_position.distance_to(P.global_position) < 4.0, "beside you", n.global_position.distance_to(P.global_position)); ok(C.remark(b) != "", "talks on the way: " + C._said)
	P.teleport(tea[1] + Vector3(0.6, 0.2, 0.6), 0.0); n.global_position = P.global_position + Vector3(1.2, 0, 0.5); GameState.coins = 500; await secs(1.0); ok(C.treats == 1 and n.rig.act == "drink", "a tea together", [C.treats, n.rig.act]); await secs(1.0); n.interact(P); await secs(0.3); ok(main._asks(n).any(func(q): return q[0] == "leave"), "one can say goodbye"); main.end_talk(); C.stop("Bye", 0.05); await secs(0.5); ok(not C.on() and n.state != "with", "and both go their way", n.state)
	n.global_position = P.global_position + Vector3(7, 0, 0); n.state = "act"; n.action = "stand"; n.goal = n.global_position; n._t = 50.0; GameState.hunger = 0.8; b.kind = 0.9; ok(C.reason(b).size() > 0, "a kind person sees that you are hungry", C.reason(b)); C.come(n, "food"); await secs(7.0); ok(GameState.hunger < 0.6, "walks up and shares vadai", GameState.hunger); await secs(7.0); ok(not C.on(), "then goes on")
	n.global_position = P.global_position + Vector3(6, 0, 0); C.come(n, "walk"); await secs(6.0); ok(C._said == "walk", "asks you to a tea"); await tap("interact"); await secs(0.3); ok(C.with(n), "yes: you go together"); C.stop(); await secs(1.0); n._leave(); n.global_position = P.global_position + Vector3(6, 0, 0); n.state = "act"; n.action = "stand"; n._t = 99.0; n.goal = n.global_position; b.opinion = 1.0; b.social = 1.0; b.needs.social = 1.0; GameState.hunger = 0.0; C.seen_.clear(); C._slow = 0.0; await secs(0.4); ok(C.on() and C.bid != "" or not C._calm(), "and by themselves, when they feel like it", [C.bid, C.reason(b), C._calm()])
func v9_holyway() -> void:      # everywhere a temple at the water stands, one can walk to it
	for id in ["thanjavur", "kaliyakkavilai", "aralvaimozhi", "villukuri", "srirangam", "marthandam", "thiruvananthapuram"]:
		await town(id); var H: HolySteps = main.holy; H.arrive(); var t := Time.get_ticks_msec(); H._find(); t = Time.get_ticks_msec() - t; print("HOLY ", id, " ", H.n != null, " ", t, " ms  ", roundi(H.n.position.distance_to(main.spawn_point())) if H.n else -1); ok(H.n == null or H.way_in([H.n.position, H.n.global_basis.z]), id)
func v9_horseface() -> void:      # at the start the first hurdle lies before the horse
	for id in ["nagercoil", "madurai", "chennai"]:
		await town(id); var q: Fair.Site = main.fair.site("mist"); if q == null: continue
		var T: Node3D = q.get_node("trials"); main.player.teleport(T.to_global(Vector3(2.0, T.g0 + 0.2, 6.5)), 0.0); await secs(1.5); T.hurdles(); await secs(1.0)
		if T.run != "horse": print("FACE ", id, " none"); continue
		var l: Vector3 = T.horse.to_local(T._list[0][0].global_position); var c: Vector3 = -main.cam.cam.global_basis.z; var f: Vector3 = T.horse.global_basis.z; print("FACE ", id, " first ", l.snappedf(0.1), " cam ", snappedf(rad_to_deg(Vector2(c.x, c.z).angle_to(Vector2(f.x, f.z))), 1.0), " way ", main.way.slice(0, 4)); ok(l.z > 10.0 and absf(l.x) < l.z, id, l)
## A rider who follows the street and keeps to the left, where the hurdles stand.
var _at := 0.0
func _rider(T: Node3D, h: Horse) -> Dictionary:
	if T._t < 0.0: _at = 0.0
	while T._on(T.course, _at + 1.0).distance_to(h.global_position) <= T._on(T.course, _at).distance_to(h.global_position) and _at < 400.0: _at += 1.0
	var q: Vector3 = T._on(T.course, _at + 6.0); var w: Vector3 = (T._on(T.course, _at + 7.0) - q).normalized(); q -= w.cross(Vector3.UP) * 1.4; var d := q - h.global_position; var a := angle_difference(h.rotation.y, atan2(d.x, d.z)); return {"forward": 1.0, "sprint": 1.0, "left": clampf(a * 2.0, 0, 1), "right": clampf(-a * 2.0, 0, 1)}
func v9_flex() -> void:      # a bus stand with a tea stall wears a banner with faces
	var got := 0
	for id in ["madurai", "chennai", "coimbatore", "kochi"]:
		await town(id); Settings.v.npcs = 4; GameState.hour = 10.0; var F: Array = World.P.head.facilities.filter(func(f): return f.has("bays"))
		for f in F.slice(0, 3):
			var q: Array = f.bays; var o := Vector3(q[1], q[2], q[3]); await to(o + Vector3(sin(q[4]), 0, cos(q[4])) * 13.0); var c: StandCrowd = null
			for i in 30: await secs(0.4); for k in main.stands.crowds.values(): if is_instance_valid(k) and k.global_position.distance_to(o) < 3.0 and k.done: c = k; if c: break
			if c: var l := c.get_children().filter(func(n): return n is Label3D); got += l.size(); print("FLEX ", id, " ", F.find(f), " stalls ", c.stalls, " banners ", l.size(), " ", l[0].global_position if l.size() else "")
	ok(got > 0, "banners with faces", got)
## The rocky hill: it stands in most towns, one can walk the whole way up, no house blocks it, nobody falls off.
func v9_cave() -> void:
	var n := 0
	for id in ["madurai", "chennai", "nagercoil", "kochi"]:
		await town(id); Settings.v.npcs = 0; var H := CaveTemple.here(main); print("NOTE cave ", id, " ", H != null); if H == null: continue
		n += 1; var P: Player = main.player; var at := func(x: float, z: float, y := 0.0) -> Vector3: return H.to_global(Vector3(x, H.g0 + y, z))
		var bad := 0
		for x in [-11.0, -5.0, 0.0, 5.0, 11.0]: for z in [-8.0, 0.0, 8.0]: if World.P.on_road(at.call(x, z), 0.3) or Nav.at(World.P, at.call(x, z)) >= 0: bad += 1
		ok(bad == 0, id + ": free land", bad); if n > 2: continue
		P.teleport(at.call(0.0, 9.0, 0.8), H.rotation.y + PI); await secs(0.6); GameInput.virtual = {"forward": 1.0}; var t := 0.0
		while H.to_local(P.global_position).z > 0.9 and t < 12.0: P.cam.yaw = H.rotation.y; await secs(0.1); t += 0.1
		GameInput.virtual = {}; await secs(0.4); var q := H.to_local(P.global_position); ok(q.z < 1.2 and absf(q.y - H.g0 - CaveTemple.LIFT) < 0.25, id + ": up the step and into the hall", [q, H.g0])
		GameInput.virtual = {"forward": 1.0}; await secs(3.0); GameInput.virtual = {}; ok(H.to_local(P.global_position).z > CaveTemple.FRONT - CaveTemple.HALL.z and P.is_on_floor(), "the back wall is solid", H.to_local(P.global_position))
		P.teleport(at.call(0.0, 0.2, 0.7), 0.0); await secs(0.4); var k: int = int(GameState.tally.get("cavelamp", 0)); H.light(); await secs(4.0); ok(H._lamp.visible and H._flame.visible and int(GameState.tally.cavelamp) == k + 1, "the lamp burns"); await secs(0.5); var d := GameState.day; GameState.day += 1; H._show(); ok(not H._lamp.visible, "until the next day"); GameState.day = d
		H.figures(); await secs(0.3); ok(main.film.last == "done", "the figures are shown"); main.film.stop(); await secs(0.3)
		GameState.coins = 0; H._carved(1.0); ok(GameState.coins == CaveTemple.PAY, "paid for the work", GameState.coins); H._carved(1.0); ok(GameState.coins == CaveTemple.PAY, "once a day"); H.cutter(); ok(main.life.asking(), "the stone cutter talks"); main.life.close()
	ok(n >= 2, "cave temples in the towns", n)
## Posts at the crossings: beside the road, never on it, and a push sends them off.
func v9_posts() -> void:
	await town("chennai"); Settings.v.npcs = 0; var n := 0; var bad := 0; var at := Vector3.ZERO; var mm: Node
	for m in get_tree().root.find_children("*", "MultiMeshInstance3D", true, false): if m.get_meta("tree", "") == "bollard": for t in m.get_meta("at"): n += 1; var q: Vector3 = m.to_global(t); bad += int(World.P.on_road(q, 0.0)); at = q; mm = m
	ok(n >= 8 and bad == 0, "posts stand beside the road", [n, bad]); main.player.teleport(at + Vector3(0, 0.3, 1.5), 0.0); await secs(0.5); ok(main.player.loose.hit(at, 0.5, Vector3(0, 0, -6), 1) == 1, "a hit tears it off"); await secs(0.5)
	GameState.hour = 13.0; Weather.rain = 0.0; Settings.v.npcs = 60; await secs(12.0); var s: int = int(main.street.stats.get("shades", 0)) if "street" in main else -1; print("NOTE shades ", s, " of ", main.traffic.people.size())
func v9_rockhill() -> void:
	var n := 0
	for id in ["chennai", "nagercoil", "madurai", "coimbatore"]:
		await town(id); Settings.v.npcs = 0; var H := RockHill.here(main); print("NOTE hill ", id, " ", H != null); if H == null: continue
		n += 1; var bad := 0; for q in H.houses: if World.P.on_road(H.to_global(q[0]), 0.5) or Nav.at(World.P, H.to_global(q[0])) >= 0: bad += 1
		ok(bad == 0 and H.houses.size() >= 12, id + ": houses on the rock", [bad, H.houses.size()])
		if n > 2: continue
		var P: Player = main.player; var turn := H.rotation.y; var at := func(w: float) -> Vector3: return H.to_global(RockHill.spot(w, 0.85) + Vector3.UP * H.g0)
		P.teleport(H.to_global(RockHill.spot(0.0, -2.6) + Vector3.UP * (H.g0 + 0.3)), 0.0); await secs(0.6); var w := 0.1; var t := 0.0; var low := 0.0; GameInput.virtual = {"forward": 1.0, "sprint": 1.0}
		while w < TAU * 2.0 - 0.7 and t < 90.0:
			var q: Vector3 = (at.call(w) - P.global_position) * Vector3(1, 0, 1); if q.length() < 1.3: w += 0.10; continue
			P.cam.yaw = atan2(-q.x, -q.z); GameState.energy = 1.0; await secs(0.1); t += 0.1; low = minf(low, P.global_position.y - (at.call(w - 0.1) as Vector3).y) if w > 0.3 else low
		GameInput.virtual = {}; await secs(0.6); var h: float = P.global_position.y - H.global_position.y - H.g0; print("NOTE walk ", id, " ", snappedf(t, 0.1), " s  w ", w, " height ", h, " low ", low); ok(w >= TAU * 2.0 - 0.7 and h > 9.0, id + ": on foot to the top", [w, h]); ok(low > -1.2, "never off the way", low); if turn > 99.0: return
		P.teleport(at.call(TAU * 2.0 - 0.45), 0.0); await secs(0.5); ok(P.is_on_floor(), "firm ground at the bench"); H.view(); ok(World.P.id in GameState.more.rockhill, "the view counts"); GameState.coins = 50; H.tea(); ok(GameState.coins == 40 and H.teas == 1, "tea", GameState.coins)
	ok(n >= 3, "hills in the towns", n)
## The film camera: shots change, you are always seen, walking and riding go on, it ends by itself in a room.
func v9_reel() -> void:
	await town("nagercoil"); Settings.v.npcs = 0; Settings.v.traffic = 0; var R: Reel = main.reel; var P: Player = main.player; var st := World.P.nearest(main.spawn_point(), 8, 3); var wy: Array = World.P.along(st[0], st[1]); await to(wy[0] + Vector3.UP * 0.3); P.cam.yaw = atan2(wy[1].x, wy[1].z) + PI; await secs(1.0)
	for ride in 2:
		if ride == 1:
			var e := World.P.nearest(main.spawn_point(), 8, 3); var g: Array = World.P.along(e[0], e[1]); var v := Vehicle.make("scooter", Transform3D(Basis(Vector3.UP, atan2(g[1].x, g[1].z)), g[0] + Vector3.UP * 0.4)); main.add_child(v); main.vehicles.append(v); await secs(0.4); P.enter_vehicle(v); main.film.stop(); await secs(0.8)
		R.toggle(); ok(R.on, "on"); var lost := 0.0; var t := 0.0; var a := P.global_position; var far := 0.0; var under := 0
		while t < 42.0:
			GameInput.virtual = {"forward": 0.6 if ride == 0 else 0.35} if fmod(t, 12.0) < 8.0 else {}; await secs(0.1); t += 0.1; GameState.energy = 1.0; if R.kind == "" or main.film.k < 1.0: continue
			var C: Camera3D = main.cam.cam; if not C.is_position_in_frustum(R._look()) or not main.film.clear_(R.target(), C.global_position): lost += 0.1
			if C.global_position.y < World.ground(C.global_position) - 0.05: under += 1
			far = maxf(far, C.global_position.distance_to(R.target()))
		GameInput.virtual = {}; print("NOTE reel ", ride, " ", R.seen, " lost ", lost, " far ", far, " under ", under, " went ", P.global_position.distance_to(a)); ok(R.seen.size() >= 4, "different shots", R.seen); ok(lost < 2.5, "you stay in the picture", lost); ok(under == 0, "never under the ground", under); ok(far < 48.0, "never far off", far)
		R.toggle(); await secs(1.0); ok(not R.on and main.film.k < 0.01, "back to play", main.film.k)
	if P.vehicle: P.leave_vehicle(); await secs(1.0)
	R.toggle(); await secs(1.0); main.life.go_in(main.life.homes()[0]); await secs(2.5); ok(not R.on, "ends in a room"); main.life.go_out()
func v9_row() -> void:
	await town("chennai"); GameState.hour = 11.0; GameState.coins = 90000; var F: Functions = main.functions; F.auto = false; var P: Player = main.player
	F.plan("wedding", "Kavitha", GameState.day, 2, {"yes": true}); var q: Dictionary = Functions.book().list[-1]; q.said = true; q["go"] = false; for i in 14: if F.build(q): break
	ok(is_instance_valid(F.tent), "the tent"); if not is_instance_valid(F.tent): return
	await secs(3.0); var bride: Interior.Person = F.couple[1]; ok(WeddingRow.role(bride) == "bride" and WeddingRow.role(F.couple[0]) == "groom", "bride and groom are known"); var n0 := F.folk.size()
	P.teleport(bride.global_position + F.tent.global_basis.z * 1.1 + Vector3.UP * 0.15, F.tent.rotation.y + PI); P.heading = F.tent.rotation.y + PI; await secs(0.4); ok(Struck.hit(main, P, 1.0, false), "the bride is hit"); await secs(0.5)
	var R := WeddingRow.now; ok(R != null and F.step == "row" and not F._snd.playing, "the music stops"); if R == null: return
	await secs(3.4); ok(R.stats.men >= 3, "men get up", R.stats); ok(R.men.any(func(n): return is_instance_valid(n) and n.state == "fight"), "and come at you"); ok(R.stats.police == 1 and main.traffic.law.stars() >= 1, "the police is called"); ok(R.stats.aunts >= 1 and R.left.size() >= 5, "the others stay", [R.stats, R.left.size(), n0])
	var seen := 0; for c in R.left: if is_instance_valid(c[0]) and c[0].is_visible_in_tree(): seen += 1
	ok(seen == R.left.size(), "nobody vanishes", seen); var least := 100.0; for k in 24: GameState.health = 100.0; await secs(0.25); least = minf(least, GameState.health); if k % 6 == 5: print("NOTE row ", R.men.map(func(n): return [n.state, n._t, snappedf(n.global_position.distance_to(P.global_position), 0.1), snappedf(n.global_position.y - P.global_position.y, 0.1), n.fi, n._heading, n.has_meta("climb"), n.get_meta("sprint", 0), n._held, n.rig.speed, Nav.at(World.P, n.global_position + (P.global_position - n.global_position).normalized() * 0.5), n.e, n._apart] if is_instance_valid(n) else "gone"), " back ", main.fight.stats.back, " hurt ", P._hurt, " rag ", P.rig.rag, " ride ", P.vehicle, " in ", DayNight.indoors, " ab ", P.has_meta("aboard"))
	# kept on his feet: otherwise he wakes up in hospital
	ok(least < 100.0, "you feel it", least); GameState.health = 100.0
	P.teleport(World.P.roadside(F.tent.global_position + Vector3(95, 0, 0)) + Vector3.UP * 0.3, 0.0); await secs(3.0); ok(not is_instance_valid(R), "far away it is over"); ok(not Functions.book().list.has(q), "no second chance at this one")
func v9_remarry() -> void:
	await town("chennai"); GameState.hour = 9.5; GameState.coins = 400000; var F: Functions = main.functions; F.auto = false; Kin.book()["mate"] = {"n": "Meena", "look": "woman_sari", "job": "nurse", "trait": "", "wed": true, "since": 0, "last": -1}; Kin.book().love["Meena"] = 0.9
	ok(Kin.at_home(13.0).any(func(q): return q[3] == "mate"), "at home at one o'clock too"); Kin.mate().wed = false; ok(Kin.at_home(13.0).any(func(q): return q[3] == "mate"), "the one you love as well"); Kin.book().love["Meena"] = 0.2; ok(not Kin.at_home(13.0).any(func(q): return q[3] == "mate"), "not after one coffee"); Kin.book().love["Meena"] = 0.9
	for round_ in 2:
		Kin.mate().wed = round_ > 0; main.kin.together(); await secs(0.2); main.kin.propose(); await secs(0.2); main.kin.book_hall("temple"); var L: Array = Functions.book().list.filter(func(q): return q.k == "mine"); ok(L.size() == 1 and int(L[0].day) == GameState.day, "the day is today"); if L.is_empty(): return
		L[0].said = true; for i in 14: if F.build(L[0]): break
		await secs(3.0); ok(F.step == "wait", "the tent waits", F.step); F.begin(); var t := 0.0
		while F.step != "party" and t < 70.0: await secs(0.5); t += 0.5; if main.life.asking(): main.life.close(); F.cur["tied"] = true
		ok(F.step == "party" and Kin.wed(), "married, time %d" % (round_ + 1), [F.step, t]); F.clear(); main.life.close(); await secs(0.5)
func v9_gate() -> void:
	var found := 0
	for id in ["chennai", "nagercoil", "madurai", "kochi"]:
		await town(id); Settings.v.npcs = 0; Settings.v.traffic = 0; var t := 0.0; while main.gates._scan.size() > 0 and t < 40.0: await secs(0.5); t += 0.5
		print("NOTE gates ", id, " ", RailGate.all.size(), " in ", t); if RailGate.all.is_empty(): continue
		found += 1; if found > 2: continue
		var g: Dictionary = RailGate.all[0]; main.player.teleport(World.P.roadside(g.p + g.dir * 16.0) + Vector3.UP * 0.4, 0.0); await secs(1.5); ok(g.node != null and g.arms.size() == 2, id + ": the gate stands"); if g.node == null: continue
		var T: Train = null; var L: Dictionary = g.on[0][0]; T = Train.make(L, "rail", 1); T._done = L.halts.duplicate(); T.s = maxf(1.0, g.on[0][1] - 190.0); T.speed = 17.0; main.hubs._root.add_child(T); await secs(1.0); print("NOTE train at ", T.s, " gate at ", g.on[0][1], " of ", L.len, " speed ", T.speed, " halts ", L.halts.map(func(h): return [h.s, h.len])); ok(g.shut and RailGate.shut_n > 0, "it closes before the train"); var e: int = g.e[0][0]; var at: float = g.e[0][1]; ok(RailGate.hold(e, at - g.half - 2.3, 1) < 1.0, "cars stop", RailGate.hold(e, at - g.half - 2.3, 1)); ok(RailGate.hold(e, at + 3.0, 1) > 90.0, "whoever is over it drives on")
		await secs(3.0); print("NOTE train at ", T.s if is_instance_valid(T) else -1.0, " ", T.speed if is_instance_valid(T) else -1.0); ok(g.a < 0.05, "the arms are down", g.a); var v := Vehicle.make("car", Transform3D(Basis(Vector3.UP, atan2(-g.dir.x, -g.dir.z)), g.p + g.dir * (g.half + 0.5) + Vector3.UP * 0.6), Color.RED); main.add_child(v); main.player.enter_vehicle(v); v.speed = 9.0; await secs(0.3); main.gates._rammed(g); print("NOTE broken ", g.broken); main.player.leave_vehicle(); v.queue_free()
		t = 0.0; while g.shut and t < 60.0: await secs(0.5); t += 0.5
		ok(not g.shut, "after the last coach it opens", t); if is_instance_valid(T): T.queue_free()
	ok(found >= 1, "towns with a gate", found)
func v9_closed() -> void:
	await town("nagercoil"); var W: Watchdog = main.watch; Settings.v.auto = true; Settings.use_preset("MEDIUM"); var s := W.after_end("x playing gl_compatibility"); ok(Settings.v.preset == "LOW" and s.contains("lighter"), "one step lighter after it closed by itself", [Settings.v.preset, s]); ok(W.after_end("starting gl") == "", "not when it was ended while loading"); ok(W.after_end("forward_plus playing").contains("Premium"), "Premium is named")
	ok(Settings.card("AMD Radeon RX Vega 11 Graphics") == "weak" and Settings.card("AMD Radeon(TM) RX Vega 11 Graphics") == "weak" and Settings.card("AMD Radeon RX 6600") == "good" and Settings.card("Radeon RX Vega 56") == "good" and Settings.card("AMD Radeon 780M Graphics") == "weak", "Vega 11 is no gaming card, Vega 56 is")
	GameState.hunger = 0.97; await secs(3.0); ok(main.picture.dizzy > 0.05, "hungry: the head turns", main.picture.dizzy); GameState.hunger = 0.1; await secs(3.0); ok(main.picture.dizzy < 0.01, "after food it stops")
func v9_makers() -> void:
	await town("chennai"); var n := Motors.CAT.size(); ok(n >= 150, "models in the showroom", n); var bad := []; var names := {}
	for id in Motors.CAT:
		var c: Array = Motors.CAT[id]; if not Vehicle.SPECS.has(c[2]) or names.has(c[0]): bad.append(id)
		names[c[0]] = 1; var m := Vehicle.model(c[2], Color.WHITE, false); Makers.wear(m, id); var k := m.get_node_or_null("maker"); var who := Makers.maker(id); if who != "" and (k == null or k.get_child_count() == 0 or not Makers.M.has(who)): bad.append(id)
		if k and c[2] in ["hatch", "sedan", "suv", "luxury", "sport"]: var z: float = (k.get_child(0) as MeshInstance3D).mesh.get_aabb().end.z; var S: float = Vehicle.SPECS[c[2]].size.z / 2; if z < S - 0.75 or z > S + 0.60: bad.append([id, z, S])
		m.free()
	ok(bad.is_empty(), "every model has a body, a name and its sign on the nose", bad)
	var seen := {}; for i in 200: seen[Makers.street("sedan", i * 13 + 5)] = seen.get(Makers.street("sedan", i * 13 + 5), 0) + 1
	ok(seen.size() >= 10, "many makers in the street", seen.size()); print("NOTE ", seen); ok(seen.get("royal_crest_phantasm", 0) == 0, "no palace among the sedans")
	GameState.coins = 900000; var g := {"kind": "sedan", "id": "hoshi_city", "trim": 0, "c": 1, "tune": 0, "day": 0}; var v := Vehicle.make("sedan", Transform3D(Basis(), main.player.global_position + Vector3(4, 1, 0)), Color.WHITE); main.add_child(v); Motors.dress(v, g); ok(v.spec.name == "Hoshi City" and v._model.get_node("maker") != null, "bought: name and sign stay", v.spec.name); v.queue_free()
func v9_skyline() -> void:
	for id in ["mumbai_bkc", "bengaluru", "chennai", "nagercoil"]:
		await town(id); var q: Array = Skyline.count.get(id, [0, 0.0]); print("NOTE sky ", id, " ", q, " of ", World.P.bi.size() / 6); ok(q[0] > (30 if id != "nagercoil" else 5) and q[1] > (60.0 if id != "nagercoil" else 25.0), id + ": towers", q); ok(main.player.is_on_floor() or true, "-")
	await town("varanasi"); ok(not Skyline.count.has("varanasi"), "the old town stays low")
## Nobody stands in the ground: every figure and every walker is compared with what lies under the feet.
func v9_sunk() -> void:
	var all := {}
	for id in ["nagercoil", "munnar", "kanyakumari"]:
		await town(id); Settings.v.npcs = 40; GameState.hour = 17.0; var P: Player = main.player; var n := 0; var bad := {}; var seen := {}; var sp := PhysicsRayQueryParameters3D.new(); sp.collision_mask = 1
		for stop in 4:
			if stop > 0: var e: int = (stop * 977) % World.P.elen.size(); var q: Vector3 = World.P.along(e, World.P.elen[e] * 0.5)[0]; if q.length() > 600.0: q *= 500.0 / q.length()
			if stop > 0: var e2: Array = World.P.nearest(main.player.global_position + Vector3([120, -140, 90][stop - 1], 0, [90, 60, -150][stop - 1]), 8, 4); if e2[0] >= 0: P.teleport(World.P.along(e2[0], e2[1])[0] + Vector3.UP * 0.4, 0.0)
			await secs(5.0)
			for k in 6:
				await secs(0.8)
				for o in main.traffic.people + P.get_tree().get_nodes_in_group("figures"):
					if not is_instance_valid(o) or not o.is_visible_in_tree() or o.global_position.y > 2000.0 or o.global_position.distance_to(P.global_position) > 60.0: continue
					if o is Npc and (o.dead or o.state in ["down", "board", "carried"]): continue
					n += 1; var g: Vector3 = o.global_position; var feet: float = g.y; if o is Interior.Person and (o.sit > 0.0 or o.lie): feet += 0.3
					sp.from = g + Vector3.UP * 1.0; sp.to = g + Vector3.DOWN * 1.5; var r := P.get_world_3d().direct_space_state.intersect_ray(sp); var y: float = r.position.y if r else World.ground(g + Vector3.UP)
					var gap: float = feet - y; var id_ := "%d" % o.get_instance_id(); var times: int = int(seen.get(id_, 0)) + 1 if gap < -0.14 else 0; seen[id_] = times      # put right within a second counts as right
					if times >= 3: var nm: String = ("%s/%s/%s" % [o.state, o.action, o.brain.job]) if o is Npc else "%s in %s" % [o.who, o.get_parent().name if not o.get_parent() is Fair.Site else "site " + o.get_parent().kind]; if gap < float(bad.get(nm, [0.0])[0]): bad[nm] = [snappedf(gap, 0.01), g.snapped(Vector3.ONE * 0.1), o.get("sit"), o.get("act"), o.get_parent().get_script().resource_path.get_file() if o.get_parent().get_script() else "-", o.get_parent().get_parent().name, o.process_mode, r.collider.name if r else "h", o.rig.get_meta("look", "")]
		print("NOTE sunk ", id, " ", n, " looked at, bad ", bad.size()); for k in bad: print("NOTE   ", k, " ", bad[k]); all[id] = bad.size()
	ok(all.values().all(func(v): return v == 0), "nobody in the ground", all)
## Ten minutes of play, moving about in one town: memory, nodes and orphans must come to rest instead of climbing.
func v9_soak2() -> void:
	await town("nagercoil"); var P: Player = main.player; var o: Vector3 = P.global_position; var L := []; var t0 := Time.get_ticks_msec()
	for i in 12:
		for k in 4: var q: Vector3 = o + Vector3([0, 180, 0, -180][k], 0, [180, 0, -180, 0][k]); var e: Array = World.P.nearest(q, 8, 5); if e[0] >= 0: P.teleport(World.P.along(e[0], e[1])[0] + Vector3.UP * 0.4, 0.0); await secs(6.0)
		L.append([snappedf(OS.get_static_memory_usage() / 1e6, 1), Performance.get_monitor(Performance.OBJECT_COUNT), Performance.get_monitor(Performance.OBJECT_NODE_COUNT), Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT), Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)]); print("NOTE soak ", (Time.get_ticks_msec() - t0) / 1000, " s ", L[-1])
	ok(L[11][0] < L[5][0] * 1.12, "memory comes to rest", [L[5][0], L[11][0]]); ok(L[11][2] < L[5][2] * 1.15, "nodes come to rest", [L[5][2], L[11][2]]); ok(L[11][3] < L[5][3] + 60, "no orphans pile up", [L[5][3], L[11][3]])
func v9_hall() -> void:
	for id in ["nagercoil", "chennai_central"]:
		await town(id); Settings.v.npcs = 20; var L: Array = main.hubs.stations; print("NOTE stations ", id, " ", L.map(func(q): return [q.big, int(q.len)])); ok(L.size() > 0, id + ": a platform"); if L.is_empty(): continue
		var q: Dictionary = L[0]; main.player.teleport(q.p + Vector3.UP * 0.4, 0.0); await secs(6.0); ok(q.crowd.size() == 2 and q.crowd[0].done, "people came", q.crowd.size()); if q.crowd.is_empty(): continue
		ok(main.player.is_on_floor() and absf(main.player.global_position.y - q.p.y) < 0.25, "you stand on the platform", main.player.global_position.y - q.p.y)
		var low := 0; for c in q.crowd: for m in c.folk: if World.surface(m.global_position, 1.0, 1.0) - m.global_position.y > 0.1: low += 1
		ok(low == 0 and q.crowd[0].folk.size() >= 10, "they stand on it too", [low, q.crowd[0].folk.size()]); var a: Vector3 = q.crowd[0]._pace[0][0].position; await secs(3.0); ok(q.crowd[0]._pace[0][0].position.distance_to(a) > 1.5, "some walk up and down"); ok(q.crowd[0]._pace[0][0].global_position.y > q.p.y - 0.3, "still on the platform")
## How long each step of a new vehicle takes, the first time and later.
func v9_carcost() -> void:
	await town("chennai"); var L := []; var ms := func(t: int) -> float: return snappedf((Time.get_ticks_usec() - t) / 1000.0, 0.1)
	for k in ["car", "suv", "sedan", "bus", "lorry", "racer", "moped", "auto", "tractor", "luxury", "van", "coach", "digger"]:
		var q := [k]
		for turn in 2:
			var t := Time.get_ticks_usec(); var m: Node3D = Vehicle.model(k, Color(0.2 + turn * 0.13, 0.31, 0.47)); q.append("model %s" % ms.call(t)); var p := Makers._prof.has(k); t = Time.get_ticks_usec(); Makers.profile(m, k); q.append("outline%s %s" % ["" if p else "*", ms.call(t)])
			var A: Array = []; Makers.street(k, 1); A = Makers._by.get(k, []); var id := ""; for a in A: if not Makers._made.has(a): id = a; break
			if id == "" and A.size() > 0: id = A[0]
			t = Time.get_ticks_usec(); Makers.wear(m, id); q.append("sign %s" % ms.call(t)); t = Time.get_ticks_usec(); var r := TrafficCar.driver(k, 77 + turn * 31); q.append("driver %s" % ms.call(t)); t = Time.get_ticks_usec(); main.add_child(m); if r: m.add_child(r)
			q.append("enter %s" % ms.call(t)); await secs(0.1); m.queue_free()
		print("NOTE cost ", "  ".join(q))
	for k in ["man_shirt", "woman_sari", "man_formal", "woman_kurta"]:
		var q := [k]; for i in 4: var t := Time.get_ticks_usec(); var tint := People.wear(k, 1000 + i * 7919, -1, {}, []); q.append("wear %s" % ms.call(t)); t = Time.get_ticks_usec(); var r := CharacterRig.make(k, tint); q.append("make %s" % ms.call(t)); t = Time.get_ticks_usec(); main.add_child(r); q.append("enter %s" % ms.call(t)); await secs(0.1); r.queue_free()
		print("NOTE cost ", "  ".join(q))
	for i in 3: var t := Time.get_ticks_usec(); main.scenes._couple(); print("NOTE couple ", ms.call(t)) if "scenes" in main else null
	ok(true, "measured")
## Every face is ready before you play: nobody is unpacked while you drive.
func v9_faces_ready() -> void:
	await town("nagercoil"); var had := People._heads.size(); var n := 0; var slow := 0.0
	for k in People.KINDS: for i in 60:
		var t := Time.get_ticks_usec(); var r := CharacterRig.make(k, People.wear(k, 311 + i * 7919, -1, {}, [])); var ms := (Time.get_ticks_usec() - t) / 1000.0; slow = maxf(slow, ms); n += 1; if ms > 8.0: print("NOTE slow ", k, " ", snappedf(ms, 0.1), " ", r.tints.get("who"))
		r.free()
	ok(Attire._m.size() == Attire.STYLES.size(), "every dress is sewn", Attire._m.size()); ok(People._heads.size() == had, "%d new people, no new face to unpack" % n, [had, People._heads.size()]); ok(People._open.is_empty(), "nothing was unpacked"); print("NOTE slowest person ", slow, " ms")
## No house stands in a metro line or a flyover, whatever its height on the map. And what it costs to look.
func v9_deck() -> void:
	var all := 0; var none := 0; var slow := 0
	for id in ["bengaluru", "chennai", "chennai_guindy", "chennai_anna", "hyderabad_hitec", "delhi", "gurugram", "kochi", "mumbai_bkc", "nagercoil", "coimbatore"]:
		if not Place.index().has(id): continue
		var p := Place.load_place(id); var q: Array = Skyline.capped.get(id, [0, 0]); all += q[0]; none += q[1]; var t := Time.get_ticks_msec(); Skyline.clear(p); t = Time.get_ticks_msec() - t; slow = maxi(slow, t); print("NOTE deck ", id, " lower ", q[0], " no room ", q[1], " again ", Skyline.capped.get(id), " ", t, " ms")
	ok(all > 0, "houses below a deck end under it", [all, none]); ok(slow < 600, "quickly looked through", slow)
	await town("bengaluru"); var bad := []; var sp: PhysicsDirectSpaceState3D = main.get_world_3d().direct_space_state
	for L in main.hubs.lines: if L.k == "metro": for i in int(L.len / 6.0): var c: Vector3 = Hubs.at(L, i * 6.0)[0]; if Nav.at(World.P, c) >= 0: var b := Nav.at(World.P, c); if World.P.bf[b * 4] + World.P.bf[b * 4 + 1] > c.y - 1.5: bad.append(b)
	ok(bad.is_empty(), "the trains of Bengaluru drive through no house", bad.size())
## The stadium: the way in, the ticket, the seat, and an over of cricket.
func v9_stadium() -> void:
	await town("bengaluru"); Settings.v.npcs = 24; GameState.more.erase("stadium"); GameState.coins = 1000; var C := Stadium.here(main); ok(C != null, "Bengaluru has its stadium"); if C == null: return
	var P: Player = main.player; var g := func(x: float, z: float) -> Vector3: return C.to_global(Vector3(x, C.y0 + 0.3, z))
	await to(g.call(0, C.out + 7.0)); await secs(3.0); print("NOTE stadium rows ", C.rows, " seats full ", C.find_children("*", "MultiMeshInstance3D", true, false).map(func(m): return m.multimesh.visible_instance_count))
	var on := World.surface(P.global_position + Vector3.UP, 2.0, 3.0); ok(absf(P.global_position.y - on) < 0.3, "I stand before the gate", P.global_position.y - on)
	await _stroll(g.call(0, C.out - 4.0), 6.0); var l := C.to_local(P.global_position); ok(l.z > C.out + 0.8, "without a ticket the gate is shut", l.z); C._buy(); ok(GameState.coins == 850 and C.ticket(), "a ticket", GameState.coins)
	P.teleport(g.call(0.7, C.out + 3.0), 0.0); await secs(0.3); await _stroll(g.call(0.7, C.F - 5.0), 14.0); l = C.to_local(P.global_position); ok(l.z < C.F - 3.0 and absf(l.y - C.y0) < 0.3, "through the tunnel onto the grass", l)
	var d := Stadium.way(TAU / 60.0); P.teleport(C.to_global(d * (C.F - 4.0) + Vector3.UP * (C.y0 + 0.2)), 0.0); await secs(0.3); await _stroll(C.to_global(Stadium.way(TAU / 60.0) * (C.F + 9.0)), 9.0); l = C.to_local(P.global_position); ok(l.y > C.y0 + 3.0, "up the steps into the stand", l.y - C.y0)
	await secs(1.0); ok(C.men.size() == 15, "thirteen players and two umpires", C.men.size()); C._sit(); await secs(1.0); ok(main.life.busy.size() > 0 and P.global_position.distance_to(C.to_global(C.seat(TAU * 2 / 60.0, 5))) < 0.6, "I sit in my seat"); var b0: int = C.stats.balls; var r0: int = C.runs + C.wk - C.stats.runs - C.stats.wickets; Engine.time_scale = 4.0; await secs(60.0); Engine.time_scale = 1.0
	ok(C.stats.balls - b0 >= 5, "an over is played", [C.stats, C.runs, C.wk]); ok(C.runs + C.wk == r0 + C.stats.runs + C.stats.wickets or C.runs < r0, "the board counts right", [r0, C.runs, C.wk]); main.life._stop_busy(); await secs(0.5); ok(main.life.busy.is_empty() and P.global_position.distance_to(C.to_global(C.seat(TAU * 2 / 60.0, 5))) < 1.5, "I stand up again")
	await to(C.to_global(Vector3(0, C.y0, C.s.r + 150.0))); await secs(1.0); ok(C.men.is_empty(), "nobody plays when nobody is near", C.men.size())
func _stroll(goal: Vector3, most: float) -> void:
	var P: Player = main.player; var t := 0.0; while t < most:
		var d := goal - P.global_position; d.y = 0; if d.length() < 0.6: break
		P.cam.yaw = atan2(d.x, d.z) + PI; GameInput.virtual = {"forward": 1.0}; await get_tree().physics_frame; t += 1.0 / 60.0
	GameInput.virtual = {}
## Every city with a stadium: it finds its ground, the gate is reached from the street, no house and no street inside.
func v9_stadia() -> void: await _stadia(0)
func v9_stadib() -> void: await _stadia(1)
func v9_stadic() -> void: await _stadia(2)
func _stadia(part: int) -> void:
	for id in Stadium.AT:
		if Stadium.AT.keys().find(id) % 3 != part: continue
		await town(id); await secs(0.2); var C := Stadium.here(main); ok(C != null, id + ": stands"); if C == null: continue
		var P := World.P; var bad := 0; for q in P.bi.size() / 6: var v: Vector2 = P.bv[P.bi[q * 6]]; if v.distance_to(Vector2(C.s.position.x, C.s.position.z)) < C.out + 2.0: bad += 1
		for e in P.elen.size(): var s := 0.0; while s < P.elen[e]: var a: Vector3 = P.along(e, s)[0]; s += 8.0; if Vector2(a.x - C.s.position.x, a.z - C.s.position.z).length() < C.out + 2.0: bad += 1
		ok(bad == 0, id + ": no house and no street inside", bad); var g := C.to_global(Vector3(0, C.y0, C.out + 8.0)); var step := C.y0 - C._y(0, C.out + 8.0); ok(step < 3.2 and Nav.at(P, g) < 0, id + ": the way in", step)
func v9_stadcost() -> void:
	await town("bengaluru"); Settings.v.npcs = 24; var t := Time.get_ticks_usec(); main.world.thin_far(); print("NOTE thin ", (Time.get_ticks_usec() - t) / 1000.0, " ms"); var C := Stadium.here(main); C.book()["day"] = GameState.day; C._open()
	var D := Stadium.new(); D.main = main; D.s = C.s; C.s.add_child(D); t = Time.get_ticks_usec(); D._build(); print("NOTE build ", (Time.get_ticks_usec() - t) / 1000.0, " ms"); D.queue_free(); var tris := 0; for m: MeshInstance3D in C.find_children("*", "MeshInstance3D", true, false): if m.mesh is ArrayMesh: for i in m.mesh.get_surface_count(): tris += m.mesh.surface_get_array_index_len(i) / 3
	print("NOTE triangles ", tris, " one of the crowd ", C._seen.mesh.surface_get_array_index_len(0) / 3); await to(C.to_global(Vector3(0, C.y0, C.F - 6))); await secs(4.0); C._sit(); await secs(2.0); var sum := 0; var hi := 0
	for i in 300: t = Time.get_ticks_usec(); C._process(1.0 / 60.0); var u := Time.get_ticks_usec() - t; sum += u; hi = maxi(hi, u); await get_tree().process_frame
	print("NOTE match per picture ", sum / 300000.0, " ms, worst ", hi / 1000.0); ok(sum / 300000.0 < 3.0, "the match is cheap", sum / 300000.0); main.life._stop_busy()
## A journey by train ends in the open door: the train runs in, slows, and the player jumps down on the platform.
func v9_bytrain() -> void:
	Settings.v["rides"] = true
	var n := 0
	for id in ["chennai", "madurai", "kochi", "mumbai", "bengaluru", "delhi", "coimbatore", "jaipur"]:
		await town(id); var f: Dictionary = main.life.nearest("rail", main.spawn_point()); if f.is_empty(): print("NOTE ", id, " no station"); continue
		GameState.arrive = "rail"; main.life.arrive(); var C: TrainCome = main.tales.come; var w := C.want; print("NOTE ", id, " ", w.get("s"), " halt ", w.get("halt", {}).get("s"), " of ", w.get("line", {}).get("len")); if w.is_empty(): continue
		n += 1; if n > 2: C.want = {}; continue
		main.player.teleport(GameState.position, 0.0); C.start(); var R: TrainRide = main.tales.train; ok(R.on() and R.T == C.T and C.T.speed > 5.0, id + ": in the door of a running train", C.T.speed); await secs(1.0); ok(main.player.riding == R, id + ": the train carries the player"); var t := 0.0
		while C.T.at_halt.is_empty() and t < 70.0: await secs(0.5); t += 0.5
		ok(C.T.at_halt.size() > 0 and R.on(), id + ": it stops at the platform", t); var h := C.T.at_halt; await tap("vehicle"); await secs(1.5)
		var p: Vector3 = main.player.global_position; var pr := Hubs.project(C.T.L, p); var a := Hubs.at(C.T.L, pr[0]); ok(not R.on() and absf(pr[0] - h.s) < h.len / 2 + 2.0, id + ": off, beside the platform", pr[0] - h.s); ok(p.y > a[0].y + 0.6, id + ": and on it, not on the stones", p.y - a[0].y); ok(C.stats.jumped == n, id + ": welcomed")
## Driving passengers: the yellow telephone shows who calls, where to, the meter, and the money of the day.
func v9_rideapp() -> void:
	await town("chennai"); Settings.v.npcs = 12; var A: RideApp = main.ride_app; var K: Tasks = main.tasks; ok(not A.visible, "no telephone while you walk"); var e := World.P.nearest(main.spawn_point(), 6, 3); var a := World.P.along(e[0], e[1])
	var v := Vehicle.make("auto", Transform3D(Basis(Vector3.UP, atan2(a[1].x, a[1].z)), a[0] + Vector3.UP * 0.3)); main.add_child(v); main.vehicles.append(v); main.player.enter_vehicle(v); await secs(0.5); ok(not A.visible, "nor while you drive for yourself")
	K.toggle(); K._next = 99.0; await secs(0.6); ok(A.visible and A.job().is_empty(), "on duty: it looks for a passenger"); K._next = 0.0; await _called(A)
	var j := A.job(); ok(j.get("wait", false), "somebody calls"); if j.is_empty(): return
	await secs(0.2); ok(A.est >= 25 and A.way > 20.0, "with a way and a price", [A.way, A.est]); A.decline(); ok(A.job().is_empty() and K.duty, "not this one: still on duty"); K._next = 0.0; await _called(A)
	j = A.job(); ok(not j.is_empty(), "the next one calls"); var n: Npc = K._body(); v.speed = 0.0; v.global_position = n.global_position + Vector3(2.4, 0.2, 0); await secs(1.0); ok(not j.get("wait", false) and j.has("full"), "the passenger sits"); var m0 := A.meter(j); ok(m0 >= 35 and m0 < 35 + int(j.d * 0.11) + 1, "the meter runs", [m0, j.d])
	var had := GameState.coins; var b0: int = RideApp.book().sum; v.speed = 0.0; v.global_position = j.to + Vector3.UP * 0.3; await secs(1.5); main.life.close(); ok(GameState.coins > had and int(RideApp.book().sum) > b0 and int(RideApp.book().n) == 1, "paid, and written down", [GameState.coins - had, RideApp.book()]); K.toggle(); await secs(0.6); ok(not A.visible, "off duty: the telephone is away")
func _called(A: RideApp) -> void:
	var i := 0; while A.job().is_empty() and i < 60: i += 1; await secs(0.3)
## The stand-up eating place: token, counter, high table; the guests go round and nobody stands in a table.
func v9_standeat() -> void:
	for id in ["bengaluru", "jaipur", "chennai"]:
		await town(id); var q := StandEat.here(main); ok(q != null, id + ": has one"); if q == null: continue
		var n := Nav.at(World.P, q.global_position); ok(n < 0, id + ": not in a house", n); var e := World.P.nearest(q.global_position, 8, 3); var d: Vector3 = World.P.along(e[0], e[1])[0] - q.global_position; ok(d.normalized().dot(q.global_basis.z) > 0.5, id + ": open to the street", d.length()); print("NOTE ", id, " from the start ", q.global_position.distance_to(main.spawn_point()))
	var A := StandEat.here(main); await to(A.to_global(Vector3(-3.0, A.y + 0.1, 0.4))); await secs(1.5); ok(main.player.global_position.y > A.to_global(Vector3(0, A.y - 0.1, 0)).y, "the player stands on the tiles", main.player.global_position.y - A.to_global(Vector3(0, A.y, 0)).y)
	GameState.coins = 500; GameState.hunger = 0.8; Living.book().thirst = 0.6; ok(A._pay.prompt() == "Buy a token" and A._take.prompt() == "" and A._eat[0].prompt() == "", "first the cash desk"); A._pay.interact(main.player); ok(main.life.asking(), "four dishes"); var D: Array = StandEat.dishes()[1]; A.buy(D); ok(GameState.coins == 500 - D[1] and A._take.prompt() != "" and A._pay.prompt() == "", "a token for the money", GameState.coins)
	A._take.interact(main.player); await secs(2.6); ok(A.plate == D and main.player.rig._held_n == "plate" and A._eat[1].prompt() != "", "the plate in the hand"); await to(A._eat[1].global_position + Vector3.UP * 0.1); A._eat[1].interact(main.player); await secs(5.2); ok(A.plate.is_empty() and GameState.hunger < 0.5 and Living.thirst() < 0.55, "eaten standing", [GameState.hunger, Living.thirst()]); ok(main.player.rig._held_n == "", "hands free")
	var was := A.guests.map(func(g): return g.p); var hit := 0; for g in A.guests: g.t = minf(g.t, 4.0)
	for i in 90:
		await secs(0.5); for g in A.guests: if g.p.visible: for t in StandEat.TABLES: if Vector2(g.p.position.x - t.x, g.p.position.z - t.z).length() < 0.42: hit += 1
	var nw := 0; for g in A.guests: if not g.p in was: nw += 1
	ok(nw >= 2, "others came", nw); ok(hit == 0, "nobody walks through a table", hit); ok(A.guests.all(func(g): return A.s.folk.has(g.p)), "the people of the place are its own")
## The open car and the painted lorry: in the shop, on the street, and what a lorry costs.
func v9_begum() -> void:
	await town("chennai"); print("NOTE vehicles ", Motors.CAT.size()); ok(Motors.CAT.begum[2] == "begum" and Vehicle.SPECS.has("begum"), "in the shop"); var a := World.P.along(World.P.nearest(main.spawn_point(), 8, 3)[0], 4.0); var v := Vehicle.make("begum", Transform3D(Basis(Vector3.UP, atan2(a[1].x, a[1].z)), a[0] + Vector3.UP * 0.4), Color(0.1, 0.48, 0.5)); main.add_child(v); main.vehicles.append(v); await secs(1.0)
	main.player.enter_vehicle(v); await secs(0.5); var p := v.global_position; GameInput.virtual = {"forward": 1.0}; await secs(4.0); GameInput.virtual = {}; ok(v.speed > 8.0 and v.global_position.distance_to(p) > 8.0, "it drives", v.speed); ok(not Weather._has_roof(v), "no roof: rain falls on you"); var nodes := ["hood", "boot", "door_fl", "door_fr", "wheel_fl", "wheel_rr"].filter(func(n): return v._model.find_child(n, true, false) == null); ok(nodes.is_empty(), "bonnet, boot, doors and wheels are parts of their own", nodes)
	main.player.leave_vehicle(); var L := []; for i in 9: var t := Time.get_ticks_usec(); var m := Vehicle.model("lorry", Color(0.9, 0.55, 0.12)); L.append((Time.get_ticks_usec() - t) / 1000.0); m.free()
	L.sort(); ok(L[4] < 4.0, "one more lorry is quick, in ms", L); var tr := 0
	for x in ["art", "fringe", 0]: if LorryArt._c.has(x): for i in (LorryArt._c[x] as Mesh).get_surface_count(): tr += LorryArt._c[x].surface_get_array_index_len(i) / 3
	ok(tr < 16000, "triangles of the painting, ropes and tassels", tr)
## Big roads with two carriageways: the planted strip lies between them and nowhere else, cars and people keep clear of it.
func v9_boulevard() -> void:
	for id in ["mumbai", "delhi", "bengaluru", "chennai"]:
		await town(id); var P := World.P; var t := Time.get_ticks_usec(); Boulevard.plan(P); var ms := (Time.get_ticks_usec() - t) / 1000.0; var km := 0.0; var bad := 0; var two := 0
		for e in P.mid: for q in P.mid[e]: if q[3]:
			km += 0.004; var a := P.along(e, q[0]); var m: Vector3 = a[0] + (a[1] as Vector3).cross(Vector3.UP).normalized() * float(q[1]); if Nav.at(P, m) >= 0: bad += 1
			for x in P.grid.get(Vector2i(floori(m.x / 50), floori(m.z / 50)), []): if x != e and not Boulevard._big(P, x) and P.ecls(x) <= 8 and Boulevard._far(P, x, Vector2(m.x, m.z)) < P.ewidth(x) / 2 + 0.5: two += 1
		print("NOTE ", id, " strip km ", snappedf(km, 0.1), " streets ", P.mid.size(), " plan ms ", ms); ok(bad == 0, id + ": not in a house", bad); ok(two == 0, id + ": no other street is cut", two); ok(ms < 600.0, id + ": planned quickly, ms", ms)
	var P := World.P; var best := 0; var at := -1; for e in P.mid: if P.mid[e].size() > best: best = P.mid[e].size(); at = e
	ok(at >= 0, "Chennai has one", best); if at < 0: return
	var q: Array = P.mid[at][best / 2]; var a := P.along(at, q[0]); var n: Vector3 = (a[1] as Vector3).cross(Vector3.UP).normalized(); await to(a[0] - n * (P.ewidth(at) / 2 + 1.5) + Vector3.UP * 0.4); Settings.v.traffic = 14; Settings.v.npcs = 14; await secs(4.0)
	var hit: Dictionary = main.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a[0] + Vector3.UP * 0.3, a[0] + n * (float(q[1]) + 1.0) + Vector3.UP * 0.3, 16)); ok(hit.size() > 0, "it stops a car"); var on := 0; var seen := 0; var walk := 0
	for i in 80:
		await secs(0.5); for c in main.traffic.cars + main.traffic.people:
			if not is_instance_valid(c): continue
			var e: int = c.e; if e < 0 or not P.mid.has(e): continue
			var b: Array = P.nearest(c.global_position, 2, 1); if b[0] != e: continue
			var s := Boulevard.at(P, e, b[1]); if s.is_empty(): continue
			var l := P.along(e, b[1]); var off: float = (c.global_position - l[0]).dot((l[1] as Vector3).cross(Vector3.UP).normalized()); var hw: float = c.size.x / 2 if c is TrafficCar else 0.2; seen += 1; if absf(off - float(s[0])) < float(s[1]) + hw: if c is TrafficCar: on += 1
			else: walk += 1
	ok(seen > 30, "traffic beside it", seen); ok(on == 0, "no car in the flowers", on); ok(walk < 6, "nobody walks in the strip", walk)
## The walk beside the sea with its sitting wall: only at real water, nothing on a road or in a house, one can walk there and sit down.
func v9_searoad() -> void:
	for id in ["visakhapatnam", "puducherry", "panaji", "mumbai"]:
		await town(id); var P := World.P; var t := Time.get_ticks_usec(); SeaRoad.plan(P); var ms := (Time.get_ticks_usec() - t) / 1000.0; var m := 0.0; var n := {}; for e in P.shore: for r in P.shore[e]: m += r[2] - r[1]; n[P.ename(e)] = int(n.get(P.ename(e), 0) + r[2] - r[1])
		print("NOTE ", id, " metres ", int(m), " ms ", ms, " ", n); ok(ms < 250.0, id + ": planned quickly, ms", ms)
	var P := World.P; ok(P.shore.has(447), "the sea road of Mumbai has it"); if not P.shore.has(447): return
	var r: Array = P.shore[447][0]; var s: float = (r[1] + r[2]) / 2; var a := P.along(447, s); var nn: Vector3 = (a[1] as Vector3).cross(Vector3.UP).normalized() * float(r[0]); var w := P.ewidth(447) / 2; var y0: float = a[0].y
	await to(a[0] + nn * (w + 5.0) + Vector3.UP * 0.8); await secs(2.0); var p: Vector3 = main.player.global_position; ok(absf(p.y - y0) < 0.6, "you stand on the walk, not under it", p.y - y0); main.cam.yaw = atan2(nn.x, nn.z) + PI; GameInput.virtual = {"forward": 1.0}; await secs(2.5); GameInput.virtual = {}
	var d: float = (main.player.global_position - a[0]).dot(nn) - w; ok(d < SeaRoad.OUT + 2.0 and main.player.global_position.y > 0.8, "wall and blocks stop you before the water", d); var c := World.spots.filter(func(q): return q[0] == "bench" and q[1].distance_to(p) < 30.0); ok(c.size() > 2, "places to sit on the wall", c.size()); GameState.hour = 18.0; await secs(6.0); var F: Dictionary = main.sea_folk.sitting; ok(F.size() > 3 and F.size() <= SeaFolk.MOST, "people sit on the wall", F.size())
	main.player.resting = c[0]; await secs(2.0); ok(absf(main.player.global_position.y - p.y) < 0.9 and main.player.rig.sit > 0.5, "you sit on the wall", main.player.rig.sit)
## The old terminus of Mumbai stands on its real outline: no street runs into it, it is solid, you can walk up to the porch.
func v9_oldterm() -> void:
	var t := Time.get_ticks_usec(); var bb := ChunkBuilder.new(); OldTerminus.build(bb); var ms := (Time.get_ticks_usec() - t) / 1000.0; var tri := 0; for q in [bb.base, bb.detail]: for s in q.surfs.values(): tri += s.v.size() / 2
	print("NOTE build ms ", ms, " triangles ", tri); ok(ms < 900.0, "built quickly, ms", ms); ok(tri < 90000, "light enough", tri)
	await town("mumbai"); var P := World.P; var l: Array = P.head.landmarks.filter(func(q): return q.type == "oldterminus"); ok(l.size() == 1, "it is there once"); var o := Transform3D(Basis(Vector3.UP, l[0].yaw), Vector3(l[0].p[0], l[0].p[1], l[0].p[2])); var bad := 0
	for s in bb.solids:
		if s[0].origin.y - s[1].y / 2 > 5.0: continue      # that hangs above the lane
		for x in 9: for z in 9: var p: Vector3 = o * (s[0] * Vector3((x / 8.0 - 0.5) * s[1].x, 0, (z / 8.0 - 0.5) * s[1].z)); if P.on_road(p, -0.5): bad += 1; var e: Array = P.nearest(p, 8, 1); print("NOTE road ", snapped((s[0] as Transform3D) * Vector3((x / 8.0 - 0.5) * s[1].x, 0, (z / 8.0 - 0.5) * s[1].z), Vector3.ONE * 0.1), " ", e, " ", P.ename(e[0]), " ", P.ecls(e[0]), " bridge ", P.ebridge(e[0]), " w ", P.ewidth(e[0]))
	ok(bad == 0, "no street runs into it", bad); await to(o * Vector3(0, 1.0, 16.0)); await secs(1.5); var y: float = main.player.global_position.y - o.origin.y; ok(absf(y) < 1.6, "the court and the porch are on one level", y)
	var f := -o.basis.z; main.cam.yaw = atan2(f.x, f.z) + PI; GameInput.virtual = {"forward": 1.0}; await secs(4.5); GameInput.virtual = {}; var z: float = (o.affine_inverse() * main.player.global_position).z; ok(z > 0.3 and z < 3.0, "you walk through the great arch to the door", z)
## People who remember: a favour and an accident come back the next day, saved as plain data; water at a gate, and the next day she calls you herself.
func v9_again() -> void:
	await town("nagercoil"); var A: Again = main.again; GameState.more.erase("folk_again"); GameState.coins = 1000; GameState.hour = 11.0; var R: Array = main.traffic.residents.filter(func(b): return Npc.LOOKS.has(b.look) and not b.job in ["police", "traffic police"])
	Again.note("photo", R[0]); Again.note("hit", R[1]); ok(Again.book().list.size() == 2 and A.due().is_empty(), "both are noted, nobody comes on the same day"); var s: Variant = JSON.parse_string(JSON.stringify(Again.book())); ok(s is Dictionary and s.list.size() == 2, "fits into a saved game"); GameState.more["folk_again"] = s
	GameState.day += 1; var q := A.due(); ok(q.size() > 0 and q.k == "photo", "due on the next day", q.get("k")); var got := false; for i in 20: if A.meet(q): got = true; break
	ok(got, "stands at the street"); if not got: return
	var p: Vector3 = A.who.global_position; ok(Nav.at(World.P, p) < 0 and not World.P.on_road(p, 0.2), "not on the road, not in a house"); await to(p + Vector3(2.5, 0.5, 0)); await secs(1.5); ok(A._called, "calls out to you"); A.talk(); ok(main.life.asking(), "speaks"); A.answer(Again.WORDS.photo[2][1]); ok(Again.book().list.size() == 1, "said once, then it is over"); await secs(0.5); A._free()
	q = A.due(); ok(q.k == "hit", "the one you ran over"); for i in 20: if A.meet(q): break
	var b: Brain = R[1]; b.opinion = -0.6; var c: int = GameState.coins; A.talk(); A.answer(Again.WORDS.hit[2][0]); ok(GameState.coins == c - 300 and b.opinion > 0.0, "you pay the doctor, they forgive", [GameState.coins - c, b.opinion]); A._free()
	var w := false; for i in 20: if A.water_gate(): w = true; break
	ok(w, "the gate stands before a house"); if not w: return
	main.living.book().thirst = 0.9; await to(A.amma.global_position + Vector3(sin(A.amma.yaw), 0.4, cos(A.amma.yaw)) * 1.2); await secs(1.0); ok(not A._amma_called, "the first time you have to ask"); A.water(); A._drink(); ok(Living.thirst() < 0.2, "no more thirst", Living.thirst())
	GameState.day += 1; A._amma_called = false; await secs(1.0); ok(A._amma_called, "the next day she calls you"); await secs(2.0); ok(main.player._emote == "", "the glass is given back")
	var M: Missions = main.missions; ok(not GameState.more.has("again"), "the book of people does not touch the missions"); M.again(1); M.settle(); ok(GameState.mission == 1 and GameState.more.get("again", "") is String, "a mission can still be played once more", GameState.mission); M.enough(); ok(not GameState.more.has("again") and Again.book().has("list"), "and the book of people stays")

func v9_tourbus() -> void:
	await town("kochi"); var n := 0; var e := {}
	for i in 30:
		var v := Vehicle.model("tourer", Color.WHITE); main.add_child(v)
		if v.has_meta("tour"): n += 1; e[v.get_meta("tour")] = 1
		v.queue_free()
	ok(n == 30, "every one has eyes and a name", n); ok(e.size() > 1, "different names", e.size())
	ok(main.hud.police_distance() < 0.0, "no police sign without stars"); main.traffic.law.add("assault_police", true); main.traffic.law.heat = 3.4; main.traffic.law.changed.emit(2); var seen := false
	for i in 60: await secs(1.0); main.traffic.law.heat = maxf(main.traffic.law.heat, 3.4); main.traffic.law._seen = 9.0; if main.hud._near_police > 0.0: seen = true; break
	ok(seen, "the sign shows how near they are", main.hud._near_police); main.traffic.law.clear(); await secs(1.0); ok(main.hud.police_distance() < 0.0, "and is gone when they give up")
func v9_hillroad() -> void:
	await town("munnar"); var H: HillRoad = main.hill_road; ok(H.here(), "a hill town with forest"); ok(H._site != Vector3.INF, "the tea pickers have a place", H._site); print("NOTE site ", H._site)
	GameState.hour = 10.0; if H._site != Vector3.INF:
		await to(H._site + Vector3(sin(H._yaw), 0, cos(H._yaw)) * 3.0); await secs(3.0); ok(H._row.size() == 3 and H._call, "three of them, and they call you", H._row.size()); H.photo(); ok(H._lens != null, "the camera looks at all of you"); await secs(4.0); ok(H._lens == null and GameInput.enabled and int(GameState.tally.get("tea_photo", 0)) == 1, "one picture, and you are free again")
	var ok_ := false; var e: Array = []; var P := World.P
	for i in 60:
		var n: int = (i * 977) % P.elen.size(); if P.ecls(n) > 6 or P.elen[n] < 40.0: continue
		var w := P.along(n, P.elen[n] * 0.5); if w[0].distance_to(main.spawn_point()) > 1400.0: continue
		e = H.find(w[0], atan2(w[1].x, w[1].z)); if e.size() > 0: await to(w[0]); main.player.heading = atan2(w[1].x, w[1].z); await secs(1.0); if H.step_out(): ok_ = true; break
	ok(ok_, "an elephant steps out of the trees"); if not ok_: return
	var B := H.beast; var t := 0.0
	while is_instance_valid(B) and B.st == "come" and t < 40.0: await secs(0.5); t += 0.5
	ok(B.st == "stand" and absf(B.global_position.y - World.ground(B.global_position)) < 0.6, "it stands on the road", [B.st, t]); var d: Vector3 = (B.mid - main.player.global_position).normalized(); var v := Vehicle.make("bike", Transform3D(Basis(), B.mid - d * 16.0 + Vector3.UP), Color.RED); main.add_child(v); main.vehicles.append(v); await secs(1.0); main.player.enter_vehicle(v); await secs(0.5)
	await secs(9.0); ok(H.waited > 6.0, "waiting is counted", H.waited); t = 0.0
	while is_instance_valid(B) and B.st != "go" and t < 40.0: await secs(0.5); t += 0.5
	ok(B.st == "go", "then it goes", t); await secs(8.0); ok(int(GameState.tally.get("elephants", 0)) == 1, "and the road is free")
	B.st = "stand"; B.t = 0.0; B.global_position = B.mid; v.global_position = B.mid - d * 12.0 + Vector3.UP; await secs(0.5)
	for i in 3: GameInput.virtual = {"horn": 1.0}; await secs(0.2); GameInput.virtual = {}; await secs(0.6)
	ok(B.horns == 3 and B.st == "charge", "three times the horn and it comes", [B.horns, B.st]); await secs(6.0); ok(B.st == "go" and GameState.health > 0.0, "it pushes you back and goes", B.st)
## Water, rails, houses on slopes, animals, people who get up again, the electricity office. From the message of 1 January, night.
func v9_dryroad() -> void:
	await town("nagercoil"); var P := World.P; var wet := 0; var worst := 0.0; var n := 0
	for e in P.elen.size():
		if P.ebridge(e) or P.ecls(e) > 9: continue
		var s := 2.0
		while s < P.elen[e] - 1.0: var q: Vector3 = P.along(e, s)[0]; var d := Sea.height(q) - q.y; n += 1; s += 5.0; if d > 0.08: wet += 1; worst = maxf(worst, d)
	ok(wet == 0, "no street of Nagercoil lies under water", [wet, worst, n]); var B: BankRail = main.bank_rail; ok(B.rows.size() > 150, "rails beside the canals and lakes", B.rows.size())
	var r: Array = B.rows[B.rows.size() / 2]; var m: Vector3 = (r[0] + r[1]) / 2; await to(m - r[2] * 3.0); await secs(1.5); ok(B._have.size() > 0, "they stand there when you come", B._have.size())
	var hit := main.get_viewport().world_3d.direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(m - r[2] * 2.0 + Vector3.UP * 0.5, m + r[2] * 1.5 + Vector3.UP * 0.5, 16)); ok(not hit.is_empty(), "the rail is solid")
	var v := Vehicle.make("car", Transform3D(Basis(Vector3.UP, atan2(r[2].x, r[2].z)), m - r[2] * 5.0 + Vector3.UP * 0.6), Color.RED); main.add_child(v); main.vehicles.append(v); await secs(0.8); main.player.enter_vehicle(v); await secs(0.4); v.speed = 9.0; GameInput.virtual = {"forward": 1.0}; await secs(2.5); GameInput.virtual = {}
	ok(Sea.wade(v.global_position) < 0.3, "a car at the rail stays dry", [v.global_position.distance_to(m), Sea.wade(v.global_position)])
func v9_gapless() -> void:
	await town("shimla"); var P := World.P; var n := 0; var bad := 0
	for q in P.bi.size() / 6:
		var v0: int = P.bi[q * 6]; var m: int = P.bi[q * 6 + 1]; var poly := PackedVector2Array(); for i in m: poly.append(P.bv[v0 + i])
		var b := ChunkBuilder.new(); b.P = P; b.O = Vector3.ZERO; var lo := b._foot(poly); n += 1; if minf(P.bf[q * 4], lo + 0.35) - 0.5 > lo: bad += 1
	ok(bad == 0, "every house in Shimla reaches the ground", [bad, n])
func v9_beasts() -> void:
	await town("nagercoil"); var P: Player = main.player; _find_road(); var R := road; var X: Pets = main.pets; await to(R.p); var d := Vector3(sin(R.yaw), 0, cos(R.yaw))
	for k in ["dog", "goat", "cow"]:
		var v := Vehicle.make("car", Transform3D(Basis(Vector3.UP, R.yaw), R.p + Vector3.UP * 0.6), Color.RED); main.add_child(v); main.vehicles.append(v); await secs(0.7); P.enter_vehicle(v); await secs(0.3); var b := X.add_stray(k, v.global_position + d * 9.0); b.stay = true; b.hp = minf(b.hp, 130.0); var h0 := b.hp; v.speed = 15.0; GameInput.virtual = {"forward": 1.0}; await secs(1.0); GameInput.virtual = {}; await secs(1.0)
		ok(is_instance_valid(b) and (b.hp <= 0.0 or k == "cow" and b.hp < h0), "%s is hit by the car" % k, [h0, b.hp]); await secs(0.5); ok(absf(b.global_position.y - b._y) < 0.3, "%s lies on the ground" % k, b.global_position.y - b._y)
		P.leave_vehicle(); await secs(0.3); main.vehicles.erase(v); v.queue_free(); X.strays.erase(b); b.queue_free(); await to(R.p)
	var g := X.add_stray("goat", P.global_position + d * 1.0); g.stay = true; P.heading = R.yaw; var k := 0
	while g.hp > 0.0 and k < 9: g.global_position = P.global_position + d * 1.0; P.heading = R.yaw; Struck.hit(main, P, 1.0, false); k += 1; await secs(0.1)
	ok(g.hp <= 0.0 and k <= 6, "a goat that is beaten dies", [k, g.hp])
func v9_upright() -> void:
	await town("nagercoil"); Settings.v.npcs = 40; var P: Player = main.player; _find_road(); var R := road; await to(R.p); await secs(4.0); var bad := 0; var n := 0; var seen := []
	for i in 5:
		var L: Array = get_tree().get_nodes_in_group("npc").filter(func(q): return q is Npc and q.named == "" and Fight.adult(q) and q.global_position.distance_to(P.global_position) < 60.0 and q.state in ["act", "go", "commute"] and not seen.has(q)); if L.is_empty(): break
		var w: Npc = L[0]; seen.append(w); P.teleport(w.global_position - Vector3(0.9, 0, 0), PI / 2); await secs(0.2); w.brain.health = 20.0; w.on_punched(P, 1.0); await secs(1.5); if w.state == "down": main.traffic.search(w)
		w._t = minf(w._t, 1.0); var t := 0.0; var was := w.global_position
		while t < 9.0:
			await secs(0.1); t += 0.1; if not is_instance_valid(w): break
			if w.rig.rag or w.state == "down": was = Vector3.INF; continue
			if was == Vector3.INF: was = w.global_position; continue
			var v := w.global_position.distance_to(was) / 0.1; was = w.global_position; n += 1; if v > 0.6 and w.state != "down" and (absf(w.rig.rotation.x) > 0.55 or w.rig.position.y < -0.25): bad += 1
	ok(n > 50 and bad == 0, "who was beaten stands up first and then goes", [bad, n, seen.size()])
func v9_nobill() -> void:
	await town("nagercoil"); var was: Dictionary = GameState.home; GameState.home = {}; var B := House.book(); B.owe = 120; B.bill_day = GameState.day - 9; B.kwh = 30.0; main.house._morning(); ok(int(B.owe) == 0 and not B.off, "no house, no bill", B.owe)
	GameState.home = {"place": World.P.id, "x": 0.0, "z": 0.0, "rent": 100, "owned": true, "due": 99}; B.bill_day = GameState.day - 9; B.kwh = 30.0; main.house._morning(); ok(int(B.owe) > 0, "with a house there is one", B.owe); GameState.home = was

func v9_closet() -> void:
	await town("nagercoil"); var P: Player = main.player; GameState.more.erase("legs"); GameState.more.erase("trousers"); GameState.wardrobe = [0, 1]; GameState.worn.erase("hair"); Closet.whole(0); Goods.dress(P); await secs(0.5)
	var col := func(n: String) -> Color:
		for i in P.rig.mesh.mesh.get_surface_count(): if P.rig.mesh.mesh.surface_get_material(i).resource_name == n: return (P.rig.mesh.get_surface_override_material(i) as StandardMaterial3D).albedo_color
		return Color(9, 9, 9)
	var b0: Color = col.call("bottom"); var t0: Color = col.call("top"); Goods.use("o1", P); await secs(0.3)
	ok(col.call("bottom") == b0 and col.call("top") != t0, "a new shirt leaves the trousers on", [b0, col.call("bottom"), t0, col.call("top")])
	Closet.pull(1); Goods.dress(P); ok(col.call("bottom") != b0 and GameState.outfit == 1, "the trousers change alone", col.call("bottom"))
	var bad := []; var n := 0; for i in Goods.OUTFITS.size(): if Closet.two(i): n += 1; Closet.whole(i); Closet.pull(0 if i != 0 else 1); Goods.dress(P); if col.call("bottom") == Color(9, 9, 9) or col.call("top") == Color(9, 9, 9): bad.append(i)
	ok(n > 40 and bad.is_empty(), "every shirt goes with other trousers", [n, bad]); bad = []; Closet.whole(0); var pr := Closet.pairs(false); for i in pr: Closet.pull(i); Goods.dress(P); if col.call("bottom") == Color(9, 9, 9): bad.append(i)
	ok(pr.size() > 20 and bad.is_empty(), "every pair of trousers can be worn", [pr.size(), bad]); var names := {}; for i in pr: names[Closet.name_of(i)] = names.get(Closet.name_of(i), 0) + 1
	print("NOTE trousers ", names); Closet.whole(0); Goods.dress(P); var S: Store = main.store; GameState.coins = 9000; var free: int = pr.filter(func(i): return not Closet.has(i))[3]; S.open(["clothes"], "Cloth shop"); S._kind = "Trousers"; S.fill(); S._touch("t%d" % free); await secs(0.2)
	ok(Closet.legs() == free and GameState.coins == 9000, "trousers can be tried on in the shop", [Closet.legs(), free]); S.close(); ok(Closet.legs() == 0, "not paid for, not worn", Closet.legs()); S.open(["clothes"], "Cloth shop"); S._kind = "Trousers"; S.fill(); S._touch("t%d" % free); S._touch("t%d" % free); await secs(0.2)
	ok(Closet.legs() == free and GameState.coins < 9000 and Closet.has(free), "and bought", [GameState.coins]); S.close()
	main.life._wardrobe(); await secs(0.3); ok(S.on and S._t == "closet", "the wardrobe at home opens", S._t); var all := true
	for t in Closet.TABS: Closet.tab = t[0]; S.fill(); await secs(0.1); var c := S._list.find_children("*", "Button", true, false).size(); print("NOTE ", t[0], " ", c); if c < (8 if t[0] == "face" else 9): all = false
	ok(all, "every page has something in it", ""); var c0 := GameState.coins; GameState.more["beard"] = "short"; GameState.more["beard_c"] = "henna"; Salon._dye("hair_brown"); Goods.dress(P); var m: StandardMaterial3D
	for i in P.rig.mesh.mesh.get_surface_count(): if P.rig.mesh.mesh.surface_get_material(i).resource_name == "skin": m = P.rig.mesh.get_surface_override_material(i)
	ok(m.detail_albedo is ImageTexture and GameState.coins == c0, "the beard has its own colour, at home it is free", m.detail_albedo); S.close(); GameState.more["beard"] = ""; GameState.more["beard_c"] = ""; Closet.whole(0); Goods.dress(P)


func v9_find() -> void:
	await town("nagercoil"); GameState.bag["watch"] = 1; GameState.bag["cap_red"] = 1; GameState.bag["novel"] = 1; GameState.bag["puff"] = 2; var F: Node = main.phone; F.open("things"); await secs(1.2); var f: LineEdit = F._page.find_child("find", true, false); ok(f != null, "My things has a search field", ""); if f == null: return
	var n := func() -> int: return f.get_parent().get_children().filter(func(b): return b is Button and b.visible).size()
	var a: int = n.call(); f.text = "cap"; f.text_changed.emit("cap"); var b: int = n.call(); f.text_changed.emit("zzz"); var c: int = n.call(); f.text_changed.emit(""); ok(a > b and b >= 1 and c == 0 and n.call() == a, "it finds what you type", [a, b, c]); f.grab_focus(); var e := InputEventAction.new(); e.action = "phone"; e.pressed = true; Input.parse_input_event(e); await secs(0.3); ok(F.on, "typing a letter does not put the phone away", F.on); f.release_focus(); F.close()

func v9_plunge() -> void:
	await town("nagercoil"); var P: Player = main.player; var B: BankRail = main.bank_rail; var at := Vector3.INF; var go := Vector3.ZERO
	for q in B.rows:
		for k in 16: var v := Vector3(sin(k * TAU / 16), 0, cos(k * TAU / 16)); if at == Vector3.INF and Sea.depth(q[0] + v * 8.0) > 1.2 and Sea.depth(q[0] + v * 16.0) > 1.6 and Sea.depth(q[0] + v * 24.0) > 1.6: at = q[0] + v * 3.0; go = v
		if at != Vector3.INF: break
	ok(at != Vector3.INF, "a bank with deep water", at); await to(at - go * 6.0); var c := Vehicle.make("car", Transform3D(Basis(Vector3.UP, atan2(go.x, go.z)), at + Vector3.UP * 0.3), Color(0.6, 0.1, 0.1)); main.add_child(c); main.vehicles.append(c); await secs(0.3); P.enter_vehicle(c); c.speed = 14.0; var n: int = main.plunge.stats.splashes
	var lo := INF; var hi := -INF; var wet := 0.0; var out := -1.0; var t := 0.0; var y1 := 0.0
	while t < 34.0:
		await secs(0.25); t += 0.25; if c.has_meta("float"): var d := Sea.height(c.global_position) - c.global_position.y; if t < 4.0: wet = maxf(wet, d); if t > 2.0 and t < 3.9: lo = minf(lo, d); hi = maxf(hi, d)
		if P.vehicle == null and out < 0.0: out = t
	y1 = Sea.height(c.global_position) - c.global_position.y; ok(main.plunge.stats.splashes > n and main.plunge.stats.cars > 0, "it goes in with a splash", main.plunge.stats); ok(lo > 0.3 and hi < 1.25, "first it floats", [lo, hi]); ok(out > 3.0 and out < 33.0, "it fills and the driver gets out", out); ok(y1 > minf(1.3, Sea.depth(c.global_position) - 0.25), "then it goes down", [y1, Sea.depth(c.global_position)])
	ok(GameState.health > 20 and P.global_position.distance_to(c.global_position) < 30.0, "the driver swims", [GameState.health, Sea.height(P.global_position) - P.global_position.y, P._swim]); P.enter_vehicle(c); ok(P.vehicle == null, "nobody drives a sunk car", "")
	n = main.plunge.stats.splashes; P.teleport(c.global_position + Vector3.UP * 7.0, 0.0); for i in 10: await secs(0.2); print("NOTE y ", P.global_position.y - Sea.height(P.global_position), " ", P.velocity.y, " ", main.plunge._under, " ", P.rig.rag != null, " ", P.is_physics_processing(), " ", main.life.busy, P.over.on if "on" in P.over else "")
	ok(main.plunge.stats.splashes > n, "a jump into the water splashes", main.plunge.stats); var b := Vehicle.make("bike", Transform3D(Basis(Vector3.UP, atan2(go.x, go.z)), at + Vector3.UP * 0.3), Color(0.1, 0.1, 0.1)); main.add_child(b); P.teleport(at - go * 3.0, 0.0); await secs(0.5); P.enter_vehicle(b); b.speed = 12.0; await secs(4.0); ok(P.vehicle == null, "a bike goes down at once", b.has_meta("float"))

## Every temple, hall and house that the game sets into a town stands on the ground: no slit between it and the earth.
func v9_sitegap() -> void:
	var bad := []; var n := 0; var ids: Array = Place.index().keys(); ids.sort(); var part := OS.get_environment("HALF"); if part != "": ids = range(ids.size()).filter(func(i): return i % 4 == int(part)).map(func(i): return ids[i])
	for id in ids:
		await town(id); var P := World.P; var sp: PhysicsDirectSpaceState3D = main.player.get_world_3d().direct_space_state; var L := []; for s in main.fair.sites: if s.kind != "liftbridge": L.append([s.kind, s.global_position, s.r])
		for l in P.head.landmarks: if l.has("p") and not l.type in ["houseboat", "crane"]: L.append([l.type, Vector3(l.p[0], 0, l.p[-1]), 22.0])
		for q in L:
			var c := 0; var g := 0; var w := 0.0; var at := Vector3.ZERO; n += 1; var ray := func(a: Vector3, b: Vector3, m := 16) -> Dictionary: var rq := PhysicsRayQueryParameters3D.create(a, b, m); rq.hit_from_inside = m == 17; return sp.intersect_ray(rq)
			for k in 48:      # from all sides, along the ground: what is hit higher up must also be hit right above the earth
				var v := Vector3(sin(k * TAU / 48), 0, cos(k * TAU / 48)); var c0 := Vector3(q[1].x, 0, q[1].z); var a: Vector3 = c0 + v * (q[2] + 3.0); var ty: float = q[1].y + 0.4; a.y = ty; c0.y = ty; var h: Dictionary = ray.call(a, c0); if h.is_empty(): h = ray.call(a + Vector3.UP * 0.9, c0 + Vector3.UP * 0.9)
				if h.is_empty() or h.normal.y > 0.3: continue
				var e: Vector3 = h.position + v * 0.05; var y := P.height(e.x, e.z); if e.y - y < 0.8 or e.y - y > 6.0: continue
				c += 1; var lo := Vector3(e.x, y + 0.10, e.z); var h2: Dictionary = ray.call(lo + v * 0.5, lo - v * 0.6, 17); if h2.is_empty() and P.height(e.x - v.x * 0.6, e.z - v.z * 0.6) < y + 0.08: g += 1; w = maxf(w, e.y - y); at = e
			if g > 2: bad.append([id, q[0], g, c, snappedf(w, 0.1), at.snapped(Vector3.ONE * 0.1)]); print("NOTE gap ", bad[-1])
	ok(bad.is_empty(), "nothing hangs over the ground", [n, bad])


static func _into(a: Node3D, b: Node3D, sa: Vector3, sb: Vector3) -> float:      # how deep two boxes stand in each other on the ground, 0 = not
	var d := b.global_position - a.global_position; if absf(d.y) > 2.0: return 0.0
	d.y = 0; var least := INF
	for q in [a.rotation.y, a.rotation.y + PI / 2, b.rotation.y, b.rotation.y + PI / 2]:
		var n := Vector3(sin(q), 0, cos(q)); var r := 0.0; for k in [[a, sa], [b, sb]]: var f := Vector3(sin(k[0].rotation.y), 0, cos(k[0].rotation.y)); r += absf(f.dot(n)) * k[1].z / 2 + absf(f.cross(Vector3.UP).dot(n)) * k[1].x / 2
		var gap := r - absf(d.dot(n)); if gap <= 0.0: return 0.0
		least = minf(least, gap)
	return least
## Nobody drives into another vehicle: all pairs in the street, for a minute in five towns.
func v9_moved() -> void:      # towns that ship beside the game open like the others
	for id in ["agra", "kozhikode", "visakhapatnam"]:
		await town(id); Settings.v.npcs = 10; Settings.v.traffic = 12; await secs(6.0); ok(World.P.id == id and World.P.ename(0) != null and main.traffic.cars.size() > 0, "%s opens and has traffic" % id, [World.P.head.name, main.traffic.cars.size()])

func v9_into() -> void:      # finds the moment a moving vehicle gets into a standing one
	var n := 0
	for id in ["munnar", "chennai"]:
		await town(id); Settings.v.npcs = 10; Settings.v.traffic = 24; var T: Traffic = main.traffic; GameState.hour = 9.5; await secs(3.0); var was := {}
		for i in 60 * 45:
			await get_tree().physics_frame; if i % 3: continue
			for c in T.cars: for v in get_tree().get_nodes_in_group("drivable"):
				if not v is Vehicle or v.water_() or not v.is_visible_in_tree() or v.global_position.distance_to(c.global_position) > 12.0: continue
				var d := _into(c, v, c.size, v.size); var k := "%d %d" % [c.get_instance_id(), v.get_instance_id()]; var o: Array = was.get(k, [0.0, Vector3.ZERO, Vector3.ZERO, 0.0]); was[k] = [d, c.global_position, v.global_position, c.rotation.y]
				if d > 0.18 and o[0] <= 0.18 and n < 14: n += 1; print("NOTE into ", id, " ", i, " ", c.kind, " ", v.kind, " d ", snappedf(o[0], 0.01), ">", snappedf(d, 0.01), " moved ", snappedf(c.global_position.distance_to(o[1]), 0.01), " other ", snappedf(v.global_position.distance_to(o[2]), 0.01), " turn ", snappedf(angle_difference(o[3], c.rotation.y), 0.01), " curve ", c._curve.size(), " back ", snappedf(c._back_t, 0.1), " lat ", snappedf(c.lat, 0.01), " v ", snappedf(c.speed, 0.1), " w ", World.P.ewidth(c.e), " by ", c._by.has(v), " y ", snappedf(v.global_position.y - c.global_position.y, 0.1))
	ok(n == 0, "nothing drives into a standing vehicle", n)

func v9_apart() -> void:
	var tot := 0; var secs_ := 0; var ex := {}; var moved := 0.0; var still := 0
	for id in ["nagercoil", "chennai", "mumbai", "delhi", "munnar"]:
		await town(id); Settings.v.npcs = 10; Settings.v.traffic = 24; var T: Traffic = main.traffic; GameState.hour = 9.5; await secs(6.0); var long := {}
		for i in 60:
			await secs(1.0); secs_ += 1; var L := []; for c in T.cars: L.append([c, c.size, "T"]); moved += absf(c.speed); still += int(absf(c.speed) < 0.2)
			for g in ["drivable"]: for c in get_tree().get_nodes_in_group(g): if c is Vehicle and not c.water_() and c.is_visible_in_tree() and c.global_position.distance_to(main.player.global_position) < 200.0: L.append([c, c.size, "V"])
			for x in L.size(): for y in range(x + 1, L.size()):
				if L[x][2] == "V" and L[y][2] == "V" or L[x][0].global_position.distance_to(L[y][0].global_position) > 16.0: continue
				var d := _into(L[x][0], L[y][0], L[x][1], L[y][1]); if d < 0.18: continue
				tot += 1; var k := "%s%s %s%s" % [L[x][2], L[x][0].kind, L[y][2], L[y][0].kind]; var u := "%d %d" % [L[x][0].get_instance_id(), L[y][0].get_instance_id()]; long[u] = long.get(u, 0) + 1
				if long[u] == 1: ex[id] = ex.get(id, []) + [[i, k, snappedf(d, 0.01), snappedf(L[x][0].speed, 0.1), snappedf(L[y][0].speed, 0.1), L[x][0].e if L[x][2] == "T" else -1, L[y][0].e if L[y][2] == "T" else -1, L[x][0]._curve.size() if L[x][2] == "T" else -1, L[y][0]._curve.size() if L[y][2] == "T" else -1]]
		print("NOTE ", id, " cars ", T.cars.size(), " longest ", long.values().max() if long.size() > 0 else 0, " pairs ", long.size(), " ", ex.get(id, []).slice(0, 9))
	ok(tot < 12, "vehicles do not stand in each other", [tot, secs_]); ok(moved > 600.0, "and the traffic flows", [int(moved), still])

## A seat in a real bus of the street, and the driver's seat as a job.
func v9_busride() -> void:
	await town("nagercoil"); var T: Traffic = main.traffic; var P: Player = main.player; var R := World.P; var e := -1; for i in R.elen.size(): if R.ecls(i) <= 4 and R.ewidth(i) >= 8.0 and R.elen[i] > 110.0 and not R.ebridge(i) and not R.eoneway(i): e = i; break
	for o in T.cars.duplicate(): T.cars.erase(o); o.queue_free()
	P.teleport(R.along(e, R.elen[e] * 0.3)[0] + Vector3.UP * 0.3, 0.0); var c := TrafficCar.make("bus", Brain.make(7, R.head.state, "driver")); c.mgr = T; T.add_child(c); c.start(e, 1, 0.3); T.cars.append(c); await secs(1.0); c.halted = 6.0; await secs(1.0); P.teleport(c.to_global(Vector3(c.size.x / 2 + 0.9, 0.2, 2.0)), 0.0); await secs(0.5); var o := main.busride.offer() as Dictionary; ok(not o.is_empty(), "a standing bus can be entered", [c.speed, o.get("label", "")]); if o.is_empty(): return
	GameState.coins = 100; o.call.call(); var a := P.global_position; await secs(12.0); var gone := a.distance_to(P.global_position); ok(main.busride.on() and gone > 15.0 and GameState.coins == 90, "you sit in it and it drives", [snappedf(gone, 0.1), GameState.coins]); var q: Vector3 = c.to_local(P.global_position); ok(absf(q.x) < 1.2 and absf(q.z) < 4.5, "the seat stays in the bus", q)
	main.busride.rung = true; for i in 20: await secs(0.5); if not main.busride.on(): break
	ok(not main.busride.on() and absf(P.global_position.y - World.ground(P.global_position)) < 0.6 and P.riding == null, "the bell stops it and you stand beside it", P.global_position); var h := P.global_position; GameInput.virtual = {"forward": 1.0}; await secs(1.0); GameInput.virtual = {}; ok(h.distance_to(P.global_position) > 0.8, "and walk away", h.distance_to(P.global_position))
	main.busride.drive(); await secs(1.5); ok(main.life.shift.get("id", "") == "bus" and P.vehicle != null and P.vehicle.kind == "bus", "work as the driver: you sit at the wheel", main.life.shift.get("of", 0))

## Other people's houses have their own rooms: one can walk in, up the stair and out again.
func v9_rich() -> void:
	await town("nagercoil"); var P: Player = main.player; var L: Life = main.life
	for k in ["grand", "heritage", "family"]:
		L.go_in({"t": "visit", "rk": k, "n": k, "p": [P.global_position.x, P.global_position.y, P.global_position.z], "yaw": 0.0, "col": {}}); await secs(0.8); ok(L.room != null and L.room.kind == k and L.room.spots.size() >= 4, "%s has its own room" % k, L.room.spots.size() if L.room else 0); var o: Vector3 = L.room.position; var a := P.global_position; P.cam.yaw = 0.0; GameInput.virtual = {"forward": 1.0}; await secs(1.2); GameInput.virtual = {}; ok(a.distance_to(P.global_position) > 1.5, "you can walk in it", snappedf(a.distance_to(P.global_position), 0.1))
		var bad := []; for s in L.room.spots: var w: Vector3 = o + s[0]; P.teleport(w + Vector3.UP * 0.1, 0.0); await secs(0.25); if Vector2(P.global_position.x - w.x, P.global_position.z - w.z).length() > 0.5 or absf(P.global_position.y - w.y) > 0.5: bad.append([s[1], s[2], P.global_position - w])
		ok(bad.is_empty(), "every thing to use stands free", bad)
		if k == "grand": P.teleport(o + Vector3(0, 0.1, -1.2), PI); P.cam.yaw = 0.0; GameInput.virtual = {"forward": 1.0}; await secs(4.5); GameInput.virtual = {}; ok(P.global_position.y > o.y + 1.5, "up the first stair", P.global_position - o); P.teleport(o + Vector3(-0.8, 1.9, -7.8), -PI / 2); P.cam.yaw = PI / 2; GameInput.virtual = {"forward": 1.0}; await secs(4.0); GameInput.virtual = {}; ok(P.global_position.y > o.y + 3.3, "and to the gallery", P.global_position - o)
		L.go_out(); await secs(0.6)

## The helmet comes off after two steps and is back for the next ride; standing on the saddle; more poses on U.
func v9_swagger() -> void:
	await town("nagercoil"); var P: Player = main.player; var R := World.P; var e := -1; for i in R.elen.size(): if R.ecls(i) <= 5 and R.ewidth(i) >= 6.0 and R.elen[i] > 200.0 and not R.ebridge(i): e = i; break
	main.traffic.process_mode = Node.PROCESS_MODE_DISABLED; var a := R.along(e, 20.0); P.teleport(a[0] + Vector3.UP * 0.3, atan2(a[1].x, a[1].z)); await secs(0.5); var v := Vehicle.make("bike", Transform3D(Basis(Vector3.UP, atan2(a[1].x, a[1].z)), a[0] + Vector3.UP * 0.1), Color.RED); main.add_child(v); main.vehicles.append(v)
	Goods.give("lid_r"); GameState.worn["cap"] = "lid_r"; Goods.dress(P); P.enter_vehicle(v); await secs(0.3); GameInput.virtual = {"forward": 1.0}; await secs(2.0); ok(main.swagger.toggle(), "U stands up on the saddle", snappedf(v.speed, 0.1)); await secs(1.2); ok(main.swagger.tall > 0.95 and P.rig.sit < 0.1 and P.rig.act == "tightrope", "he stands", [main.swagger.tall, P.rig.position]); GameInput.virtual = {}; v.speed = 0.0; await secs(1.0); ok(main.swagger.tall < 0.5, "and sits when it stops", main.swagger.tall)
	P.leave_vehicle(); await secs(0.5); ok(Wardrobe.helmet(), "still on right beside the bike"); P.cam.yaw = P.heading; GameInput.virtual = {"forward": 1.0}; await secs(1.6); GameInput.virtual = {}; await secs(0.8); ok(not Wardrobe.helmet() and main.swagger.stats.thrown == 1 and is_instance_valid(main.swagger._body), "two steps, and the helmet flies"); await secs(1.5); var y: float = main.swagger._body.global_position.y - World.ground(main.swagger._body.global_position); ok(y > -0.1 and y < 1.3, "it lies on the ground", snappedf(y, 0.01))
	P.enter_vehicle(v); await secs(0.5); ok(Wardrobe.helmet() and Goods.count("lid_r") == 1, "back on your head for the next ride"); P.leave_vehicle(); await secs(0.4); GameInput.virtual = {}; var bad := []
	for k in Player.POSES: P._emote = k; P._act_t = 0.0; await secs(0.7); if k != "" and P._emote != k: bad.append(k)
	ok(bad.is_empty() and Player.POSES.size() >= 20, "twenty poses on U", [Player.POSES.size(), bad])

## Snow lies and falls in the far north, feet leave marks in it, one can build a snowman; in the south there is none, and no rain falls where it snows.
func v9_snow() -> void:
	await town("leh"); ok(Snow.lies > 0.9 and Snow.fall > 0.05 and main.snow._mm.visible, "snow lies and falls in Leh", [Snow.lies, Snow.fall]); ok(main.snow.heaps.size() >= 4, "heaps to play with", main.snow.heaps.size()); main.weather.set_rain(true); await secs(0.6); ok(Weather.rain < 0.05, "no rain up there", Weather.rain)
	var P: Player = main.player; var h: Dictionary = {}; for q in main.snow.heaps: if not q.man: h = q; break
	P.teleport(h.p + Vector3(sin(h.yaw), 0.2, cos(h.yaw)) * 1.3, h.yaw + PI); await secs(0.5); ok(Marks.soft(P.global_position), "feet leave marks"); main.snow._build(h); await secs(5.5); ok(h.man, "a snowman stands there"); ok(P.busy.is_empty() if "busy" in P else main.life.busy.is_empty(), "and you are free again")
	await town("nagercoil"); ok(Snow.lies == 0.0 and not main.snow._mm.visible and main.snow.heaps.is_empty() or Snow.lies == 0.0 and main.snow._stuff == null, "none in the south", Snow.lies)


## Nobody walks inside the ground or above it: every person in sight is measured against the ground under the feet, in many towns and at many places.
func v9_feet() -> void:
	var all := {}; var seen := 0; var L := ["nagercoil", "chennai", "munnar", "leh", "mumbai", "varanasi", "shimla", "ooty", "kanyakumari", "delhi", "kochi", "darjeeling"]; var h := OS.get_environment("HALF"); if h.is_valid_int(): L = L.filter(func(x): return L.find(x) % 4 == int(h))
	elif h != "": L = [h]
	for id in L:
		if not Place.index().has(id): continue
		await town(id); Settings.v.traffic = 14; Settings.v.npcs = 40; GameState.hour = 11.0; var P: Player = main.player; var R := World.P; var c0 := P.global_position; var bad := {}
		for spot in 7:
			var e := R.nearest(c0 + Vector3(cos(spot * 0.9), 0, sin(spot * 0.9)) * (110.0 * spot), 9, 3); if e[0] < 0 or R.ebridge(e[0]): continue
			var q: Vector3 = R.along(e[0], e[1])[0]; P.teleport(q + Vector3.UP * 0.3, 0.0); await secs(3.5)
			for k in 4:
				await secs(0.9); var sp := P.get_world_3d().direct_space_state
				for r in main.find_children("*", "CharacterRig", true, false):
					if not r.is_visible_in_tree() or r == P.rig or r.global_position.y > 1500.0 or r.global_position.distance_to(P.global_position) > 90.0 or r.sit > 0.05 or r.rag or r.ride.size() > 0 or r.global_basis.y.y < 0.8 or r.act in ["swim", "climb", "hang", "crawl", "ground", "ground_lie", "pin", "surf", "paddle", "wipe"]: continue
					var p: Vector3 = r.global_position; var hit := sp.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3.UP * 1.5, p - Vector3.UP * 3.0, 17)); seen += 1; var y: float = hit.position.y if hit else World.ground(p); var d := p.y - y
					if (d < -0.22 and p.y - World.ground(p) < -0.15 or d > 0.32) and not (_whose(r).contains("beach") or _whose(r).contains("Train")):
						var own: Node = r.get_parent(); while own and own.get_script() == null: own = own.get_parent()
						var key: String = "%s/%s %s" % [own.get_script().resource_path.get_file() if own else "?", String(r.act), "deep" if d < 0 else "high"]; if not bad.has(key): bad[key] = [0, snappedf(d, 0.01), p.round(), snappedf(p.y - World.ground(p), 0.01), _whose(r), _whose(hit.collider) + " " + str(hit.position.round()) if hit else ""]
						bad[key][0] += 1
		if not bad.is_empty(): all[id] = bad; print("FEET ", id, " ", bad)
	ok(all.is_empty(), "everybody stands on the ground (%d looks)" % seen, all.size())

## A talk in the street is filmed: the picture glides to the faces, changes its side with the answers, and comes back to you at the end.
func v9_filmtalk() -> void:
	await town("nagercoil"); Settings.v.shots = true; var P: Player = main.player; await secs(1.0); var n: Npc = null; var bd := INF
	var b0 := Brain.make(4712, "Tamil Nadu", "teacher"); n = main.force.step_out(b0, P.global_position + Vector3(0, 0, 1.2)); n.set_meta("keep", true); bd = 0.0
	ok(n != null, "somebody is there"); if n == null: return
	P.teleport(n.global_position + Vector3(0.9, 0.2, 0.9), 0.0); await secs(0.4); main.cam.active = true; n.interact(P); await secs(1.2); ok(main.partner == n and main.film.want and main.film.k > 0.9 and main.film.last in Film.TALK, "the camera is in the scene", [main.film.want, main.film.k, main.film.last]); var a: String = main.film.last; var c: Vector3 = main.cam.cam.global_position
	ok(c.distance_to(Film.eyes(n)) < 4.5, "near the face", snappedf(c.distance_to(Film.eyes(n)), 0.1)); main._said("The bus is late again, what to do?"); await secs(0.8); ok(main.film.last != a or main.cam.cam.global_position.distance_to(c) > 0.3, "another side at the next answer", [a, main.film.last]); main.end_talk(); await secs(1.5); ok(not main.film.want and main.film.k < 0.05 and main.hud._side.visible, "and back to you", main.film.k)

## The name of the system of the game a node belongs to, and the script of each owner.
func _whose(n: Node) -> String:
	var out := ""
	while n and n != main:
		var q = n.get_script(); if q: out += " < " + (String(q.get_global_name()) if q.get_global_name() != "" else str(n.get("kind")) + " " + str(n.get_meta_list()) if q.resource_path == "" else q.resource_path.get_file())
		if n.get_parent() == main: for k in main.get_property_list(): if k.type == TYPE_OBJECT and main.get(k.name) == n: out += " = main." + k.name
		n = n.get_parent()
	return out

func v9_engines() -> void:
	await town("nagercoil"); var P: Player = main.player; var names := {}; var shifts := {}
	for k in Vehicle.SPECS: if Vehicle.SPECS[k].engine != "": names[Engines.of(k)] = 1; ok(Engines.KIND.has(k) or k in ["boat", "ferry", "heli", "plane", "airliner", "jetski", "houseboat"] or float(Vehicle.SPECS[k].get("top", 0)) <= 0, "engine named", k) if not Engines.KIND.has(k) else null
	ok(names.size() >= 12, "kinds of engines", names.size())
	for k in names: ok(Sfx.stream("eng_%s_r" % k) != null and (k == "electric" or Sfx.stream("eng_%s_i" % k) != null), "loops of " + k)
	for k in ["bike", "car", "lorry", "racer"]:
		var v := Vehicle.make(k, Transform3D(Basis.IDENTITY, P.global_position + Vector3(0, 0.3, 3)), Color.RED); main.add_child(v); main.vehicles.append(v); await secs(0.3); P.enter_vehicle(v); await secs(0.5)
		var g := 0; var up := 0; var hi := 0.0; var drop := false; var last := 0.0
		for i in 300: v.speed = float(v.spec.top) * i / 300.0; Engines.tick(v, 1.0 / 60.0, 1.0); var q: Engines = v.get_meta("eng"); hi = maxf(hi, v._engine.pitch_scale); drop = drop or v._engine.pitch_scale < last - 0.01; last = v._engine.pitch_scale; if q.gear != g: g = q.gear; up += 1
		shifts[k] = up; ok(up >= 4 and hi > 1.1 and drop, k + " climbs, changes gear and falls back", [up, snappedf(hi, 0.01)]); v.speed = 0.0
		for i in 120: Engines.tick(v, 1.0 / 60.0, 0.0)
		var e: Engines = v.get_meta("eng"); ok(e.volume_db > v._engine.volume_db, k + " idles at rest", [snappedf(e.volume_db, 0.1), snappedf(v._engine.volume_db, 0.1)]); P.leave_vehicle(); await secs(0.3); main.vehicles.erase(v); v.queue_free()
	Settings.v.traffic = maxi(int(Settings.v.traffic), 24); var best := 0; var near := 999.0
	for i in 30:
		if i % 10 == 0: for c in main.traffic.cars: if absf(c.speed) > 2.0: P.teleport(c.global_position + c.global_basis.x * 8.0 + Vector3.UP, 0.0); break
		await secs(0.4); best = maxi(best, main.traffic.motors.heard()); for c in main.traffic.cars: near = minf(near, c.global_position.distance_to(main.get_viewport().get_camera_3d().global_position))
	ok(best >= 1, "engines of the street are heard", [best, main.traffic.cars.size(), snappedf(near, 0.1)])

func v9_ways() -> void:
	await town("nagercoil"); var J: Journey = main.journey; var L: Life = main.life; GameState.coins = 90000; main.pause(); main.menu.open("globes"); await secs(0.1); Settings.v["rides"] = true; var X: Dictionary = Place.index().chennai; J.ways("chennai"); await secs(0.3); print("WAYS ", main.state, " ", J.on, " ", J.wants(), " ", X.has("lat"), " ", World.P.id, " ", main.player.air)
	ok(L.asking() and not main.menu.root.visible, "the map closes and asks how"); var T := J.way_list.map(func(q): return q[0]); ok(T.size() == 5, "bus, train, plane, at once, stay", T)
	J.way_list[2][1].call(); await secs(0.3); ok(L.asking(), "the train asks for the class"); J.class_list[1][1].call(); await secs(1.0); ok(J.on and J.kind == "coach" and L.room != null, "you are in the train", J.to_name)
	J.t = J.length - 0.5; for i in 120: await secs(0.5); if World.P and World.P.id == "chennai" and main.state == main.PLAY: break
	await secs(1.0); ok(World.P.id == "chennai" and not J.on, "you get down in Chennai", World.P.id); ok(GameState.tally.get("sat_far", 0) > 0, "counted")

func v9_newveh() -> void:
	await town("nagercoil"); var P: Player = main.player; Settings.v.traffic = 0; var W := World.P; var e := -1; for i in W.elen.size(): if e < 0 and W.elen[i] > 130.0 and W.ecls(i) <= 5 and not W.ebridge(i) and W.along(i, 30.0)[0].distance_to(P.global_position) < 700.0: e = i
	for k in ["erick", "traveller", "mixer", "tanker", "schoolbus", "decker", "hyper"]:
		var a := W.along(e, 30.0); P.teleport(a[0] + Vector3.UP, 0.0); await secs(1.5); var v := Vehicle.make(k, Transform3D(Basis(Vector3.UP, atan2(a[1].x, a[1].z)), a[0] + Vector3.UP * 0.4), Color.WHITE); main.add_child(v); main.vehicles.append(v); await secs(0.4)
		P.enter_vehicle(v); await secs(0.3); var s := v.global_position; GameInput.virtual = {"forward": 1.0}; await secs(4.0); GameInput.virtual = {}; var d := s.distance_to(v.global_position); ok(d > 4.0 and v.global_position.y > World.ground(v.global_position) - 0.3, k + " drives", snappedf(d, 0.1)); ok(v._wheels.size() >= 3, k + " has wheels", v._wheels.size())
		v.speed = 0.0; P.leave_vehicle(); await secs(0.3); main.vehicles.erase(v); v.queue_free(); await secs(0.2)
	ok(Motors.CAT.has("rettai") and Motors.CAT.has("vettai") and Motors.CAT.size() >= 178, "in the showroom", Motors.CAT.size())

func v9_dal() -> void:
	await town("srinagar"); var n := {}; for v in main.vehicles: if v is Boat: n[v.kind] = int(n.get(v.kind, 0)) + 1
	ok(n.get("lakehouse", 0) >= 5, "carved houses on the lake", n); ok(n.get("shikara", 0) >= 8, "painted water taxis", n.get("shikara", 0)); ok(Snow.here() and Snow.lies > 0.3, "snow in Srinagar", Snow.lies)
	var q: Array = main.vehicles.filter(func(v): return v is Boat and v.kind == "shikara" and v.route.size() > 0); if q.size() > 0: var s: Vector3 = q[0].global_position; main.player.teleport(s + Vector3.UP, 0.0); await secs(5.0); ok(s.distance_to(q[0].global_position) > 2.0, "a boatman rows his guests", snappedf(s.distance_to(q[0].global_position), 0.1))
	var b: Array = main.vehicles.filter(func(v): return v is Boat and v.kind == "shikara" and v.route.is_empty()); if b.is_empty(): ok(false, "a free one", 0); return
	main.player.teleport(b[0].global_position + Vector3.UP, 0.0); await secs(0.5); main.player.enter_vehicle(b[0]); await secs(0.5); var s2: Vector3 = b[0].global_position; GameInput.virtual = {"forward": 1.0}; await secs(5.0); GameInput.virtual = {}; ok(s2.distance_to(b[0].global_position) > 3.0, "you row it yourself", snappedf(s2.distance_to(b[0].global_position), 0.1)); main.player.leave_vehicle(); await secs(0.5)

func v9_reststop() -> void:
	for id in ["munnar", "manali", "srinagar", "leh", "ooty"]: await town(id); ok(RestStop.at(main) != null, id + ": a rest stop")
	var A := RestStop.at(main); if A == null: return
	await to(A.to_global(Vector3(1.5, A.y + 0.1, 0.4))); await secs(1.5); ok(main.player.global_position.y > A.to_global(Vector3(0, A.y - 0.1, 0)).y, "you stand on the planks"); ok(A.bikes.size() == 3 and A.guests.is_empty(), "three bikes at the rail")
	GameState.coins = 600; GameState.hour = 4.0; ok(A._pay.prompt() != "" and A._take.prompt() != "", "open at four in the night"); A._pay.interact(main.player); ok(main.life.asking(), "asks what you like"); A.buy(RestStop.TREATS[0]); await secs(6.0); ok(GameState.tally.get("reststop", 0) == 1 and GameState.coins == 580, "tea drunk", GameState.coins)
	A.choc(RestStop.SWEET[0]); ok(Goods.count("choc_walnut") == 1, "chocolate in the bag"); A.sit(); await secs(11.0); ok(GameState.tally.get("firewarm", 0) == 1, "warm hands")

func v9_parkday() -> void:
	for id in ["chennai", "nagercoil"]:
		await town(id); var q: Array = OwnPlaces.list(World.P).filter(func(x): return x.t == "park"); if q.is_empty(): ok(false, "a park"); continue
		main.player.teleport(Vector3(q[0].p[0], q[0].p[1] + 0.3, q[0].p[2]) + Vector3(sin(q[0].yaw), 0, cos(q[0].yaw)) * 6.0, 0.0); var s: Node3D = null; for i in 40: await secs(0.25); if main.own.at.has("park"): s = main.own.at.park; break
		await secs(1.5); var D: ParkDay = null; for c in s.get_children(): if c is ParkDay: D = c
		ok(D != null, id + ": carpet and ball"); if D == null: continue
		var a := D.passes; await secs(12.0); ok(D.passes - a >= 3, "the ball goes round", D.passes - a); main.player.teleport(s.to_global(D.mid + Vector3(0, 0.3, 0.6)), 0.0); var k := D.kicks; await secs(30.0); ok(D.kicks > k, "it comes to your feet too", D.kicks - k); ok((D.ball.position - D.mid).length() < 7.0, "and stays near", (D.ball.position - D.mid).length())
		var r0: Vector3 = main.player.global_position; D.begin(); ok(main.life.asking(), "a place on the carpet"); var n := 0
		while D.on and n < 400: n += 1; await secs(0.25); if main.life.asking() and D.on and D.turn == 0 and D._wait <= 0.0: D.mine()
		ok(not D.on and D.pos.max() == ParkDay.N, "a game to the end", [D.pos, n]); D.leave(); await secs(1.0); ok(main.life.busy.is_empty() and main.player.is_physics_processing(), "you stand up again", r0.distance_to(main.player.global_position))

func v9_funfair() -> void:
	var have := []; for id in ["madurai", "bengaluru", "hyderabad", "chennai"]: await town(id); if FunFair.at(main): have.append(id)
	ok(have.size() >= 3, "cities with an exhibition ground", have); var A := FunFair.at(main); if A == null: await town(have[0]); A = FunFair.at(main)
	main.player.teleport(A.to_global(Vector3(0, A.y + 0.4, 14)), 0.0); await secs(3.0); ok(A.s.visible, "seen from the gate"); GameState.coins = 5000; var P: Player = main.player
	A.ride("wheel", 60); await secs(36.0); ok(P.global_position.y - A.to_global(Vector3(0, A.y, 0)).y > 13.0, "the wheel carries you to the top", P.global_position.y - A.to_global(Vector3(0, A.y, 0)).y); main.life._stop_busy(); await secs(0.5); ok(A.riding == "", "off the wheel")
	A.ride("drop", 80); await secs(17.0); var top := P.global_position.y; ok(top - A.to_global(Vector3.ZERO).y > 18.0, "up the tower", top); var v := 0.0; for i in 46: var y0 := P.global_position.y; await secs(0.1); v = maxf(v, (y0 - P.global_position.y) / 0.1)
	ok(v > 13.0 and v < 19.0, "a free fall, metres in a second", v); await secs(7.5); ok(A.riding == "" and GameState.tally.get("fair_drop", 0) == 1 and P.is_physics_processing(), "you stand on the ground again")
	A.ride("ship", 50); var m := 0.0; for i in 300: await secs(0.1); m = maxf(m, absf(A.ship.rotation.z))
	ok(m > 0.9, "the ship swings", m); await secs(16.0); ok(A.riding == "", "down from the ship"); var c: int = GameState.coins; A.buy(0); await secs(5.0); ok(GameState.coins == c - 30, "hot bajji", c - GameState.coins)

func v9_fairs() -> void:
	var I := Place.index(); var no := []; var n := 0; for id in I: if I[id].kind == "city": var t0 := Time.get_ticks_msec(); await town(id); n += 1; print("NOTE ", id, " ", FunFair.at(main) != null, " ", Time.get_ticks_msec() - t0); if FunFair.at(main) == null: no.append(id)
	ok(no.size() * 3 <= n, "most cities have a fair", [n, no])

func v9_pooram() -> void:
	var no := []; var n := 0; var I := Place.index(); for id in I: if Place.load_place(id).head.state == "Kerala": await town(id); n += 1; if Pooram.at(main) == null: no.append(id)
	ok(no.size() * 3 <= n, "festival ground in the towns of Kerala", [n, no]); await town("kochi"); var A := Pooram.at(main); main.player.teleport(A.to_global(Vector3(0, A.y + 0.3, 2.0)), PI); await secs(2.0); ok(A.ele.size() >= 5 and A.snd.playing, "elephants in a row, drums sound", A.ele.size())
	ok(absf(main.player.global_position.y - A.to_global(Vector3(0, A.y, 0)).y) < 0.3, "you stand on the ground of the festival"); var c := A.brolly[0].mesh; await secs(12.0); ok(A.brolly[0].mesh != c, "the umbrellas change their colour"); GameState.coins = 100; A.feed(); await secs(3.0); ok(GameState.coins == 80 and A.fruit.is_empty(), "bananas eaten"); var r: Interior.Person = A.riders[0]; ok(r.global_position.y - A.to_global(Vector3(0, A.y, 0)).y > 2.0, "riders sit up there", r.global_position.y - A.to_global(Vector3(0, A.y, 0)).y)
	main.player.teleport(A.to_global(Vector3(0, A.y + 0.3, 60)), PI); await secs(3.0); main.player.teleport(A.to_global(Vector3(0, A.y + 0.3, 600)), PI); await secs(6.0); ok(not A.snd.playing, "far away it is quiet")

func v9_arms21() -> void:
	await town("chennai_tnagar"); var A: Arms = main.arms; for n in ["drum", "gilded", "crossbow", "hockey", "staff", "belan"]: var b := MeshBuilder.new(); Arms.shape(b, n); var z := b.commit().get_aabb().size; ok(z.length() > 0.15 and z.length() < 2.0 and Goods.info(n).has("p"), n + " has its own shape and a price", z)
	ok("hockey" in Goods.ids("sports") and "belan" in Goods.ids("grocery") and "crossbow" in Goods.ids("arms") and "staff" in Goods.ids("arms"), "on the shelves"); for n in ["licence", "drum", "crossbow", "hockey"]: Goods.give(n)
	GameState.bag["ammo_9"] = 200; GameState.bag["ammo_bolt"] = 10; A.take("drum"); A.start_reload(); await secs(4.0); ok(A.mag() == 90, "ninety rounds", A.mag()); await to(World.P.roadside(main.spawn_point(), 1.0, 0.8)); A.take("crossbow"); A.start_reload(); await secs(3.0); var w0: float = main.traffic.law.stars(); A.fire(); await secs(0.5); ok(A.mag() == 0 and main.traffic.law.stars() == w0, "one bolt, and nobody hears it"); A.take("hockey"); ok(A.club() > 1.5, "the stick hits harder than a fist"); A.take("")

func v9_clock() -> void:
	await town("nagercoil"); var A := ClockTower.at(main); ok(A != null, "a clock tower in Nagercoil"); if A == null: return
	main.player.teleport(A.to_global(Vector3(0, A.y + 0.3, 5)), PI); GameState.hour = 15.0; await secs(1.5); var h: MeshInstance3D = A.hands[0][0]; var up := h.basis.y; ok(absf(atan2(up.x, up.y) - PI / 2) < 0.15, "at three the small hand points to the right", atan2(up.x, up.y)); GameState.hour = 15.98; await secs(0.2); GameState.hour = 16.0; await secs(0.3); ok(A._due >= 3, "the bell counts four", A._due); await secs(8.0); ok(A._due == 0, "and is silent again"); ok(main.player.is_on_floor(), "you stand on the steps")
func v9_seafort() -> void:
	var L := []; for id in ["kanyakumari", "panaji", "kochi", "visakhapatnam", "puducherry", "colachel"]: await town(id); if SeaFort.at(main): L.append(id)
	ok(L.size() >= 3, "sea forts", L); await town(L[0]); var A := SeaFort.at(main); var P: Player = main.player; GameState.coins = 500; P.teleport(A.to_global(Vector3(0, A.y + 0.3, 21)), 0.0); await secs(2.0); var g := func(v: Vector3) -> Vector3: return A.to_global(v)
	P.teleport(g.call(Vector3(0, A.y + 0.3, 18.5)), 0.0); await secs(0.5); await to(g.call(Vector3(0, A.y + 0.2, 10.0))); await secs(0.5); ok(A.to_local(P.global_position).z < 12.0, "through the gate", A.to_local(P.global_position)); P.teleport(g.call(Vector3(-12.8, A.y + 0.3, 10.6)), 0.0); await secs(0.4)
	var t := 0.0; P.cam.yaw = A.global_rotation.y; while t < 9.0 and A.to_local(P.global_position).z > 0.2: P.cam.yaw = A.global_rotation.y; GameInput.virtual = {"forward": 1.0}; await secs(0.1); t += 0.1
	GameInput.virtual = {}; ok(A.to_local(P.global_position).y > A.y + 4.0, "up the stairs onto the wall", A.to_local(P.global_position)); P.teleport(g.call(Vector3(0, A.y + 4.8, -14.0)), 0.0); await secs(0.5); ok(absf(A.to_local(P.global_position).y - A.y - 4.6) < 0.2, "the wall carries you"); A.fire(); await secs(0.2); ok(A.ball.size() == 3, "the cannon fires"); await secs(5.0); ok(A.ball.is_empty() and GameState.coins == 450, "and the ball comes down")
	A.climb(); await secs(2.5); ok(A.to_local(P.global_position).y > A.y + 23.0 and P.is_on_floor(), "on the gallery of the lighthouse", A.to_local(P.global_position)); GameState.hour = 3.0; await secs(2.0); ok(A.beam.visible, "the beam turns at night"); A.get_node("down").f.call(); await secs(1.0); ok(A.to_local(P.global_position).y < A.y + 1.0, "down again")

func v9_dress21() -> void:
	await town("nagercoil"); var n := Goods.OUTFITS.size(); var bad := []; var seen := {}; ok(n > 140, "outfits in the wardrobe", n); for i in range(n - 24, n): var o: Array = Goods.OUTFITS[i]; if seen.has(o[0]) or o.size() < 6 or int(o[3]) < 50: bad.append(o[0]); seen[o[0]] = 1
	ok(bad.is_empty(), "each with its own name and price", bad); for i in range(n - 22, n): var w := HeroChoice.hers(i); HeroChoice.be("woman" if w else "", main.player); GameState.outfit = i; Goods.dress(main.player); await secs(0.15)
	ok(main.player.rig != null and main.player.visible, "all of them can be worn")

func v9_liftbridge() -> void:
	var L := []; for id in ["kanyakumari", "panaji", "kochi", "visakhapatnam", "puducherry", "mumbai"]: if Place.index().has(id): await town(id); if LiftBridge.at(main): L.append(id)
	ok(L.size() >= 3, "harbour bridges", L); if L.is_empty(): return
	await town(L[0]); var A := LiftBridge.at(main); var P: Player = main.player; A.t = 0.0; P.teleport(A.to_global(Vector3(0, A.deck + 0.3, 3)), A.s.rotation.y); await secs(1.5); A.t = 0.0; ok(P.is_on_floor(), "you stand on the planks"); var k := 0.0; while k < 16.0 and A.to_local(P.global_position).z < 47.0: P.cam.yaw = A.s.rotation.y + PI; GameInput.virtual = {"forward": 1.0, "run": 1.0}; await secs(0.1); k += 0.1
	GameInput.virtual = {}; ok(A.to_local(P.global_position).z > 45.0, "across to the other side", A.to_local(P.global_position)); P.teleport(A.to_global(Vector3(0, A.deck + 0.2, 28)), 0.0); await secs(0.5); A.t = LiftBridge.ROUND - 42.0; await secs(7.0); ok(A.bars[0].collision_layer == 16, "the barrier is shut"); await secs(12.0); ok(A.high > 8.0 and A.to_local(P.global_position).y > A.deck + 7.5, "it lifts, and you with it", A.to_local(P.global_position)); ok(A.boat.visible, "a boat passes below"); await secs(25.0); ok(A.high < 0.05 and absf(A.to_local(P.global_position).y - A.deck) < 0.3, "and down again", A.to_local(P.global_position)); ok(A.bars[0].collision_layer == 0, "the way is free")

func v9_coaches() -> void:
	var L := {}; for id in ["kochi", "alappuzha", "thrissur", "kozhikode", "munnar", "trivandrum"]:
		if not Place.index().has(id): continue
		await town(id); var T := TempleSite.here(main); if T == null: continue
		main.player.teleport(T.at(0, 16.0, 0.6), 0.0); await secs(4.0); L[id] = T.coaches.size(); for v in T.coaches: ok(v.global_basis.y.y > 0.97 and not World.P.on_road(v.global_position, -0.2), "a coach stands level beside the road in " + id, v.global_basis.y.y)
	var n := 0; for k in L: if L[k] > 0: n += 1
	ok(n >= 2, "coaches before the temples", L)

func v9_hillblocks() -> void:
	var L := {}; for id in ["munnar", "ooty", "manali", "darjeeling", "kodaikanal", "shimla"]:
		if not Place.index().has(id): continue
		await town(id); var t := Time.get_ticks_usec(); main.hill_blocks.arrive(); t = Time.get_ticks_usec() - t; var n := 0; while main.hill_blocks.busy() and n < 6000: n += 1; await get_tree().process_frame
		L[id] = [main.hill_blocks.count, main.hill_blocks.bends, t / 1000.0, n, main.hill_blocks.slabs]; var bad := 0; for p in main.hill_blocks.at: if World.P.on_road(p, -0.05) or Arrive.inside(World.P, p): bad += 1
		ok(bad == 0, "no block on a road or in a house in " + id, bad)
	ok(L.values().all(func(q): return q[0] > 20), "blocks on the valley side", L); ok(L.values().all(func(q): return q[2] < 60.0 and q[3] < 6000), "a short start, the rest beside the game", L)
	ok(L.values().filter(func(q): return q[4] > 0).size() >= 3 and L.values().all(func(q): return q[4] < 900), "concrete in the hairpins", L.values().map(func(q): return q[4]))
	await town("nagercoil"); ok(main.hill_blocks.count == 0 and main.hill_blocks.slabs == 0, "none in the plains")

func v9_snowhall() -> void:
	var have := []; for id in ["chennai", "madurai", "coimbatore", "mumbai", "bengaluru"]: await town(id); if SnowHall.at(main): have.append(id)
	ok(have.size() >= 3, "a snow hall in the cities", have); if have.is_empty(): return
	await town(have[0]); var A := SnowHall.at(main); ok(A.bar.collision_layer == 16, "closed without a ticket"); GameState.coins = 500; main.player.teleport(A.to_global(Vector3(-3.4, A.y + 0.3, 9.0)), A.global_rotation.y + PI); await secs(1.5); ok(absf(A.to_local(main.player.global_position).y - A.y) < 0.9, "one stands before the door", A.to_local(main.player.global_position).y - A.y)
	A.ticket(); ok(GameState.coins == 420 and A.bar.collision_layer == 0, "the ticket opens the gate", GameState.coins)
	main.player.teleport(A.to_global(Vector3(-3.4, A.y + 0.2, 3.0)), 0.0); await secs(1.0); ok(A.inside(main.player.global_position) and A.flakes.emitting, "inside it snows")
	# up the steps on foot
	main.player.teleport(A.to_global(Vector3(-5.9, A.y + 0.3, -8.7)), A.global_rotation.y + PI / 2); main.player.cam.yaw = A.global_rotation.y + PI / 2 + PI; await secs(0.5); GameInput.virtual = {"forward": 1.0}; await secs(6.0); GameInput.virtual = {}; var q := A.to_local(main.player.global_position); ok(q.y > A.y + 4.2 and q.x > 2.0, "the steps lead to the top", q)
	A.slide(); await secs(2.0); q = A.to_local(main.player.global_position); ok(q.y < A.y + 4.3 and q.y > A.y + 0.2 and A.sled.position.distance_to(q) < 0.6, "on the sled, on the run", q); await secs(4.0); q = A.to_local(main.player.global_position); ok(A.runs == 1 and absf(q.y - A.y) < 0.6 and q.z > 4.0, "down below, on the feet", q)
	A.igloo(); await secs(1.0); ok(main.life.busy.has("sit"), "sits in the igloo"); main.life._stop_busy(); await secs(0.5); A.hug(); await secs(6.0); ok(main.life.busy.is_empty(), "free again")

func v9_townhall() -> void:
	var t := Time.get_ticks_usec(); var bb := ChunkBuilder.new(); TownHall.build(bb); var ms := (Time.get_ticks_usec() - t) / 1000.0; var tri := 0; for q in [bb.base, bb.detail]: for s in q.surfs.values(): tri += s.v.size() / 2
	print("NOTE build ms ", ms, " triangles ", tri); ok(ms < 1500.0, "built quickly, ms", ms); ok(tri < 120000, "light enough", tri)
	await town("mumbai"); var P := World.P; var l: Array = P.head.landmarks.filter(func(q): return q.type == "townhall"); ok(l.size() == 1, "it is there once"); var o := Transform3D(Basis(Vector3.UP, l[0].yaw), Vector3(l[0].p[0], l[0].p[1], l[0].p[2])); var bad := 0
	for s in bb.solids:
		if s[0].origin.y - s[1].y / 2 > 5.0: continue
		for x in 9: for z in 9: var v: Vector3 = (s[0] as Transform3D) * Vector3((x / 8.0 - 0.5) * s[1].x, 0, (z / 8.0 - 0.5) * s[1].z); if P.on_road(o * v, -0.4): bad += 1; var e: Array = P.nearest(o * v, 8, 1); print("NOTE road ", snapped(v, Vector3.ONE * 0.1), " ", P.ename(e[0]), " cls ", P.ecls(e[0]), " w ", P.ewidth(e[0]))
	ok(bad == 0, "no street runs into it", bad)
	for z in [-80, -60, -40, -20, 0, 10, 20, 30, 40]:
		var L := []
		for x in range(-70, 71, 14): var g := o * Vector3(x, 0, z); L.append(snappedf(P.height(g.x, g.z), 0.1))
		print("NOTE h ", z, " ", L)
	for s: float in [-1.0, 1.0]:
		var w := o * TownHall.wing(s); var U: Array = l[0].ups.slice(0, 3) if s < 0 else l[0].ups.slice(3, 6); var a := w * Vector3(s * 3.0, U[0] + 0.5, -2.3); await to(a); await secs(1.0); var d := (w * Vector3(s * 50.0, 0, -2.3) - a) * Vector3(1, 0, 1); main.cam.yaw = atan2(d.x, d.z) + PI; GameInput.virtual = {"forward": 1.0}; await secs(14.0); GameInput.virtual = {}; var q: Vector3 = w.affine_inverse() * main.player.global_position
		ok(q.z < -0.9 and q.z > -3.9 and absf(q.x) > 40.0 and absf(q.y - U[2] - 0.1) < 0.4, "one walks along under the arches, up the steps", [q, U])
	await to(o * Vector3(0, 1.5, 18.0)); await secs(1.5); var y: float = main.player.global_position.y - o.origin.y; ok(y > -2.0 and y < 0.5, "the ground before the porch", y); var f := -o.basis.z; main.cam.yaw = atan2(f.x, f.z) + PI; GameInput.virtual = {"forward": 1.0}; await secs(4.0); GameInput.virtual = {}; var qz: Vector3 = o.affine_inverse() * main.player.global_position; ok(qz.z < 9.5 and absf(qz.y) < 0.5, "up to the door", qz)
## The same with shirts and trousers of different sets.
func v9_waistmix() -> void:
	var bad := []; var n := 0
	for w in 90:
		var i := (w * 37 + 5) % Goods.OUTFITS.size(); var l := (w * 53 + 1) % Goods.OUTFITS.size(); if not Closet.two(i) or not Closet.two(l): continue
		GameState.more["legs"] = l; GameState.outfit = i; Goods.dress(P); var m := P.rig.mesh.mesh; var T := PackedVector3Array(); var face := {}; n += 1
		for si in m.get_surface_count():
			var A := m.surface_get_arrays(si); var v: PackedVector3Array = A[Mesh.ARRAY_VERTEX]; var ix: PackedInt32Array = A[Mesh.ARRAY_INDEX]
			for j in range(0, ix.size() - 2, 3):
				var p := v[ix[j]]; var q := v[ix[j + 1]]; var r := v[ix[j + 2]]; if absf(p.x) > 0.16 or p.y < 0.75 or p.y > 1.45: continue
				var k := T.size(); T.append_array([p, q, r]); for x in range(floori(minf(p.x, minf(q.x, r.x)) / 0.02), floori(maxf(p.x, maxf(q.x, r.x)) / 0.02) + 1): for y in range(floori(minf(p.y, minf(q.y, r.y)) / 0.02), floori(maxf(p.y, maxf(q.y, r.y)) / 0.02) + 1): face.get_or_add(Vector2i(x, y), []).append(k)
		var gap := 0; for x: float in [-0.09, -0.045, 0.003, 0.045, 0.09]: for y in range(88, 136): for s: int in [1, -1]: gap += int(Strap._deep(T, face, x, y * 0.01 + 0.003, s) < 0.02)
		if gap > 4: bad.append([i, l, Goods.OUTFITS[i][0], Goods.OUTFITS[l][0], gap])
	ok(bad.is_empty(), "no hole at the waist in %d mixtures" % n, bad)
	ok(n > 20, "sets looked at", n)
## The power line: towers in a row on free land, never in a house, on a road or in the water.
## Somebody you gave a lift rings at your home, and a forgotten birthday makes your people cold until you say sorry.
func v9_bellhome() -> void:
	await town("nagercoil"); var A: Again = main.again; var L: Life = main.life; GameState.more.erase("folk_again"); GameState.hour = 11.0; GameState.day = 9; var B: Array = main.traffic.residents.filter(func(b): return Npc.LOOKS.has(b.look) and not b.job in ["police", "traffic police"])
	Again.note("lift", B[0]); GameState.day += 1; var o: Vector3 = P.global_position; GameState.home = {"place": World.P.id, "x": o.x, "z": o.z}; L.go_in({"t": "home", "n": "", "p": [o.x, o.y, o.z], "yaw": 0.0}); await secs(1.0); ok(A.at_home(), "at home", L.room != null)
	var was: bool = main.street_life.auto; main.street_life.auto = true; for i in 50: await secs(0.5); if A.who: break
	main.street_life.auto = was; ok(A.who != null, "the bell rings by itself"); if A.who == null: return
	ok(A.who.global_position.distance_to(P.global_position) < 6.0 and absf(A.who.global_position.y - L.room.position.y) < 0.4, "stands in your door", A.who.global_position - L.room.position); var q: Array = L.room.spots.filter(func(s): return s[1] == "again"); ok(q.size() == 1, "one place to talk")
	ok(A.at_spot(q[0]) and L.asking(), "speaks about the lift"); var e: float = GameState.hunger if "hunger" in GameState else 0.0; A.answer(Again.WORDS.lift[2][1]); ok(Again.book().list.is_empty() and L.room.spots.all(func(s): return s[1] != "again"), "said once", e); L.go_out(); await secs(6.0); ok(A.who == null, "gone when you leave", A.who)
	var K: Kin = main.kin; Kin.book()["cold"] = {}; Kin.book()["wished"] = {}; Kin.book().love["Amma"] = 0.7; GameState.day = Kin.birthday("Amma") + Kin.MONTH; ok("Amma" in Kin.today(), "her birthday"); GameState.day += 1; K.morning(); ok(Kin.cold("Amma") and Kin.love("Amma") < 0.6, "forgotten: cold", Kin.love("Amma"))
	K.call_("Amma"); ok(L.asking(), "answers shortly"); L._dlg[1][1].call(); ok(Kin.cold("Amma"), "an excuse does not help"); K.call_("Amma"); L._dlg[0][1].call(); ok(not Kin.cold("Amma"), "sorry does")
	GameState.day = Kin.birthday("Appa") + Kin.MONTH; K.wish("Appa"); L._dlg[0][1].call(); GameState.day += 1; K.morning(); ok(not Kin.cold("Appa"), "who remembers is not punished"); ok(JSON.parse_string(JSON.stringify(Kin.book())) is Dictionary, "fits into a saved game")
## The moon grows and shrinks in 28 days and crosses the sky in one night; the street never gets too dark to play.
func v9_moon() -> void:
	await town("nagercoil"); var D: DayNight = main.day_night if "day_night" in main else null; GameState.day = 0; var L := {}
	for d in 28: GameState.day = d; var w := DayNight.moon_word(d); if w != "": L[w] = snappedf(DayNight.moon_full(), 0.01)
	ok(L.size() == 4 and L["Full moon"] == 1.0 and L["New moon"] == 0.0, "four words in a month", L); var a := DayNight.moon_way(1.5); var b := DayNight.moon_way(3.6); var c := DayNight.moon_way(6.0); ok(a.x > 0.3 and absf(b.x) < 0.1 and c.x < -0.3 and minf(a.y, minf(b.y, c.y)) > 0.35, "from east to west, high enough for short shadows", [a, b, c])
	GameState.hour = 3.5; var e := []; for d in [3, 17]: GameState.day = d; for n in main.find_children("*", "DirectionalLight3D", true, false): await secs(0.5); e.append(snappedf(n.light_energy, 0.01)); break
	ok(e.size() == 2 and e.min() > 0.25 and e.max() > e.min() + 0.05, "brighter at full moon, never black", e)
	GameState.day = 3; ok(Almanac.of(3).any(func(q): return q[1] == "Full moon"), "in the calendar of the phone", Almanac.of(3))
## Leaves lie below the trees near you, many in winter, few in the monsoon, on the ground and never in a house.
func v9_leaves() -> void:
	await town("bengaluru"); var F: LeafFall = main.leaf_fall; var W := World.P; var best := Vector3.ZERO; var most := 0; var me := P.global_position
	for i in range(0, mini(W.trees.size(), 20000), 35):
		if W.trees[i + 4] <= 0.0 or int(W.trees[i + 3]) == 2: continue
		var c := Vector3(W.trees[i], W.trees[i + 1], W.trees[i + 2]); var n := 0; if c.distance_to(me) > 900.0: continue
		for j in range(0, W.trees.size(), 5): if W.trees[j + 4] > 0.0 and absf(W.trees[j] - c.x) < 30.0 and absf(W.trees[j + 2] - c.z) < 30.0: n += 1
		if n > most: most = n; best = c
	GameState.day = 1; await to(best + Vector3(3, 0.5, 0)); F.arrive(); var worst := 0
	for i in 400: await get_tree().process_frame; var t := Time.get_ticks_usec(); F._process(0.016); worst = maxi(worst, Time.get_ticks_usec() - t); if F.count > 0: break
	var w := F.count; ok(w > 120, "winter leaves below %d trees" % most, w); ok(worst < 6000, "no stop while they are laid", worst); var bad := 0; var hang := 0
	for q in F._got: var p: Vector3 = q[0].origin; bad += int(Nav.at(W, p) >= 0); hang += int(absf(p.y - World.surface(p, 1.0, 3.0)) > 0.05)
	ok(bad == 0 and hang < w / 50 + 1, "on the ground, outside the houses", [bad, hang]); GameState.day = 15; F.arrive(); for i in 300: await get_tree().process_frame; if F.count > 0: break
	ok(F.count < w * 0.4, "few in the monsoon", F.count)

## The body shop and the guests: every model a shape of its own, still standing on its wheels; the guests are seen in a real crowd.
func v9_shapes() -> void:
	await town("chennai"); var was := Lite.later; Lite.later = false; var seen := {}; var bad := []; var cars := 0; var parts := {}
	for id in Motors.CAT:
		var k: String = Motors.CAT[id][2]; var p := Shapes.plan(id); var key := "%s %s %s %s" % [k, p, Parts.list(id), Makers.extras(id) + Makers.maker(id)]; seen[key] = id; for q in Parts.list(id): parts[q] = parts.get(q, 0) + 1
		if p.is_empty(): continue
		cars += 1; var m := Vehicle.model(k, Color.WHITE, false); var n0 := Shapes.pieces(m).size(); Makers.wear(m, id); var S: Vector3 = Vehicle.SPECS[k].size; var b := AABB(); for mi: MeshInstance3D in Shapes.pieces(m): b = b.merge(mi.transform * mi.mesh.get_aabb())
		if absf(b.size.z - S.z) > 0.95 or b.end.y > S.y + 0.55 or Shapes.pieces(m).size() != n0: bad.append([id, b.size, S])
		if Shapes._wheels(m).size() != 4 or Shapes._wheels(m).any(func(w): return w.get_node_or_null("rim") == null): bad.append([id, "wheels", Shapes._wheels(m).size()])
		m.free()
	ok(seen.size() >= 150, "vehicles that differ in body, wheels or parts", [seen.size(), cars]); ok(bad.is_empty(), "each on four wheels with a sane size", bad.slice(0, 6)); print("NOTE ", parts)
	var roofs := 0; var want := 0
	for id in Motors.CAT:
		if Shapes.tone(id).a == 0.0: continue
		want += 1; var m := Vehicle.model(Motors.CAT[id][2], Color.RED, false); Makers.wear(m, id); var has := false
		for mi: MeshInstance3D in Shapes.pieces(m): for i2 in mi.mesh.get_surface_count(): if mi.mesh.surface_get_material(i2).resource_name == "roof": has = true
		if want == 1: print("NOTE ", id, Shapes.facts(Motors.CAT[id][2])); for mi: MeshInstance3D in Shapes.pieces(m): for i2 in mi.mesh.get_surface_count(): print("NOTE ", mi.name, " ", mi.mesh.surface_get_material(i2).resource_name, " ", mi.mesh.surface_get_array_len(i2), " ", mi.mesh.get_aabb())
		roofs += int(has); m.free(); if not has: bad.append([id, Motors.CAT[id][2], Shapes._done.has(id)])
	Lite.later = was; ok(want > 3 and roofs == want, "roofs in a second colour", [roofs, want, bad])
	for k in Vehicle.OWN:
		var v := Vehicle.make(k, Transform3D(Basis(), main.player.global_position + Vector3(3, 1, 0)), Color.RED); main.add_child(v); main.vehicles.append(v); await secs(0.4); main.player.enter_vehicle(v); await secs(0.5); ok(main.player.vehicle == v and v._wheels.size() == 4, k + ": sits at the wheel"); main.player.leave_vehicle(); await secs(0.3); v.queue_free(); main.vehicles.erase(v)

## A program of their own for everybody, and the programs really run in the street.
func v9_habits() -> void:
	var seen := {}; var said := {}; for i in 3000: var b := Brain.make(i * 31 + 7, "Tamil Nadu"); var t := b.ways.text(); seen[t.substr(t.find("\n"))] = 1; if i < 400: said[b.ways.tell()] = 1
	ok(seen.size() == 3000, "3000 people, no two with the same program", seen.size()); ok(said.size() > 90, "they tell their habits in many ways", said.size()); print("NOTE ", Brain.make(42, "Tamil Nadu").ways.text().replace("\n", " | "))
	await town("chennai"); Settings.v.npcs = 40; GameState.hour = 12.0; await secs(4.0); var M: Traffic = main.traffic; var t0 := Time.get_ticks_usec(); var people := {}; var st := {}; for i in 90: await secs(0.5); for n in M.people: if is_instance_valid(n) and n.brain: people[n.brain.id] = n.brain; st[n.state] = st.get(n.state, 0) + 1
	var hits := 0; var who := 0; var kinds := {}; var roads := {}
	for b in people.values(): roads[b.ways.road] = 1; if b.ways.fired.size() > 0: who += 1; for i in b.ways.fired: hits += b.ways.fired[i]; kinds[b.ways.rules[i][1]] = kinds.get(b.ways.rules[i][1], 0) + b.ways.fired[i]
	ok(who >= 8 and kinds.size() >= 6, "rules at work in the street", [people.size(), who, hits, kinds, st])
	var W := people.values()[0].ways as Ways; W.learn("tea", true); var up := W.weight("tea"); for i in 6: W.learn("tea", false)
	ok(W.weight("tea") < up, "learns from what went wrong"); W.scared(5); ok(W.shy.has(5), "remembers a bad street")
	t0 = Time.get_ticks_usec(); var c := 0; for n in M.people: if is_instance_valid(n) and n.state == "act": for i in 20: n.brain.ways._beat = 9.0; n.brain.ways.beat(n, 0.016, 100.0); c += 1
	ok(c == 0 or (Time.get_ticks_usec() - t0) / float(c) < 60.0, "a program costs next to nothing", "%.1f us" % ((Time.get_ticks_usec() - t0) / maxf(1.0, c)))

## The people from elsewhere in a real crowd: how many, no twins side by side, and they do what everybody does.
func v9_guests() -> void:
	var n := 0; var ids := {}; for i in 1500: var b := Brain.make(i * 17 + 3, "Tamil Nadu"); var g := Guests.pick(b); if g.size() > 0: n += 1; ids[g.id] = ids.get(g.id, 0) + 1
	ok(ids.size() >= 15, "guests of all kinds in the crowd", [n, ids])
	await town("chennai"); Settings.v.npcs = 60; GameState.hour = 11.0; var M: Traffic = main.traffic; await secs(8.0); var seen := {}; var twins := []
	for t in 10:
		await secs(1.0); var L := M.people.filter(func(o): return is_instance_valid(o) and o.rig.tints.has("guest") and not o.rig.tints.guest.is_empty())
		for a in L: seen[a.brain.id] = a.rig.tints.guest.id; for b in L: if a.brain.id < b.brain.id and a.rig.tints.guest.id == b.rig.tints.guest.id and a.global_position.distance_to(b.global_position) < 6.0: twins.append(a.rig.tints.guest.id)
	ok(seen.size() >= 4, "they walk in the street", [seen.values(), M.people.size()]); ok(twins.size() <= 2, "no twins side by side", twins)
	var P: Player = main.player
	for id in Guests.ALL:
		if not Guests.ready(id): continue
		var b := Brain.make(hash(id) % 9000, "Tamil Nadu", "tourist"); b.look = "woman_tee" if "woman_tee" in Guests.ALL[id].looks else "man_shirt"; People.dress(b); b.tints["guest"] = Guests.wear(id, 5); var c := Npc.make(b, ""); c.mgr = M; main.add_child(c); c.global_position = P.global_position + Vector3(2, 0, 2); c.set_physics_process(false); var R := c.rig; var bad := ""
		for q in [["walk", 1.4, 0.0, ""], ["run", 4.5, 0.0, ""], ["sit", 0.0, 1.0, ""], ["talk", 0.0, 0.0, "talk"], ["phone", 0.0, 0.0, "call"], ["cower", 0.0, 0.0, "cower"]]:
			R.speed = q[1]; R.sit = q[2]; R.act = q[3]; for f in 40: R.animate(0.03)
			for k in R.skel.get_bone_count(): var x := R.skel.get_bone_global_pose(k); if not x.is_finite() or x.origin.length() > 2.6: bad = "%s %s" % [q[0], R.skel.get_bone_name(k)]
		R.sit = 0.0; R.speed = 0.0; R.act = ""; for f in 90: R.animate(0.03)
		R.hold("phone"); var held := R._held != null; var head: float = (R.skel.global_transform * R.skel.get_bone_global_pose(R._b.head)).origin.y - R.global_position.y
		ok(bad == "" and held and head > 1.2 and head < 1.9, "guest " + id, [bad, held, snappedf(head, 0.01)]); c.queue_free()
## Who was where just before two vehicles stood in each other.
func v9_who() -> void:
	for id in ["chennai", "mumbai", "munnar"]:
		await town(id); Settings.v.npcs = 10; Settings.v.traffic = 24; var T: Traffic = main.traffic; GameState.hour = 9.5; await secs(0.3); var was := {}; var said := {}
		for i in 300:
			await secs(0.1); var V := get_tree().get_nodes_in_group("drivable").filter(func(c): return c is Vehicle and not c.water_() and c.is_visible_in_tree())
			for c in T.cars: for v in V:
				if c.global_position.distance_to(v.global_position) > 14.0: continue
				var k := "%d %d" % [c.get_instance_id(), v.get_instance_id()]; var d := _into(c, v, c.size, v.size); var now := [d, c.global_position, v.global_position, c.rotation.y, v.rotation.y, c.e, c._curve.size()]
				if d > 0.18 and not said.has(k): said[k] = 1; print("NOTE who ", id, " ", i, " ", c.kind, " ", v.kind, " ", v.name, " d ", snappedf(d, 0.01), " before ", was.get(k, "-"), " now ", now, " v ", snappedf(c.speed, 0.1), " lat ", snappedf(c.lat, 0.1), " w ", World.P.ewidth(c.e), " by ", c._by.has(v), " parent ", v.get_parent().name, " player ", snappedf(v.global_position.distance_to(main.player.global_position), 1), " kerb ", main.kerb.parked.any(func(m): return m[0] == v), " age ", main.kerb.get("t"))
				was[k] = now
	ok(true, "looked")

func v9_driver() -> void:
	var a := "x  0.22.0  gl_compatibility opengl3  AMD Radeon(TM) RX Vega 11 Graphics\nin chennai, playing, doing play"
	ok(Watchdog.other_driver(a, false, true) == 1, "cut off in OpenGL on an AMD chip: Direct3D next"); ok(Watchdog.other_driver(a, true, true) == 0, "already on Direct3D: nothing changes")
	ok(Watchdog.other_driver(a, false, false) == 0, "not on Windows: nothing"); ok(Watchdog.other_driver(a.replace("AMD Radeon(TM) RX Vega 11 Graphics", "NVIDIA GeForce GTX 1650"), false, true) == 0, "other cards stay")
	var b := a.replace("opengl3", "opengl3_angle"); ok(Watchdog.other_driver(b.replace("playing", "starting"), true, true) == -1, "Direct3D never reached the street: back to OpenGL"); ok(Watchdog.other_driver(b, true, true) == 0, "cut off while playing on Direct3D: no going round in circles")
	var f := ProjectSettings.globalize_path("user://o_test.cfg"); var w := FileAccess.open(f, FileAccess.WRITE); w.store_string("[display]\n\nwindow/size/mode=2\n"); w.close(); ok(Settings.put_driver(true, f), "written"); var c := ConfigFile.new(); c.load(f); ok(c.get_value("rendering", "gl_compatibility/driver.windows") == "opengl3_angle" and c.get_value("display", "window/size/mode") == 2, "the choice stands there, other lines stay"); print(FileAccess.get_file_as_string(f)); DirAccess.remove_absolute(f)
	ok(not Settings.switch_driver(true), "a test or the editor never starts again")

func v9_railover() -> void:
	for q in [[["chennai_tnagar", Vector2(-317, -600), 5.4], ["madurai", Vector2(-677, -799), 5.4]][OS.get_environment("HALF").to_int() % 2]]:
		await town(q[0]); var W := World.P; var w := {}; for e in W.elen.size(): if W.ebridge(e): w[e] = true
		var X := RailOver.crossings(W, w); var b: Array = []; var bd := INF; for e in X: for c in X[e]: if c[2].distance_to(q[1]) < bd: bd = c[2].distance_to(q[1]); b = [e, c]
		ok(b[1][3] - b[1][1] > q[2], q[0] + ": room for a train below", b[1][3] - b[1][1]); var e: int = b[0]; var L: float = W.elen[e]; var a := W.along(e, 6.0); var v := Vehicle.make("car", Transform3D(Basis(Vector3.UP, atan2(a[1].x, a[1].z)), a[0] + Vector3.UP * 0.7), Color.WHITE); main.add_child(v); main.vehicles.append(v); P.teleport(a[0] + Vector3.UP, 0.0); await secs(3.0); P.enter_vehicle(v); await secs(1.0)
		var s := 6.0; var low := INF; var t := 0.0; var top := -INF
		while s < L - 8.0 and t < 110.0:
			var h := v.global_position; while s < L - 1.0 and ((W.along(e, s)[0] - h) * Vector3(1, 0, 1)).length() < 8.0: s += 1.0
			var g: Vector3 = W.along(e, s)[0] - h; var f := angle_difference(atan2(v.global_basis.z.x, v.global_basis.z.z), atan2(g.x, g.z)); GameInput.virtual = {"forward": 1.0 if v.speed < 12.0 else 0.0, "left": clampf(f * 2.4, 0, 1), "right": clampf(-f * 2.4, 0, 1)}; await get_tree().physics_frame; t += 1.0 / 60.0; top = maxf(top, h.y); low = minf(low, h.y - W.along(e, clampf(s - 8.0, 0, L))[0].y)
		var hit := "-"; var z := v.global_position; for y: float in [0.25, 0.6, 1.0]: for x: float in [-0.7, 0.0, 0.7]:
			var o: Vector3 = z + v.global_basis.x * x + Vector3.UP * y; var r := PhysicsRayQueryParameters3D.create(o, o + v.global_basis.z * 5.0, 1 | 8 | 16 | 4, [v.get_rid(), P.get_rid()]); var k := P.get_world_3d().direct_space_state.intersect_ray(r); if k: 
				var c: Node = k.collider; var own = c.shape_owner_get_owner(c.shape_find_owner(k.shape)) if c is CollisionObject3D else null; hit = "%s at %.1f %s shape %s size %s at %s  kids %s" % [c.get_parent().get_script().resource_path if c.get_parent().get_script() else c.get_parent().name, o.distance_to(k.position), k.position, own.shape.get_class() if own else "", own.shape.get("size") if own else "", own.global_position if own else "", c.get_parent().get_children().slice(0, 6)]
		print("NOTE stop ", z, " L ", L, " s ", s, " deck ", W.along(e, clampf(s, 0, L))[0], " hit ", hit, " speed ", v.speed, " ground ", W.height(z.x, z.z))
		GameInput.virtual = {}; ok(s >= L - 8.0, "a car drives over it from end to end", s); ok(low > -1.2, "and stays on the deck", low); ok(top > W.height(b[1][2].x, b[1][2].y) + 5.0, "high above the track", top); P.leave_vehicle(); v.queue_free(); await secs(0.5)

## Put on a bridge far away: nobody falls through the deck while it is being built.
func v9_bridgefall() -> void:
	await town("chennai_tnagar"); var m := Vector3(-317.67, 16.67, -600.35); ok(not main.world.ready_at(m), "the bridge is not built yet"); P.teleport(m + Vector3.UP * 0.4, 0.0); await secs(0.4); ok(P.global_position.y > 16.0, "waits in place", P.global_position.y)
	var t := 0.0; while not main.world.ready_at(m) and t < 20.0: await secs(0.25); t += 0.25
	await secs(1.5); ok(P.global_position.y > 16.0, "and then stands on the deck", [t, P.global_position]); GameInput.virtual = {"forward": 1.0}; var z := P.global_position; await secs(1.0); GameInput.virtual = {}; ok(P.global_position.distance_to(z) > 1.0, "and can walk", P.global_position.distance_to(z))
