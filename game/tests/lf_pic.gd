extends "res://tests/pic_culture.gd"
## Pictures of the things in lf_life. --script=lf_pic --part=church --out=folder
func _prayer(k: String, festive := false) -> void:
	var T := PrayerHouse.here(main, k); if T == null: print("NOTE none"); return
	GameState.hour = 9.5; var d := 7; if festive: for i in range(3, 200, 3): if Fair.festival(i) == PrayerHouse.FEAST[k]: d = i; break
	GameState.day = d; if festive: GameState.hour = 18.6
	P_at(T.at(0, 18)); for i in 300: if T.stage < 2 or T.elder == null: await w(0.1)
	await settle(2.0); var n := k + ("_f" if festive else ""); T._snd.stop(); await look(n + "1", T.at(-9, 27, 4.0), T.at(0, 0, 4.2), 60); await look(n + "2", T.at(1.5, 13.5, 1.7), T.at(1.0, 4, 2.2), 66); if festive: await look(n + "3", T.at(2.2, 11.5, 1.8), T.at(6.0, 7.6, 1.0), 60); return
	T.wear(false, {"church": "", "mosque": "topi", "gurdwara": "patka"}[k]); main.player.teleport(T.at(0.3, -2.6, 0.1), T.face(PI)); await w(0.6); await look(n + "3", T.at(0.2, 2.6, 1.9), T.at(0, -9, 1.7), 70); await look(n + "4", T.at(-0.6, -8.4, 1.8), T.at(1.0, 1.0, 1.0), 72)
	if k == "gurdwara": await look(n + "5", T.at(0.6, 0.6, 2.0), T.at(4.8, -4.5, 0.6), 66)
func church() -> void: await _prayer("church")
func mosque() -> void: await _prayer("mosque")
func gurdwara() -> void:
	main.travel("delhi"); while main.state != main.PLAY or World.P.id != "delhi": await get_tree().process_frame
	await _prayer("gurdwara")
func churchf() -> void: await _prayer("church", true)
func mosquef() -> void: await _prayer("mosque", true)
func stairs() -> void:
	GameState.hour = 10.0; Neighbours.stairs(main, main.player.global_position, 0.0, 0); await w(1.0); var R := main.life.room as RoomsHomes; var o := R.position; main.player.teleport(o + Vector3(0.3, 0.05, 2.6), PI)
	await look("st1", o + Vector3(1.2, 1.7, 4.4), o + Vector3(-1.4, 1.3, -2.5), 72); await look("st2", o + Vector3(0.2, 1.6, -0.6), o + Vector3(2.9, 1.2, -1.2), 66); await look("st3", o + Vector3(-1.9, 4.9, 3.4), o + Vector3(1.6, 3.9, -2.8), 70)
	await look("st4", o + Vector3(-0.6, 1.5, 0.6), o + Vector3(2.9, 1.5, 3.4), 60); var D: DoorWood = R.get_meta("door"); D.turn(1.0, 0.2); await w(0.6); await look("st5", o + Vector3(0.5, 1.6, 1.4), o + Vector3(0, 1.0, 4.8), 66)
	Neighbours._in(main, 0, R.f, 0); await w(1.0); R = main.life.room as RoomsHomes; o = R.position; await look("nf1", o + Vector3(3.6, 1.8, 3.2), o + Vector3(-1.5, 0.9, -2.0), 74); await look("nf2", o + Vector3(-3.4, 1.8, -2.6), o + Vector3(2.0, 0.9, 1.6), 74)
func villa() -> void:
	for k in ["villa", "manor"]:
		var V := Villa.here(main, k); if V == null: print("NOTE no ", k); continue
		GameState.hour = 9.0; P_at(V.at(0, 17)); for i in 200: if V.stage < 4 or not V._parked: await w(0.1)
		await settle(2.0); await look(k + "1", V.at(-6, 22, 4.5), V.at(0, 2, 2.4), 60); await look(k + "2", V.at(0.4, 14.5, 1.6), V.at(0.3, 4, 1.7), 62); V.let(6.0); await w(2.0); await look(k + "3", V.at(1.0, 9.6, 1.9), V.at(4.6, 1.4, 1.0), 66); await look(k + "4", V.at(-2.6, 8.8, 2.1), V.at(-6.2, 1.0, 1.0), 66)
