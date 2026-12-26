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

func _storm(r: float, fl: float) -> void: main.weather.set_process(false); Weather.rain = r; main.weather.target = r; RenderingServer.global_shader_parameter_set("rain", r); Weather.wind = 0.3 + 0.7 * smoothstep(0.55, 1.0, r); RenderingServer.global_shader_parameter_set("wind", Weather.wind); main.fair.flood = fl; await get_tree().create_timer(4.0).timeout
func p_cstorm() -> void:
	await _start("", 15.0); var P0 := World.P; var best := Vector3.INF; var n := -1      # the lowest street near the start
	for i in 200: var e := P0.nearest(main.player.global_position + Vector3(randf_range(-250, 250), 0, randf_range(-250, 250)), 8, 2); if e[0] >= 0: var a: Vector3 = P0.along(e[0], e[1])[0]; main.fair._pools(a); if main.fair.pools > n: n = main.fair.pools; best = a
	print("POOLS ", n); var b := P0.nearest(best, 8, 2); var d: Vector3 = P0.along(b[0], b[1])[1]; await _at(best + Vector3.UP * 0.3); main.weather.set_process(true); await _storm(1.0, 1.0)
	_look(best - d * 7 + Vector3.UP * 2.0, best + d * 6 + Vector3.UP * 1.0); await shot("cstorm_a"); _look(best + d * 5 + Vector3.UP * 5.0, best - d * 9); await shot("cstorm_b"); _look(best + Vector3.UP * 2.0, best + d * 40 + Vector3.UP * 14.0, 75); await shot("cstorm_sky")
	await _storm(0.5, 0.0); _look(best - d * 7 + Vector3.UP * 2.0, best + d * 6 + Vector3.UP * 1.0); await shot("cstorm_rain")
