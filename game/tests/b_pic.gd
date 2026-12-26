extends "res://tests/pic_night.gd"
## Pictures of helper b. Run: --script=b_pic --part=salon
func secs(t: float) -> void: await get_tree().create_timer(t).timeout
func p_bag() -> void:
	await _start("chennai", 10.0); var n := 0
	for id in Goods.ITEMS: if Goods.info(id).get("slot", "") in ["food", "cook"] and Goods.info(id).get("snack", 0) != 1: Goods.give(id); n += 1; if n > 40: break
	main.bag.open(); main.bag.slot = 1; main.bag.fill(); await shot("bag1"); main.bag.leaf(1); await shot("bag2")
func p_salon() -> void:
	await _start("chennai", 10.0); GameState.coins = 90000; var L: Life = main.life; var tag := OS.get_environment("TAGB")
	for t in ["mall", "salon"]:
		var F := L.facilities(t); if F.is_empty(): print("none ", t); continue
		L.go_in(F[0]); await secs(1.0); var S := L.room.spots.filter(func(q): return q.size() > 3 and q[3] is Array and "salon" in q[3] or q[1] == "salon" or q[1] == "mirror"); print(t, " ", S.map(func(q): return [q[0], q[1], q[2]]))
		for q in S.slice(0, 1):
			if t == "mall": L._shop(q)
			else: L._mirror()
			await secs(1.2); Salon.tab = "hair"; main.store.fill(); await secs(1.0); await shot("salon_%s%s" % [t, tag]); main.store.close(); await secs(0.4)
		if t == "mall":
			for q in L.room.spots: if q.size() > 3 and q[3] is Array and q[3].size() > 0 and str(q[3][0]) in ["clothes", "shoes", "access"]: L._shop(q); await secs(1.5); await shot("shop_%s%s" % [q[3][0], tag]); main.store.close(); await secs(0.4)
		L.go_out(); await secs(0.8)
## The head of the hero from close, with things on it; and riders in the street.
func _portrait(n: String, yaw: float, d := 0.9, up := 1.66) -> void:
	var c := Camera3D.new(); c.fov = 32; main.add_child(c); var p := P.global_position; var h := P.rig.global_rotation.y + yaw; c.global_position = p + Vector3(sin(h) * d, up, cos(h) * d); c.look_at(p + Vector3(0, up - 0.03, 0)); c.make_current(); main.hud.hide(); await secs(0.5); await shot(n); c.queue_free(); main.player.cam.cam.make_current() if "cam" in main.player.cam else null
func p_ears() -> void:
	await _start("chennai", 10.0); GameState.worn = {}
	for q in [["buds_w", 1.2], ["buds_b", 0.7], ["head_r", 0.7], ["lid_r", 0.6], ["lid_w", 0.0], ["half_y", 0.6], ["half_b", 1.4]]: GameState.worn = {Goods.info(q[0]).slot: q[0]}; Goods.dress(P); await secs(0.3); await _portrait("ears_" + q[0], q[1])
