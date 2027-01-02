extends "res://tests/late_story.gd"
## Ways in and out again, the partner, the phone orders: what the player reported after 0.22. --script=f_live --part=inout
func _free_steps() -> int:      # into how many of eight directions can you walk two metres?
	var n := 0; var a := P.global_position
	for i in 8:
		var d := Vector3(sin(i * TAU / 8), 0, cos(i * TAU / 8)); var q := PhysicsRayQueryParameters3D.create(a + Vector3.UP * 1.0, a + Vector3.UP * 1.0 + d * 1.6, 1 | 8 | 16); if P.get_world_3d().direct_space_state.intersect_ray(q).is_empty(): n += 1
	return n
func _walk_away() -> float:
	var a := P.global_position; var best := 0.0
	for i in 8:
		P.cam.yaw = i * TAU / 8; GameInput.virtual = {"forward": 1.0}; await secs(0.7); GameInput.virtual = {}; best = maxf(best, Vector2(P.global_position.x - a.x, P.global_position.z - a.z).length()); if best > 2.0: return best
		if main.life.room: return -1.0
	return best
func _inout(f: Dictionary, tag: String) -> void:
	var L: Life = main.life; await to(Life.front(f)); var a := P.global_position; L.go_in(f); await secs(0.5); if L.room == null: print("NOTE closed ", tag); return
	var x := []; for q in L.room.spots: if q[1] == "exit": x = q
	if x.is_empty(): ok(false, tag + ": no way out in " + L.room.kind); L.go_out(); return
	var e: Vector3 = L.room.position + x[0]
	P.heading = 0.0; var s := P.global_position; var stuck := await _walk_away_in(e); ok(Vector2(P.global_position.x - e.x, P.global_position.z - e.z).length() < 1.5, "%s (%s): the door can be reached on foot" % [tag, L.room.kind], [s - L.room.position, P.global_position - L.room.position, x[0]])
	P.teleport(e + Vector3.UP * 0.05, 0.0); await secs(0.2); await tap("interact"); await secs(1.6); ok(L.room == null, tag + ": out", L.room.kind if L.room else ""); if L.room: L.go_out()
	await secs(1.0); var w := await _walk_away(); ok(w > 1.5, tag + ": free before the door", [w, P.global_position.distance_to(a)])
func _walk_away_in(e: Vector3) -> bool:
	for i in 24:
		var d := e - P.global_position; if Vector2(d.x, d.z).length() < 0.9: break
		P.cam.yaw = atan2(d.x, d.z) + PI; GameInput.virtual = {"forward": 1.0}; await secs(0.12)
	GameInput.virtual = {}; return true
func v9_inout() -> void:
	for id in (["leh"] if OS.get_environment("IDS") == "" else OS.get_environment("IDS").split(",")):
		await town(id); GameState.hour = 11.0; GameState.coins = 900000
		var H: Array = main.life.homes(); print("NOTE ", id, " homes ", H.map(func(h): return h.get("rk", "")))
		var h := OS.get_environment("HALF").to_int(); var m := 4 if OS.get_environment("HALF") != "" else 1      # in four pieces
		for i in H.size(): if i % m == h: await _inout(H[i], "%s home %d %s" % [id, i, H[i].get("rk", "")])
		var seen := {}; for f in main.life.facilities():
			if not seen.has(f.t): seen[f.t] = 1; if seen.size() % m == h: await _inout(f, "%s %s" % [id, f.t])
func v9_ward() -> void:
	for id in (["leh", "chennai"] if OS.get_environment("IDS") == "" else OS.get_environment("IDS").split(",")):
		await town(id); GameState.hour = 2.5; GameState.coins = 5000; Life.rise = true; Settings.v.dive = true; await to(World.P.roadside(main.spawn_point(), 1.0, 0.8)); P.damage(500); await secs(12.0)
		var L: Life = main.life; ok(L.room != null and L.room.f.t == "hospital", id + ": awake in the hospital", [L.room.f.t if L.room else "", P.visible, P.is_physics_processing(), main.dive.t, GameInput.enabled]); ok(GameInput.enabled and P.is_physics_processing(), "keys work")
		var amb := 0; for c in main.get_children(): if c is Vehicle and c.kind == "ambulance": amb += 1
		ok(amb == 0, "the ambulance is gone", amb); if L.room: L.go_out(); await secs(1.0); var w := await _walk_away(); ok(w > 1.5, id + ": free in front of it", w)
		P.damage(500); await secs(1.0); P.damage(500); await secs(1.0); P.damage(500); await secs(12.0); ok(L.room != null and GameInput.enabled and P.is_physics_processing() and P.visible, "hurt three times in a row"); if L.room: L.go_out()
		await secs(1.0); main.traffic.law.clear(); Life.rise = false
