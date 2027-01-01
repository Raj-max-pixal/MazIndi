class_name Mosaic
## A picture of small glazed tiles for the long wall of a metro hall: a rising sun with rays, hills, palms, the sea, and a train on its bridge. Every town lays it in its own colours.
const T := 0.085
static func put(b: MeshBuilder, x: float, z0: float, z1: float, y0: float, y1: float, sd: int, n := 1.0) -> void:
	var W := z1 - z0; var H := y1 - y0; var cw := int(W / T); var ch := int(H / T); var r := RandomNumberGenerator.new(); r.seed = sd; var hue := r.randf_range(-0.05, 0.05)
	b.box("stone", Vector3(x + n * 0.008, (y0 + y1) / 2, (z0 + z1) / 2), Vector3(0.016, H + 0.16, W + 0.16), Color(0.50, 0.46, 0.40), "lrtdfb")
	for i in cw: for j in ch:
		var u := (i + 0.5) / cw; var v := (j + 0.5) / ch; var c := paint(u * W / H, v, W / H, sd); c = Color.from_hsv(fposmod(c.h + hue + r.randf_range(-0.012, 0.012), 1.0), clampf(c.s * r.randf_range(0.85, 1.1), 0, 1), clampf(c.v * r.randf_range(0.82, 1.08), 0, 1))
		var z := z0 + (i + 0.025) * W / cw; var e := z0 + (i + 0.975) * W / cw; var y := y0 + (j + 0.025) * H / ch; var t := y0 + (j + 0.975) * H / ch; var q := x + n * 0.020
		if n > 0: b.quad("gloss", Vector3(q, y, e), Vector3(q, y, z), Vector3(q, t, z), Vector3(q, t, e), c)
		else: b.quad("gloss", Vector3(q, y, z), Vector3(q, y, e), Vector3(q, t, e), Vector3(q, t, z), c)
## The picture itself: x from 0 to w, y from 0 to 1.
static func paint(x: float, y: float, w: float, sd: int) -> Color:
	var m := 0.055; if x < m or x > w - m or y < m or y > 1.0 - m: return Color(0.84, 0.58, 0.12) if int(x * 22.0) + int(y * 22.0) & 1 else Color(0.55, 0.08, 0.10)
	var s := Vector2(w * (0.36 + 0.28 * float(sd % 7) / 6.0), 0.50); var d := Vector2(x, y) - s; var l := d.length(); var c := Color(0.98, 0.72, 0.30).lerp(Color(0.18, 0.38, 0.62), smoothstep(0.1, 0.95, l))
	if l < 0.19: c = Color(0.98, 0.86, 0.34) if l < 0.13 else Color(0.95, 0.52, 0.10)
	elif d.y > -0.1 and int(floorf(atan2(d.y, d.x) * 24.0 / TAU + 40.0)) % 2 == 0: c = c.lerp(Color(1.0, 0.90, 0.55), 0.45 * (1.0 - smoothstep(0.2, 0.9, l)))
	if y < 0.50 + 0.15 * sin(x * 3.1 + sd) + 0.06 * sin(x * 7.3): c = Color(0.36, 0.46, 0.60)
	if y < 0.42 + 0.10 * sin(x * 4.3 + 2.0 + sd) + 0.03 * sin(x * 11.0): c = Color(0.12, 0.44, 0.30) if sin(x * 30.0 + y * 20.0) > -0.3 else Color(0.20, 0.55, 0.32)
	if y < 0.28: c = Color(0.04, 0.34, 0.52) if sin(y * 62.0 + sin(x * 9.0) * 1.6) > 0.0 else Color(0.14, 0.58, 0.68)
	if y < 0.28 and absf(x - s.x) < 0.10 + 0.12 * absf(sin(y * 40.0)) * (0.28 - y) * 4.0: c = Color(0.98, 0.72, 0.28)
	if y > 0.33 and y < 0.355: c = Color(0.80, 0.78, 0.72)
	if y > 0.14 and y < 0.33 and fposmod(x, 0.34) < 0.045: c = Color(0.72, 0.70, 0.66)
	var t := w * 0.62; if y > 0.355 and y < 0.46 and x > t - 0.72 and x < t + 0.72 - maxf(0.0, (y - 0.39)) * 1.2: c = Color(0.92, 0.93, 0.95); if y > 0.40 and y < 0.438: c = Color(0.06, 0.12, 0.18) if fposmod(x, 0.115) > 0.026 else c
	if y > 0.37 and y < 0.388 and x > t - 0.72 and x < t + 0.72: c = Color(0.80, 0.08, 0.12)
	for p in [[w * 0.10, 0.74], [w * 0.17, 0.62], [w * 0.91, 0.78]]:
		var k := Vector2(x - p[0] - 0.05 * sin(y * 3.0), y - p[1]); if absf(k.x) < 0.014 and y < p[1] and y > 0.20: c = Color(0.34, 0.20, 0.10)
		if k.length() < 0.17 and absf(sin(k.angle() * 3.5)) > 0.55 and k.y > -0.10: c = Color(0.05, 0.36, 0.20) if k.length() > 0.07 else Color(0.18, 0.52, 0.20)
	return c
