extends "res://tests/pic_culture.gd"
## Pictures of systems/story. --script=pic_story --part=sriver --city=varanasi --out=folder
var T: Tales:
	get: return main.tales
const TOWN := {"srail": "mumbai", "svault": "chennai", "sriver": "varanasi", "stower": "varanasi", "sfish": "nagercoil", "sgate": "jaipur", "scamel": "jaipur", "sher": "chennai", "skings": "nagercoil", "sfull": "nagercoil", "sbuschase": "nagercoil", "sdance": "nagercoil", "nager": "nagercoil", "vara": "varanasi", "jaip": "jaipur"}
func town() -> void:
	print("NOTE town ", main.state, " ", World.P.id if World.P else "")
	var id: String = TOWN[arg("part", "")]; if World.P.id != id: main.travel(id)
	while main.state != main.PLAY or World.P.id != id: await get_tree().process_frame
	print("NOTE there ", main.world.pending()); main.hud.visible = false; Settings.v.weather = 1; main.weather.set_rain(false, false); await settle(1.0)
func nager() -> void:
	for q in arg("do", "skings,sher,sfull,sdance,sfish,svault").split(","): await call(q); GameInput.virtual = {}; main.hud.visible = false; await w(0.5)
func vara() -> void: await sriver(); await stower()
func jaip() -> void: await sgate(); await scamel()
func rel(o: Node3D, v: Vector3) -> Vector3: return o.global_transform * v
func me() -> Vector3: return main.player.global_position
func ring(n: String, c: Vector3, yaw: float, r: float, h: float, fov := 50.0, aim := 1.1) -> void: await look(n, c + Vector3(sin(yaw) * r, h, cos(yaw) * r), c + Vector3.UP * aim, fov)
func srail() -> void:
	GameState.hour = 9.0; await town(); var L: LocalTrain = T.local; var R: TrainRide = T.train; var f := L.find(); P_at(L.spot("")); await settle(2.0)
	var t := Train.make(f.line, "rail", 1); t._done = f.line.halts.duplicate(); t.s = f.from + 60.0; t.set_meta("duty", -7); main.hubs._root.add_child(t); t.top = 6.0; t.speed = 6.0; await w(0.5); R.T = t; R.c = 1; R._hold(true); R.st = "door"; await w(2.5)
	var c: Node3D = t.cars[1]; var s := signf((c.global_transform.affine_inverse() * me()).x); print("NOTE ", R.st, " ", me(), " ", c.global_position); await look("r_door", rel(c, Vector3(s * 5.5, 2.2, -3.0)), me() + Vector3.UP * 1.0, 50); await look("r_side", rel(c, Vector3(s * 16, 3.2, -14.0)), rel(c, Vector3(0, 2.2, 0)), 62)
	R.st = "roof"; R.at = Vector3(0, 3.87, 0); await w(0.8); await look("r_roof", rel(c, Vector3(s * 6, 6.6, 7.0)), me() + Vector3.UP * 0.6, 58); R.sitting = true; await w(1.0); await look("r_sit", rel(c, Vector3(2.4, 5.6, 4.5)), me() + Vector3.UP * 0.5, 52)
	var line := {}; for l in R.bars: if R.bars[l].size() > 0: line = l
	if line.is_empty(): print("NOTE no bars"); return
	var b: float = R.bars[line][0]; t.L = line; t.set_process(true); R.sitting = false; GameInput.virtual = {"crouch": 1.0}; await w(0.5); print("NOTE bar ", b)
func svault() -> void:
	GameState.hour = 10.0; await town(); var P: Player = main.player; var y := P.heading; var d := Vector3(sin(y), 0, cos(y)); var o := P.global_position + d * 3.5; var g := StaticBody3D.new(); g.collision_layer = 17; main.add_child(g); var x := BoxShape3D.new(); x.size = Vector3(4, 0.9, 0.18); var c := CollisionShape3D.new(); c.shape = x; g.add_child(c); var m := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = x.size; m.mesh = bm; g.add_child(m); g.global_position = Vector3(o.x, World.ground(o) + 0.45, o.z); g.rotation.y = y
	main.cam.yaw = y + PI; await w(0.3); GameInput.virtual = {"forward": 1.0}; for i in 200: await get_tree().physics_frame; if P.global_position.distance_to(o) < 1.35: break
	GameInput.virtual["jump!"] = 1.0; for i in 20: await get_tree().physics_frame; if P.over.on(): break
	GameInput.virtual = {}; var side := Vector3(d.z, 0, -d.x); for k in 4:
		for i in 60: if P.over.on() and P.over.t < [0.2, 0.42, 0.62, 0.85][k]: await get_tree().physics_frame
		get_tree().paused = true; await look("v_%d" % k, o + side * 3.4 - d * 0.6 + Vector3.UP * 1.3, o + Vector3.UP * 0.8, 50); get_tree().paused = false