func _mate() -> void:
	Kin.book()["mate"] = {"n": "Priya", "look": "woman_kurta", "job": "teacher", "trait": "laughs", "wed": true, "since": 0, "last": -1}; Kin.book().love["Priya"] = 0.6
func _watch_scene(limit: float) -> float:
	var t := 0.0
	while TalkScene.on and t < limit: await secs(0.25); t += 0.25
	return t
## The partner: hug in the street and in a shop, comes in with you and walks after you, present, cleaning, an evening out.
func v9_couple() -> void:
	await town("chennai"); GameState.hour = 11.0; GameState.coins = 90000; _mate(); await to(World.P.roadside(main.spawn_point(), 1.0, 0.8)); ok(main.buddy.come(), "comes along"); await secs(1.0)
	var was := Kin.love("Priya"); Couple.hug(main); await secs(3.2); ok(TalkScene.on is FilmScene, "the hug is a scene"); var F: FilmScene = TalkScene.on; var a: Puppet = F.cast.You; var b: Puppet = F.cast.Priya
	var d := Vector2(a.global_position.x - b.global_position.x, a.global_position.z - b.global_position.z).length(); ok(d < 0.42 and d > 0.2, "they stand in each other's arms", d); ok(a.close > 0.8 and b.close > 0.8, "the arms are round", [a.close, b.close])
	var t := await _watch_scene(40.0); ok(TalkScene.on == null and t < 30.0, "it ends by itself", t); ok(Kin.love("Priya") > was, "the bond grows", [was, Kin.love("Priya")]); ok(GameInput.enabled and P.is_physics_processing() and main.hud.root.visible and main.buddy.body.visible, "you can walk again")
	var w := await _walk_away(); ok(w > 1.0, "and do", w)
	for k in ["clothes", "hotel", "mall", "food"]:
		var fs: Array = main.life.facilities(k); if fs.is_empty(): continue
		await to(Life.front(fs[0])); main.life.go_in(fs[0]); await secs(0.8); var R: Interior = main.life.room; ok(R != null and main.kin._here.size() > 0, k + ": the partner is in the room"); if R == null or main.kin._here.is_empty(): continue
		var h: Node3D = main.kin._here[0][0]; ok(h.position.distance_to(P.global_position - R.position) < 2.5, k + ": beside you", h.position.distance_to(P.global_position - R.position)); var goal := Vector3.INF; for s in R.spots: if s[1] not in ["exit", "kin"] and absf(s[0].y) < 0.5 and s[0].distance_to(R.enter) > 4.0: goal = s[0]
		if goal != Vector3.INF:
			for i in 20: P.cam.yaw = atan2(goal.x - (P.global_position - R.position).x, goal.z - (P.global_position - R.position).z) + PI; GameInput.virtual = {"forward": 1.0}; await secs(0.12)
			GameInput.virtual = {}; await secs(1.5); ok(h.position.distance_to(P.global_position - R.position) < 3.0, k + ": walks after you", h.position.distance_to(P.global_position - R.position))
		if k == "clothes": Couple.hug(main); await secs(3.0); ok(TalkScene.on != null, "a hug in the shop too"); await _watch_scene(30.0); ok(main.life.room != null, "still in the shop")
		main.life.go_out(); await secs(0.5)
	Goods.give("roses"); was = Kin.love("Priya"); await secs(0.6); Couple._given(main, "roses"); ok(TalkScene.on != null, "a present"); await secs(0.5); TalkScene.on.skip(); ok(Kin.love("Priya") > was and Goods.count("roses") == 0, "roses are given")
	await secs(0.3); Couple.evening(main); ok(TalkScene.on != null, "an evening like in a film"); t = await _watch_scene(75.0); ok(TalkScene.on == null, "the evening ends", t); ok(GameState.hour > 21.5, "it is late", GameState.hour)
