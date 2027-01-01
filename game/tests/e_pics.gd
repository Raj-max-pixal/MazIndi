extends "res://tests/pic_night.gd"
## Pictures of the street scenes. --part=street | spice | colours
func _w(t: float) -> void: await get_tree().create_timer(t).timeout
func p_street() -> void:
	await _start("madurai", 10.0); var S: StreetLife = main.street_life; var P: Player = main.player; P.teleport(World.P.roadside(main.spawn_point(), 1.0, 0.8) + Vector3.UP * 0.3, 0.0); await _w(3.0)
	if is_instance_valid(S.old): S.clear()
	var at := Vector3.INF; for i in 9: if at == Vector3.INF: at = S.place_old(P.global_position)
	S.seat(at); P.teleport(at + S._basket.global_basis * Vector3(3, 0.3, 5), 0.0); await _w(4.0); var X := S._basket.global_transform; _look(X * Vector3(1.3, 1.35, 2.7), X * Vector3(0, 0.45, 0), 50); await shot("e_old")
	S.begin(); P.teleport(S._head_at + Vector3.UP * 0.3, 0.0); await _w(4.0); var O := S.office.global_transform; P.rig.hide(); _look(O * Vector3(3.6, 2.3, 6.6), O * Vector3(0, 1.4, 0), 55); await shot("e_office"); _look(O * Vector3(0.9, 1.7, 2.6), O * Vector3(0, 0.95, -0.5), 55); await shot("e_head"); P.rig.show()
	S.asking.ask("Village head", "Bring me a glass of tea. In two minutes, hot. Can you?", func(_y): pass); await _w(0.6); await shot("e_ask")
	var L: Array = main.traffic.people.filter(func(n): return is_instance_valid(n) and "elder" in n.brain.look); print("OLD ", L.size())
	var Q := CharacterRig.make("woman_elder", {}); add_child(Q); Q.stride(true); Q.global_position = O * Vector3(0, 0, 5); Q.global_position.y = World.ground(Q.global_position + Vector3.UP) ; Q.rotation.y = 0.8; for i in 40: Q.speed = 0.8; Q.animate(0.03)
	_look(Q.global_position + Vector3(2.4, 1.3, 1.0), Q.global_position + Vector3.UP * 0.85, 45); await shot("e_walk")
func p_spice() -> void:
	await _start("chennai", 11.0); var P: Player = main.player; var B: Bazaar = null; for c in main.fair.site("bazaar").get_children(): if c is Bazaar: B = c
	var X := B.global_transform; P.teleport(X * Vector3(0.2, 0.6, B.LONG * 0.20), B.rotation.y); await _w(5.0); _look(X * Vector3(0.3, 1.9, B.LONG * 0.5 + 0.6), X * Vector3(-0.1, 0.5, B.LONG * 0.22), 58); await shot("e_spice"); _look(X * Vector3(0.7, 1.35, B.LONG * 0.36), X * Vector3(-1.7, 0.45, B.LONG * 0.27), 55); await shot("e_spice2")
func p_colours() -> void:
	await _start("varanasi", 11.0); var P: Player = main.player; P.teleport(World.P.roadside(main.spawn_point(), 1.0, 0.8) + Vector3.UP * 0.3, 0.0); await _w(2.0); main.season._slow = 9999.0; main.season.deck("Holi", P.global_position); await _w(3.0); var C: ColourCrowd = null; for c in main.season.find_children("*", "Node3D", true, false): if c is ColourCrowd: C = c
	if C == null: print("view NONE"); return
	var X := C.global_transform; P.teleport(X * Vector3(1.0, 0.4, 5.4), C.rotation.y + PI); await _w(4.0); C.throw_(); await _w(1.2); C.puff(3); await _w(0.4); _look(X * Vector3(2.6, 2.3, 9.6), X * Vector3(0, 1.1, 0), 58); await shot("e_colours"); C.puff(4); await _w(0.5); _look(X * Vector3(-3.4, 1.5, 5.6), X * Vector3(0.4, 1.2, 0), 60); await shot("e_colours2")
func p_farm() -> void:
	await _start("nagercoil", 10.0); var P: Player = main.player; var F: FishFarm = main.fair.site("fishfarm").get_node("fishfarm"); var X := F.global_transform; P.teleport(X * Vector3(2.2, 1.0, 3.4), F.rotation.y + PI); await _w(5.0); P.teleport(X * Vector3(-6.4, 1.0, 1.0), 0.0); await _w(0.5); _look(X * Vector3(1.5, 4.4, 9.8), X * Vector3(0, 0.6, -2.5), 62); await shot("e_farm"); F._food = 9.0; await _w(1.5); _look(X * Vector3(2.6, 1.7, 3.6), X * Vector3(0.8, 0.45, 0.6), 60); await shot("e_farm2"); _look(X * Vector3(-0.6, 1.5, -0.2), X * Vector3(-3.4, 0.6, -2.6), 60); await shot("e_farm3"); _look(X * Vector3(5.6, 1.7, 5.4), X * Vector3(8.9, 1.5, 1.6), 62); await shot("e_farm4")
func p_block() -> void:
	await _start("chennai", 16.0); var P: Player = main.player; await _w(3.0); Settings.v.npcs = 9; for i in 40: if main.traffic.people.filter(func(q): return Fight.adult(q) and q.named == "" and not q.dead).is_empty(): await _w(0.5)
	var n: Npc = main.traffic.people.filter(func(q): return Fight.adult(q) and q.named == "" and not q.dead)[0]; var X := P.global_position; n.global_position = X + Vector3(0, 0, 1.0); n._heading = PI; n.rotation.y = PI; n.target = P; n.state = "fight"; n._t = 60.0; n.fi = {"cd": 60.0}; P.heading = 0.0
	await _w(0.4); n.fi["blow"] = {"t": 9.0, "wind": 0.55, "dmg": 15.0, "k": "heavy"}; _look(X + Vector3(2.6, 1.9, -1.4), X + Vector3(0, 1.1, 0.5), 58); await shot("e_block1"); main.fight.perfect(n); main.fight.chain.end += 60.0; await get_tree().process_frame; if main.fight.chain.size() > 0: main.fight._chain_hit(n); await shot("e_block2"); Engine.time_scale = 1.0
func p_card() -> void:
	await _start("chennai", 16.0); await _w(2.0); main.missions.result = {"time": 214.0, "par": 260.0, "hurt": 8.0, "medal": 3, "better": true}; main.hud.mission_done("Tea first", 500); await _w(0.4); await shot("e_card")
func p_night() -> void:
	await _start("chennai", 2.6); var P: Player = main.player; var F: NightStreet = main.fair.site("nightfood").get_node("nightfood"); var X := F.global_transform; var y := F._y0; P.teleport(X * Vector3(-6.4, y + 0.3, 5.8), F.rotation.y + PI); await _w(5.0); _look(X * Vector3(2.6, y + 2.4, 9.4), X * Vector3(-0.4, y + 1.4, -2.0), 62); await shot("e_night"); _look(X * Vector3(-3.0, y + 1.6, 3.2), X * Vector3(-3.6, y + 1.7, -3.0), 66); await shot("e_night2"); _look(X * Vector3(6.6, y + 1.5, 4.4), X * Vector3(1.0, y + 0.8, 0.2), 62); await shot("e_night3")
	GameState.hour = 15.0; await _w(3.0); _look(X * Vector3(2.6, y + 2.4, 9.4), X * Vector3(-0.4, y + 1.4, -2.0), 62); await shot("e_night4")
func p_lunch() -> void:
	await _start("chennai", 11.0); await _w(2.0); var P: Player = main.player; main.lunch.begin(); await _w(1.0); var X := P.global_position; var f := P.heading; _look(X + Vector3(sin(f + 2.0), 0.9, cos(f + 2.0)) * 1.9 + Vector3.UP * 0.2, X + Vector3.UP * 0.85, 55); await shot("e_lunch"); _look(X + Vector3(sin(f - 0.8), 0.7, cos(f - 0.8)) * 1.9, X + Vector3.UP * 0.85, 55); await shot("e_lunch2")
func p_sit() -> void:
	await _start("chennai", 11.0); var P: Player = main.player; var L: Life = main.life; main.journey._begin("coach", "Madurai", 100, 90.0, "SL", true, func(): pass); await _w(1.5); var X: Vector3 = L.room.position; var q := P.global_position; _look(q + Vector3(2.0, 1.1, 1.1), q + Vector3(0, 0.3, 0), 62); await shot("e_sit1"); _look(X + Vector3(0.9, 1.6, 5.0), X + Vector3(-0.4, 1.0, -2.0), 66); await shot("e_sit2"); main.journey.stop(); L.go_out(); await _w(0.3)
	var f := {"t": "home", "n": "", "p": [P.global_position.x, P.global_position.y, P.global_position.z], "yaw": 0.0}; L.go_in(f); await _w(0.5); var d: Array = L.room.spots.filter(func(w): return w[1] == "study"); P.global_position = L.room.position + d[0][0]; L._do("read", 30.0, func(): pass, d[0][0], PI); L.at_desk("read"); P.rig.hold("paper"); await _w(1.0); q = P.global_position; _look(q + Vector3(1.5, 1.6, 1.3), q + Vector3(0, 0.75, -0.3), 60); await shot("e_sit3"); L._stop_busy(); L.go_out(); await _w(0.3); f.t = "office"; L.go_in(f); await _w(0.5); main.play.begin("code", [], func(_s: float): pass); await _w(1.0); q = P.global_position; _look(q + Vector3(1.6, 1.7, -1.0), q + Vector3(0, 0.8, 0.3), 60); await shot("e_sit4")
