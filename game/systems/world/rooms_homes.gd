class_name RoomsHomes extends RoomsCivic
## Behind other people's doors: the staircase of a block of flats (dark steps, iron railing, cream walls that are brown-red
## below, meter box, a neighbour in the door) and the hall and kitchen of a neighbour. Who lives where: systems/living/neighbours.gd
const NEW := {"stairs": [Vector3(8.8, 6.2, 9.6), [Color(0.93, 0.88, 0.76), Color(0.42, 0.17, 0.12)]], "nflat": [Vector3(8.6, 2.9, 7.4), [Color(0.93, 0.90, 0.82), Color(0.80, 0.70, 0.58)]]}
const CREAMW := Color(0.93, 0.88, 0.76)
const LOWER := Color(0.42, 0.17, 0.12)
const FLOOR2 := 3.1                    # height of the first floor
const SX := 2.9                        # the inner wall on the right
const BZ := -3.4                       # the inner wall behind
## The doors of the staircase: [middle of the opening, turn (which way it looks), floor]
const DOORS := [[Vector3(SX, 0, -1.2), -PI / 2, 0], [Vector3(1.2, 0, BZ), 0.0, 0], [Vector3(SX, FLOOR2, -1.2), -PI / 2, 1], [Vector3(1.2, FLOOR2, BZ), 0.0, 1]]
var doors: Array = []                  # DoorWood of each flat
var host: Interior.Person              # who is at home in the flat
var fam := {}
static func fresh(_f: Dictionary) -> Interior:
	if not Interior.SIZE.has("nflat"): for k in NEW: Interior.SIZE[k] = NEW[k][0]; Interior.PAINT[k] = NEW[k][1]; Interior.OWN.append(k)
	return RoomsHomes.new()

# --- the staircase ------------------------------------------------------------------------------------------------
func _dado(a: Vector3, b: Vector3, cuts: Array, y: float) -> void:      # the lower half of a wall, painted brown-red, with its line
	var d := (b - a).normalized(); var n := Vector3.UP.cross(d) * 0.082; var L := a.distance_to(b); var s := 0.0; var C := cuts.duplicate(); C.append(L + 0.5)
	for c: float in C:
		var e := minf(L, c - 0.5)
		if e - s > 0.05:
			var o := a + d * s + n + Vector3.UP * (y + 0.005); var w := d * (e - s)
			_panel("gloss", o + w, -w, Vector3.UP * 1.22, LOWER, 0.4, 0.72); _b.quad("gloss", o + w + n * 0.03 + Vector3.UP * 1.20, o + n * 0.03 + Vector3.UP * 1.20, o + n * 0.03 + Vector3.UP * 1.245, o + w + n * 0.03 + Vector3.UP * 1.245, LOWER.darkened(0.55))
		s = c + 0.5
func _step(c: Vector3, s: Vector3) -> void:      # dark polished stone with a pale worn edge
	_b.box("gloss", c, s, Color(0.17, 0.15, 0.15), "fblrtd")
func _flight(a: Vector3, b: Vector3, w: float, n: int) -> void:
	_ramp(a, b, w); var d := b - a; var h := d.z / n; var r := d.y / n
	for i in n:
		var c := Vector3(a.x, a.y + r * (i + 1), a.z + h * (i + 0.5)); _step(c - Vector3.UP * 0.025, Vector3(w, 0.05, absf(h) + 0.04))
		_b.box("plaster", c - Vector3.UP * (0.05 + r / 2), Vector3(w - 0.02, r, absf(h)), Color(0.52, 0.47, 0.42), "fblrd"); _b.box("rail", c + Vector3(0, 0.002, -signf(h) * absf(h) * 0.46), Vector3(w - 0.06, 0.004, 0.02), Color(0.62, 0.52, 0.34), "t")