func v9_mine() -> void:
	await town("chennai"); GameState.garage.append({"kind": "bike", "c": 0, "tune": 0, "st": {"plate": "TN 01 A 1"}}); var i := GameState.garage.size() - 1; var g: Dictionary = GameState.garage[i]; g["gone"] = {"day": 0, "told": false}
	ok(Cabin.gone(i), "stolen"); main.phone._fetch(i); await to(World.P.roadside(main.spawn_point(), 1.0, 0.8)); main.phone._fetch(i); ok(g.gone.told, "one touch tells the police"); await secs(2.5); ok(Cabin.gone(i), "not at once"); GameState.hour += 3.2; await secs(2.6); ok(not Cabin.gone(i), "found after three hours")
	main.phone._fetch(i); await secs(0.5); ok(main.vehicles.any(func(v): return is_instance_valid(v) and v.get_meta("own", -1) == i), "and it comes when you call")
	var v: Vehicle = main.life.bring("auto"); P.enter_vehicle(v); await secs(0.5); await tap("duty"); ok(not main.tasks.duty, "one wrong key does nothing"); await tap("duty"); ok(main.tasks.duty, "twice opens it"); await secs(1.0); ok(main.nav._card.offset_top > 500.0, "directions stand below", main.nav._card.offset_top); await tap("duty"); ok(not main.tasks.duty, "once closes it"); await secs(1.0); ok(main.nav._card.offset_top < 250.0, "directions back", main.nav._card.offset_top)
	GameState.garage.remove_at(i)
## As the player does it: to the door, E, "Look inside first", and out again.
func v9_lookin() -> void:
	for id in (["chennai"] if OS.get_environment("IDS") == "" else OS.get_environment("IDS").split(",")):
		if not Place.index().has(id): print("NOTE no town ", id); continue
		await town(id); GameState.hour = 11.0; GameState.coins = 900000; GameState.home = {}; var L: Life = main.life
		for f in L.homes():
			var tag := "%s %s" % [id, f.get("rk", "")]; GameState.hour = 11.0; await to(Life.front(f)); P.heading = atan2(f.p[0] - P.global_position.x, f.p[2] - P.global_position.z); await secs(1.2); await tap("interact"); await secs(0.6)
			if not L.asking(): ok(false, tag + ": the owner answers at the door", [P.global_position, f.p, Life.front(f), f.keys(), L.room.f.t if L.room else "", L.room.f.get("rk", "") if L.room else "", GameState.home, main.dwell.owns(f)]); continue
			var o: Array = L._dlg.filter(func(q): return q[0] == "Look inside first"); if o.is_empty(): ok(false, tag + ": can look inside", L._dlg); L.close(); continue
			var c: int = GameState.coins; o[0][1].call(); await secs(1.5); ok(L.room != null and P.global_position.y > 900.0, tag + ": inside", [L.room != null, P.global_position]); if L.room == null: continue
			ok(GameState.coins == c and GameState.home.is_empty(), tag + ": nothing paid"); var e: Vector3 = L.room.position; for q in L.room.spots: if q[1] == "exit": e += q[0]; break
			await _walk_away_in(e); P.teleport(e + Vector3.UP * 0.05, 0.0); await secs(0.2); await tap("interact"); await secs(1.5); ok(L.room == null and P.global_position.y < 900.0, tag + ": out again", P.global_position); if L.room: L.go_out()