func p_stuck() -> void:      # --spots=x,z;x,z --town=id
	var id := "nagercoil"; var L := []; for a in OS.get_cmdline_user_args(): if a.begins_with("--town="): id = a.substr(7)
	for a in OS.get_cmdline_user_args(): if a.begins_with("--spots="): for q in a.substr(8).split(";"): L.append(Vector3(float(q.get_slice(",", 0)), 0, float(q.get_slice(",", 1))))
	await _start(id, 11.0); var P: Player = main.player; var i := 0
	for q in L: i += 1; var p := Vector3(q.x, World.P.height(q.x, q.z) + 0.3, q.z); P.teleport(p, 0.0); await _w(4.0); print("GROUND ", p, " ", World.ground(p + Vector3.UP * 3.0)); _look(p + Vector3(-7.0, 5.0, -5.0), p + Vector3(1.0, 0.8, 0), 66); await shot("e_stuck%d" % i)
func p_hands() -> void:
	await _start("chennai", 16.0); var P: Player = main.player; var O: ByHand = main.play.own; GameState.coins = 500; main.play.begin("drums"); await _w(3.0); var q := P.global_position; var f := Vector3(sin(P.heading), 0, cos(P.heading)); var r := f.cross(Vector3.UP); O.stroke("L"); _look(q + f * 2.3 + r * 0.8 + Vector3.UP * 1.5, q + Vector3.UP * 1.05, 45); await shot("e_hands1"); main.play.stop(); await _w(0.4)
	main.play.begin("dance"); await _w(1.0); O.step_(0); O._w[4] = 1.0; GameInput.virtual = {"forward": 1.0, "dodge_left": 1.0}; await _w(0.35); _look(q + f * 3.2 + Vector3.UP * 1.4, q + Vector3.UP * 1.05, 45); await shot("e_hands2"); GameInput.virtual = {}; await _w(0.6); O.step_(1); O.step_(7); await _w(0.3); await shot("e_hands3"); main.play.stop()
	var B: Seaside = main.culture.beach; B.find_now(); P.teleport(B.spot(0, 13.0, 0.3), 0.0); await _w(6.0); for z in B.s.get_children(): if z is Fair.Spot and z.label.begins_with("Shoot at"): z.interact(P)
	P.cam.cam.make_current(); await _w(2.0); O.shoot(); await _w(0.3); await shot("e_hands4")
func p_finds() -> void:
	await _start("nagercoil", 10.0); var P: Player = main.player; var F: Finds = main.finds; F.auto = false; F.clear(); var o := World.P.roadside(P.global_position, 1.0, 1.2); o.y = World.ground(o + Vector3.UP); P.teleport(o + Vector3(6, 0.2, 0), 0.0); await _w(1.0); o.y = World.surface(o, 2, 5); F.lay("coin", 5, o); F.lay("note", 50, o + Vector3(0.45, 0, 0.2)); F.lay("purse", 300, o + Vector3(-0.4, 0, 0.25)); F.box(o + Vector3(0.1, 0, -0.9)); await _w(0.6); _look(o + Vector3(0.1, 0.75, 1.0), o + Vector3(0, 0.05, 0.05), 50); await shot("e_finds1"); _look(o + Vector3(0.4, 1.65, 3.4), o + Vector3(0, 0.1, 0), 60); await shot("e_finds2")
func p_gamer() -> void:
	await _start("chennai", 16.0); var P: Player = main.player; var o := World.P.roadside(P.global_position, 1.0, 1.2); o.y = World.surface(o, 2, 5); P.teleport(o + Vector3.UP * 0.1, 0.0); await _w(2.0); var n: Npc = main.force.step_out(Brain.make(77, World.P.head.state, "student"), o + Vector3(0, 0.1, 2.4)); n.set_meta("keep", true); n._do("phone_game"); n._t = 60.0; n.e = -1; n.goal = o + Vector3(0, 0, -3); n._heading = PI; await _w(0.5)
	_look(o + Vector3(-2.0, 1.5, 2.6), o + Vector3(0, 1.2, 1.2), 45); await shot("e_gamer1"); for i in 60: await _w(0.1); if n._sorry > 1.0: break
	await _w(0.5); await shot("e_gamer2")
func p_cal() -> void:
	await _start("chennai", 11.0); GameState.day = 5; main.phone.open(); await _w(5.0); main.phone.show_app("cal"); await _w(1.5); await shot("e_cal1"); Almanac._tab(main.phone, true); await _w(0.5); await shot("e_cal2"); main.phone.close(); main.phone.open(); await _w(0.6); await shot("e_cal3"); main.phone.close()
	GameState.day = 21; for d in range(3, 60, 3): if Fair.festival(d) == "Christmas": GameState.day = d; break
	GameState.hour = 5.0; await _w(7.0); var s: Node3D = null; for q in main.season._deco.get_children(): if q is Interior.Person and q.who == "santa": s = q
	if s: _look(s.global_position + Vector3(0.6, 1.6, 3.4), s.global_position + Vector3(0, 1.2, 0), 60)
	await _w(0.5); await shot("e_cal4")
func p_look() -> void:
	await _start("chennai", 11.0); GameState.coins = 200000; var P := World.P; var at := Vector3.INF; var best := INF
	for e in P.elen.size(): for h in Potholes.of(P, e): if Holes.planted(P, e, h) and h[0].distance_to(main.player.global_position) < best: best = h[0].distance_to(main.player.global_position); at = h[0]
	var fs: Array = P.head.facilities.filter(func(f): return f.t in ["clothes", "gift", "books", "shoes"] and f.has("front")); var f: Dictionary = fs[0]; var o: Vector3 = f.front.mid + f.front.out * 7.0; main.player.teleport(o + Vector3(1, 0.4, 1), 0.0); await _w(7.0); _look(o + Vector3.UP * 1.9, f.front.mid + Vector3.UP * 2.0, 62); await _w(0.4); await shot("e_look1")
	main.tasks.buy(f); var k := Tasks.key(f); for q in [["board", 0], ["roof", 1], ["wall", 2], ["shelf", 1]]: main.look.choose(k, q[0], q[1])
	main.look._keep(k, "green", 1); main.look.rename("Anbu Stores", k); main.board.close(); await _w(0.8); await shot("e_look2"); var rm := Interior.make(f); main.add_child(rm); await _w(1.0); _look(rm.global_position + Vector3(2.6, 2.0, 3.6), rm.global_position + Vector3(-0.8, 1.0, -2.0), 74); await _w(0.5); await shot("e_look3"); rm.queue_free()
	if at != Vector3.INF: main.player.teleport(at + Vector3(3, 0.4, 4), 0.0); await _w(9.0); _look(at + Vector3(1.0, 1.5, 3.2), at + Vector3(0, 0.7, 0), 60); await _w(0.4); await shot("e_look4")
func p_cloth() -> void:
	await _start("madurai", 11.0); var P := World.P; var n := 0; await _w(5.0); var me: Vector3 = main.player.global_position; var B := []; var f: Dictionary = P.head.facilities.filter(func(q): return q.has("front") and q.t in ["clothes", "shoes", "gift", "books"])[0]
	main.player.teleport(f.front.mid + f.front.out * 4.0 + Vector3.UP * 0.4, 0.0); await _w(6.0); main.player.rig.hide(); _look(f.front.mid + f.front.out * 4.0 + Vector3(1.6, 2.2, 0.6), f.front.mid + Vector3.UP * 2.4, 60); await _w(0.4); await shot("e_cloth1")
	var c := World.P.chunk_of(main.player.global_position); var found := []
	for m in main.world.find_children("*", "MeshInstance3D", true, false):
		if m.mesh == null: continue
		for i in m.mesh.get_surface_count():
			var mt: Material = m.mesh.surface_get_material(i); for k in ["signcloth", "banner", "fabric"]:
				if mt != Mats.get_mat(k): continue
				var A: Array = m.mesh.surface_get_arrays(i); var v: PackedVector3Array = A[Mesh.ARRAY_VERTEX]; var cl: PackedColorArray = A[Mesh.ARRAY_COLOR]; var j := v.size() / 2 / 4 * 4
				if mt == Mats.get_mat(k) and k == "fabric": for x in range(0, v.size(), 4): if cl[x].a < 0.5: j = x; break
				if mt == Mats.get_mat(k): found.append([k if k != "fabric" or cl[j].a < 0.5 else "x", m.global_transform * v[j], v.size()])
	print("CLOTH ", found.slice(0, 12)); for k in ["signcloth", "banner", "fabric"]:
		for q in found: if q[0] == k: n += 1; var p: Vector3 = q[1]; var e := P.nearest(p, 6, 2); var t: Vector3 = P.along(e[0], e[1])[1]; _look(p + t * 4.6 - Vector3.UP * 1.4, p + Vector3.UP * 0.4, 52); await _w(0.5); await shot("e_cloth%d" % (n + 1)); break
func p_mundu() -> void:
	await _start("kochi", 9.0); await _w(5.0); var P: Player = main.player; var o := P.global_position; main.hud.hide(); var L := []; for i in Goods.OUTFITS.size(): GameState.outfit = i; if Mundu.worn(): L.append(i)
	GameState.outfit = L[0]; GameState.more["fold"] = true; Goods.dress(P); P.heading = 0.4; await _w(0.6)
	for i in 4:
		var k: String = ["man_lungi", "man_veshti", "man_lungi", "man_veshti"][i]; var r := CharacterRig.make(k, {"skin": Color(0.72, 0.55, 0.42), "top": Color(0.85, 0.85, 0.80), "bottom": [Color(0.25, 0.35, 0.60), Color(0.95, 0.93, 0.86), Color(0.5, 0.2, 0.2), Color(0.95, 0.93, 0.86)][i], "accent": Color(0.75, 0.55, 0.15)}); main.add_child(r); r.global_position = o + Vector3(0.9 + i * 0.8, 0, 0); r.rotation.y = 0.2; if i < 3: Mundu.street(r, k)
		r.speed = 1.2 if i == 2 else 0.0; for j in 40: r.animate(0.03)
	_look(o + Vector3(1.6, 1.3, 4.0), o + Vector3(1.6, 0.85, 0), 54); await _w(0.5); await shot("e_mundu1"); GameState.outfit = L[-1]; Goods.dress(P); GameInput.virtual = {"forward": 1.0}; await _w(1.6); var q := P.global_position; _look(q + Vector3(2.0, 1.0, 1.6), q + Vector3(0, 0.8, 0), 50); await _w(0.05); await shot("e_mundu2"); GameInput.virtual = {}
