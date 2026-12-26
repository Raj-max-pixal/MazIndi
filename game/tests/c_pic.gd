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
