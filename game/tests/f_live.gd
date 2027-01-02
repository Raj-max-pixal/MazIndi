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