func p_storm() -> void:
	await _start("kochi", 11.0); await _w(4.0); var P: Player = main.player; var o := P.global_position + Vector3(0, 60, 0); main.hud.hide(); P.rig.hide(); for i in 3: var m := MeshInstance3D.new(); m.mesh = Props.mesh(["palm", "palm", "neem"][i]); main.add_child(m); m.global_position = o + Vector3(i * 6.5, 0, 0); m.rotation.y = i * 1.3
	for i in 3: RenderingServer.global_shader_parameter_set("wind", [0.3, 0.7, 1.0][i]); Weather.wind = [0.3, 0.7, 1.0][i]; main.weather.set_process(false); _look(o + Vector3(6.5, 5.0, 17), o + Vector3(6.5, 4.6, 0), 60); await _w(0.8); await shot("e_storm%d" % (i + 1))
func p_road() -> void:
	await _start("chennai", 11.0); await _w(2.0); var P := World.P; var K: Player = main.player; var L := []; for e in P.elen.size(): if P.ecls(e) <= 2 and P.ewidth(e) >= 7.0 and P.elen[e] > 45.0 and not P.ebridge(e) and P.nodes[P.enode(e, 1)].size() >= 3: L.append(e)
	var got := false
	for i in 6:
		var e: int = L[(i * 37 + 5) % L.size()]; K.teleport(P.roadside(P.along(e, P.elen[e] * 0.6)[0], 1.0, 0.8) + Vector3.UP * 0.3, 0.0); await _w(5.0)
		for n in main.signposts.find_children("*", "MeshInstance3D", true, false): if n.has_meta("over") and not got: got = true; K.teleport(n.global_transform * Vector3(-1, 0.4, 14), 0.0); await _w(5.0); if is_instance_valid(n): var X: Transform3D = n.global_transform; _look(X * Vector3(-1.5, 1.9, 15), X * Vector3(0, 4.0, 0), 62); await _w(0.5); await shot("e_road1"); _look(X * Vector3(1.0, 2.6, 30), X * Vector3(0, 2.6, 0), 60); await _w(0.5); await shot("e_road2")
		if got: break
	var o := K.global_position; var i := 0
	for k in Plates.BACK: var v: Vehicle = Vehicle.make(k, Transform3D(Basis.IDENTITY, o + Vector3((i % 3) * 3.0 - 3.0, 60.0, -(i / 3) * 7.0))); v.set_physics_process(false); main.add_child(v); Plates.put(v); i += 1
	_look(o + Vector3(0, 62.6, -13.5) , o + Vector3(0, 61.0, -5), 62); await _w(0.5); await shot("e_road3"); _look(o + Vector3(0, 62.0, -6.0) , o + Vector3(0, 61.0, 0), 66); await _w(0.5); await shot("e_road4")
func p_posts() -> void:
	var done := 0
	for t in ["chennai", "bengaluru", "hyderabad"]:
		await _start(t, 11.0); await _w(1.0); var P := World.P; var L := []; for e in P.elen.size(): if P.ecls(e) <= 4 and P.ewidth(e) >= 9.0 and P.elen[e] > 75.0 and not P.ebridge(e) and not P.eoneway(e): L.append(e)
		print("WIDE ", t, " ", L.size()); if L.is_empty(): continue
		var e: int = L[L.size() / 2]; var a := P.along(e, 22.0); var d: Vector3 = a[1]; main.player.teleport(P.roadside(a[0], 1.0, 0.8) + Vector3.UP * 0.3, 0.0); await _w(8.0); _look(a[0] - d * 6.0 + Vector3(0, 2.4, 0) + d.cross(Vector3.UP) * 1.8, a[0] + d * 12.0 + Vector3.UP * 0.3, 62); await _w(0.5); done += 1; await shot("e_posts%d" % done); if done == 2: return
func p_soak() -> void:
	await _start("chennai", 17.0); Settings.v.npcs = 16; main.weather.set_rain(true, true); await _w(5.0); var o: Vector3 = World.P.along(World.P.nearest(main.player.global_position, 5, 1)[0], 20.0)[0]; var d: Vector3 = World.P.along(World.P.nearest(main.player.global_position, 5, 1)[0], 20.0)[1]; main.player.teleport(World.P.roadside(o, 1.0, 0.8) + Vector3.UP * 0.3, 0.0); await _w(5.0)
	var v: Vehicle = Vehicle.make("hatch", Transform3D(Basis(Vector3.UP, atan2(d.x, d.z)), o + Vector3.UP * 0.3)); main.add_child(v); await _w(1.0); _look(o + d * 8.0 + Vector3(0, 1.6, 0) + d.cross(Vector3.UP) * 1.4, o + Vector3.UP * 0.8, 60); await _w(0.4); Engine.time_scale = 0.1; main.soak.wall(v.global_position, d, 14.0, 1.6); for i in 9: await get_tree().process_frame
	Engine.time_scale = 0.05; await shot("e_soak1"); Engine.time_scale = 1.0
	for n in main.traffic.people: if n.rig.act == "roof": var q: Vector3 = n.global_position; var f: Vector3 = Vector3(sin(n._heading), 0, cos(n._heading)); _look(q + f * 4.2 + Vector3.UP * 1.6, q + Vector3.UP * 0.9, 55); await _w(0.05); await shot("e_soak2"); break
func p_fare() -> void:
	await _start("kochi", 11.0); var T: Tasks = main.tasks; var P: Player = main.player; var b: Brain = main.traffic.residents[0]; var v: Vehicle = Vehicle.make("auto", Transform3D(Basis(), World.P.along(World.P.nearest(P.global_position, 6, 1)[0], 8.0)[0] + Vector3.UP * 0.4)); main.add_child(v); main.vehicles.append(v); await _w(0.5); P.enter_vehicle(v)
	T._rider = CharacterRig.make(b.look, {}); Seats.put(v, T._rider); T.job = {"k": "fare", "title": "Passenger", "pay": 0, "who": b, "f": T._shop(30, 3000), "from": v, "to": P.global_position + Vector3(400, 0, 0), "left": 300.0, "full": 300.0, "d": 500.0, "bumps": 0}; main.fare_talk._t = 7.0; await _w(0.6); await shot("e_fare")
func p_tin() -> void:
	var k := 0
	for t in ["varanasi", "mumbai", "madurai"]:
		await _start(t, 9.0); await _w(0.5); var P := World.P; var L := []; for e in P.elen.size(): if StreetMore.tin(P, e) and P.elen[e] > 40.0: var a := P.along(e, P.elen[e] / 2); L.append(e)
		print("LANES ", t, " tin ", L.size()); var best := []; var me: Vector3 = main.player.global_position; L.sort_custom(func(x, y): return P.along(x, 5.0)[0].distance_to(me) < P.along(y, 5.0)[0].distance_to(me))
		for e in L.slice(0, 5): var a := P.along(e, 10.0); var d: Vector3 = a[1]; main.player.teleport(a[0] + Vector3.UP * 0.3, 0.0); await _w(3.0); main.player.hide(); _look(a[0] + Vector3.UP * 1.7, a[0] + d * 12.0 + Vector3.UP * 1.0, 68); await _w(0.2); k += 1; await shot("e_tin%d" % k)
		return
func p_rainlight() -> void:
	await _start("kozhikode", 17.0); main.weather.set_rain(true, true); await _w(7.0); var L: Array = World.P.head.facilities.filter(func(f): return f.t in ["super", "bakery", "cafe", "sweets", "phone", "clothes"]); L.sort_custom(func(a, b): return Life.at(a).distance_to(main.player.global_position) < Life.at(b).distance_to(main.player.global_position)); var f: Dictionary = L[0]; var o := Life.front(f, 5.0); main.player.teleport(o + Vector3.UP * 0.3, 0.0); await _w(6.0); main.player.hide(); _look(o + Vector3.UP * 1.7, Life.at(f) + Vector3.UP * 1.8, 70); await _w(0.4); await shot("e_rainlight")
func p_jam() -> void:
	await _start("chennai", 17.2); Settings.v.traffic = 14; await _w(1.0); var J: Jam = main.jam; var P: Player = main.player; var q := J.road(P.global_position, 0.0); var o: Vector3 = World.P.along(q, World.P.elen[q] - 24.0)[0]; P.teleport(World.P.roadside(o, 1.0, 1.0) + Vector3.UP * 0.4, 0.0); await _w(6.0); J.start(q); await _w(1.5); print("ROWS ", J.rows.size())
	var a := World.P.along(q, World.P.elen[q] - 2.0); var d: Vector3 = a[1]; P.hide(); _look(a[0] + d * 6.0 + Vector3.UP * 3.4, a[0] - d * 14.0 + Vector3.UP * 0.6, 60); await _w(0.3); await shot("e_jam1"); _look(o + Vector3.UP * 3.0 - d * 10.0, o + d * 14.0 + Vector3.UP * 0.5, 62); await _w(0.3); await shot("e_jam2")
	for c in J.rows: if c.has_node("leaner"): var z: Vector3 = c.global_basis.z; var x: Vector3 = c.global_basis.x * signf(c.get_node("leaner").position.x); _look(c.global_position + z * 3.2 + x * 1.9 + Vector3.UP * 1.7, c.global_position + x * 0.8 + Vector3.UP * 1.1, 50); await _w(0.3); await shot("e_jam3"); break