## Iron bars with a curl in every second one, and a wooden rail for the hand. From a to b, both at floor height.
func _irons(a: Vector3, b: Vector3) -> void:
	var iron := Color(0.05, 0.05, 0.055); var d := b - a; var L := d.length(); var n := maxi(2, int(Vector2(d.x, d.z).length() / 0.17)); var f := d.normalized(); var x := Vector3.UP.cross(f).normalized(); var B := Basis(x, f.cross(x), f)
	for y in [0.10, 0.86]: _b.xf = Transform3D(B, (a + b) / 2 + Vector3.UP * y); _b.box("metal", Vector3.ZERO, Vector3(0.022, 0.022, L), iron, "fblrtd")
	_b.xf = Transform3D(B, (a + b) / 2 + Vector3.UP * 0.93); _b.box("wood", Vector3.ZERO, Vector3(0.065, 0.055, L + 0.06), Color(0.24, 0.11, 0.06), "fblrtd", true); _b.xf = Transform3D()
	for i in n + 1:
		var p := a + d * i / n; _b.box("metal", p + Vector3.UP * 0.46, Vector3(0.016, 0.92, 0.016), iron, "fblr")
		if i % 2 == 0 and i < n:
			var m := a + d * (i + 0.5) / n; for k in 8: var t := TAU * k / 8.0; _b.box("metal", m + Vector3.UP * (0.52 + 0.075 * sin(t)) + f * 0.055 * cos(t), Vector3(0.012, 0.055, 0.012) if absf(cos(t)) > 0.6 else Vector3(0.05, 0.012, 0.05) * Vector3(1 if absf(f.x) > 0.5 else 0.25, 1, 1 if absf(f.z) > 0.5 else 0.25), iron, "fblrtd")
	_solid((a + b) / 2 + Vector3.UP * 0.6, Vector3(maxf(0.06, absf(d.x)), 1.2 + absf(d.y), maxf(0.06, absf(d.z)))) if absf(d.y) < 0.1 else null
func _marble(x0: float, x1: float, z0: float, z1: float, y: float) -> void:      # white marble with a black border and grey veins
	_panel("marble", Vector3(x0, y, z1), Vector3(x1 - x0, 0, 0), Vector3(0, 0, z0 - z1), Color(0.93, 0.92, 0.90), 0.5, 0.86); var k := Color(0.05, 0.05, 0.055)
	for q in [[(x0 + x1) / 2, z0 + 0.22, x1 - x0 - 0.3, 0.10], [(x0 + x1) / 2, z1 - 0.22, x1 - x0 - 0.3, 0.10], [x0 + 0.20, (z0 + z1) / 2, 0.10, z1 - z0 - 0.34], [x1 - 0.20, (z0 + z1) / 2, 0.10, z1 - z0 - 0.34]]: _b.box("gloss", Vector3(q[0], y + 0.004, q[1]), Vector3(q[2], 0.004, q[3]), k, "t")
func _tubelight(p: Vector3, yaw: float, e: float) -> void:
	_b.xf = Transform3D(Basis(Vector3.UP, yaw), p); _b.box("paint", Vector3(0, 0, 0.03), Vector3(1.24, 0.07, 0.05), Color(0.86, 0.86, 0.82), "fblrtd"); _b.box("room_light", Vector3(0, -0.01, 0.075), Vector3(1.14, 0.032, 0.032), Color(0.94, 0.98, 1.0), "fblrtd"); _b.xf = Transform3D()
	_light(p + Basis(Vector3.UP, yaw) * Vector3(0, -0.12, 0.55), e, 7.5); lamps.back().light_color = Color(0.92, 0.97, 1.0)