func sriver() -> void:
	GameState.hour = 6.3; await town(); var R: RiverSteps = T.river; P_at(R.at(0, 0.2, -3)); await settle(3.0); print("NOTE river ", R.D, R.low, R.end_z); await look("w_all", R.at(-17, 6.0, -5), R.at(4, -3, 14), 65); await look("w_priest", R.at(-1.5, 1.0, 9.0), R.at(1.5, -0.4, 0.0), 60); await look("w_from_water", R.at(5, R.end_y() + 2.6 if R.has_method("end_y") else -6.0, R.end_z + 9.0), R.at(0, -3, 2), 62)
	await look("w_bath", R.at(R.low.x + 6, R.low.y + 1.6, R.low.z + 4), R.at(R.low.x - 2, R.low.y - 0.2, R.low.z + 3), 60); await look("w_tap", R.at(-R.W + 3.6, 1.7, -0.4), R.at(-R.W + 0.8, 0.9, -3.6), 58); if is_instance_valid(R.scooter): await look("w_slide", rel(R.scooter, Vector3(3.6, 2.0, -3.4)), rel(R.scooter, Vector3(0, 0.0, 4.0)), 62)
func stower() -> void:
	GameState.hour = 10.0; await town(); var B: BoxTower = T.tower; B.begin({"objective": "x"}); if not is_instance_valid(B.cycle): print("NOTE none"); return
	P_at(B.cycle.global_position + Vector3(1, 0, 0)); await settle(2.0); main.player.enter_vehicle(B.cycle); await w(1.0); var v := B.cycle; await look("b_side", rel(v, Vector3(4.6, 1.9, 1.2)), rel(v, Vector3(0, 1.4, -0.4)), 52); B.th = 0.32; B.om = 0.1; await w(0.12); await look("b_back", rel(v, Vector3(1.4, 2.2, -4.8)), rel(v, Vector3(0, 1.4, 0)), 50)
func sfish() -> void:
	GameState.hour = 13.0; await town(); var F: FishShed = T.fire; print("NOTE shed ", F._at); P_at(F.spot("")); await settle(3.0); F.shout(FishShed.CRY[0]); await w(0.4); var o := F.n; await look("f_all", rel(o, Vector3(2.6, 2.4, 6.2)), rel(o, Vector3(0, 1.1, 0)), 56); await look("f_pan", rel(o, Vector3(0.9, 1.9, 1.9)), rel(o, Vector3(0, 0.8, 0)), 52); GameState.hour = 19.5; await w(0.8); await look("f_night", rel(o, Vector3(-2.4, 1.8, 4.2)), rel(o, Vector3(0, 1.0, 0)), 56)
func sgate() -> void:
	GameState.hour = 10.0; await town(); var G: PinkGate = T.gate; print("NOTE gate ", G.at); if G.gate == null: return
	P_at(World.P.roadside(G.at, 1.5)); await settle(3.0); G.start(); await w(1.0); var g := G.gate; await look("g_gate", rel(g, Vector3(3, 2.2, 24)), rel(g, Vector3(0, 5, 0)), 62); await look("g_back", rel(g, Vector3(-3, 2.2, -24)), rel(g, Vector3(0, 5, 0)), 62); var b := G.beast; await look("g_beast", rel(b, Vector3(4.2, 2.6, 6.0)), rel(b, Vector3(0, 1.9, 0)), 55); await w(3.0); await look("g_walk", rel(b, Vector3(-4.6, 3.4, -7.0)), rel(b, Vector3(0, 1.8, 6)), 60)
func scamel() -> void:
	GameState.hour = 16.8; await town(); var D: Dunes = T.dunes; if D.stand: P_at(D.spot("")); await settle(2.0); await look("c_stand", rel(D.stand, Vector3(3.5, 2.4, 6.5)), rel(D.stand, Vector3(0, 1.3, 0)), 56)
	D.open(); await w(1.0); GameInput.virtual = {"forward": 1.0}; await w(4.0); var c: Node3D = D.camel; await look("c_side", rel(c, Vector3(5.0, 2.4, 2.4)), rel(c, Vector3(0, 1.6, 0)), 54); await look("c_wide", rel(c, Vector3(-4, 4.5, -12)), rel(c, Vector3(0, 1.8, 6)), 62); GameInput.virtual = {}; main.cam.cam.current = true; main.hud.visible = true; await snap("c_play")