## Story mode from the menu to the end of a part: every scene, every goal, and the free world is as it was.
func v9_saga() -> void:
	var ch := OS.get_environment("IDS"); if ch == "": ch = "1a"
	await town("chennai"); var base: String = GameState.PATH; GameState.coins = 4321; main.save(); var S: Saga = main.saga; main.to_menu(); await secs(0.5); S.play(ch); var t0 := Time.get_ticks_msec(); var last := -1; var seen := 0; var stuck := 0.0; var says := 0; var pick := 1
	while main.state != main.PLAY: await get_tree().process_frame
	ok(S.on and GameState.PATH != base, "the story has its own saved game", GameState.PATH); ok(main.missions.mission().is_empty(), "no mission of the free world in it")
	while S.at != -2 and Time.get_ticks_msec() - t0 < 560000:
		await get_tree().process_frame; if S.at != last and S.at >= 0: last = S.at; seen += 1; stuck = 0.0; print("   step %d  %s  %s  room %s" % [S.at, S.now().get("k"), S.now().get("say", ""), main.life.room.f.t if main.life.room else "-"])
		stuck += get_process_delta_time(); if stuck > 40.0: ok(false, "stuck at step", [S.at, S.now().get("say", ""), S.target, P.global_position, S.near, TalkScene.on]); break
		if main.state != main.PLAY: continue
		if TalkScene.on is FilmScene:
			var F: FilmScene = TalkScene.on; if F._age < 0.3: continue
			for k in F.cast: var c: Node3D = F.cast[k]; if not is_finite(c.global_position.x) or main.life.room and absf(c.global_position.y - main.life.room.position.y) > 1.2: ok(false, "somebody is not on the floor", [S.at, k, c.global_position])
			if F.opts.size() > 0: pick = (pick + 1) % F.opts.size(); F.choose(pick); says += 1
			else: F.next()
		elif S.now().get("k") == "drive" and stuck > 1.0 and is_instance_valid(S.car):
			if P.vehicle != S.car: P.enter_vehicle(S.car); await secs(0.6); ok(S.extra.size() >= (S.now().get("who", []) as Array).size(), "passengers sit", S.now().get("who")); continue
			if S.now().get("chase", false): S.car.global_position += Vector3(0, 0, 0.9) if stuck < 4.0 else Vector3.ZERO; S._went = maxf(S._went, 9999.0 if stuck > 5.0 else 0.0); continue
			if S.target != Vector3.INF: S.car.global_position = S.target + Vector3(0, 0.3, 0); S.car.speed = 0.0; await secs(0.3)
		elif S.target != Vector3.INF and S.now().get("k") == "go" and stuck > 0.5:
			if S.near: GameInput.virtual["interact!"] = true; await secs(0.25); continue
			if P.global_position.distance_to(S.target) > 1.2: P.teleport(S.target + Vector3(0, 0.05, 0), 0.0); await secs(0.25)
			elif main.life.room and S.target.y > 900 and not S.inside(S.now().get("room", "none")): main.life.go_out(); await secs(0.3)
	ok(S.at == -2, "played to the end", [seen, S.L.size(), int((Time.get_ticks_msec() - t0) / 1000.0)]); ok(says >= 3, "choices were asked", says); print("   remembered: ", S.book().flags); print("   notes: ", S.book().notes)
	while main.state != main.MENU and Time.get_ticks_msec() - t0 < 600000: await get_tree().process_frame
	ok(not S.on and GameState.PATH == base, "back in the menu with the own file"); main.continue_game(); while main.state != main.PLAY: await get_tree().process_frame
	await secs(0.5); ok(GameState.coins == 4321 and not GameState.more.has("saga"), "the free world is untouched", GameState.coins); ok(not Saga.peek().is_empty(), "the story is kept")

