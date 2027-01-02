class_name Ruin
## Rooms that only the story has: the abandoned house with the third door, and the small rented room.
const W := 6.5
## A long corridor, one door on each side and the third at its end. Nothing here has current, except the television.
static func build(i: Interior, S: Vector3) -> void:
	var H := S.y; var wall := Color(0.46, 0.45, 0.38); var dirt := Color(0.33, 0.31, 0.27)
	for s in [-1.0, 1.0]:
		var gap := 6.0 if s < 0 else 1.5; var x: float = s * 1.6      # the walls of the corridor, each with a hole for its door
		for q in [[-5.2, gap - 0.55], [gap + 0.55, 11.0]]:
			var L: float = q[1] - q[0]; i._box("wallpaint", Vector3(x, H / 2, (q[0] + q[1]) / 2), Vector3(0.16, H, L), wall, true, "flrb"); i._box("gloss", Vector3(x - s * 0.085, 0.55, (q[0] + q[1]) / 2), Vector3(0.012, 1.1, L), Color(0.24, 0.33, 0.30), false, "lr")
		i._box("wallpaint", Vector3(x, H - 0.45, gap), Vector3(0.16, 0.9, 1.1), wall, false, "flrbd"); _door(i, Vector3(x, 0, gap - 0.5), 0.0, "door%d" % (1 if s < 0 else 2))
		i._box("wallpaint", Vector3(s * (1.68 + W) / 2, H / 2, -5.2), Vector3(W - 1.68, H, 0.16), wall, true); i._box("wallpaint", Vector3(s * (0.5 + 1.68) / 2, H / 2, -5.2), Vector3(1.18, H, 0.16), wall, true)
		i._box("wallpaint", Vector3(s * (1.68 + W) / 2, H / 2, -1.6 if s > 0 else 2.6), Vector3(W - 1.68, H, 0.16), wall, true)
	i._box("wallpaint", Vector3(0, H - 0.45, -5.2), Vector3(1.0, 0.9, 0.16), wall); _door(i, Vector3(-0.5, 0, -5.2), PI / 2, "door3"); i._text("3", Vector3(0, 2.4, -5.10), 0.0, 0.14, 0.2, Color(0.50, 0.06, 0.05))
	# room 1: school benches in rows, all of them facing the wall
	for r in 3: for c in 2: var p := Vector3(-3.3 - c * 1.7, 0, 4.0 + r * 1.9); i._box("wood", p + Vector3(0, 0.66, 0), Vector3(0.42, 0.04, 1.3), dirt.lightened(0.08)); i._box("wood", p + Vector3(0.5, 0.40, 0), Vector3(0.28, 0.04, 1.3), dirt.lightened(0.05)); for k in [-0.55, 0.55]: i._box("wood", p + Vector3(0.2, 0.33, k), Vector3(0.75, 0.66, 0.05), dirt, true)
	i._text("I WILL NOT TELL\nI WILL NOT TELL\nI WILL NOT TELL\nI WILL NOT TELL", Vector3(-W + 0.03, 1.5, 6.0), PI / 2, 2.6, 1.2, Color(0.80, 0.80, 0.74, 0.55))
	# room 2: a calendar that ends eight years ago, a small bed, drawings
	i._box("paint", Vector3(W - 0.5, 0.30, 0.6), Vector3(0.85, 0.10, 1.7), Color(0.26, 0.24, 0.24), true); i._box("cloth", Vector3(W - 0.5, 0.38, 0.6), Vector3(0.80, 0.08, 1.6), Color(0.40, 0.36, 0.30)); i._box("paper" if false else "flat", Vector3(4.0, 1.55, -1.505), Vector3(0.44, 0.60, 0.012), Color(0.80, 0.76, 0.64), false, "f"); i._text("AUGUST\n14", Vector3(4.0, 1.58, -1.495), 0.0, 0.34, 0.4, Color(0.55, 0.08, 0.06))
	for k in 5: i._box("flat", Vector3(W - 0.012, 1.1 + 0.22 * (k % 2), 2.2 + k * 0.5), Vector3(0.012, 0.28, 0.36), [Color(0.72, 0.62, 0.50), Color(0.55, 0.60, 0.64)][k % 2], false, "l"); i._text(["house", "Anna\nand me", "sun", "the man\nwith tea", "car"][k], Vector3(W - 0.022, 1.1 + 0.22 * (k % 2), 2.2 + k * 0.5), -PI / 2, 0.26, 0.2, Color(0.16, 0.14, 0.2))
	# rubbish of years
	for k in 26: var p := Vector3(i._r.randf_range(-6.0, 6.0), 0.02, i._r.randf_range(-10.0, 10.0)); i._box("flat", p, Vector3(i._r.randf_range(0.1, 0.35), 0.02, i._r.randf_range(0.1, 0.3)), dirt.lightened(i._r.randf() * 0.3), false, "tfblr")
	i._box("wood", Vector3(1.25, 0.42, 8.2), Vector3(0.45, 0.84, 1.1), dirt, true); i._box("wood", Vector3(-1.2, 0.25, -1.0), Vector3(0.5, 0.5, 0.5), dirt.darkened(0.2), true)
	# the third room: a chair, a television without a cable, and the wall
	i._chair(Vector3(0, 0, -8.0), PI, Color(0.30, 0.20, 0.14)); i._box("wood", Vector3(0, 0.35, -10.3), Vector3(1.1, 0.7, 0.5), dirt, true); i._box("paint", Vector3(0, 0.98, -10.3), Vector3(0.72, 0.56, 0.46), Color(0.10, 0.10, 0.11), true)
	for r in 4: for c in 9:
		var x := -4.6 + c * 0.55; if absf(x) < 0.55 and r < 2: continue
		var at := Vector3(x + i._r.randf_range(-0.05, 0.05), 1.05 + r * 0.42, -10.985); i._box("flat", at, Vector3(0.34, 0.26, 0.008), Color(0.66, 0.62, 0.52), false, "f"); _face(i, at + Vector3(0, 0, 0.008), (r + c) % 3 == 0)
	i._text("DON'T OPEN\nTHE THIRD DOOR", Vector3(3.8, 1.6, -10.98), 0.0, 1.8, 0.6, Color(0.50, 0.05, 0.04))
	i._commit(); var tv := MeshInstance3D.new(); var qm := QuadMesh.new(); qm.size = Vector2(0.60, 0.44); tv.mesh = qm; var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; var n := FastNoiseLite.new(); n.frequency = 0.4; var nt := NoiseTexture2D.new(); nt.noise = n; nt.width = 128; nt.height = 96; m.albedo_texture = nt; m.albedo_color = Color(0.75, 0.85, 1.0); tv.material_override = m; tv.position = Vector3(0, 0.98, -10.06); tv.name = "tv"; i.add_child(tv); tv.hide()
	i._light(Vector3(0, 1.1, -9.4), 0.0, 6.0); i.lamps[0].light_color = Color(0.55, 0.70, 1.0); i.lamps[0].name = "tvlight"; i._light(Vector3(0, 2.6, 5.0), 0.16, 9.0); i.lamps[1].light_color = Color(0.60, 0.70, 0.9)
	i._spot(Vector3(0, 0, -8.6), "ruin_wall", "The wall of photographs")
