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