## Food and rides ordered on the phone: they really come, in three towns.
func v9_doorstep() -> void:
	for id in (["chennai", "bengaluru", "madurai"] if OS.get_environment("IDS") == "" else OS.get_environment("IDS").split(",")):
		await town(id); var D: Doorstep = main.doorstep; var P: Player = main.player; GameState.coins = 5000; GameState.hour = 12.0; await secs(1.0)
		var n0 := Goods.count("dosa"); main.phone._order("dosa"); ok(D.food.size() > 0, id + ": the kitchen takes the order", D.food.get("step")); var t := 0.0; var seen := false; var jump := 0.0
		while t < 110.0 and D.food.size() > 0 and not (D.food.step == "walk" and is_instance_valid(D.food.p) and D.food.p.global_position.distance_to(P.global_position) < 2.2):
			await get_tree().process_frame; t += get_process_delta_time(); if D.food.get("step") == "way" and D.food.has("run") and is_instance_valid(D.food.run): seen = true; var r: StreetRun = D.food.run; jump = maxf(jump, absf(r.global_position.y - World.ground(r.global_position)))
		ok(seen and jump < 0.6, id + ": a bike comes along the street", [jump, t]); ok(D.food.get("step") == "walk", id + ": the rider stands before you", [t, D.food.get("step"), [D.food.run.at, D.food.run.len, D.food.run.v, D.food.run._stuck, D.food.run.global_position.distance_to(P.global_position), D.food.run.free_()] if D.food.has("run") and is_instance_valid(D.food.run) else 0]); await secs(0.5); tap("interact"); await secs(0.5); ok(Goods.count("dosa") == n0 + 1 and main.life.asking(), id + ": the food is yours", Goods.count("dosa"))
		main.life.close(); D._for_other("dosa"); var n: Npc = null; for q in get_tree().get_nodes_in_group("npc"): if q is Npc and q.visible and q.brain and q.state != "ride": n = q; break
		if n: P.teleport(n.global_position + Vector3(0.8, 0.1, 0), 0.0); await secs(0.4); var g: int = D.stats.given; if D._hungry(): tap("interact"); await secs(0.4); ok(D.stats.given == g + 1, id + ": given to somebody", n.brain.name)
		D.bag = ""; t = 0.0; while D.food.size() > 0 and t < 30.0: await secs(0.5); t += 0.5
		ok(D.food.is_empty(), id + ": the rider drives on", t)
		for k in ["bike", "auto", "car"]:
			var f: Dictionary = main.life.nearest("hospital", P.global_position); if f.is_empty() or Life.front(f).distance_to(P.global_position) < 200.0: f = main.life.nearest("rail", P.global_position)
			var to := Life.front(f, 2.0); main.phone._cab_kind = k; var c0 := GameState.coins; main.phone._call_cab(to, Life.title(f), 1.0, 60); ok(D.ride.size() > 0, "%s: %s ordered" % [id, k], D.ride.get("num")); if D.ride.is_empty(): continue
			t = 0.0; while D.ride.size() > 0 and D.ride.step == "come" and t < 100.0: await secs(0.25); t += 0.25
			ok(D.ride.get("step") == "wait", "%s: %s stands at the kerb" % [id, k], [t, D.ride.get("step")]); if D.ride.get("step") != "wait": D._end_ride(false); continue
			P.teleport(D.ride.run.to_global(Vector3(D.ride.run.size.x / 2 + 0.7, 0.2, 0)), 0.0); await secs(0.4); tap("interact"); await secs(0.5); ok(D.aboard() and GameState.coins == c0 - 60, "%s: %s: you sit in it" % [id, k], GameState.coins)
			if not D.aboard(): D._end_ride(false); continue
			t = 0.0; var low := 0.0; while D.aboard() and t < (160.0 if k == "car" else 14.0): await secs(0.25); t += 0.25; low = maxf(low, absf(P.global_position.y - World.ground(P.global_position)) if D.aboard() else 0.0)
			if k == "car" : ok(D.ride.is_empty() and P.global_position.distance_to(to) < 60.0, "%s: you are brought there" % id, [t, P.global_position.distance_to(to)])
			else: tap("vehicle"); await secs(4.0); ok(D.ride.is_empty() and P.riding == null, "%s: %s: out on the way" % [id, k], low)
			ok(low < 1.5, "%s: %s keeps to the road" % [id, k], low); await secs(1.0); ok(absf(P.global_position.y - World.ground(P.global_position)) < 1.2 and P.collision_layer != 0, "%s: you stand on the ground" % id, P.global_position); D._end_ride(false)

