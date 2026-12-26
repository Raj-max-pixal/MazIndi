class_name RoomRented extends RoomsCivic
## A small rented room in Delhi: one bed with a flowered sheet, a steel cupboard, a fan, a corner to cook, and a window to the lane.
const ONE := {"rented": [Vector3(5.4, 2.8, 5.0), [Color(0.55, 0.72, 0.68), Color(0.42, 0.56, 0.54)]]}
static func fresh(_f: Dictionary) -> Interior:
	if not Interior.SIZE.has("rented"): for k in ONE: Interior.SIZE[k] = ONE[k][0]; Interior.PAINT[k] = ONE[k][1]; Interior.OWN.append(k)
	return RoomRented.new()
func _rented(S: Vector3) -> void:
	var x := S.x / 2; var z := S.z / 2; var H := S.y; var c := Vector3(-x + 0.75, 0, -z + 1.12); _bed_at(c, Color(0.93, 0.80, 0.78), true); bed = Vector3(c.x, 0.63, c.z); _spot(c + Vector3(1.05, 0, 0.4), "delhi_sleep", "Lie down and sleep")
	var r := RandomNumberGenerator.new(); r.seed = 5; for i in 26:      # flowers on the sheet
		var p := c + Vector3(r.randf_range(-0.40, 0.40), 0.584, r.randf_range(-0.26, 0.92)); var C: Color = [Color(0.82, 0.15, 0.28), Color(0.95, 0.60, 0.15), Color(0.55, 0.20, 0.60)][i % 3]; for k in 5: _b.lathe("flat", p + Vector3(cos(TAU * k / 5), 0, sin(TAU * k / 5)) * 0.035, [Vector2(0.024, 0), Vector2(0, 0.004)], 6, C)
		_b.lathe("flat", p, [Vector2(0.018, 0.001), Vector2(0, 0.007)], 6, Color(1, 0.9, 0.3))
	_box("rail", Vector3(0.55, 0.95, -z + 0.27), Vector3(0.90, 1.9, 0.48), Color(0.36, 0.46, 0.50), true); for s in [-1, 1]: _b.box("rail", Vector3(0.55 + s * 0.225, 0.95, -z + 0.515), Vector3(0.43, 1.82, 0.012), Color(0.42, 0.53, 0.57), "flrtd"); _b.box("rail", Vector3(0.55 + s * 0.05, 1.0, -z + 0.53), Vector3(0.02, 0.16, 0.02), Color(0.85, 0.85, 0.85), "fblrtd")
	_b.box("gloss", Vector3(0.775, 1.35, -z + 0.523), Vector3(0.26, 0.62, 0.006), Color(0.75, 0.84, 0.88), "f")      # its mirror
	_box("concrete", Vector3(x - 0.32, 0.42, -z + 1.35), Vector3(0.62, 0.84, 1.9), Color(0.70, 0.66, 0.60), true); _b.box("gloss", Vector3(x - 0.33, 0.86, -z + 1.35), Vector3(0.66, 0.05, 1.94), Color(0.16, 0.16, 0.17), "fblrtd"); _box("rail", Vector3(x - 0.32, 0.93, -z + 1.0), Vector3(0.40, 0.09, 0.62), Color(0.55, 0.55, 0.57)); _pot(Vector3(x - 0.32, 1.0, -z + 1.15), 0.12, 0.13, Color(0.78, 0.78, 0.80)); _b.lathe("metal", Vector3(x - 0.32, 1.0, -z + 0.83), [Vector2(0.0, 0.0), Vector2(0.15, 0.012), Vector2(0.15, 0.02), Vector2(0, 0.02)], 18, Color(0.12, 0.12, 0.13)); _b.lathe("flat", Vector3(x - 0.32, 1.022, -z + 0.83), [Vector2(0.115, 0), Vector2(0.10, 0.012), Vector2(0, 0.016)], 16, Color(0.90, 0.76, 0.50))
	for i in 4: _b.lathe("gloss", Vector3(x - 0.18, 0.89, -z + 1.62 + i * 0.15), [Vector2(0.03, 0), Vector2(0.036, 0.09), Vector2(0.028, 0.09)], 10, [Color(0.75, 0.45, 0.25), Color(0.85, 0.85, 0.82)][i % 2])
	_spot(Vector3(x - 1.05, 0, -z + 1.2), "delhi_tea", "Make tea and flat bread")
	_window(Vector3(-x, 1.55, 0.9), 1.1, 1.0, PI / 2); _table(Vector3(-x + 0.55, 0, 1.55), Vector3(0.6, 0.7, 0.6), Color(0.62, 0.30, 0.24), "gloss"); _b.lathe("gloss", Vector3(-x + 0.5, 0.70, 1.5), [Vector2(0.09, 0), Vector2(0.10, 0.2), Vector2(0.04, 0.26), Vector2(0.04, 0.29)], 12, Color(0.35, 0.60, 0.85)); _chair(Vector3(-x + 1.25, 0, 1.6), -PI / 2, Color(0.75, 0.20, 0.16))
	_b.box("rail", Vector3(1.0, 2.25, 0.6), Vector3(3.2, 0.012, 0.012), Color(0.3, 0.45, 0.7), "fblrtd"); for i in 3: _b.box("cloth", Vector3(0.2 + i * 0.75, 1.92, 0.6), Vector3(0.52, 0.64, 0.02), [Color(0.90, 0.88, 0.82), Color(0.25, 0.40, 0.62), Color(0.80, 0.42, 0.22)][i], "fblr")
	_fan(Vector3(-0.3, H, 0.0)); _lamp(Vector3(0.6, H, 0.5), 0.9, 6.0); var a := Label3D.new(); a.text = "RENT  4500\nNO COOKING\nAFTER 10"; a.font = Style.font(false, 700); a.font_size = 40; a.pixel_size = 0.0035; a.outline_size = 0; a.modulate = Color(0.25, 0.15, 0.12); a.position = Vector3(1.5, 1.6, z - 0.02); a.rotation.y = PI; add_child(a)