func p_oldshop() -> void:
	await _start("madurai", 11.0); var fs: Array = World.P.head.facilities.filter(func(f): return Rooms.old_style(f)); print("OLD ", fs.size()); var rm := Interior.make(fs[0]); main.add_child(rm); main.player.hide(); await _w(1.0); var o := rm.global_position; _look(o + Vector3(1.6, 1.75, 2.9), o + Vector3(-0.3, 1.35, -1.5), 74); await _w(0.5); await shot("e_old1"); _look(o + Vector3(-1.2, 1.6, 0.9), o + Vector3(-0.2, 1.3, -2.5), 70); await _w(0.5); await shot("e_old2")
func p_grove() -> void:
	await _start("nagercoil", 9.0); var g: Grove = main.fair.site("grove").get_node("grove"); main.player.teleport(g.to_global(Vector3(0, 1.0, 11)), 0.0); await _w(7.0); main.player.hide(); _look(g.to_global(Vector3(-1, 3.0, 13.5)), g.to_global(Vector3(-4.0, 0.4, 0)), 68); await _w(0.4); await shot("e_grove1"); _look(g.to_global(Vector3(7.2, 1.7, 11.5)), g.to_global(Vector3(7.0, 1.4, 0)), 66); await _w(0.4); await shot("e_grove2")
func p_nets() -> void:
	await _start("kochi", 17.8); var B: Seaside = main.culture.beach; B.find_now(); main.player.teleport(B.s.global_position + Vector3.UP, 0.0); await _w(3.0); main.shore_nets.look(); print("NETS ", main.shore_nets.nets.size()); if main.shore_nets.nets.is_empty(): return
	var n: Node3D = main.shore_nets.nets[0][0].get_parent(); main.player.teleport(n.to_global(Vector3(-9, 1.0, -9)), 0.0); await _w(6.0); main.player.hide(); main.shore_nets._u = 28.0; _look(n.to_global(Vector3(-13, 3.4, -9)), n.to_global(Vector3(2, 3.4, 4)), 66); await _w(0.4); await shot("e_nets1"); main.shore_nets._u = 10.0; _look(n.to_global(Vector3(11, 3.4, 13)), n.to_global(Vector3(0, 2.4, 2)), 66); await _w(0.4); await shot("e_nets2")
func p_hunted() -> void:
	await _start("chennai", 17.0); await _w(4.0); main.hunted.begin(); GameInput.virtual = {"forward": 1.0, "sprint": 1.0}; await _w(1.6); main.player.show(); await shot("e_hunt1"); var P: Player = main.player; var f := Vector3(sin(P.heading), 0, cos(P.heading)); _look(P.global_position + f * 3.4 + Vector3.UP * 1.5, P.global_position + Vector3.UP * 1.1 - f * 2.0, 60); await _w(0.05); await shot("e_hunt2")
func p_surfboat() -> void:
	await _start("chennai", 8.0); var B: Seaside = main.culture.beach; B.find_now(); main.player.teleport(B.s.global_position + Vector3.UP, 0.0); await _w(3.0); var T: SurfTrip = main.surf_trip; if not T.man: T._stand(B)
	T.begin(); GameInput.virtual = {"forward": 1.0}; await _w(5.0); await shot("e_surfb1"); GameInput.virtual = {}; T.stage = 1; T.boat.speed = 0; T._t = 1.0; await _w(3.0); var p := T.boat.global_position; _look(p + T.boat.global_basis.x * 10.0 + Vector3.UP * 3.2 + T.boat.global_basis.z * 3.0, p + T.boat.global_basis.x * 1.5, 62); await _w(0.3); await shot("e_surfb2")
func p_tiles() -> void:
	await _start("madurai", 9.5); var H: TileHouse = main.fair.site("tilehouse").get_node("tilehouse"); H.book().phase = "old"; H._day = GameState.day; H._show(); main.player.teleport(H.to_global(Vector3(-7, 1.0, 10)), 0.0); await _w(4.0); main.player.hide(); var eye := H.to_global(Vector3(-6.5, 3.2, 9.5)); var aim := H.to_global(Vector3(0.3, 1.6, 0)); _look(eye, aim, 62); await _w(0.4); await shot("e_tile1")
	H.book().phase = "tear"; H.book()["cut"] = 5; await _w(1.5); H._k = 1; H._t = 0.95; Engine.time_scale = 0.4; await _w(0.25); await shot("e_tile2"); Engine.time_scale = 1.0; H._clear_digger(); H.book().phase = "build"; H.book().n = 150; await _w(1.5); await shot("e_tile3"); H.book().phase = "new"; H._show(); H.miss_bend() if not H._road.is_empty() else print("NO ROAD"); H._u = 0.93; await _w(1.0); await shot("e_tile4")
func p_tilebus() -> void:
	await _start("kochi", 9.5); var H: TileHouse = main.fair.site("tilehouse").get_node("tilehouse"); H.book().phase = "new"; H._day = GameState.day; H._show(); main.player.teleport(H.to_global(Vector3(-8, 1.0, 9)), 0.0); await _w(4.0); main.player.hide(); _look(H.to_global(Vector3(-6.0, 3.4, 9.5)), H.to_global(Vector3(0.6, 1.5, 0.5)), 66); await _w(0.4); await shot("e_tile5"); H.miss_bend(); H._u = 0.95; await _w(0.9); Engine.time_scale = 0.3; await _w(0.1); await shot("e_tile6")
func p_sway() -> void:
	await _start("chennai", 10.0); main.player.teleport(World.P.roadside(main.spawn_point(), 1.0, 0.8), 0.0); await _w(2.0); main.player.hide(); var P: Vector3 = main.player.global_position; var R := []; var i := 0
	for k in ["man_shirt", "man_veshti", "woman_sari", "woman_kurta", "man_lungi"]: var b := Brain.make(50 + i, "Tamil Nadu", "clerk"); b.look = k; var n: Npc = main.force.step_out(b, P + Vector3(-1.8 + i * 0.9, 0, 3.0)); n.set_meta("keep", true); n.process_mode = Node.PROCESS_MODE_DISABLED; n.rotation.y = 0.7; n.rig.speed = 1.6; R.append(n); i += 1
	_look(P + Vector3(0, 1.1, 6.6), P + Vector3(0, 0.85, 3.0), 50); for f in 50: for n in R: n.rig.speed = 1.6; n.rig.animate(1.0 / 30.0)
	main.sway.set_process(false); await shot("e_sway0"); main.sway.set_process(true); main.sway._pick(); print("SWAY ", main.sway.on_.size()); for q in main.sway.on_: q[2] = 1.0
	await _w(0.3); for n in R: n.rig.speed = 1.6; n.rig.animate(0.2)
	await shot("e_sway1"); for n in R: n.rig.animate(0.35)
	await _w(0.1); await shot("e_sway2")
func p_sway2() -> void:
	await _start("chennai", 10.0); main.player.teleport(World.P.roadside(main.spawn_point(), 1.0, 0.8), 0.0); await _w(2.0); main.player.hide(); var P: Vector3 = main.player.global_position; var R := []; var i := 0
	for k in ["man_shirt", "man_veshti", "woman_sari"]: var b := Brain.make(50 + i, "Tamil Nadu", "clerk"); b.look = k; var n: Npc = main.force.step_out(b, P + Vector3(-0.8 + i * 0.8, 0, 3.0)); n.set_meta("keep", true); n.process_mode = Node.PROCESS_MODE_DISABLED; n.rotation.y = 0.5; n.rig.speed = 1.6; R.append(n); i += 1
	_look(P + Vector3(0, 0.9, 5.2), P + Vector3(0, 0.62, 3.0), 45); for f in 57: for n in R: n.rig.speed = 1.6; n.rig.animate(1.0 / 30.0)
	main.sway._pick(); await _w(0.2); main.sway.set_process(false); print("SWX ", Sway.can(), " ", main.state, " ", Settings.v.shadows, " ", main.sway.on_.size(), " ", main.sway.is_inside_tree()); for n in R: print("SW ", Sway.whole(n.rig), " ", n.rig.get_meta("sway", {}).keys(), " ", n.rig.mesh.get_instance_shader_parameter("sway"), " ", n.rig.mesh.is_visible_in_tree(), " ", n.rig.mesh.visibility_range_end, " ", n.rig.lite.visible)
	for v in 3:
		for n in R: n.rig.mesh.set_instance_shader_parameter("sway", Vector4([0.0, 1.6, 4.7][v], [0.0, 1.0, 1.0][v], 1.0, 0.0 if v == 0 else 1.0))
		await _w(0.05); await shot("e_swc%d" % v)
func p_rays() -> void:
	await _start("nagercoil", 6.9); var g: Node3D = main.fair.site("grove").get_node("grove"); main.player.teleport(g.to_global(Vector3(7, 1.0, 0)), 0.0); await _w(5.0); main.player.hide(); var i := 0; for h in [7.8, 0.6]:
		GameState.hour = h; main.sky.update(); var a := DayNight.sun_angle(h); var d := Vector3(cos(a), 0, 0.42).normalized(); var P := g.to_global(Vector3(6, 0, 0)) - d * 12.0; P.y = World.ground(P + Vector3.UP * 3); _look(P + Vector3.UP * 1.7, P + Vector3.UP * (1.7 + sin(a) * 6.0) + d * 10.0, 66)
		for on in [false, true]: Settings.v["rays"] = 1 if on else 2; await _w(0.4); print("RAYS ", SunRays.strength(GameState.hour), " ", main.rays._r.visible); await shot("e_rays%d" % i); i += 1
func p_kites() -> void:
	await _start("chennai", 17.0); main.player.teleport(World.P.roadside(main.spawn_point(), 1.0, 0.8), 0.0); await _w(3.0); main.kite_wing._t = 0.0; await _w(0.4); var P: Vector3 = main.player.global_position; var e := World.P.nearest(P, 6, 3); var c: Vector3 = World.P.along(e[0], e[1])[0]; var d := (World.P.along(e[0], minf(e[1] + 12.0, World.P.elen[e[0]]))[0] - c as Vector3).normalized(); main.player.hide(); _look(c + Vector3.UP * 2.0, c + Vector3.UP * 9.0 + d * 14.0, 70); await _w(0.4); await shot("e_kite1"); main.player.show(); main.cam.active = true; main.cam.cam.make_current()
	main.player.teleport(main.culture.beach.s.global_position + Vector3.UP if main.culture.beach.find_now() else c, 1.0); await _w(1.5); GameState.coins = 900; main.kite_wing.hire(); await _w(5.5); await shot("e_kite2")