static func _face(i: Interior, p: Vector3, crossed: bool) -> void:
	var t: Color = [Color(0.40, 0.28, 0.20), Color(0.50, 0.36, 0.26), Color(0.30, 0.21, 0.16)][i._r.randi() % 3]; i._box("flat", p + Vector3(0, -0.07, 0), Vector3(0.18, 0.09, 0.004), Color(i._r.randf() * 0.5 + 0.1, 0.25, 0.3), false, "f"); i._box("flat", p + Vector3(0, 0.02, 0.001), Vector3(0.085, 0.11, 0.004), t, false, "f"); i._box("flat", p + Vector3(0, 0.075, 0.002), Vector3(0.095, 0.035, 0.004), Color(0.06, 0.05, 0.05), false, "f")
	if crossed: for s in [-1.0, 1.0]: i._b.xf = Transform3D(Basis(Vector3.BACK, s * 0.62), p + Vector3(0, 0, 0.006)); i._b.box("flat", Vector3.ZERO, Vector3(0.36, 0.014, 0.003), Color(0.62, 0.05, 0.04), "f"); i._b.xf = Transform3D()
## A door leaf that can really turn. Its hinge is at p.
static func _door(i: Interior, p: Vector3, yaw: float, n: String) -> void:
	var b := MeshBuilder.new(); b.box("wood", Vector3(0, 1.06, 0.5), Vector3(0.05, 2.1, 0.98), Color(0.30, 0.21, 0.15), "fblrtd"); b.box("rail", Vector3(0.05, 1.0, 0.88), Vector3(0.05, 0.14, 0.05), Color(0.5, 0.45, 0.3), "fblrtd"); b.box("rail", Vector3(-0.05, 1.0, 0.88), Vector3(0.05, 0.14, 0.05), Color(0.5, 0.45, 0.3), "fblrtd")
	var d := StaticBody3D.new(); d.collision_layer = 17; d.name = n; d.position = p; d.rotation.y = yaw; var m := MeshInstance3D.new(); m.mesh = b.commit(); d.add_child(m); var c := CollisionShape3D.new(); var s := BoxShape3D.new(); s.size = Vector3(0.07, 2.1, 0.98); c.shape = s; c.position = Vector3(0, 1.05, 0.5); d.add_child(c); i.add_child(d)