## Puncture shops, what is done with a dead animal, the bill on the phone.
func v9_bits() -> void:
	for id in (["chennai", "madurai"] if OS.get_environment("IDS") == "" else OS.get_environment("IDS").split(",")):
		await town(id); var T: TyreMan = main.tyre_man; var P: Player = main.player; GameState.coins = 5000; await secs(1.5); ok(T.at.size() >= 5, id + ": puncture shops", T.at.size())
		for q in T.at.slice(0, 3):
			await to(q[0] + Vector3(sin(q[1]), 0, cos(q[1])) * 1.6); await secs(1.6); ok(T._up.size() > 0, id + ": built", q[2]); ok(World.P.on_road(q[0], 0.0) == false, id + ": not on the road")
			var v: Vehicle = main.life.bring("bike"); if v == null: continue
			main.garage.flat(v, 1); v.global_position = q[0] + Vector3(sin(q[1]), 0.3, cos(q[1])) * 3.2; v.speed = 0.0; await secs(0.4); var c := GameState.coins; tap("interact"); await secs(0.3); ok(main.life.asking(), id + ": he asks"); T._work(v, 80, true); await secs(3.6); ok(main.garage.state(v).tyres.all(func(t): return t > 0) and GameState.coins == c - 80, id + ": mended", GameState.coins); main.life.close()
	var P2: Player = main.player; await to(main.spawn_point())
	for k in [["hen", 0], ["pig", 1], ["dog", 2]]:
		var b: Pets.Beast = main.pets.add_stray(k[0], P2.global_position + Vector3(0.9, 0, 0)); await secs(0.2); b.hp = 0; await secs(0.2); ok(b.prompt() != "", "a dead %s: a button" % k[0], b.prompt()); main.pets.menu(b); ok(main.life.asking(), "  and a choice"); main.life.close()
		if k[1] == 1: main.pets._meat(b); await secs(0.2); ok(not is_instance_valid(b) and Goods.count(Pets.MEAT.pig[0]) > 0, "  meat in the bag")
		else: main.pets._lay_away(b); await secs(0.2); ok(not is_instance_valid(b), "  laid away")
	var hf: Dictionary = main.life.homes()[0]; GameState.home = {"place": World.P.id, "x": hf.p[0], "z": hf.p[2], "rent": 700, "rk": "home", "owned": false, "due": GameState.day + 7}; var B := House.book(); B.owe = 240; B.owe_day = GameState.day; main.phone.open("bill"); await secs(0.5); ok(main.phone.on, "the bill is on the phone"); main.house.pay_bill(); ok(int(House.book().owe) == 0, "and is paid", House.book().owe); main.phone.close()
	await to(Life.front(hf)); main.life.go_in(hf); await secs(1.5); ok(main.life.room != null and main.house.mine(), "at home"); main.phone._order("dosa"); var t := 0.0; while t < 110.0 and main.house.bell.is_empty(): await secs(0.5); t += 0.5
	ok(main.house.bell.get("kind", "") == "food", "the rider rings at your door", t); main.house.open_door(); await secs(0.3); ok(main.life.asking() and Goods.count("dosa") > 0, "and the food is yours"); main.life.close(); main.doorstep.eat("dosa"); await secs(7.0); ok(Goods.count("dosa") == 0 and main.life.busy.is_empty(), "eaten at home")

## A visit does not always begin at the same corner.
func v9_visit() -> void:
	for id in (["chennai", "madurai"] if OS.get_environment("IDS") == "" else OS.get_environment("IDS").split(",")):
		await town(id); var seen := {}; var bad := 0
		for i in 6:
			var w := Arrive.first(main, i); if w.size() == 0: bad += 1; continue
			seen[w[2]] = true; await to(w[0]); await secs(0.6); var P: Player = main.player; if Vector2(P.global_position.x - w[0].x, P.global_position.z - w[0].z).length() > 2.5 or not P.is_on_floor() or P.global_position.y < World.surface(P.global_position, 2.0, 4.0) - 0.4: bad += 1; print("NOTE ", w, P.global_position)
		ok(seen.size() >= 4, id + ": different places to begin", seen.keys()); ok(bad == 0, id + ": one stands on free ground at each", bad)
	main.saga.on = false; main.visit = true; GameState.place = "nagercoil"; GameState.position = Vector3.ZERO; main._enter(); var t := 0.0; while main.state != main.PLAY and t < 90.0: await secs(0.5); t += 0.5
	ok(main.state == main.PLAY and main.player.global_position.distance_to(main.spawn_point()) > 15.0, "a real visit starts away from the station", main.player.global_position.distance_to(main.spawn_point()))