func p_dare() -> void:
	await _start("nagercoil", 15.0); var D: DareRide = main.dare_ride; D.begin(); await _w(0.4); var v: Vehicle = D.bike; main.player.teleport(D.a + Vector3.UP, 0.0); await _w(4.0); main.player.enter_vehicle(v); v.global_transform = Transform3D(Basis(Vector3.UP, atan2(D.way.x, D.way.z)), DareRide.floor_(D.a, 2.0, 4.0) + Vector3.UP * 0.3); await _w(4.0); v.global_position = DareRide.floor_(D.lorry * Vector3(0.6, 1.0, -9.0), 2.0, 4.0) + Vector3.UP * 0.2; v.speed = 3.0; GameInput.virtual = {"stance": 1.0, "forward": 0.3}; await _w(0.5); await shot("e_dare1")
	v.global_position = DareRide.floor_(D.lorry * Vector3(0.9, 1.0, -1.6)) + Vector3.UP * 0.1; v.speed = 1.2; GameInput.virtual = {"stance": 1.0}; _look(D.lorry * Vector3(-1.9, 1.0, 3.8), D.lorry * Vector3(1.4, 0.8, -1.0), 62); await _w(0.4); v.speed = 1.0; await shot("e_dare2"); main.cam.active = true; main.cam.cam.make_current(); GameInput.virtual = {}; D._under = true; D.stage = 3; v.global_position = DareRide.floor_(D.herd * Vector3(0, 1.0, -26.0), 2.0, 4.0) + Vector3.UP * 0.2; v.speed = 12.0; await _w(0.2); await shot("e_dare3"); D._fly(v); await _w(0.75); await shot("e_dare4")
func p_faces() -> void:
	await _start("chennai", 7.2); main.player.teleport(World.P.roadside(main.spawn_point(), 1.0, 0.8), 0.0); await _w(3.0); main.player.hide(); Settings.v.npcs = 24; GameState.hour = 7.6; main.sky.update(); var a := DayNight.sun_angle(7.6); var sun := Vector3(cos(a), 0, 0.42).normalized(); var sd := sun.cross(Vector3.UP); var L := []; for i in 3:
		var b := Brain.make(1000 + i * 77, World.P.head.state, "student"); var q: Npc = main.force.step_out(b, main.player.global_position + sun * 1.2 + sd * (i - 1) * 0.55); q.set_meta("keep", true); q._leave(); q.state = "stand"; q._t = 90.0; q._heading = atan2(-sun.x, -sun.z) + 0.5; L.append(q)
	await _w(0.6); var at: Vector3 = L[1].global_position + Vector3.UP * 1.55; _look(at - sun * 1.15 + sd * 0.25, at, 50); await _w(2.5); print("NOTE faces ", main.faces.live.size()); await shot("e_face1"); for q in L: Face.on(q.rig).say("Haha aa aa aa aa aa aa aa aa aa aa aa, welcome aa aa aa aa aa aa aa aa aa aa", "laugh")
	await _w(0.6); await shot("e_face2"); for q in L: var f := Face.of(q.rig); f._wink = -0.08; f.set_process(false); q.rig.head.set_blend_shape_value(4, 1.0)
	await _w(0.1); await shot("e_face3")
func p_grade() -> void:
	await _start("chennai", 10.0); main.player.teleport(World.P.roadside(main.spawn_point(), 1.0, 0.8), 0.0); await _w(3.0); main.player.hide(); var P: Vector3 = main.player.global_position; var e := World.P.nearest(P, 6, 3); var c: Vector3 = World.P.along(e[0], e[1])[0]; var d: Vector3 = World.P.along(e[0], e[1])[1]; _look(c + Vector3.UP * 2.0, c + Vector3.UP * 2.4 + d * 14.0, 66); var i := 0
	for h in [12.0, 0.9]: for on in [false, true]:
		GameState.hour = h; main.sky.update(); Settings.v.glow = on; main.sky.update(); main.sky.env.glow_enabled = true; await _w(0.5); await shot("e_grade%d" % i); i += 1
func p_away() -> void:
	await _start("nagercoil", 15.0); var G: GetAway = main.get_away; G.begin(); main.player.teleport(Life.front(G._house, 1.0) + Vector3.UP * 0.2, 0.0); await _w(1.0); print("NOTE stage ", G.stage); main.player.cam.yaw = atan2(-G._gate.x + main.life.room.enter.x, -G._gate.z + main.life.room.enter.z); await _w(0.4); await shot("e_away1"); G._outside(); await _w(3.5); await shot("e_away2"); main.player.teleport(G.bike.global_position + Vector3(1.0, 0.3, 0.6), 0.0); await _w(3.0); await shot("e_away3")
	main.cam.yaw = G.bike.rotation.y + PI * 0.5; await _w(0.1); await shot("e_away4")
func p_pan() -> void:
	await _start("chennai", 15.0); main.player.teleport(World.P.roadside(main.spawn_point(), 1.0, 0.8), 0.0); await _w(2.0); var P: Player = main.player; var C: PanCook = main.pan_cook; var e := World.P.nearest(P.global_position, 6, 3); var c: Vector3 = World.P.along(e[0], e[1])[0]; P.teleport(c + Vector3.UP * 0.3, 0.0); await _w(0.5); C.begin(P.global_position + Vector3(1.8, 0, 0)); await _w(1.0); C.cook.rig.guard = 1.0; var m := (P.global_position + C.cook.global_position) / 2.0; var d := (C.cook.global_position - P.global_position).normalized(); _look(m + d.cross(Vector3.UP) * 2.3 + Vector3.UP * 1.5, m + Vector3.UP * 1.15, 50); await _w(0.15); await shot("e_pan1"); C.green = 30.0; await _w(0.3); await shot("e_pan2")
func p_garden() -> void:
	await _start("nagercoil", 23.0); var G: GardenWedding = main.fair.site("garden").get_node("garden"); main.player.teleport(G.to_global(Vector3(3.0, G._y(3, 12.0) + 0.3, 12.0)), G.rotation.y + PI); await _w(4.0); main.hud.visible = false; _look(G.to_global(Vector3(1.5, 4.6, 19.5)), G.to_global(Vector3(-0.8, 1.0, 0)), 62); await _w(0.4); await shot("e_garden1"); _look(G.to_global(Vector3(-1.4, 1.9, 0.6)), G.to_global(Vector3(0, 1.9, -10)), 55); await _w(0.3); await shot("e_garden2")
	main.player.teleport(G.to_global(Vector3(-13.0, G.bowls[0][1].y + 0.1, 1.0)), G.rotation.y + PI); await _w(0.5); for i in 8: G._kick(G.bowls[6 + i], G.global_basis * Vector3(0, 0, -4))
	_look(G.to_global(Vector3(-9.6, 2.4, -5.6)), G.to_global(Vector3(-13.0, 1.4, 0.6)), 55); await _w(0.15); await shot("e_garden3"); GameState.hour = 3.0; await _w(2.5); _look(G.to_global(Vector3(3.0, 2.6, 15.0)), G.to_global(Vector3(-1.0, 1.6, -4)), 62); await _w(0.4); await shot("e_garden4")
func p_houses() -> void:
	await _start("nagercoil", 15.5); for k in HouseKinds.KIND:
		var st: Fair.Site = main.fair.site(k); if st == null: print("NOTE none ", k); continue
		var h: HouseKinds = st.get_node(k); var R: float = HouseKinds.KIND[k][1]; main.player.teleport(h.to_global(Vector3(R + 5, h._g + 0.4, R + 5)), 0.0); await _w(3.0); main.hud.visible = false; main.player.visible = false; var far := 1.55 if k != "crane" else 2.6; _look(h.to_global(Vector3(-R * 0.75, h._g + (3.4 if k != "crane" else 9.0), R * far)), h.to_global(Vector3(0.0, h._g + (2.4 if k != "crane" else 11.0), -1.0)), 60); await _w(0.4); await shot("e_house_" + k)
func p_teambus() -> void:
	await _start("nagercoil", 16.0); var B: TeamBus = main.team_bus; B.begin(); main.player.teleport(B.auto.global_position + B.auto.basis.x * 1.4 + Vector3.UP * 0.2, 0.0); await _w(0.6); main.player.enter_vehicle(B.auto); B.s = 40.0; var a := Fair.at_way(B.way, 28.0); B.auto.global_transform = Transform3D(Basis(Vector3.UP, atan2(a[1].x, a[1].z)), DareRide.floor_(B.lane(28.0)) + Vector3.UP * 0.1); await _w(2.4); await shot("e_team1"); main.hud.visible = false
	var f := B.bus.global_basis.z; var r := f.cross(Vector3.UP); _look(B.bus.global_position + f * 11.0 + r * 3.0 + Vector3.UP * 2.6, B.bus.global_position + Vector3.UP * 2.4, 60); await _w(0.3); await shot("e_team2"); var A := B.auto; _look(A.global_position + A.basis.z * 3.4 + A.basis.x * 2.0 + Vector3.UP * 1.5, A.global_position + Vector3.UP * 0.9, 55); await _w(0.2); await shot("e_team3")