func _stairs(S: Vector3) -> void:
	var x := S.x / 2; var z := S.z / 2; var H := S.y; var w := CREAMW; _shell(H, w); var dark := w.darkened(0.1)
	_marble(-x, x, -z, z, 0.004)
	# the hall wall on the right and the one behind, with two flats on each floor
	for fl in 2:
		var y := FLOOR2 * fl; var hh := FLOOR2 - 0.2 if fl == 0 else H - FLOOR2; _wall(Vector3(SX, y, z), Vector3(SX, y, BZ), [z + 1.2], hh, dark, w); _wall(Vector3(SX, y, BZ), Vector3(-1.1, y, BZ), [SX - 1.2], hh, dark, w)
		_dado(Vector3(SX, 0, z), Vector3(SX, 0, BZ), [z + 1.2], y); _dado(Vector3(SX, 0, BZ), Vector3(-1.1, 0, BZ), [SX - 1.2], y)
	_dado(Vector3(-x - 0.07, 0, -z), Vector3(-x - 0.07, 0, z), [], 0.0); _dado(Vector3(-x, 0, z + 0.07), Vector3(-0.72, 0, z + 0.07), [], 0.0); _dado(Vector3(0.72, 0, z + 0.07), Vector3(SX, 0, z + 0.07), [], 0.0); _dado(Vector3(-1.1, 0, -z - 0.07), Vector3(-x, 0, -z - 0.07), [], 1.55); _dado(Vector3(-x, 0, z + 0.07), Vector3(SX, 0, z + 0.07), [], FLOOR2)
	# the stairs: up along the left wall, a landing with a window, and back again
	_flight(Vector3(-3.72, 0, 1.4), Vector3(-3.72, 1.55, -3.1), 1.3, 9); _slab(1.55, -x, -1.1, -z, -3.1, Color(0.30, 0.27, 0.26)); _flight(Vector3(-2.0, 1.55, -3.1), Vector3(-2.0, FLOOR2, 1.4), 1.3, 9)
	_slab(FLOOR2, -1.1, x, -z, z, Color(0.80, 0.77, 0.72)); _slab(FLOOR2, -x, -1.1, 1.4, z, Color(0.80, 0.77, 0.72)); _marble(-1.0, SX - 0.1, BZ + 0.1, z, FLOOR2 + 0.006)
	_irons(Vector3(-3.0, 0.02, 1.3), Vector3(-3.0, 1.57, -3.0)); _irons(Vector3(-2.72, 1.57, -3.0), Vector3(-2.72, FLOOR2 + 0.02, 1.35)); _irons(Vector3(-1.2, FLOOR2, 1.35), Vector3(-1.2, FLOOR2, BZ + 0.1)); _irons(Vector3(-x + 0.05, FLOOR2, 1.5), Vector3(-2.75, FLOOR2, 1.5))
	_b.lathe("wood", Vector3(-3.0, 0, 1.45), [Vector2(0.09, 0), Vector2(0.09, 0.12), Vector2(0.055, 0.2), Vector2(0.06, 0.85), Vector2(0.085, 0.95), Vector2(0.07, 1.05), Vector2(0, 1.12)], 14, Color(0.24, 0.11, 0.06)); _solid(Vector3(-3.0, 0.5, 1.45), Vector3(0.14, 1.0, 0.14))
	_solid(Vector3(-2.0, 0.5, -1.6), Vector3(1.3, 1.0, 1.0)); _window(Vector3(-2.7, 3.1, -z), 1.5, 1.3, 0.0); _light(Vector3(-2.7, 3.0, -z + 0.9), 0.9, 6.0); lamps.back().light_color = Color(0.90, 0.95, 1.0)
	_tubelight(Vector3(SX - 0.075, 2.45, 1.9), -PI / 2, 1.15); _tubelight(Vector3(SX - 0.075, FLOOR2 + 2.45, 1.9), -PI / 2, 1.15); _tubelight(Vector3(-0.2, 2.45, BZ + 0.075), 0.0, 0.8)
	# meter box, its pipes, water pipes, a round brass plate, letter boxes, fuse board
	var mb := Vector3(SX - 0.16, 1.55, 3.55); _box("paint", mb, Vector3(0.18, 0.95, 1.25), Color(0.50, 0.53, 0.52)); for i in 4: for k in 2: var c := mb + Vector3(-0.095, 0.22 - k * 0.42, -0.45 + i * 0.30); _b.box("gloss", c, Vector3(0.02, 0.30, 0.22), Color(0.12, 0.12, 0.13), "lfbtd"); _b.box("paint", c + Vector3(-0.012, 0.05, 0), Vector3(0.004, 0.08, 0.15), Color(0.88, 0.88, 0.82), "l"); _b.box("bulb", c + Vector3(-0.013, -0.08, 0.05), Vector3(0.004, 0.014, 0.014), Color(1.0, 0.15, 0.08), "l")
	for i in 4: _b.box("paint", Vector3(SX - 0.10, 2.45, 3.1 + i * 0.30), Vector3(0.028, 0.9, 0.028), Color(0.82, 0.80, 0.74), "lfb")
	_text("Danger 440 V", mb + Vector3(-0.10, 0.415, 0), -PI / 2, 0.5, 0.06, Color(0.85, 0.12, 0.08))
	for q in [[-x + 0.10, 2.6, Color(0.70, 0.70, 0.68)], [-x + 0.10, 2.9, Color(0.40, 0.22, 0.15)]]: _b.lathe("paint", Vector3(q[0], 0, q[1]), [Vector2(0.05, 0), Vector2(0.05, 6.2)], 10, q[2]); for y in [0.8, 2.4, 4.4]: _b.box("metal", Vector3(q[0] - 0.02, y, q[1]), Vector3(0.10, 0.04, 0.14), Color(0.3, 0.3, 0.3), "fbrtd")
	_b.xf = Transform3D(Basis(Vector3.BACK, PI / 2), Vector3(SX - 0.09, 1.95, 0.55)); _b.lathe("gold", Vector3.ZERO, [Vector2(0.24, 0), Vector2(0.24, 0.02), Vector2(0.20, 0.035), Vector2(0.17, 0.02), Vector2(0.12, 0.03), Vector2(0.07, 0.05), Vector2(0, 0.06)], 28, Color(0.92, 0.70, 0.34)); _b.xf = Transform3D()
	for i in 6: _b.box("paint", Vector3(1.35 + (i % 3) * 0.36, 1.30 + int(i / 3.0) * 0.28, z - 0.06), Vector3(0.32, 0.24, 0.10), [Color(0.60, 0.16, 0.12), Color(0.18, 0.34, 0.30)][i % 2], "bltrd"); _b.box("gloss", Vector3(1.35 + (i % 3) * 0.36, 1.36 + int(i / 3.0) * 0.28, z - 0.112), Vector3(0.20, 0.02, 0.004), Color(0.03, 0.03, 0.03), "b")
	_text("Keep the stairs clean.\nWater comes 6 to 8.", Vector3(-1.6, 1.75, z - 0.03), PI, 0.8, 0.26, Color(0.45, 0.08, 0.06)); _plant(Vector3(-0.75, 0, BZ + 0.45), 1.1); _plant(Vector3(-0.8, FLOOR2, z - 0.45), 0.9)
	_box("metal", Vector3(-1.75, 0.45, z - 0.35), Vector3(0.5, 0.05, 1.2) * Vector3(1.6, 1, 0.35), Color(0.2, 0.3, 0.45)); for sx in [-0.34, 0.34]: for sz in [-0.15, 0.15]: _b.box("metal", Vector3(-1.75 + sx, 0.22, z - 0.35 + sz), Vector3(0.04, 0.44, 0.04), Color(0.14, 0.2, 0.3), "fblr")
	_cycle(Vector3(-2.3, 0, 3.6))
	# the flats: a niche behind each opening, so that an open door shows somebody's home
	for i in DOORS.size():
		var q: Array = DOORS[i]; var B := Basis(Vector3.UP, q[1]); var o: Vector3 = q[0]; _b.xf = Transform3D(B, o); var c: Color = [Color(0.70, 0.84, 0.80), Color(0.93, 0.84, 0.66), Color(0.86, 0.76, 0.84), Color(0.80, 0.86, 0.70)][i]
		_b.box("wallpaint", Vector3(0, 1.3, -1.25), Vector3(2.4, 2.7, 0.04), c, "f"); for s in [-1.0, 1.0]: _b.box("wallpaint", Vector3(s * 0.95, 1.3, -0.68), Vector3(0.04, 2.7, 1.2), c.darkened(0.12), "lr")
		_b.box("wallpaint", Vector3(0, 2.62, -0.68), Vector3(1.9, 0.04, 1.2), Color(0.95, 0.95, 0.93), "d"); _b.box("tile", Vector3(0, 0.012, -0.62), Vector3(1.9, 0.01, 1.3), Color(0.86, 0.80, 0.70), "t")
		_b.box("wood", Vector3(0.35, 1.65, -1.21), Vector3(0.62, 0.46, 0.03), DARK, "flrtd"); _b.box("paint", Vector3(0.35, 1.65, -1.19), Vector3(0.52, 0.36, 0.01), [Color(0.20, 0.44, 0.52), Color(0.62, 0.30, 0.20), Color(0.30, 0.46, 0.24), Color(0.56, 0.40, 0.16)][i], "f"); _b.box("room_light", Vector3(-0.3, 2.55, -0.7), Vector3(0.3, 0.05, 0.3), Color(1, 0.93, 0.78), "d")
		for k in 5: _b.box("linen", Vector3(-0.86 + k * 0.075, 1.15, -1.17 + 0.02 * (k % 2)), Vector3(0.078, 2.1, 0.03), [Color(0.72, 0.30, 0.16), Color(0.20, 0.42, 0.40), Color(0.52, 0.20, 0.36), Color(0.80, 0.60, 0.20)][i] * (0.82 if k % 2 else 1.0), "f", true)
		_b.box("flat", Vector3(0, 0.02, 0.62), Vector3(0.80, 0.02, 0.48), [Color(0.45, 0.16, 0.10), Color(0.16, 0.28, 0.22), Color(0.36, 0.26, 0.14), Color(0.20, 0.20, 0.36)][i], "tfblr"); _pair_at(Vector3(0.62, 0.0, 0.42), i)
		_b.box("paint", Vector3(0.68, 1.35, 0.085), Vector3(0.09, 0.13, 0.02), Color(0.93, 0.92, 0.88), "flrtd"); _b.box("gloss", Vector3(0.68, 1.35, 0.10), Vector3(0.035, 0.045, 0.012), Color(0.60, 0.10, 0.08), "flrtd"); _b.xf = Transform3D()
		_solid(o + B * Vector3(0, 1.1, -0.35), Vector3(1.0, 2.2, 0.1) if q[1] == 0.0 else Vector3(0.1, 2.2, 1.0))
		var D := DoorWood.make(self, Transform3D(B, o + B * Vector3(0, 0, 0.02)), false); doors.append(D); _spot(o + B * Vector3(0.1, 0, 0.85), "nb_bell", "Ring the bell", i)
	_text("Block A" if f.get("block", 0) == 0 else "Block B", Vector3(0, 2.62, z - 0.03), PI, 0.9, 0.16, Color(0.40, 0.14, 0.10)); enter = Vector3(0, 0.05, z - 1.5)
