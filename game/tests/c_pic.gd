extends "res://tests/pic_night.gd"
## Pictures of the ground, the ways and the weather.
func _at(p: Vector3, yaw := 0.0) -> void: main.player.teleport(p, yaw); await get_tree().create_timer(3.0).timeout
func p_cmosque() -> void:
	await _start(); var s: Fair.Site = main.fair.site("mosque"); var o := s.global_position; var g: PackedVector2Array = World.P.head.gates.get("mosque", PackedVector2Array()); print("WAY ", g.size(), " ", o); var a := Vector3(g[0].x, o.y, g[0].y); var d := (a - o).normalized(); await _at(a + d * 3.0 + Vector3.UP * 0.4)
	_look(a + d * 14 + Vector3.UP * 5 + d.cross(Vector3.UP) * 5, o + Vector3.UP * 3); await shot("cmosque_a"); _look(o + d * 1.0 + Vector3.UP * 2.0, a + Vector3.UP * 1.6, 75); await shot("cmosque_b"); _look(o + Vector3(0, 60, 1), o); await shot("cmosque_top")
func p_cpark() -> void:
	await _start(); for q in main.identity.made:
		var n: Node3D = q[1]; var o := n.global_position; var f := n.global_transform.basis.z.normalized(); await _at(o + f * 21 + Vector3.UP * 1.0); _look(o + f * 34 + Vector3.UP * 7 + f.cross(Vector3.UP) * 14, o + Vector3.UP * 5); await shot("cpark_" + q[0]); _look(o - f * 20 + Vector3.UP * 6 + f.cross(Vector3.UP) * 26, o + Vector3.UP * 2); await shot("cpark_%s_side" % q[0])
		if q[0] == "techpark": var c := n.global_transform * Vector3(3.2, 1.2, 8.4); _look(c + f * 7 + Vector3.UP * 1.0 + f.cross(Vector3.UP) * 2, c); await shot("cpark_fountain")

func _storm(r: float, fl: float) -> void: Settings.v.weather = 0; Weather.rain = r; main.weather.target = r; RenderingServer.global_shader_parameter_set("rain", r); Weather.wind = 0.3 + 0.7 * smoothstep(0.55, 1.0, r); RenderingServer.global_shader_parameter_set("wind", Weather.wind); main.fair.flood = fl; await get_tree().create_timer(4.0).timeout
func p_cstorm() -> void:
	await _start("", 15.0); var P0 := World.P; var best := Vector3.INF; var n := -1      # the lowest street near the start
	for i in 200: var e := P0.nearest(main.player.global_position + Vector3(randf_range(-250, 250), 0, randf_range(-250, 250)), 8, 2); if e[0] >= 0: var a: Vector3 = P0.along(e[0], e[1])[0]; main.fair._pools(a); if main.fair.pools > n: n = main.fair.pools; best = a
	print("POOLS ", n); var b := P0.nearest(best, 8, 2); var d: Vector3 = P0.along(b[0], b[1])[1]; await _at(best + Vector3.UP * 0.3); await _storm(1.0, 1.0)
	_look(best - d * 7 + Vector3.UP * 2.0, best + d * 6 + Vector3.UP * 1.0); await shot("cstorm_a"); _look(best + d * 5 + Vector3.UP * 5.0, best - d * 9); await shot("cstorm_b"); _look(best + Vector3.UP * 2.0, best + d * 40 + Vector3.UP * 14.0, 75); await shot("cstorm_sky")
	await _storm(0.5, 0.0); _look(best - d * 7 + Vector3.UP * 2.0, best + d * 6 + Vector3.UP * 1.0); await shot("cstorm_rain")

func p_cpro() -> void:
	Settings.pro = true; Settings.v.merge(Settings.PRO, true); Settings.v.target_height = 540; Settings.apply(); print("PRO ", Settings.pro, " ", Settings.premium()); await _start("", 7.4); var P0 := World.P; var p: Vector3 = main.player.global_position; var b := P0.nearest(p, 8, 3); var d: Vector3 = P0.along(b[0], b[1])[1]; Settings.v.npcs = 40; Settings.v.traffic = 16; await get_tree().create_timer(20.0).timeout
	_look(p - d * 6 + Vector3.UP * 2.2, p + d * 20 + Vector3.UP * 1.6); await shot("cpro_a"); _look(p - d * 3 + Vector3.UP * 2.2, p - d * 40 + Vector3.UP * 4); await shot("cpro_b")
	main.pause(); main.menu.open("main"); main.menu._want_pro = true; main.menu.open("premium"); await shot("cpro_menu"); main.menu.open("settings"); await shot("cpro_set")

func p_cmenu() -> void:
	await get_tree().create_timer(6.0).timeout; GameState.hour = 9.0; main.sky.update(); main.menu.root.hide()
	for i in 3: main._t = [0.0, 31.0, 94.0][i]; await shot("cmenu_%d" % i)
	GameState.hour = 0.55; main.sky.update(); await shot("cmenu_night"); main.menu.root.show(); await shot("cmenu_full")
func p_cpalm() -> void:
	await _start("", 9.5); var p: Vector3 = main.player.global_position; var g := Node3D.new(); add_child(g); var o := p + Vector3(0, 60, 0)
	for i in 2: var m := MeshInstance3D.new(); m.mesh = Props.mesh(["palm", "far_palm"][i]); m.position = o + Vector3(i * 11 - 5.5, 0, 0); g.add_child(m); print("PALM ", i, " ", m.mesh.get_faces().size() / 3)
	_look(o + Vector3(0, 3, 17), o + Vector3(0, 5.5, 0)); await shot("cpalm_a"); _look(o + Vector3(-7.5, 5.8, 4.4), o + Vector3(-4.8, 8.3, 0)); await shot("cpalm_b")
func p_cmenus() -> void:
	for id in ["kanyakumari", "muttom", "rameswaram", "colachel", "alappuzha", "kochi"]:
		GameState.place = id; GameState.position = Vector3.ZERO; main._load_then(main.to_menu); await get_tree().create_timer(1.0).timeout; while main.state != 0: await get_tree().process_frame
		await get_tree().create_timer(7.0).timeout; main.menu.root.hide(); GameState.hour = 9.0; main._t = 0.0; main.sky.update(); await shot("cmenus_" + id)
func _menu_at(id: String) -> void:
	GameState.place = id; GameState.position = Vector3.ZERO; main._load_then(main.open_menu); await get_tree().create_timer(1.0).timeout; while main.state != 0: await get_tree().process_frame
	await get_tree().create_timer(7.0).timeout; main.menu.root.hide(); GameState.hour = 9.0; main._t = 0.0; main.sky.update(); await shot("cm_" + id); var e: Vector3 = main._eye; var f := Vector3(sin(main._look + PI), 0, cos(main._look + PI)); _look(e + Vector3.UP * 26 - f * 6, e + f * 12 + Vector3.DOWN * 2.6); await shot("cm_%s_top" % id)
func p_cmkk() -> void: await _menu_at("kanyakumari")
func p_cmmu() -> void: await _menu_at("muttom")
func p_cmra() -> void: await _menu_at("rameswaram")