func p_stow() -> void:
	await _start("varanasi", 16.5); var W: Stowaway = main.stowaway; main.player.teleport(main.tales.river.at(0, 0.2, -3), 0.0); await _w(1.5); W.begin(); main.player.enter_vehicle(W.boat); await _w(1.0); W._asked = true; W._show(); await _w(0.4); var f := W.boat.global_basis.z; var r := f.cross(Vector3.UP); _look(W.boat.global_position - f * 6.0 + r * 3.4 + Vector3.UP * 2.6, W.boat.global_position + Vector3.UP * 0.6, 55); await _w(0.3); await shot("e_stow1"); W._choose(true); W.cop.global_position = W.boat.global_position - f * 13.0 + r * 3.0; await _w(0.2); _look(W.boat.global_position + f * 7.0 + r * 3.0 + Vector3.UP * 2.2, W.boat.global_position - f * 3.0 + Vector3.UP * 1.0, 60); await _w(0.3); await shot("e_stow2")
func p_bridge() -> void:
	await _start("madurai", 14.0)
	var B: BridgeStop = main.bridge_stop; main.player.teleport(DareRide.floor_(B.here - B.dir * 9.0), atan2(B.dir.x, B.dir.z)); await _w(4.0); main.hud.visible = false; B._look = 9.0; _look(B.here - B.dir * 11.0 + Vector3.UP * 1.7, B.here + B.dir * 3.0 + Vector3.UP * 1.6, 65); await _w(0.4); await shot("e_bridge1"); _look(B.here + B.dir * 9.0 - B.dir.cross(Vector3.UP) * -2.0 + Vector3.UP * 1.6, B.here - B.dir * 2.0 + Vector3.UP * 1.3, 60); await _w(0.3); await shot("e_bridge2")
func p_karai() -> void:
	await _start("karaikudi", 17.0); for k in ["mansion", "engine"]:
		var st: Fair.Site = main.fair.site(k); if st == null: print("NOTE none ", k); continue
		var h: HouseKinds = st.get_node(k); var R: float = HouseKinds.KIND[k][1]; main.player.teleport(h.to_global(Vector3(R + 5, h._g + 0.4, R + 5)), 0.0); await _w(3.0); main.hud.visible = false; main.player.visible = false; _look(h.to_global(Vector3(-R * 0.6, h._g + 3.0, R * 1.5)), h.to_global(Vector3(0.0, h._g + (4.2 if k == "mansion" else 1.6), -1.0)), 60); await _w(0.4); await shot("e_kar_" + k)
	main.player.visible = true; main.player.teleport(World.P.roadside(main.spawn_point(), 1.0, 0.8), 0.0); await _w(3.0); await shot("e_kar_street")
func p_varkala() -> void:
	await _start("varkala", 16.0); var p := main.spawn_point() as Vector3; main.player.teleport(p, 0.0); await _w(2.0); main.hud.visible = false; var best := 1e9; var o := Vector3.RIGHT; for i in 32:
		var a := i * TAU / 32; var d := Vector3(sin(a), 0, cos(a)); var k := 0.0; while k < 300.0 and World.ground(p + d * k) > 0.6: k += 3.0
		if k < best: best = k; o = d
	var q := p + o * best; q.y = 0.0; var side := o.cross(Vector3.UP); main.player.teleport(DareRide.floor_(q - o * 8.0 + Vector3.UP * 30.0, 2.0, 60.0), 0.0); await _w(3.0); _look(q + side * 45.0 + Vector3.UP * 2.5, q - o * 40.0 - side * 25.0 + Vector3.UP * 9.0, 65); await _w(0.4); await shot("e_var_beach")
	_look(p + Vector3.UP * 5.0 - o * 6.0, p + o * 60.0 + side * 60.0 - Vector3.UP * 8.0, 70); await _w(0.4); await shot("e_var_top")
func p_func() -> void:
	await _start("chennai", 11.0); await _w(1.0); main.hud.visible = false; var F: Functions = main.functions; F.auto = false; GameState.day = 5; var P: Player = main.player
	for k in [["wedding", 11.0, 3], ["wedding", 3.0, 3], ["myhouse", 10.0, 2]]:
		GameState.hour = 12.0; var q := F.plan(k[0], "Karthik", 5, k[2], {"yes": true, "said": true}); for i in 14: if F.build(q): break
		await _w(1.2); if F.tent == null: print("NOTE no place"); continue
		var n := "e_f%s%d" % [k[0].left(2), int(k[1])]; var T := F.tent.global_transform; P.teleport(T * Vector3(0, F._g(0, 5) + 0.2, 5), F._yaw + PI); GameState.hour = k[1]; await _w(0.8); F.begin(); await _w(1.0); if k[1] == 3.0: F._party(); await _w(1.2)
		P.hide(); _look(T * Vector3(6.5, 2.6, 15), T * Vector3(0, 1.9, 0), 60); await _w(0.4); await shot(n + "a"); _look(T * Vector3(1.4, 2.3, 2.6), T * Vector3(-0.2, 1.5, -5), 60); await _w(0.4); await shot(n + "b"); _look(T * Vector3(-3.0, 2.4, -1.8), T * Vector3(3, 1.0, 3), 65); await _w(0.4); await shot(n + "c"); P.show()
		if k[1] == 11.0: F.drive_home(); await _w(0.6); if main.tasks.job.has("v"): var v: Vehicle = main.tasks.job.v; _look(v.global_transform * Vector3(2.6, 1.0, 4.2), v.global_position, 55); await _w(0.4); await shot("e_fcar"); main.tasks.job = {}
		main.life._stop_busy(); F.clear()
func p_menunew() -> void:
	await get_tree().create_timer(5.0).timeout; main.menu.root.show(); await shot("e_menu1"); GameState.hour = 9.0; main.sky.update(); await get_tree().create_timer(0.5).timeout; await shot("e_menu2")
	await _start("chennai", 11.0); main.pause(); await get_tree().create_timer(0.6).timeout; await shot("e_menu3"); main.menu.open("map"); await get_tree().create_timer(2.5).timeout; await shot("e_menu4"); main.menu._fold(); await get_tree().create_timer(0.6).timeout; await shot("e_menu5")
func p_species() -> void:
	await _start("chennai", 10.0); var o := Vector3(0, 600, 0); var fl := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(60, 60); fl.mesh = pm; var m := StandardMaterial3D.new(); m.albedo_color = Color(0.42, 0.46, 0.34); fl.material_override = m; main.add_child(fl); fl.global_position = o; main.hud.hide()
	var S := [["wild", 31, 0], ["wild", 30, 31], ["bird", 60, 0], ["pet", 34, 0]]; var k := 0
	for q in S:
		var L := Species.names(q[0]).slice(q[2], q[2] + q[1]); var A := []; var bird: bool = q[0] == "bird"; var gap := 0.62 if bird else (1.3 if q[0] == "pet" else 2.5); var per := 12 if bird else (9 if q[0] == "pet" else 8)
		for i in L.size(): var a := Animal.make(L[i]); main.add_child(a); a.global_position = o + Vector3((i % per - per / 2.0 + 0.5) * gap, 0, -int(i / per) * gap * 1.5); a.rotation.y = 0.9; a.animate(0.1); A.append(a)
		await _look(o + Vector3(0, gap * 2.4, gap * 3.4), o + Vector3(0, 0, -gap * 1.6), 58); await _w(0.4); await shot("e_sp%d" % k); k += 1
		for a in A: a.queue_free()
func p_quarry() -> void:
	await _start("tenkasi" if Place.index().has("tenkasi") else "madurai", 11.0); var Q: Quarry = main.quarry; var o := Q.pit.global_position; main.player.teleport(o + Vector3(-1.5, 0.5, 9.0), PI); await _w(4.0); _look(o + Vector3(3.0, 3.4, 16.0), o + Vector3(0, 1.6, -4), 66); await _w(0.4); await shot("e_quarry1")
	GameState.hour = 3.0; o = Q.cut.global_position; main.player.teleport(o + Vector3(-1.5, 0.5, 9.5), PI); await _w(4.0); _look(o + Vector3(2.0, 3.2, 15.0), o + Vector3(0, 1.4, -4), 66); await _w(0.4); await shot("e_quarry2")
	var L: Life = main.life; L.go_in({"t": "club", "n": "", "p": [o.x, o.y, o.z], "yaw": 0.0}); await _w(0.6); GameState.coins += 2000; main.club_night.hire(); await _w(1.5); var r := L.room.global_position; _look(r + Vector3(4.6, 2.3, 4.2), r + Vector3(-0.5, 0.9, -1.5), 70); await _w(0.3); await shot("e_quarry3")
func p_bullock() -> void:
	await _start("nagercoil", 10.0); GameState.coins += 500; var s: Fair.Site = main.fair.site("farm"); var c = main.outdoors.cart(s); await _w(2.5); var B: Basis = c.global_basis; _look(c.global_position + B * Vector3(4.6, 2.2, 4.4), c.global_position + B * Vector3(0, 0.9, 0.4), 60); await _w(0.3); await shot("e_bull1"); _look(c.global_position + B * Vector3(-3.6, 2.4, -4.6), c.global_position + B * Vector3(0, 1.0, 0.4), 60); await _w(0.3); await shot("e_bull2"); main.player.leave_vehicle()
func p_porch() -> void:
	await _start("thuckalay", 10.0); var L := []; var o: Vector3 = main.player.global_position
	for r in 150: for i in 150:
		var q := o + Vector3(r - 75, 0, i - 75) * 1.4; q.y = World.P.height(q.x, q.z); var g := World.surface(q, 2.0, 3.0); if g == INF or g < q.y + 0.2 or g > q.y + 1.5 or World.P.on_road(q, 0.0) or L.any(func(x): return x.distance_to(q) < 14.0): continue
		var e := World.P.nearest(q, 8, 3); if e[0] >= 0 and World.P.ewidth(e[0]) < 9.0 and q.distance_to(World.P.along(e[0], e[1])[0]) < 14.0: L.append(q)
	print("PORCHES ", L.size()); for i in mini(4, L.size()):
		var q: Vector3 = L[i * L.size() / 4]; var e := World.P.nearest(q, 8, 3); var m: Vector3 = World.P.along(e[0], e[1])[0]; main.player.teleport(m + Vector3.UP * 0.3, 0.0); await _w(1.2); var d := ((m - q) * Vector3(1, 0, 1)).normalized(); _look(q + d * 6.0 + d.cross(Vector3.UP) * 2.5 + Vector3.UP * 1.9, q + Vector3.UP * 1.1, 65); await _w(0.3); await shot("e_porch%d" % (i + 1))