func _pair_at(c: Vector3, i: int) -> void:
	for s in [-0.055, 0.055]: _b.box("hide", c + Vector3(s, 0.03, 0), Vector3(0.085, 0.045, 0.25), [Color(0.30, 0.16, 0.09), Color(0.10, 0.10, 0.11), Color(0.55, 0.20, 0.24), Color(0.44, 0.32, 0.18)][i], "fblrt", true)
func _cycle(c: Vector3) -> void:      # somebody's bicycle leans at the wall
	var k := Color(0.05, 0.05, 0.05); for s in [-0.52, 0.52]: _b.xf = Transform3D(Basis(Vector3.RIGHT, PI / 2), c + Vector3(s, 0.33, 0)); _b.lathe("paint", Vector3(0, -0.018, 0), [Vector2(0.29, 0), Vector2(0.33, 0), Vector2(0.33, 0.036), Vector2(0.29, 0.036), Vector2(0.29, 0)], 24, k); _b.lathe("rail", Vector3(0, -0.03, 0), [Vector2(0.03, 0), Vector2(0.03, 0.06)], 8, STEEL)
	_b.xf = Transform3D(); for q in [[Vector3(-0.52, 0.33, 0), Vector3(-0.16, 0.78, 0)], [Vector3(-0.16, 0.78, 0), Vector3(-0.02, 0.32, 0)], [Vector3(-0.16, 0.74, 0), Vector3(0.36, 0.76, 0)], [Vector3(-0.02, 0.32, 0), Vector3(0.38, 0.70, 0)], [Vector3(-0.52, 0.33, 0), Vector3(-0.02, 0.32, 0)], [Vector3(0.34, 0.92, 0), Vector3(0.52, 0.33, 0)]]:
		var d: Vector3 = q[1] - q[0]; _b.xf = Transform3D(Basis(Vector3.BACK, atan2(d.y, d.x)), c + (q[0] + q[1]) / 2); _b.box("gloss", Vector3.ZERO, Vector3(d.length(), 0.032, 0.032), Color(0.10, 0.22, 0.16), "fblrtd")
	_b.xf = Transform3D(); _b.box("hide", c + Vector3(-0.18, 0.86, 0), Vector3(0.26, 0.06, 0.16), Color(0.16, 0.10, 0.07), "fblrtd", true); _b.box("rail", c + Vector3(0.32, 0.95, 0), Vector3(0.03, 0.03, 0.52), STEEL, "fblrtd"); _solid(c + Vector3(0, 0.45, 0), Vector3(1.6, 0.9, 0.3))