static func swing(i: Interior, n: String, to: float, t := 1.6) -> void:
	var d: Node3D = i.get_node_or_null(n); if d == null: return
	if not d.has_meta("y"): d.set_meta("y", d.rotation.y)
	Sfx.play("lock", -6, 0.45); var w := d.create_tween(); w.tween_property(d, "rotation:y", float(d.get_meta("y")) + to, t).set_trans(Tween.TRANS_SINE)
static func set_(i: Interior, n: String, to: float) -> void:
	var d: Node3D = i.get_node_or_null(n); if d == null: return
	if not d.has_meta("y"): d.set_meta("y", d.rotation.y)
	d.rotation.y = float(d.get_meta("y")) + to
static func tv(i: Interior, on: bool) -> void: i.get_node("tv").visible = on; i.lamps[0].light_energy = 1.5 if on else 0.0
## The small room on the floor above hers: a mattress, a fan that clicks, books on the floor.
static func small(i: Interior, S: Vector3) -> void:
	var H := S.y; i._window(Vector3(-S.x / 2 + 0.02, 1.45, -0.6), 1.1, 1.1, PI / 2); i._box("cloth", Vector3(-1.45, 0.09, -1.35), Vector3(1.9, 0.16, 0.95), Color(0.30, 0.38, 0.52)); i._box("cloth", Vector3(-2.15, 0.21, -1.35), Vector3(0.36, 0.11, 0.62), Color(0.86, 0.83, 0.76)); i._table(Vector3(1.55, 0, -1.75), Vector3(1.1, 0.72, 0.55), Color(0.46, 0.32, 0.20)); i._chair(Vector3(1.55, 0, -1.15), PI, Color(0.60, 0.16, 0.14))
	for k in 6: i._box("flat", Vector3(1.25 + 0.02 * (k % 2), 0.775 + k * 0.04, -1.85), Vector3(0.19, 0.035, 0.26), [Color(0.14, 0.26, 0.50), Color(0.60, 0.16, 0.12), Color(0.80, 0.66, 0.24)][k % 3], false, "tfblr")
	i._box("paint", Vector3(2.35, 0.55, 0.9), Vector3(0.5, 1.1, 0.5), Color(0.34, 0.38, 0.40), true); i._box("gloss", Vector3(2.35, 1.16, 0.9), Vector3(0.34, 0.10, 0.34), Color(0.75, 0.76, 0.78)); i._box("cloth", Vector3(-0.3, 1.5, -2.06), Vector3(0.5, 0.75, 0.05), Color(0.52, 0.66, 0.86)); i._box("flat", Vector3(1.55, 1.55, -2.085), Vector3(0.5, 0.36, 0.012), Color(0.88, 0.85, 0.78), false, "f"); i._text("POLICE EXAM\nEVERY DAY 2 HOURS", Vector3(1.55, 1.55, -2.075), 0.0, 0.42, 0.22, Color(0.12, 0.16, 0.34))
	i._fan(Vector3(0, H, 0)); i._light(Vector3(0.6, H - 0.35, -0.4), 1.1, 6.5)