func p_legs() -> void:
	await _start("chennai", 11.0); var o: Vector3 = main.player.global_position; var R: Interior = Interior.make({"t": "mall", "rk": "mall", "n": "", "p": [o.x + 60, o.y, o.z], "yaw": 0.0}); main.add_child(R); for q in R.staff: q.player = main.player
	main.player.teleport(R.position + Vector3(4.5, 5.7, 6.0), 0.0); await _w(1.0); for q in R.find_children("*", "Node3D", true, false): if q is Interior.Person: q.show()
	_look(R.position + Vector3(5.2, 7.0, 5.0), R.position + Vector3(6.9, 6.1, 7.2), 60); await _w(0.3); await shot("e_legs1"); R.queue_free()
	Goods.give("laptop_b"); main.life.go_in({"t": "home", "n": "", "p": [o.x, o.y, o.z], "yaw": 0.0}); await _w(0.6); var r: Interior = main.life.room; var d := r.desk_seat(Vector3.ZERO); main.life.busy = {"act": "type", "left": 99.0, "line": ""}; main.life.at_desk("type"); await _w(1.0); var c: Vector3 = r.position + d.at; var f := Vector3(sin(d.yaw), 0, cos(d.yaw)); _look(c - f * 0.9 + f.cross(Vector3.UP) * 1.2 + Vector3.UP * 1.6, c + f * 0.5 + Vector3.UP * 0.8, 62); await _w(0.3); await shot("e_legs2"); _look(c + f * 0.1 + f.cross(Vector3.UP) * 1.7 + Vector3.UP * 0.9, c + f * 0.3 + Vector3.UP * 0.5, 62); await _w(0.3); await shot("e_legs3")
func p_shorewalk() -> void:
	await _start("kanyakumari", 16.0); var P: Player = main.player; var W: ShoreWalk = main.shore_walk; var q := SeaLife.beach(P.global_position); P.teleport(q + Vector3.UP * 0.4, 0.0); await _w(3.0); W._free(); W.open(P.global_position); W.walk(); var s := W._sea.cross(Vector3.UP); P.heading = atan2(s.x, s.z); main.cam.yaw = P.heading + PI; GameInput.virtual = {"forward": 1.0}; await _w(5.0); GameInput.virtual = {}; await _w(4.0); var o := P.global_position
	W._bubble(1, "Trip cancelled."); W._bubble(0, "WHAT"); W._bubble(2, "We bought the tickets!"); _look(o - W._sea * 5.5 + s * 1.5 + Vector3.UP * 1.9, o + W._sea * 20.0 + Vector3.UP * 0.8, 62); await _w(0.4); await shot("e_shore1"); _look(o + s * 4.5 + W._sea * 1.0 + Vector3.UP * 1.6, o + Vector3.UP * 1.1, 55); await _w(0.4); await shot("e_shore2")
	W._n = 99; W.ride(); await _w(0.6); var J: Dictionary = main.tasks.job
	if J.get("k", "") == "shore": P.enter_vehicle(J.v); await _w(1.2); var v: Node3D = J.v; _look(v.global_position + v.global_basis * Vector3(3.0, 1.2, -0.2), v.global_position + v.global_basis * Vector3(0, 0.9, -0.2), 58); await _w(0.4); await shot("e_shore3")
func p_metro() -> void:
	Settings.v.rides = true; await _start("chennai", 11.0); var L: Life = main.life; var F: Array = L.facilities("metro").filter(func(f): return f.n != ""); GameState.coins = 5000; var M: Metro = main.journey.metro
	L.go_in(F[0]); await _w(1.2); var r: Interior = L.room; main.hud.hide(); _look(r.position + Vector3(4.0, 2.2, 3.6), r.position + Vector3(-2, 1.0, -3.0), 75); await _w(0.4); await shot("e_metro1"); var q := {}
	for b in F: if b.n != F[0].n and Vector2(F[0].p[0] - b.p[0], F[0].p[2] - b.p[2]).length() > 200: var z: Dictionary = Metro.route(main.hubs, F, F[0], b); if q.is_empty() or z.stops.size() > q.stops.size(): q = z
	L.close(); M.ride(F[0], q.stops, q.goal, 20); await _w(1.5); r = L.room; _look(r.position + Vector3(0.0, 1.9, 7.0), r.position + Vector3(0, 1.2, -2.0), 72); await _w(0.4); await shot("e_metro2"); _look(r.position + Vector3(0.6, 1.6, 1.5), r.position + Vector3(-1.6, 1.3, 0.2), 75); await _w(0.4); await shot("e_metro3")
	await _w(12.0); L.close(); _look(r.position + Vector3(0.6, 1.6, 1.5), r.position + Vector3(-1.6, 1.3, 0.2), 75); await _w(0.4); await shot("e_metro4")
func p_basin() -> void:
	await _start("kochi", 20.0); var L: Life = main.life; var o: Vector3 = main.player.global_position; L.go_in({"t": "food", "n": "", "p": [o.x, o.y, o.z], "yaw": 0.0}); await _w(1.0); var r: Rooms = L.room; main.hud.hide(); var q: Array = r.spots.filter(func(x): return x[1] == "wash")[0]; print("WASH ", q); main.player.teleport(r.position + q[0], -PI / 2); await _w(0.4); L.use(q) if L.has_method("use") else null; r.run_tap(9.0); await _w(0.8)
	_look(r.position + Vector3(-2.3, 1.7, 4.0), r.position + Vector3(-4.3, 0.95, 3.4), 60); await _w(0.4); await shot("e_basin1"); _look(r.position + Vector3(3.6, 2.4, 3.9), r.position + Vector3(-2.5, 0.7, 0.0), 72); await _w(0.4); await shot("e_basin2"); L.go_out(o); await _w(0.5)
	var F: Array = L.facilities("metro").filter(func(f): return f.n != ""); print("METRO ", F.size()); if F.size() > 0: L.go_in(F[0]); await _w(0.8); r = L.room; _look(r.position + Vector3(3.6, 1.9, 0.0), r.position + Vector3(4.0, 2.6, -6.0), 65); await _w(0.4); await shot("e_basin3")
## Every kind of room, from two corners, for looking at.
func _rooms(part: int) -> void:
	await _start("chennai", 11.0); main.hud.hide(); var o: Vector3 = main.player.global_position; var K: Array = Interior.SIZE.keys(); K.sort(); print("ROOMS ", K.size(), " ", K); RoomsHomes.fresh({})
	for i in range(part, K.size(), 3):
		var k: String = K[i]; var R: Interior = Interior.make({"t": k, "rk": k, "n": "", "p": [o.x, o.y, o.z], "yaw": 0.0}); main.add_child(R); for q in R.find_children("*", "Node3D", true, false): if q is Interior.Person: q.player = main.player; q.show()
		var s: Vector3 = Interior.SIZE[k]; main.player.teleport(R.position + Vector3(0, 0.1, s.z * 0.42), PI); main.player.hide(); await _w(0.5); var h := minf(s.y - 0.35, 2.5)
		_look(R.position + Vector3(s.x * 0.46, h, s.z * 0.45), R.position + Vector3(-s.x * 0.18, 0.7, -s.z * 0.2), 74); await _w(0.2); await shot("rm_%s_a" % k); _look(R.position + Vector3(-s.x * 0.46, h, -s.z * 0.40), R.position + Vector3(s.x * 0.18, 0.7, s.z * 0.2), 74); await _w(0.2); await shot("rm_%s_b" % k); R.queue_free(); await _w(0.05)
func p_rooms0() -> void: await _rooms(0)
func p_rooms1() -> void: await _rooms(1)
func p_rooms2() -> void: await _rooms(2)
func p_homewall() -> void:
	await _start("chennai", 11.0); main.hud.hide(); var o: Vector3 = main.player.global_position; main.life.go_in({"t": "home", "n": "", "p": [o.x, o.y, o.z], "yaw": 0.0}); await _w(0.8); var R: Interior = main.life.room; var s: Vector3 = Interior.SIZE["home"]; main.player.hide(); var a := R.position + Vector3(-s.x * 0.46, 2.4, -s.z * 0.40)
	_look(a, R.position + Vector3(s.x * 0.18, 0.7, s.z * 0.2), 74); await _w(0.3); await shot("e_hw1"); _look(a + Vector3(1.0, -0.6, 0.0), R.position + Vector3(0, 1.5, -s.z * 0.1), 45); await _w(0.3); await shot("e_hw2"); _look(R.position + Vector3(s.x * 0.46, 2.3, s.z * 0.45), R.position + Vector3(-s.x * 0.18, 0.7, -s.z * 0.2), 74); await _w(0.3); await shot("e_hw3"); _look(R.position + Vector3(-2.9, 1.6, 2.6), R.position + Vector3(-3.1, 1.5, 0.0), 74); await _w(0.3); await shot("e_hw4")
func p_homes2() -> void:
	await _start("chennai", 11.0); main.hud.hide(); var o: Vector3 = main.player.global_position; main.player.hide()
	for k in ["flat", "villa", "pent", "hotelroom"]:
		main.life.go_in({"t": k, "rk": k, "n": "", "p": [o.x, o.y, o.z], "yaw": 0.0}); await _w(0.6); var R: Interior = main.life.room; var s: Vector3 = Interior.SIZE[R.kind]; var h := minf(s.y - 0.35, 2.4); print("KIND ", k, " ", R.kind)
		_look(R.position + Vector3(s.x * 0.46, h, s.z * 0.45), R.position + Vector3(-s.x * 0.18, 0.9, -s.z * 0.2), 78); await _w(0.2); await shot("h2_%s_a" % k); _look(R.position + Vector3(-s.x * 0.46, h, -s.z * 0.42), R.position + Vector3(s.x * 0.18, 0.9, s.z * 0.2), 78); await _w(0.2); await shot("h2_%s_b" % k); main.life.go_out(o); await _w(0.4)