func sher() -> void:
	GameState.hour = 10.0; await town(); var P: Player = main.player; HeroChoice.choose(true, P); await w(0.6); for i in HeroChoice.WOMEN.size(): main.life.wear(HeroChoice.first() + i); await w(0.7); if i in [0, 2]: await ring("h_%d" % i, me(), P.heading + 0.5, 2.7, 1.3, 44, 0.9)
	main.life.wear(HeroChoice.first()); GameState.done = ["001", "002", "003"]; var H: HeroChoice = T.hero; if not H.come_fan(): return
	H.fan.global_position = me() + Vector3(sin(P.heading), 0, cos(P.heading)) * 1.5; await w(0.6); H.selfie(); await w(1.2); await ring("h_selfie", me(), P.heading, 2.8, 1.5, 48, 1.1); H._fan_off(); await w(3.0)
	H.come_kids(); for i in 60: await w(0.3); if H._kst == "wait": break
	if H.kids.size() > 0: await ring("h_kids", me(), P.heading + 1.2, 3.4, 1.5, 52, 0.8)
	main.hud.visible = true; main.cam.cam.current = true; main.store.open(["salon"], "Mirror"); await w(1.0); await snap("h_salon"); main.store.close(); await w(0.3); main.pause(); await w(0.5); await snap("h_pause"); main.resume()
func skings() -> void:
	await town(); var K: KingsDream = T.kings; K.open(); await w(9.0); K._hp = 1e6; var P: Player = main.player; await ring("k_me", me(), P.heading + 0.6, 3.2, 1.6, 48, 1.0); await ring("k_field", me(), 0.35, 11.0, 4.6, 62, 1.0); GameInput.virtual = {"stance": 1.0}; await w(0.7); await ring("k_guard", me(), P.heading + 0.5, 2.8, 1.5, 48, 1.0); GameInput.virtual = {}
	var e: Node3D = K.elephants[1][0]; await look("k_elephant", rel(e, Vector3(5, 3.0, 7)), rel(e, Vector3(0, 2.4, 0)), 56); await look("k_fort", K.area.at(6, 0, 6.0), K.area.at(0, -100, 8.0), 58); if K.foes.size() > 0: var f: Node3D = K.foes[0]; await ring("k_foe", f.global_position, f.rotation.y + 0.5, 2.9, 1.5, 48, 1.0); f.st = "kneel"; f.t = 0.0; await w(1.2); await ring("k_kneel", f.global_position, f.rotation.y + 0.5, 2.9, 1.5, 48, 0.8)
	await ring("k_host", K.area.at(0, 74), PI + 0.4, 9.0, 2.5, 56, 1.2); main.hud.visible = true; main.cam.cam.current = true; await snap("k_play")
func sfull() -> void:
	GameState.hour = 15.0; await town(); var F: FullBike = T.full; F.begin({"objective": "x"}); P_at(F.stand); await settle(2.0); F._agree(); for i in 200: await w(0.2); if F.seated() == 5: break
	GameInput.virtual = {"forward": 1.0}; await w(2.0); var v := F.bike; await look("m_side", rel(v, Vector3(3.6, 1.6, 0.6)), rel(v, Vector3(0, 0.9, 0)), 48); await look("m_front", rel(v, Vector3(1.6, 1.7, 3.6)), rel(v, Vector3(0, 0.9, 0)), 48); main.hud.visible = true; main.cam.cam.current = true; await snap("m_play"); GameInput.virtual = {}
func sdance() -> void:
	GameState.hour = 19.3; await town(); var B: DanceBattle = T.battle; print("NOTE ring ", B.ring); P_at(B.spot("")); await settle(2.0); B.begin_battle(); await w(5.0); main.hud.visible = true; main.cam.cam.current = true; await snap("d_play"); await look("d_side", rel(B.set_, Vector3(5.0, 2.6, 6.0)), rel(B.set_, Vector3(0, 1.0, 0)), 56)
func sbuschase() -> void:
	GameState.hour = 9.0; await town(); var B: BusChase = T.bus; B.begin({"objective": "x"}); P_at(B.stand); await settle(3.0); var f := B.bus.global_basis.z; var r := B.bus.global_basis.x; P_at(B.door() + f * 0.4 + r * 0.3); await w(0.3)
	await look("chase", B.bus.global_position + r * 8.0 - f * 9.0 + Vector3.UP * 2.6, B.bus.global_position + Vector3.UP * 1.4 - f * 1.5, 58); B.catch_(); await w(2.0); f = B.bus.global_basis.z; r = B.bus.global_basis.x; await look("hang", B.bus.global_position + r * 5.0 + f * 1.5 + Vector3.UP * 2.0, B.bus.global_transform * (BusChase.DOOR + Vector3.UP), 58)