## Six malls and five theatres: you can walk from the door to every counter.
func v9_variety() -> void:
	await town("nagercoil"); var P: Player = main.player; var seen := {}; var i := 0
	while seen.size() < 11 and i < 120:
		i += 1; for k in ["mall", "cinema"]:
			var h: Dictionary = main.life.homes()[0]; var f := {"t": k, "rk": k, "n": "Place %d" % i, "p": [h.p[0] + i * 0.01, h.p[1], h.p[2]], "yaw": h.yaw}; var id: String = (Variety.mall(f) if k == "mall" else Variety.film(f)).values()[-2 if k == "mall" else -1]; if seen.has(k + id): continue
			seen[k + id] = true; main.life.go_in(f); await secs(1.2); var R: Interior = main.life.room; ok(R != null and P.is_on_floor(), "%s %s: you stand inside" % [k, id]); if R == null: continue
			var bad := []; var n := 0; var sp: PhysicsDirectSpaceState3D = P.get_world_3d().direct_space_state; for q in R.spots:
				if q[1] in ["exit", "seat"]: continue
				n += 1; var z := PhysicsShapeQueryParameters3D.new(); var c := CapsuleShape3D.new(); c.radius = 0.24; c.height = 1.5; z.shape = c; z.collision_mask = 17; z.transform = Transform3D(Basis(), R.position + q[0] + Vector3.UP * 0.95); if not sp.intersect_shape(z, 1).is_empty(): bad.append([q[1], q[2], q[0]])
			ok(n > 0 and bad.is_empty(), "  %d places to use, all free" % n, bad)
			var T := {}; if k == "mall": for q in R.deal[0] + R.deal[1]: T[q[0]] = true
			if k == "mall": ok(T.size() == 17, "  seventeen different shops", T.keys())
			main.life.go_out(); await secs(0.8); ok(main.life.room == null, "  and out again")
## Cleaning the house together; bus, train and aeroplane to another town with a seat in them.
func v9_together() -> void:
	await town("nagercoil"); var P: Player = main.player; var hf: Dictionary = main.life.homes()[0]; _mate(); GameState.coins = 20000; GameState.home = {"place": World.P.id, "x": hf.p[0], "z": hf.p[2], "rent": 700, "rk": hf.get("rk", "home"), "owned": false, "due": GameState.day + 7}
	await to(Life.front(hf)); main.life.go_in(hf); await secs(1.5); ok(main.buddy.come() or main.kin._here.size() > 0, "the partner is with you"); await secs(1.0); var was := Kin.love("Priya"); Couple.clean(main); await secs(1.5); ok(TalkScene.on is FilmScene, "you clean together, as a scene")
	var t := await _watch_scene(70.0); ok(TalkScene.on == null, "it ends", t); ok(Kin.love("Priya") >= was, "the bond does not fall"); ok(main.life.room != null and P.is_on_floor(), "still at home"); main.life.go_out(); await secs(0.6)
	for k in ["bus", "rail", "airport"]:
		var J: Journey = main.journey; J.far("madurai" if World.P.id != "madurai" else "nagercoil", k, 100, 2.0); await secs(0.4)
		if main.life.asking(): var o: Array = main.life._dlg; var pick: Array = o[1] if k == "rail" and o.size() > 1 else o[0]; pick[1].call(); await secs(0.6)
		ok(J.on, k + ": on the way", J.kind); if not J.on: continue
		var R: Interior = main.life.room; var q: Array = R.spots.filter(func(s): return s[1] in ["ride_seat", "berth"]); ok(q.size() > 0, k + ": seats", R.spots.map(func(s): return s[1])); if q.size() > 0 and not J.sat: J.use(q[0]); await secs(0.8)
		ok(J.sat or P.resting.size() > 0 or main.life.busy.size() > 0, k + ": you sit in it"); var id: String = World.P.id; J.t = J.length; t = 0.0; while (World.P.id == id or main.state != main.PLAY) and t < 120.0: await secs(0.5); t += 0.5
		ok(World.P.id != id and main.life.room == null, k + ": you get out in the other town", World.P.id); await secs(1.5); ok(P.is_on_floor(), k + ": on the ground")