# --- the flat of a neighbour --------------------------------------------------------------------------------------
func _nflat(S: Vector3) -> void:
	var k := int(f.get("fam", 0)); fam = Neighbours.FAM[k % Neighbours.FAM.size()]; var x := S.x / 2; var z := S.z / 2; var H := S.y
	var w: Color = [Color(0.72, 0.84, 0.78), Color(0.94, 0.86, 0.68), Color(0.86, 0.80, 0.86), Color(0.84, 0.88, 0.74), Color(0.92, 0.80, 0.70), Color(0.76, 0.84, 0.90)][k % 6]; var tone: Color = [Color(0.46, 0.20, 0.16), Color(0.20, 0.36, 0.38), Color(0.40, 0.32, 0.16), Color(0.34, 0.20, 0.36)][k % 4]
	_shell(H, w); _panel("tile", Vector3(-x, 0.005, z), Vector3(S.x, 0, 0), Vector3(0, 0, -S.z), [Color(0.80, 0.76, 0.70), Color(0.62, 0.30, 0.24), Color(0.70, 0.74, 0.70)][k % 3], 0.7, 0.8)
	_wall(Vector3(-x, 0, -1.1), Vector3(x, 0, -1.1), [x - 1.6, x + 2.6], H, w.lightened(0.15), w)
	for q in [[Vector3(-1.8, H, 1.4), 1.35, 7.5], [Vector3(2.8, H, 1.4), 0.9, 5.5], [Vector3(-2.0, H, -2.4), 0.9, 5.0], [Vector3(2.8, H, -2.4), 1.0, 5.0]]: _lamp(q[0], q[1], q[2])
	_fan(Vector3(-1.8, H, 1.1)); var ts := Vector2(0.98, 0.55); var tv := TvSet.make(ts, 480); tv.transform = Transform3D(Basis(Vector3.UP, PI / 2), Vector3(-x + 0.115, 1.2, 1.3)); add_child(tv); tvs.append(tv); _b.box("paint", Vector3(-x + 0.06, 1.2, 1.3), Vector3(0.06, ts.y + 0.05, ts.x + 0.05), Color(0.02, 0.02, 0.02), "rtdfb"); _box("wood", Vector3(-x + 0.24, 0.24, 1.3), Vector3(0.42, 0.42, 1.7), WOOD, true)
	_sofa(Vector3(-x + 3.4, 0, 1.3), -PI / 2, 2.0, tone); sofa = Vector3(-x + 3.24, 0, 1.3); _sofa(Vector3(-x + 1.7, 0, z - 0.52), PI, 1.0, tone); _b.box("linen", Vector3(-x + 1.75, 0.014, 1.3), Vector3(1.8, 0.014, 2.2), tone.lightened(0.2), "tfblr"); _b.box("linen", Vector3(-x + 1.75, 0.023, 1.3), Vector3(1.55, 0.003, 1.95), Color(0.86, 0.78, 0.60), "t"); _table(Vector3(-x + 1.75, 0, 1.3), Vector3(0.55, 0.40, 0.95), WOOD, "wood")
	for i in 3: _b.lathe("gloss", Vector3(-x + 1.68 + 0.12 * (i % 2), 0.405, 1.05 + i * 0.22), [Vector2(0.025, 0), Vector2(0.036, 0.07), Vector2(0.032, 0.07), Vector2(0.022, 0.01)], 12, Color(0.93, 0.92, 0.88))
	_b.lathe("rail", Vector3(-x + 1.62, 0.405, 1.55), [Vector2(0, 0), Vector2(0.11, 0.004), Vector2(0.12, 0.018), Vector2(0, 0.012)], 18, STEEL); for i in 5: _b.lathe("cloth", Vector3(-x + 1.62 + 0.05 * cos(i * 1.26), 0.415, 1.55 + 0.05 * sin(i * 1.26)), [Vector2(0, 0), Vector2(0.026, 0.012), Vector2(0, 0.036)], 8, Color(0.92, 0.58, 0.16))
	_table(Vector3(2.6, 0, 1.2), Vector3(1.3, 0.75, 0.85), WOOD, "wood"); for s in [-1.0, 1.0]: _chair(Vector3(2.6 + s * 0.35, 0, 0.45), 0.0, Color(0.55, 0.12, 0.10)); _chair(Vector3(2.6 + s * 0.35, 0, 1.95), PI, Color(0.55, 0.12, 0.10))
	_pot(Vector3(2.4, 0.78, 1.2), 0.10, 0.11); _pot(Vector3(2.8, 0.78, 1.1), 0.08, 0.09, Color(0.80, 0.56, 0.30))
	_kitchen(x, -3.0, 1.9, false); _box("wood", Vector3(-x + 1.2, 0.22, -2.9), Vector3(1.5, 0.44, 1.5), DARK, true); _b.box("linen", Vector3(-x + 1.2, 0.50, -2.9), Vector3(1.46, 0.16, 1.46), tone.lightened(0.35), "fblrt", true); _box("paint", Vector3(-0.6, 0.95, -z + 0.32), Vector3(0.9, 1.9, 0.5), Color(0.30, 0.38, 0.36), true)
	_window(Vector3(-x, 1.6, -2.5), 1.1, 1.1, PI / 2); _window(Vector3(-2.6, 1.6, z), 1.4, 1.1, PI); _curtain(Vector3(-2.6, 1.6, z), 1.4, 1.35, PI, tone.lightened(0.15)); _plant(Vector3(-x + 0.4, 0, z - 0.4), 0.9)
	# family pictures, and the corner of the faith of the house
	for i in 4: _picture(Vector3(-3.6 + i * 0.52, 1.72 + 0.1 * (i % 2), -1.02), 0.40, 0.48, 0.0, [[Color(0.40, 0.28, 0.20), Color(0.80, 0.62, 0.48), Color(0.70, 0.78, 0.80)], [Color(0.24, 0.36, 0.30), Color(0.70, 0.50, 0.38), Color(0.90, 0.86, 0.70)]][i % 2])
	_spot(Vector3(-2.6, 0, -0.35), "nb_photos", "Look at the family photos"); var hc := Vector3(0.55, 0, -0.90); _b.box("wood", hc + Vector3(0, 1.30, 0), Vector3(0.62, 0.05, 0.26), WOOD, "fblrtd")
	match fam.faith:
		"Hindu": _b.box("wood", hc + Vector3(0, 1.58, -0.08), Vector3(0.46, 0.50, 0.04), Color(0.62, 0.40, 0.14), "fblrt"); _b.box("gold", hc + Vector3(0, 1.58, -0.055), Vector3(0.34, 0.38, 0.006), Color(0.86, 0.30, 0.16), "f"); for i in 9: _b.lathe("cloth", hc + Vector3(-0.22 + i * 0.055, 1.80 - 0.10 * sin(i / 8.0 * PI), -0.03), [Vector2(0, -0.025), Vector2(0.028, 0), Vector2(0, 0.025)], 6, [Color(0.98, 0.55, 0.05), Color(0.98, 0.95, 0.88)][i % 2])
		"Christian": _b.box("wood", hc + Vector3(0, 1.66, -0.07), Vector3(0.06, 0.52, 0.03), DARK, "fblrtd"); _b.box("wood", hc + Vector3(0, 1.76, -0.07), Vector3(0.30, 0.06, 0.03), DARK, "fblrtd"); for s in [-0.2, 0.2]: _b.lathe("gloss", hc + Vector3(s, 1.325, 0.02), [Vector2(0.018, 0), Vector2(0.018, 0.14)], 10, Color(0.95, 0.94, 0.88))
		"Muslim": _b.box("wood", hc + Vector3(0, 1.62, -0.08), Vector3(0.50, 0.42, 0.03), Color(0.24, 0.15, 0.08), "fblrt"); _b.box("gloss", hc + Vector3(0, 1.62, -0.062), Vector3(0.42, 0.34, 0.004), Color(0.10, 0.34, 0.26), "f"); for i in 3: _b.box("gold", hc + Vector3(0, 1.54 + i * 0.08, -0.058), Vector3(0.30 - absf(i - 1) * 0.08, 0.012, 0.004), Color(0.95, 0.80, 0.45), "f")
		_: _b.box("wood", hc + Vector3(0, 1.60, -0.08), Vector3(0.42, 0.50, 0.03), DARK, "fblrt"); _b.box("paint", hc + Vector3(0, 1.60, -0.062), Vector3(0.34, 0.42, 0.004), Color(0.92, 0.70, 0.30), "f")
	_b.lathe("gold", hc + Vector3(0, 1.325, 0.04), [Vector2(0.05, 0), Vector2(0.015, 0.02), Vector2(0.015, 0.07), Vector2(0.05, 0.10), Vector2(0, 0.09)], 14, Color(0.95, 0.75, 0.4)); _b.lathe("interior", hc + Vector3(0, 1.42, 0.04), [Vector2(0.008, 0), Vector2(0.012, 0.02), Vector2(0, 0.05)], 6, Color(1, 0.75, 0.3))
	spots = spots.filter(func(q): return not q[1] in ["fridge", "stove", "cupboard", "micro", "laundry"])      # not my kitchen
	_spot(Vector3(-x + 2.45, 0, 1.3), "nb_tea", "Sit down with them"); _spot(Vector3(x - 1.05, 0, -2.1), "nb_help", "Help in the kitchen"); _spot(Vector3(0.2, 0, 1.0), "nb_talk", "Talk to %s" % fam.n)
	host = _who(Vector3(0.75, 0, 0.75), -PI / 4, fam.look, "", 0.0, Neighbours.dress(fam)); var other: Array = fam.with; _who(Vector3(-x + 1.7, 0, z - 0.68), PI, other[0], other[1], 1.0); if fam.has("cook"): _who(Vector3(x - 1.0, 0, -2.5), PI / 2, fam.cook, "fill")