func p_hang() -> void:
	await _start("chennai", 16.0); main.hud.hide(); var P: Player = main.player; P.hide(); var o := P.global_position; Settings.v.npcs = 0; var x := 0
	for h in ["long01", "plait", "braid01", "ponytail01"]:
		for lean in [Vector2.ZERO, Vector2(0.4, -0.1), Vector2(0.0, -0.5)]:
			var r: CharacterRig = null
			for sd in 400:
				var c: Dictionary = People.wear("woman_kurta", sd, 24); if c.get("who", {}).get("h", "") == h: r = CharacterRig.make("woman_kurta", c); break
			if r == null: print("NONE ", h); continue
			main.add_child(r); r.global_position = o + Vector3((x % 6) * 0.75 - 1.9, 0.0, 0.0 if x < 6 else 2.2); r.global_position.y = World.ground(r.global_position); r.rotation.y = PI + 0.35; r.animate(0.1); Sway.hair_on(r); print("HANG ", h, " ", r.hair.has_meta("hang"))
			r.hair.set_instance_shader_parameter("hang", Vector4(lean.x, lean.y, Sway.long_(r.hair.mesh) - 0.20, 0.0)); x += 1
	for v in main.vehicles: v.hide()
	_look(o + Vector3(0, 1.75, 2.15), o + Vector3(0, 1.15, 0), 75); await _w(0.4); await shot("e_hang1"); _look(o + Vector3(0, 1.75, 4.3), o + Vector3(0, 1.15, 2.2), 75); await _w(0.3); await shot("e_hang2")
func p_gun() -> void:
	await _start("chennai", 16.0); var P: Player = main.player; Settings.v.npcs = 0; for i in ["licence", "pistol", "ammo_9"]: Goods.give(i)
	var near: Array = World.P.nearest(P.global_position, 8, 3); var line: Array = World.P.along(near[0], near[1]); P.teleport(line[0] + Vector3.UP * 0.2, 0.0); var f: Vector3 = line[1]; main.cam.yaw = atan2(-f.x, -f.z); main.cam.pitch = -0.06; GameState.bag["ammo_9"] = 60; var A: Arms = main.arms; A.take("pistol"); A.start_reload(); await _w(1.0); await shot("e_gun1"); await _w(1.0); GameInput.virtual = {"aim": 1.0}; await _w(0.5); A.fire(); for i in 3: await get_tree().process_frame
	A.feel.mark("head"); await shot("e_gun2"); GameInput.virtual = {}
func p_busnight() -> void:
	await _start("chennai", 2.4); main.hud.hide(); var P: Player = main.player; P.hide(); var near: Array = World.P.nearest(P.global_position, 5, 3); var line: Array = World.P.along(near[0], near[1]); P.teleport(line[0] + Vector3.UP * 0.2, 0.0); await _w(1.0); var f: Vector3 = line[1]; var r := f.cross(Vector3.UP); var i := 0
	for k in ["bus", "coach"]: var v := Vehicle.make(k, Transform3D(Basis(Vector3.UP, atan2(f.x, f.z)), line[0] + f * (14.0 * i) - r * 1.5 + Vector3.UP * 0.1), Color(0.6, 0.1, 0.1)); main.add_child(v); v.set_physics_process(false); i += 1
	_look(line[0] + r * 2.6 - f * 9.0 + Vector3.UP * 1.9, line[0] + f * 3.0 - r * 1.2 + Vector3.UP * 1.5, 65); await _w(0.5); await shot("e_busn1"); _look(line[0] - f * 30.0 + r * 1.5 + Vector3.UP * 1.9, line[0] + Vector3.UP * 1.5, 40); await _w(0.5); await shot("e_busn2"); _look(line[0] + r * 3.2 - f * 5.5 + Vector3.UP * 2.0, line[0] + f * 0.5 - r * 1.5 + Vector3.UP * 1.8, 60); await _w(0.5); await shot("e_busn3")
func p_flowers() -> void:
	await _start("nagercoil", 11.0); main.hud.hide(); main.player.hide(); var o: Vector3 = main.player.global_position; var x := 0
	for n in ["hibiscus", "marigold", "jasmine"]: var m := MeshInstance3D.new(); m.mesh = Props.mesh(n); main.add_child(m); m.global_position = o + Vector3(x * 1.5 - 1.5, 0, 0); m.global_position.y = World.ground(m.global_position); x += 1; print("TRIS ", n, " ", m.mesh.get_faces().size() / 3)
	_look(o + Vector3(0, 1.3, 2.9), o + Vector3(0, 0.35, 0), 60); await _w(0.4); await shot("e_fl1"); var best := Vector3.INF; var bd := 1e9
	for k in main.world.chunks.values(): for c in k.get_children(): if c is MultiMeshInstance3D and c.multimesh.mesh in [Props.mesh("hibiscus"), Props.mesh("marigold"), Props.mesh("jasmine")]: for i in c.multimesh.instance_count: var q: Vector3 = c.global_transform * c.multimesh.get_instance_transform(i).origin; if q.distance_to(o) < bd: bd = q.distance_to(o); best = q
	print("NEAREST ", bd); if best != Vector3.INF: var r: Array = World.P.nearest(best, 11, 3); var s: Vector3 = World.P.along(r[0], r[1])[0]; var d := (s - best) * Vector3(1, 0, 1); _look(best + d.normalized() * 4.5 + Vector3.UP * 1.6, best + Vector3.UP * 0.5, 65); await _w(0.8); await shot("e_fl2")
func p_holy() -> void:
	await _start("madurai", 9.0); var H: HolySteps = main.holy; main.hud.hide(); if H.n == null: print("NO STEPS"); return
	var P: Player = main.player; P.teleport(H.at(1.5, 0.1, -3.0), H.n.rotation.y); main.world.snap() if main.world.has_method("snap") else null; await _w(2.0); _look(H.at(9, 5.5, 13), H.at(-1, 0.3, -2), 62); await _w(0.8); await shot("e_holy1"); _look(H.at(1.8, 1.7, 2.5), H.at(-4, 1.6, -7), 65); await _w(0.5); await shot("e_holy2"); _look(H.at(-2.0, 2.0, -6.5), H.at(1.5, -1.2, 5), 65); await _w(0.5); await shot("e_holy3")
	HolySteps.book().mark = true; H.mark(); var h := P.global_position + Vector3.UP * 1.62; var f := Vector3(sin(P.rig.rotation.y), 0, cos(P.rig.rotation.y)); HolySteps.brow(P.rig); _look(h + f * 0.55 + Vector3.UP * 0.05, h + Vector3.UP * 0.05, 40); await _w(0.5); await shot("e_holy4")
func p_worn() -> void:
	await _start("nagercoil", 11.0); main.hud.hide(); var P: Player = main.player; P.set_physics_process(false); var f := Vector3(sin(P.rig.rotation.y), 0, cos(P.rig.rotation.y)); var r := f.cross(Vector3.UP); var o := P.global_position; var w0: Dictionary = GameState.worn.duplicate(); var n := 0
	for id: String in Goods.ITEMS.keys():
		var q := Goods.info(id); var s: String = q.get("slot", ""); if not s in ["cap", "eyes", "wrist", "back", "neck", "ears", "shoes", "hair"] or OS.get_environment("ONLY") != "" and not id in OS.get_environment("ONLY").split(","): continue
		GameState.worn = w0.duplicate(); for k in ["cap", "eyes", "wrist", "back", "neck", "ears"]: GameState.worn.erase(k)
		GameState.worn[s] = id; Goods.dress(P); var h := o + Vector3.UP * 1.66
		match s:
			"shoes": _look(o + f * 1.1 + r * 0.5 + Vector3.UP * 0.55, o + Vector3.UP * 0.08 + f * 0.08, 40)
			"wrist": _look(o + f * 0.9 - r * 0.9 + Vector3.UP * 1.1, o + Vector3.UP * 0.92 - r * 0.15, 40); 
			"back": _look(o - f * 1.9 + r * 0.9 + Vector3.UP * 1.5, o + Vector3.UP * 1.2, 45)
			"neck": _look(o + f * 1.0 + Vector3.UP * 1.5, o + Vector3.UP * 1.38, 40)
			_: _look(h + f * 0.85 + r * 0.45 + Vector3.UP * 0.08, h + Vector3.UP * 0.02, 34)
		await _w(0.12); await shot("w_%02d_%s" % [n, id]); n += 1
func p_gate() -> void:
	await _start("karaikudi", 17.5); var G: TownGate = main.gate; main.hud.hide(); if G.n == null: print("NO GATE"); return
	var P: Player = main.player; var T: Transform3D = G.n.global_transform; P.teleport(T * Vector3(1.5, 0.3, 9), G.n.rotation.y + PI); await _w(2.5); P.hide(); _look(T * Vector3(-1.5, 1.8, 17), T * Vector3(0, 4.2, 0), 60); await _w(0.8); await shot("e_gate1"); _look(T * Vector3(1.0, 2.2, -14), T * Vector3(0, 4.2, 0), 60); await _w(0.5); await shot("e_gate2")
	if G.seller: var c: Node3D = G.seller.get_parent(); _look(c.global_transform * Vector3(1.1, 1.6, 3.0), c.global_transform * Vector3(0, 1.1, 0), 60); await _w(0.5); await shot("e_gate3")
	GameState.hour = 2.2; main.sky.update(); await _w(1.2); _look(T * Vector3(-1.5, 1.8, 17), T * Vector3(0, 4.2, 0), 60); await _w(0.5); await shot("e_gate4")