## The seventeen working vehicles: each one drives, has wheels and a seat, goes with the traffic, and the showroom with all models opens fast.
const WORK := ["cargoauto", "shareauto", "parcel", "container", "garbage", "hydra", "roller", "foodtruck", "gaslorry", "minibus", "ebus", "limo", "harvester", "towtruck", "vajra", "icecream", "canelorry"]
func v9_fleet17() -> void:
	await town("nagercoil"); var P: Player = main.player; Settings.v.traffic = 0; for c in main.traffic.cars.duplicate(): main.traffic.cars.erase(c); c.queue_free()
	var W := World.P; var e := -1; for i in W.elen.size(): if e < 0 and W.elen[i] > 130.0 and W.ecls(i) <= 5 and W.ewidth(i) >= 7.0 and not W.ebridge(i) and W.along(i, 30.0)[0].distance_to(P.global_position) < 900.0: e = i
	for k in WORK:
		var a := W.along(e, 30.0); P.teleport(a[0] + Vector3.UP, 0.0); await secs(0.6); var v := Vehicle.make(k, Transform3D(Basis(Vector3.UP, atan2(a[1].x, a[1].z)), a[0] + Vector3.UP * 0.4), Color.WHITE); main.add_child(v); main.vehicles.append(v); await secs(0.3); ok(v._wheels.size() >= 3, k + " has wheels", v._wheels.size())
		P.enter_vehicle(v); await secs(0.3); var s := v.global_position; GameInput.virtual = {"forward": 1.0}; await secs(4.0); var top := v.speed; GameInput.virtual = {}; var d := s.distance_to(v.global_position); ok(d > (3.0 if top < 6.0 and v.spec.top < 8.0 else 6.0) and absf(v.global_position.y - World.ground(v.global_position)) < 1.2, k + " drives", [snappedf(d, 0.1), snappedf(top, 0.1)]); ok(absf(v.rotation.x) < 0.3 and absf(v.rotation.z) < 0.3, k + " stands upright", v.rotation)
		v.speed = 0.0; P.leave_vehicle(); await secs(0.4); ok(P.vehicle == null and P.global_position.distance_to(v.global_position) < v.size.z / 2 + 3.0, k + ": you get out"); main.vehicles.erase(v); v.queue_free(); await secs(0.1)
	var n := Motors.CAT.size(); ok(n >= 500, "models in the showroom", n); var t := Time.get_ticks_msec(); main.motors.page(1); await secs(0.3); var ms := Time.get_ticks_msec() - t; ok(ms < 1800, "the catalogue opens at once", ms);
	await town("chennai"); var seen := {}
	for i in 400:
		main.traffic._add_car(P.global_position)
		if i % 40 < 39: continue
		for c in main.traffic.cars: seen[c.kind] = seen.get(c.kind, 0) + 1
		for c in main.traffic.cars.duplicate(): main.traffic.cars.erase(c); c.queue_free()
		await secs(0.1)
	var w := WORK.filter(func(k): return seen.has(k)); ok(w.size() >= 12, "working vehicles in the traffic", [w, seen.size()]); ok(not seen.has("harvester"), "no harvester between the buses")
## Each of the three endings shows its own scenes and nothing of the others; too many lies turn the uniform into the friend.
func v9_endings() -> void:
	await town("chennai"); main.save(); var S: Saga = main.saga; main.to_menu(); await secs(0.5); S.play("9a"); while main.state != main.PLAY: await get_tree().process_frame
	for q in [["uniform", 0.8, "uniform", [10, 11]], ["uniform", 0.2, "friend", [12, 13]], ["friend", 0.5, "friend", [12, 13]], ["chair", 0.5, "chair", [14, 15]]]:
		S._wait = 99.0; if TalkScene.on is FilmScene: TalkScene.on.i = 9999; TalkScene.on._end()
		await secs(0.3); S.book().honest = q[1]; SagaEnd.decide(S, q[0]); ok(S.said("ending", q[2]), "%s with honesty %.1f ends as" % [q[0], q[1]], S.book().flags.get("ending"))
		S._wait = 0.0; S.book().step = 10; S.at = -1; var ran := []; var t := 0.0
		while t < 60.0 and int(S.book().step) < 16:
			await get_tree().process_frame; t += get_process_delta_time()
			if TalkScene.on is FilmScene and int(S.book().step) < 16: var n := int(S.book().step); if not n in ran: ran.append(n)
			if TalkScene.on is FilmScene and TalkScene.on._age > 0.3: TalkScene.on.next()
		ok(ran == q[3], "only its own scenes", ran)