func police() -> void:
	var c := Camera3D.new(); add_child(c); var o: Vector3 = main.spawn_point() + Vector3(0, 400, 0); c.global_position = o + Vector3(0, 2.6, 9.5); c.look_at(o + Vector3(0, 0.7, 0)); c.fov = 58; c.current = true; main.sky.running = false; GameState.hour = 9.5; main.hud.hide(); main.sky.update(); var h0: Dictionary = World.P.head; var st: String = h0.state; var L := []; var i := 0
	for s in ["Tamil Nadu", "Karnataka", "Kerala", "Puducherry", "West Bengal", "Delhi"]:
		h0.state = s; var r := CharacterRig.make("man_formal", Uniform.tint().merged({"who": People.who("man_formal", 11 + i, 30, {"plain": true})})); add_child(r); Uniform.cap(r); r.global_position = o + Vector3(-3.2 + i * 1.28, 0, 4.6); L.append(r); i += 1
	for q in [["police", "Tamil Nadu", -4.2, 0.9], ["police", "Delhi", 0.0, 0.6], ["police_bike", "Karnataka", 2.9, 1.2], ["police", "Kerala", 5.2, -2.4]]: h0.state = q[1]; var m := Vehicle.model(q[0]); add_child(m); m.global_position = o + Vector3(q[2], 0, 0); m.rotation.y = q[3]; L.append(m)
	h0.state = "Tamil Nadu"; var k0: String = h0.kind; h0.kind = "town"; for a in [[-4.0, 0.9], [0.2, 2.5]]: var m := Vehicle.model("police"); add_child(m); m.global_position = o + Vector3(a[0], 0, -4.6); m.rotation.y = a[1]; L.append(m)
	h0.kind = k0; h0.state = st; get_viewport().disable_3d = false; await w(0.5); for k in 3: await get_tree().process_frame
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/pc_police1.png" % arg("out", "user://")); c.global_position = o + Vector3(-1.5, 3.6, 2.6); c.look_at(o + Vector3(-1.9, 0.6, -4.6)); for q in 6: L[q].hide()
	for q in range(6, 10): L[q].hide()
	for k in 3: await get_tree().process_frame
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/pc_police2.png" % arg("out", "user://")); print("view police")
func ink() -> void:
	main.menu.hide(); var c := Camera3D.new(); add_child(c); var o: Vector3 = main.spawn_point() + Vector3(0, 400, 0); c.global_position = o + Vector3(0, 1.25, 2.6); c.look_at(o + Vector3(0, 1.15, 0)); c.fov = 44; c.current = true; main.sky.running = false; GameState.hour = 9.5; main.hud.hide(); main.sky.update(); var P: Player = main.player; var D := Ink.DESIGNS.keys(); GameState.outfit = 1; GameState.worn = {}
	var L := []; for i in 4:
		GameState.more["ink"] = {"forearm_L": D[i], "forearm_R": D[(i + 3) % 7], "upperarm_L": D[(i + 5) % 7], "upperarm_R": D[(i + 6) % 7]}; Goods.dress(P); var r: CharacterRig = P.rig.duplicate(0) if false else P.rig; P.set_physics_process(false); P.global_position = o; P.rig.global_rotation.y = [0.0, 0.8, -0.8, 0.3][i]; P.rig.act = ["", "", "", "greet"][i]; get_viewport().disable_3d = false; await w(0.8); await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/pc_ink%d.png" % [arg("out", "user://"), i]); L.append(i)
	for i in 6: Trades.new() if false else null; var q: Array = Trades.CRAZY[i]; GameState.more["cut"] = q[1]; GameState.worn["hair"] = q[2]; GameState.more["beard"] = q[3]; Goods.dress(P); P.rig.act = ""; P.rig.global_rotation.y = 0.35; c.global_position = o + Vector3(0, 1.68, 1.25); c.look_at(o + Vector3(0, 1.66, 0)); await w(0.4); await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/pc_crazy%d.png" % [arg("out", "user://"), i])
	print("view ink")
func feast() -> void:
	var Z: Season = null; for q in main.find_children("*", "", true, false): if q is Season: Z = q
	for f in ["Pongal", "Diwali", "Holi"]:
		var d := 0; for i in range(3, 200, 3): if Fair.festival(i) == f: d = i; break
		GameState.day = d; GameState.hour = 19.2 if f == "Diwali" else 9.0; await w(3.0); var C: FeastCorner = null; if Z._deco: for q in Z._deco.get_children(): if q is FeastCorner: C = q
		if C == null: print("NOTE none ", f); continue
		P_at(C.to_global(Vector3(3.4, 0, 3.0))); await settle(2.0); match f:
			"Pongal": C.pongal(); await w(4.6)
			"Diwali": C.lamps(); await w(3.4); C.fountain(); await w(1.4)
			"Holi": C.holi(); await w(2.35)
		await look("feast_" + f, C.to_global(Vector3(2.6, 2.3, 4.6)), C.to_global(Vector3(0, 0.6, -0.4)), 60)
func school() -> void:
	var K: Kids = main.life.kids if "kids" in main.life else main.kids; var A: Dictionary = main.life.nearest("school", main.player.global_position); P_at(Life.front(A, 9.0)); await settle(1.5); GameState.day = 8; GameState.hour = 14.85; K.clear(); K.add("wait"); await w(0.5); if K.groups.is_empty(): print("NOTE none"); return
	var g: Vector3 = K.groups[0].global_position; await look("school1", Life.front(A, 8.0) + Vector3(1.5, 1.8, 0), g + Vector3.UP * 0.9, 56); GameState.hour = 15.1; for i in 20: if K.stats.home == 0: K.add("home")
	await w(1.0); if K.groups.size() > 1: var h: Node3D = K.groups[-1].folk[0]; var f: Vector3 = h.global_basis.z; await look("school2", h.global_position + f * 4.0 + Vector3(1.0, 1.6, 0.5), h.global_position + Vector3.UP * 0.8, 50)
