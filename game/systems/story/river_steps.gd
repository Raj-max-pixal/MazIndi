class_name RiverSteps extends Node3D
## The bathing steps of Varanasi: stone stairs down into the river, boats, umbrellas, people who bathe and pray at sunrise, floating lamps,
## a tap for clean water, and a stone slide with a plank at its end for whoever wants to fly into the river on a scooter.
const W := 15.0                      # half the width
const RISE := 0.22
const RUN := 0.36
var main: Node
var n: Node3D = null                 # +Z points at the river, y 0 is the top of the bank
var D := 9.0                         # from the top down to the water
var low := Vector3.ZERO              # the lowest landing
var end_z := 20.0
var folk: Array[Interior.Person] = []
var priests: Array[Interior.Person] = []
var scooter: Vehicle = null
var dirty := -1.0                    # seconds left to wash after a swim in the river
var flew := 0.0                      # metres of the last jump
var stats := {"jumps": 0, "lamps": 0, "washed": 0, "sick": 0, "dips": 0}
var _lamps: MultiMeshInstance3D
var _lp: Array = []                  # where each lamp floats
var _boats: Array[Node3D] = []
var _mist: CPUParticles3D
var _t := 0.0
var _slow := 0.0
var _swam := 0.0
var _air := Vector3.INF
var _gone := 0.0
var _said := 0.0
var _glow: OmniLight3D
func arrive() -> void:
	if n: n.queue_free()
	n = null; folk.clear(); priests.clear(); _boats.clear(); scooter = null; dirty = -1.0; _lp.clear(); _air = Vector3.INF
	if World.P and World.P.id == "varanasi": var q := _find(); if q.size() > 0: _build(q[0], q[1], q[2])
## A straight piece of high bank beside deep water, near the landing place: [edge, way to the river, height of the water].
func _find() -> Array:
	var P := World.P; var F: Array = main.life.facilities("ferry"); var c := Vector3(F[0].p[0], 0, F[0].p[2]) if F.size() > 0 else main.spawn_point() as Vector3; var best := []; var bs := -INF
	for x in range(-20, 21): for z in range(-20, 21):
		var p := c + Vector3(x, 0, z) * 7.0; if maxf(absf(p.x), absf(p.z)) > P.R - 60: continue
		var f := Sea.field(p); if f.x < 5.0 or f.x > 13.0: continue
		var o := Sea.out(p); if o.length() < 0.5: continue
		var e := p; var k := 0; while P.height(e.x, e.z) < f.y + 2.0 and k < 40: e -= o * 0.5; k += 1
		if k >= 40: continue
		var a := o.cross(Vector3.UP); var sc := -c.distance_to(e) * 0.06; var y0 := P.height(e.x - o.x * 3.0, e.z - o.z * 3.0)
		for u in [-14.0, -7.0, 0.0, 7.0, 14.0]:
			var q: Vector3 = e + a * u; var up := q - o * 4.0; var y := P.height(up.x, up.z); sc -= absf(y - y0) * 1.6; var out := q + o * 26.0; if Sea.depth(out) < 1.2: sc -= 12.0
			var d := q + o * 6.0; if P.height(d.x, d.z) > f.y - 0.5: sc -= 4.0
			if absf(u) < 10.0 and Plot.house(P, Vector2(up.x, up.z), 4.5): sc -= 25.0
			var ch := P.chunk_of(up); if P.has_chunk(ch): sc -= 5.0 * minf(P.corners_near(ch, Vector2(up.x, up.z), 6.0), 4.0)
		if y0 - f.y < 3.0 or y0 - f.y > 14.0: sc -= 30.0
		if sc > bs: bs = sc; best = [Vector3(e.x, y0, e.z), o, f.y]
	return best
func at(x: float, y: float, z: float) -> Vector3: return n.global_transform * Vector3(x, y, z) if n else Vector3.INF
func spot(k: String) -> Vector3: return Vector3.INF if n == null else at(0, 0.2, -4.0) if k != "low" else at(low.x, low.y + 0.1, low.z)
func _build(e: Vector3, o: Vector3, wy: float) -> void:
	n = Node3D.new(); n.position = e; n.rotation.y = atan2(o.x, o.z); n.process_mode = Node.PROCESS_MODE_PAUSABLE; add_child(n); n.reset_physics_interpolation(); D = e.y - wy; var b := MeshBuilder.new(); var S := Tales.body(n, 1); var st := Color(0.80, 0.66, 0.50); var g := RandomNumberGenerator.new(); g.seed = 77
	b.box("paving", Vector3(0, -0.45, -3.6), Vector3(W * 2, 1.0, 8.0), Color(0.80, 0.72, 0.62), "fblrt"); Tales.solid(S, Vector3(0, -0.45, -3.6), Vector3(W * 2, 1.0, 8.0))
	var y := 0.05; var z := 0.4; var N := ceili((D + 1.75) / RISE); var last := ceili((D - 0.45) / RISE); var z0 := z; var y0 := y
	for i in N:
		y -= RISE; var c := st.lightened(0.06 * (i % 3 - 1)) if y > -D + 0.15 else Color(0.34, 0.36, 0.26); b.quad("sandstone", Vector3(-W, y, z), Vector3(W - 4.0, y, z), Vector3(W - 4.0, y + RISE, z), Vector3(-W, y + RISE, z), c * 0.82)
		var run := RUN; if i in [N / 3, last - 1]: run = 2.9
		b.quad("sandstone", Vector3(-W, y, z + run), Vector3(W - 4.0, y, z + run), Vector3(W - 4.0, y, z), Vector3(-W, y, z), c)
		if run > 1.0:
			_ramp(S, Vector3(-2.0, y0, z0), Vector3(-2.0, y, z), W * 2 - 4.0); Tales.solid(S, Vector3(-2.0, y - 0.5, z + run / 2), Vector3(W * 2 - 4.0, 1.0, run + 0.1)); z += run; z0 = z; y0 = y
			if i == last - 1: low = Vector3(-2.0, y, z - run / 2)
		else: z += run
	_ramp(S, Vector3(-2.0, y0, z0), Vector3(-2.0, y, z), W * 2 - 4.0); end_z = z
	b.box("sandstone", Vector3(-W - 0.35, -D / 2 - 0.6, z / 2), Vector3(0.7, D + 2.6, z), st * 0.75, "fblrt"); Tales.solid(S, Vector3(-W - 0.35, -D / 2 - 0.6, z / 2), Vector3(0.7, D + 2.6, z))
	# the slide for two wheels: straight down, flat for a moment, then a plank that points up
	var a := Vector3(W - 2.0, 0.05, 0.4); var m := Vector3(W - 2.0, -D + 1.15, low.z + 0.5); var l := Vector3(W - 2.0, -D + 1.15, low.z + 3.4); var lip := Vector3(W - 2.0, -D + 2.05, low.z + 7.0)
	for q in [[a, m, "concrete", Color(0.72, 0.68, 0.62)], [m, l, "concrete", Color(0.72, 0.68, 0.62)], [l, lip, "wood", Color(0.50, 0.33, 0.18)]]:
		_ramp(S, q[0], q[1], 3.8); b.quad(q[2], q[1] + Vector3(-1.9, 0.02, 0), q[1] + Vector3(1.9, 0.02, 0), q[0] + Vector3(1.9, 0.02, 0), q[0] + Vector3(-1.9, 0.02, 0), q[3])
		if q[2] == "concrete": for s in [-1.9, 1.9]: var p0: Vector3 = q[0]; var p1: Vector3 = q[1]; b.quad("sandstone", Vector3(p0.x + s, -D - 1.5, p0.z), Vector3(p0.x + s, -D - 1.5, p1.z), Vector3(p1.x + s, p1.y, p1.z), Vector3(p0.x + s, p0.y, p0.z), st * 0.7); b.quad("sandstone", Vector3(p0.x + s, -D - 1.5, p1.z), Vector3(p0.x + s, -D - 1.5, p0.z), Vector3(p0.x + s, p0.y, p0.z), Vector3(p1.x + s, p1.y, p1.z), st * 0.7)
	for s in [-1.6, 1.6]: for zz in [low.z + 4.4, low.z + 6.6]: b.box("wood", Vector3(W - 2.0 + s, -D + 0.2, zz), Vector3(0.14, 3.2, 0.14), Color(0.36, 0.24, 0.13), "fblr")
	for i in 9: b.box("signpaint", Vector3(W - 3.7 + i * 0.42, lip.y + 0.03, lip.z - 0.12), Vector3(0.42, 0.02, 0.24), Color(0.95, 0.75, 0.05) if i % 2 else Color(0.75, 0.10, 0.08), "t")
	_place_things(b, g); _shore(S, wy, g); Tales.mesh(n, b, 700); _people(g); _float(g)
	scooter = Vehicle.make("scooter", Transform3D(Basis(Vector3.UP, n.rotation.y), at(W - 2.0, 0.15, -4.4)), Color(0.75, 0.10, 0.08)); scooter.process_mode = Node.PROCESS_MODE_PAUSABLE; main.add_child(scooter); main.vehicles.append(scooter)
	Tales.use(n, Vector3(low.x + 3.0, low.y + 0.1, low.z + 0.6), "Float a lamp on the river · ₹10", _lamp); Tales.use(n, Vector3(-W + 1.2, 0.2, -3.4), "Wash at the tap", _wash); Tales.use(n, Vector3(low.x - 4.0, low.y + 0.1, low.z + 1.0), "Pray at sunrise", _pray)
	main.fair.taken.append([e, 24.0])
## The stone front goes on to both sides as long as the bank is high enough: more flights of steps, towers between them, some with a small domed roof.
const WORDS := ["गंगा माता की जय", "नाव यहाँ मिलती है", "स्वागतम्", "घाट साफ़ रखें", "शुभ यात्रा", "ॐ"]
var bays := 0
func _shore(S: StaticBody3D, wy: float, g: RandomNumberGenerator) -> void:
	var P := World.P; var b := MeshBuilder.new(); bays = 0; const B := 16.0
	for s: float in [-1.0, 1.0]:
		for k in 6:
			var x := s * (W + 1.6 + B / 2 + k * (B + 1.6)); var ze := INF; var yt := 0.0
			for i in 72:      # the edge of the bank at this place, from the water backwards
				var z := 20.0 - i * 0.5; var q := at(x, 0, z); if absf(q.x) > P.R - 20 or absf(q.z) > P.R - 20: break
				if P.height(q.x, q.z) > wy + minf(D, 5.0) * 0.55: var u := at(x, 0, z - 4.0); yt = P.height(u.x, u.z) - n.position.y; ze = z - 1.0; break
			if ze == INF or yt + D < 2.4: continue
			var bad := false; for u in [-6.0, 0.0, 6.0]: var q := at(x + u, 0, ze); bad = bad or Plot.house(P, Vector2(q.x, q.z), 1.0) or P.on_road(q, 0.5)
			if bad: continue
			bays += 1; var c: Color = [Color(0.80, 0.66, 0.50), Color(0.78, 0.58, 0.46), Color(0.84, 0.72, 0.52), Color(0.74, 0.64, 0.54)][(k + (2 if s > 0 else 0)) % 4]; var y := yt + 0.08; var z := ze; var N := ceili((y + D + 1.6) / RISE); var x0 := x - B / 2 - 0.85; var x1 := x + B / 2 + 0.85
			b.box("paving", Vector3(x, yt - 1.2, ze - 2.5), Vector3(B, 2.55, 5.0), Color(0.80, 0.72, 0.62), "fblrt"); Tales.solid(S, Vector3(x, yt - 1.2, ze - 2.5), Vector3(B, 2.55, 5.0)); var ya := y; var za := z
			for i in N:
				y -= RISE; var dc := c.lightened(0.05 * (i % 3 - 1)) if y > -D + 0.15 else Color(0.34, 0.36, 0.26); b.quad("sandstone", Vector3(x0, y, z), Vector3(x1, y, z), Vector3(x1, y + RISE, z), Vector3(x0, y + RISE, z), dc * 0.82)
				var run := 2.2 if i == N / 2 else RUN; b.quad("sandstone", Vector3(x0, y, z + run), Vector3(x1, y, z + run), Vector3(x1, y, z), Vector3(x0, y, z), dc)
				if run > 1.0: _ramp(S, Vector3(x, ya, za), Vector3(x, y, z), B); Tales.solid(S, Vector3(x, y - 0.5, z + run / 2), Vector3(B, 1.0, run + 0.1)); ya = y; za = z + run
				z += run
			_ramp(S, Vector3(x, ya, za), Vector3(x, y, z), B)
			# the tower on its far side, with words on the wall that looks at the river
			var tx := x + s * (B / 2 + 0.8); var h := yt + 1.1; var zl := ze + minf(5.0, (z - ze) * 0.45)
			b.box("sandstone", Vector3(tx, (h - D - 1.6) / 2, zl - 1.5), Vector3(3.6, h + D + 1.6, zl - ze + 5.0), c * 0.92, "fblrt"); Tales.solid(S, Vector3(tx, (h - D - 1.6) / 2, zl - 1.5), Vector3(3.6, h + D + 1.6, zl - ze + 5.0)); var zf := zl - 1.5 + (zl - ze + 5.0) / 2
			b.box("sandstone", Vector3(tx, h + 0.08, zl - 1.5), Vector3(4.0, 0.16, zl - ze + 5.4), c * 0.75, "fblrtd"); b.quad("plaster", Vector3(tx - 1.6, h - 2.5, zf + 0.02), Vector3(tx + 1.6, h - 2.5, zf + 0.02), Vector3(tx + 1.6, h - 0.5, zf + 0.02), Vector3(tx - 1.6, h - 0.5, zf + 0.02), [Color(0.92, 0.72, 0.28), Color(0.90, 0.88, 0.82), Color(0.84, 0.42, 0.34)][k % 3])
			n.add_child(_word(WORDS[(k + (3 if s > 0 else 0)) % WORDS.size()], Vector3(tx, h - 1.5, zf + 0.05), [Color(0.55, 0.06, 0.05), Color(0.10, 0.22, 0.50), Color(1, 0.94, 0.80)][k % 3]))
			if k % 2 == 0:      # four posts and a dome
				var m := Vector3(tx, h + 0.16, zf - 2.2); for a in [-1.3, 1.3]: for e in [-1.3, 1.3]: b.lathe("sandstone", m + Vector3(a, 0, e), [Vector2(0.17, 0), Vector2(0.12, 0.2), Vector2(0.12, 2.1), Vector2(0.20, 2.35)], 8, c)
				b.box("sandstone", m + Vector3(0, 2.45, 0), Vector3(3.3, 0.2, 3.3), c * 0.8, "fblrtd"); b.lathe("sandstone", m + Vector3(0, 2.55, 0), [Vector2(1.45, 0), Vector2(1.50, 0.35), Vector2(1.30, 0.9), Vector2(0.80, 1.4), Vector2(0.16, 1.7), Vector2(0.10, 2.0), Vector2(0, 2.3)], 14, [Color(0.86, 0.50, 0.34), Color(0.92, 0.84, 0.66), Color(0.80, 0.40, 0.32)][k / 2 % 3])
			for i in 3: if g.randf() < 0.7: var dx := g.randf_range(-6, 6); var st := g.randi_range(3, maxi(4, N / 2 - 2)); b.xf = Transform3D(Basis(Vector3.RIGHT, 0.55), Vector3(x + dx, yt + 0.08 - st * RISE - 0.06, ze + st * RUN)); b.quad("cloth", Vector3(-0.5, 0, 1.6), Vector3(0.5, 0, 1.6), Vector3(0.5, 0, 0), Vector3(-0.5, 0, 0), Color.from_hsv(g.randf(), 0.7, 0.75)); b.xf = Transform3D()
	if bays > 0: Tales.mesh(n, b, 900)
func _word(t: String, p: Vector3, c: Color) -> Label3D:
	var l := Label3D.new(); l.text = t; l.font = Style.font(false, 800); l.font_size = 96; l.pixel_size = 0.0045; l.width = 680; l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.modulate = c; l.outline_size = 0; l.position = p; l.shaded = true; l.visibility_range_end = 140.0; l.double_sided = false; return l
static func _ramp(S: StaticBody3D, a: Vector3, b: Vector3, w: float) -> void:
	var d := b - a; var L := d.length(); if L < 0.05: return
	var bas := Basis.looking_at(-d.normalized(), Vector3.UP); Tales.solid(S, (a + b) / 2 - bas.y * 0.25, Vector3(w, 0.5, L + 0.05), bas)
func _place_things(b: MeshBuilder, g: RandomNumberGenerator) -> void:
	# round platforms with umbrellas of palm leaf and cloth
	for i in 7:
		var up := i < 3; var x := -W + 3.0 + (i % 4) * 6.0 + g.randf_range(-0.8, 0.8); var p := Vector3(x, 0.05 if up else low.y, -2.0 if up else low.z - 0.5); if x > W - 6: continue
		var c: Color = [Color(0.86, 0.42, 0.08), Color(0.82, 0.68, 0.40), Color(0.72, 0.12, 0.10), Color(0.20, 0.40, 0.55), Color(0.90, 0.72, 0.18)][i % 5]; var tilt := g.randf_range(-0.12, 0.12); b.xf = Transform3D(Basis(Vector3.BACK, tilt), p)
		b.lathe("wood", Vector3.ZERO, [Vector2(0.03, 0), Vector2(0.03, 2.45)], 6, Color(0.55, 0.40, 0.20)); b.lathe("cloth", Vector3(0, 2.0, 0), [Vector2(1.35, 0.0), Vector2(0.75, 0.32), Vector2(0.0, 0.50)], 12, c, c.lightened(0.25), 1); b.lathe("cloth", Vector3(0, 1.98, 0), [Vector2(0.0, 0.46), Vector2(0.75, 0.29), Vector2(1.35, -0.02)], 12, c * 0.6); b.xf = Transform3D()
		b.box("wood", p + Vector3(0.2, 0.22, 0.2), Vector3(1.7, 0.12, 1.3), Color(0.48, 0.32, 0.17), "fblrtd"); for s in [-0.7, 0.9]: b.box("wood", p + Vector3(s + 0.1, 0.1, 0.2), Vector3(0.1, 0.2, 1.1), Color(0.36, 0.24, 0.13), "fblr")
	# a small shrine with a pointed tower at the top of the steps
	var s := Vector3(-W + 4.0, 0.05, -6.0); b.xf.origin = s; b.box("sandstone", Vector3(0, 0.3, 0), Vector3(3.6, 0.6, 3.4), Color(0.74, 0.52, 0.38), "fblrt"); b.box("sandstone", Vector3(0, 1.7, -0.1), Vector3(2.5, 2.2, 2.4), Color(0.80, 0.44, 0.28), "fblrt", true); b.box("flat", Vector3(0, 1.45, 1.12), Vector3(1.0, 1.7, 0.04), Color(0.08, 0.04, 0.03), "f"); b.box("interior", Vector3(0, 1.0, 1.15), Vector3(0.26, 0.30, 0.02), Color(1.0, 0.6, 0.2), "f")
	for i in 6: var w := 2.3 * (1.0 - i * 0.145); b.box("sandstone", Vector3(0, 3.0 + i * 0.52, -0.1), Vector3(w, 0.54, w), Color(0.82, 0.46, 0.30).lightened(0.04 * (i % 2)), "fblrt")
	b.lathe("gold", Vector3(0, 6.1, -0.1), [Vector2(0.0, 0), Vector2(0.18, 0.1), Vector2(0.10, 0.25), Vector2(0.14, 0.4), Vector2(0.0, 0.8)], 10, Color.WHITE); b.box("cloth", Vector3(0.35, 6.9, -0.1), Vector3(0.7, 0.35, 0.02), Color(0.92, 0.40, 0.05), "fb"); b.lathe("wood", Vector3(0, 6.1, -0.1), [Vector2(0.02, 0), Vector2(0.02, 1.05)], 5, Color(0.4, 0.3, 0.2)); b.xf = Transform3D()
	Tales.solid(Tales.body(n), s + Vector3(0, 1.5, -0.1), Vector3(3.6, 3.0, 3.4))
	# the tap: a pillar with a brass tap and a wet basin
	b.box("concrete", Vector3(-W + 1.2, 0.6, -4.2), Vector3(0.5, 1.2, 0.4), Color(0.62, 0.72, 0.74), "fblrt"); b.box("metal", Vector3(-W + 1.2, 0.85, -3.94), Vector3(0.05, 0.05, 0.16), Color(0.85, 0.65, 0.25), "fblrtd"); b.box("concrete", Vector3(-W + 1.2, 0.14, -3.6), Vector3(1.0, 0.18, 0.9), Color(0.50, 0.56, 0.56), "fblrt"); b.quad("tap", Vector3(-W + 1.18, 0.24, -3.87), Vector3(-W + 1.23, 0.24, -3.87), Vector3(-W + 1.22, 0.84, -3.87), Vector3(-W + 1.19, 0.84, -3.87), Color(0.8, 0.9, 1.0))
	# clothes drying on the stones, marigolds, brass pots
	for i in 9: var x := g.randf_range(-W + 1, W - 6); var k := g.randi_range(4, 12); b.xf = Transform3D(Basis(Vector3.RIGHT, 0.55), Vector3(x, 0.05 - k * RISE - 0.06, 0.4 + k * RUN)); b.quad("cloth", Vector3(-0.5, 0, 1.6), Vector3(0.5, 0, 1.6), Vector3(0.5, 0, 0), Vector3(-0.5, 0, 0), Color.from_hsv(g.randf(), 0.7, 0.75)); b.xf = Transform3D()
	for i in 5: var p := Vector3(-W + 3 + i * 4.4, low.y, low.z + 0.9); b.lathe("gold", p, [Vector2(0.0, 0), Vector2(0.13, 0.03), Vector2(0.16, 0.14), Vector2(0.08, 0.22), Vector2(0.12, 0.28)], 12, Color.WHITE); for k in 6: b.lathe("cloth", p + Vector3(0.3 + 0.1 * cos(k * 1.05), 0.02, 0.1 * sin(k * 1.05)), [Vector2(0, 0), Vector2(0.05, 0.02), Vector2(0, 0.05)], 6, Color(0.96, 0.52, 0.04))
func _people(g: RandomNumberGenerator) -> void:
	var P: Player = main.player; var saffron := {"bottom": Color(0.90, 0.38, 0.05), "top": Color(0.95, 0.46, 0.08), "accent": Color(0.70, 0.10, 0.05)}
	for i in 5: var w := Tales.who(n, P, Vector3(-W + 3.4 + i * 3.9, low.y, low.z + 0.75), 0.0, "man_veshti", "aarti", saffron); priests.append(w); folk.append(w)
	var wet := low.z + 1.45 + 1.1; var yw := -D - 0.62
	for i in 7:      # bathers: up to the waist in the water, hands together towards the sun
		var x := -W + 2.6 + i * 3.1 + g.randf_range(-0.6, 0.6); var L: String = ["man_lungi", "woman_salwar", "man_veshti", "woman_sari", "man_lungi", "man_tee", "woman_kurta"][i]; var k := int((low.y - yw) / RISE); var w := Tales.who(n, P, Vector3(x, low.y - k * RISE, low.z + 1.45 + k * RUN + RUN * 0.5), g.randf_range(-0.4, 0.4), L, ["pray", "splash", "pray", "pray", "splash", "wipe", "greet"][i]); folk.append(w)
	folk.append(Tales.who(n, P, Vector3(-W + 1.8, low.y, low.z + 1.1), 0.5, "woman_sari", "washcloth", {"bottom": Color(0.20, 0.45, 0.30)})); folk.append(Tales.who(n, P, Vector3(1.5, 0.05, -2.2), 0.2, "man_veshti", "", saffron, 1.0)); folk[-1].drop = 0.50; folk[-1].rig.cross = 1.0
	folk.append(Tales.who(n, P, Vector3(-5.2, 0.05, -2.0), -0.2, "man_veshti", "read", {"bottom": Color(0.95, 0.90, 0.80)}, 1.0)); folk[-1].drop = 0.50; folk[-1].rig.cross = 1.0; folk.append(Tales.who(n, P, Vector3(5.5, 0.05, -1.0), 0.0, "woman_tee", "film")); folk.append(Tales.who(n, P, Vector3(-9.0, 0.05, -1.0), 0.3, "man_formal", "fold"))
	for w in folk: w.rig.until(75)
	_glow = OmniLight3D.new(); _glow.light_color = Color(1.0, 0.62, 0.25); _glow.omni_range = 9.0; _glow.light_energy = 1.3; _glow.position = Vector3(-4.0, low.y + 1.6, low.z + 1.6); _glow.distance_fade_enabled = true; _glow.distance_fade_begin = 50; n.add_child(_glow)
func _float(g: RandomNumberGenerator) -> void:
	var b := MeshBuilder.new(); b.lathe("flat", Vector3.ZERO, [Vector2(0.0, -0.02), Vector2(0.13, 0.0), Vector2(0.16, 0.05), Vector2(0.10, 0.035), Vector2(0.0, 0.035)], 9, Color(0.24, 0.36, 0.12)); for k in 5: b.lathe("cloth", Vector3(0.09 * cos(k * 1.26), 0.04, 0.09 * sin(k * 1.26)), [Vector2(0, 0), Vector2(0.04, 0.02), Vector2(0, 0.045)], 5, Color(0.96, 0.50, 0.04)); b.lathe("bulb", Vector3(0, 0.05, 0), [Vector2(0.0, 0.0), Vector2(0.022, 0.03), Vector2(0.0, 0.10)], 6, Color(1.0, 0.72, 0.30))
	_lamps = MultiMeshInstance3D.new(); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = b.commit(); mm.instance_count = 60; _lamps.multimesh = mm; _lamps.visibility_range_end = 160; _lamps.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _lamps.custom_aabb = AABB(Vector3(-60, -D - 2, 0), Vector3(120, 6, 90)); n.add_child(_lamps)
	for i in 60: _lp.append(Vector3(g.randf_range(-26, 26), 0, end_z + 0.5 + pow(g.randf(), 1.6) * 34.0))
	for i in 9:      # rowing boats: some tied up, some on the river with people
		var m := MeshInstance3D.new(); m.mesh = _boat([Color(0.16, 0.42, 0.55), Color(0.80, 0.26, 0.12), Color(0.90, 0.76, 0.30), Color(0.25, 0.50, 0.28)][i % 4]); m.visibility_range_end = 420; var tied := i < 5; m.position = Vector3(-W - 3.0 - i * 2.4 if tied and i > 2 else (-W + 3.5 + i * 7.0 if tied else g.randf_range(-30, 30)), -D, end_z + (3.4 if tied else 12.0 + i * 5.0)); m.rotation.y = g.randf_range(-0.2, 0.2) if tied else PI / 2 + g.randf_range(-0.4, 0.4); m.set_meta("tied", tied); n.add_child(m); _boats.append(m)
		if i in [1, 5, 6]: var c := Tales.col("man_lungi", i * 3); var r := CharacterRig.make("man_lungi", c); r.position = Vector3(0, 0.02, -1.1); r.sit = 1.0; r.act = "haul"; m.add_child(r); r.animate(0.4); r.animate(0.4); r.until(70); if i != 1: for k in 2: var v := CharacterRig.make(["woman_salwar", "man_tee"][k], Tales.col(["woman_salwar", "man_tee"][k], i + k)); v.position = Vector3(0, 0.02, 0.4 + k * 1.1); v.rotation.y = PI * k; v.sit = 1.0; m.add_child(v); v.animate(0.4); v.until(70)
	_mist = Tales.smoke(n, Vector3(0, -D + 0.8, end_z + 14.0), Color(1.0, 0.86, 0.72, 0.10), 9.0, 16, 0.12); _mist.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; _mist.emission_box_extents = Vector3(30, 0.4, 12); _mist.lifetime = 9.0; _mist.gravity = Vector3(0.05, 0, 0); _mist.visibility_range_end = 220
static func _boat(c: Color) -> Mesh:
	var b := MeshBuilder.new(); var sec := []; var L := 3.0
	for i in 9: var u := i / 4.0 - 1.0; var w := 0.72 * sqrt(maxf(0.0, 1.0 - pow(absf(u), 2.6))) + 0.03; sec.append([u * L, w, 0.42 + 0.34 * u * u, -0.16 + 0.22 * pow(absf(u), 3.0)])
	for i in 8:
		var p: Array = sec[i]; var q: Array = sec[i + 1]
		for s in [-1.0, 1.0]:
			var v := [Vector3(s * p[1] * 0.6, p[3], p[0]), Vector3(s * q[1] * 0.6, q[3], q[0]), Vector3(s * q[1], q[2], q[0]), Vector3(s * p[1], p[2], p[0])]; if s > 0: b.quad("wood", v[1], v[0], v[3], v[2], c); b.quad("wood", v[0], v[1], v[2], v[3], Color(0.42, 0.28, 0.16))
			else: b.quad("wood", v[0], v[1], v[2], v[3], c); b.quad("wood", v[1], v[0], v[3], v[2], Color(0.42, 0.28, 0.16))
		b.quad("wood", Vector3(-p[1] * 0.8, p[3] + 0.12, p[0]), Vector3(-q[1] * 0.8, q[3] + 0.12, q[0]), Vector3(q[1] * 0.8, q[3] + 0.12, q[0]), Vector3(p[1] * 0.8, p[3] + 0.12, p[0]), Color(0.45, 0.31, 0.18))
	for z in [-1.4, 0.2, 1.3]: b.box("wood", Vector3(0, 0.34, z), Vector3(1.25, 0.05, 0.26), Color(0.55, 0.38, 0.20), "fblrtd")
	for s in [-1.0, 1.0]: b.xf = Transform3D(Basis(Vector3.BACK, s * 1.15), Vector3(s * 1.15, 0.30, -0.6)); b.box("wood", Vector3.ZERO, Vector3(0.05, 2.4, 0.05), Color(0.60, 0.45, 0.25), "fblr"); b.xf = Transform3D()
	return b.commit()
# --- what one can do ----------------------------------------------------------------------------------------------
func _lamp() -> void:
	if not main.life.pay(10, "Leaf lamp"): return
	stats.lamps += 1; GameState.count("lamp"); var p: Vector3 = n.global_transform.affine_inverse() * main.player.global_position; _lp[stats.lamps % _lp.size()] = Vector3(p.x, 0, end_z - 3.6); main.player.play_act("pray", 2.6); Sfx.play("temple_bell", -14); Deeds.add(1); GameState.toast.emit("Your lamp floats away", "Follow it with your eyes as long as you can.")
func _pray() -> void: main.player.play_act("pray", 4.0); Sfx.play("temple_bell", -10); GameState.energy = minf(1.0, GameState.energy + 0.03); GameState.toast.emit("A quiet moment", "The river goes by. Somewhere a bell rings.")
func _wash() -> void:
	main.player.play_act("splash", 3.0); Sfx.play("splash", -12, 1.4); main.body.wash(); if dirty > 0: stats.washed += 1; GameState.toast.emit("Clean again", "The tap water is cold, but it is clean.")
	else: GameState.toast.emit("Cold and clean", "")
	dirty = -1.0
func tick() -> bool: return false
func _process(dt: float) -> void:
	if n == null or main.state != main.PLAY: return
	_t += dt; var P: Player = main.player; var d := P.global_position.distance_to(n.global_position); var near := d < 170.0; n.visible = d < 750.0; _river(dt, P); if not near: return
	_slow -= dt; if _slow <= 0:
		_slow = 0.5; var h := GameState.hour; var dawn := h > 5.2 and h < 8.0; var dusk := h > 0.4 and h < 3.5; _mist.emitting = dawn; _glow.visible = World.night > 0.15 or dusk
		for i in folk.size(): var w := folk[i]; w.visible = d < 95 and (not DayNight.dark() or dusk or dawn) and (dawn or dusk or i % 2 == 0); w.set_process(w.visible)
		for w in priests: w.act = "aarti" if dawn or dusk else "fold"; _torch(w, dawn or dusk)
	for i in _boats.size(): var b := _boats[i]; b.position.y = -D + 0.02 + 0.03 * sin(_t * 1.1 + i); b.rotation.z = 0.03 * sin(_t * 0.9 + i * 2.0); if not b.get_meta("tied"): b.position += b.basis.z * 0.35 * dt; if absf(b.position.x) > 42.0: b.rotation.y += PI; b.position.x = signf(b.position.x) * 41.5
	if Engine.get_process_frames() % 2 == 0: for i in _lp.size(): var q: Vector3 = _lp[i]; if Engine.get_process_frames() % 2 == 0: q.x = q.x + 0.24 * dt if q.x < 30.0 else -30.0; q.z = q.z + 0.10 * dt if q.z < end_z + 34.0 else end_z + 0.5; _lp[i] = q; _lamps.multimesh.set_instance_transform(i, Transform3D(Basis(Vector3.UP, i), Vector3(q.x, -D + 0.02 + 0.015 * sin(_t * 1.7 + i), q.z)))
func _torch(w: Interior.Person, on_: bool) -> void:
	var f: Node3D = w.get_meta("torch") if w.has_meta("torch") else null
	if f == null:
		if not on_: return
		var b := MeshBuilder.new(); b.lathe("gold", Vector3(0, -0.05, 0), [Vector2(0.02, -0.14), Vector2(0.03, 0.0), Vector2(0.14, 0.05), Vector2(0.15, 0.08)], 12, Color.WHITE); for k in 7: b.lathe("bulb", Vector3(0.10 * cos(k * 0.9), 0.05, 0.10 * sin(k * 0.9)), [Vector2(0, 0), Vector2(0.018, 0.03), Vector2(0, 0.11)], 5, Color(1.0, 0.65, 0.22))
		var m := MeshInstance3D.new(); m.mesh = b.commit(); var a := BoneAttachment3D.new(); a.bone_name = "hand_R"; w.rig.skel.add_child(a); a.add_child(m); m.position = w.rig._dir["fR"] * 0.09; m.visibility_range_end = 60; w.set_meta("torch", a); f = a
	f.visible = on_
# --- dirty water, and flying into it --------------------------------------------------------------------------------
func _river(dt: float, P: Player) -> void:
	if _gone > 0: _gone -= dt; if _gone <= 0 and is_instance_valid(scooter): scooter.show(); scooter.global_transform = scooter.home; scooter.speed = 0.0; scooter.tipped = 0.0; scooter.push = Vector3.ZERO; scooter.reset_physics_interpolation()
	var v := P.vehicle
	if v and v.size.x < 1.0 and not v is Boat and not v is Horse:
		var q := n.global_transform.affine_inverse() * v.global_position; if q.z > low.z + 5.5 and q.z < low.z + 40 and absf(q.x - (W - 2.0)) < 6.0 and _air == Vector3.INF and v.speed > 3.0: _air = v.global_position
		if Sea.wade(v.global_position) > 0.25 and v.speed > 1.0 or _air != Vector3.INF and v.global_position.y < Sea.height(v.global_position) + 0.1: _splash(P, v)
	elif v == null: _air = Vector3.INF
	if main.life.room or P.riding: return
	var wet := P.vehicle == null and Sea.wade(P.global_position) > 0.9; _swam = _swam + dt if wet else maxf(0.0, _swam - dt * 0.2)
	if wet and _swam > 2.5 and stats.dips == 0: stats.dips = 1
	if wet and _swam > 2.5: dirty = 100.0; Body.book().dirt = maxf(float(Body.book().get("dirt", 0.0)), 0.55)
	elif dirty > 0 and not wet:
		if float(Body.book().get("dirt", 1.0)) < 0.05: dirty = -1.0; stats.washed += 1; return
		if dirty >= 99.9: main.player.body._seen = ""; Tales.toast("This water is dirty. Wash at once!", "The tap stands at the top of the steps, on the left."); main.way = PackedVector3Array([P.global_position, at(-W + 1.2, 0.2, -3.0)])
		dirty -= dt; _said -= dt; if dirty < 40.0 and _said <= 0: _said = 15.0; GameState.toast.emit("Your skin itches", "Wash at a tap or take a bath. %d seconds." % dirty)
		if dirty <= 0: stats.sick += 1; dirty = -1.0; P._hurt = 0.0; P.damage(22.0); GameState.energy = maxf(0.1, GameState.energy - 0.25); GameState.toast.emit("You feel sick", "River water in the ears and the stomach. Drink tea, rest, and wash next time.")
func _splash(P: Player, v: Vehicle) -> void:
	flew = Vector2(v.global_position.x - _air.x, v.global_position.z - _air.z).length() if _air != Vector3.INF else 0.0; _air = Vector3.INF; var f := Vector3(sin(v.rotation.y), 0, cos(v.rotation.y)); var p := v.global_position + f * 2.5; p.y = Sea.height(p) - 0.7; P.leave_vehicle(); v.speed = 0.0; v.hide(); v.global_position = at(0, -30, -20); _gone = 4.0; if v != scooter: v.home = Transform3D(Basis(Vector3.UP, n.rotation.y), at(W - 5.0, 0.15, -5.0)); scooter.show()
	if v != scooter: get_tree().create_timer(3.0, false).timeout.connect(func(): if is_instance_valid(v): v.show(); v.global_transform = v.home; v.reset_physics_interpolation())
	P.teleport(p, atan2(f.x, f.z)); P.velocity = f * 3.0 + Vector3.DOWN * 3.0; stats.jumps += 1; GameState.count("riverjump"); Sfx.play("splash", 0, 0.7); Sfx.play("cheer", -8); var fx := WaterFx.drops(90, 0.9); fx.one_shot = true; fx.emitting = false; add_child(fx); fx.global_position = p + Vector3.UP * 0.8; fx.emitting = true; get_tree().create_timer(3.0, false).timeout.connect(fx.queue_free)
	if flew > 1.0: var best: float = float(GameState.more.get("riverjump", 0.0)); if flew > best: GameState.more["riverjump"] = snappedf(flew, 0.1)
	Tales.toast("Into the river!", "%.1f metres through the air. The boatmen clap." % flew if flew > 1.0 else "The scooter gurgles. Boys pull it out for you."); for w in folk: if w.visible: w.act = "clap"
func begin(_s: Dictionary) -> void: _mark = stats.lamps
var _mark := 0
func step(s: Dictionary, _dt: float) -> int:
	match String(s.scene):
		"river_lamp": return 1 if stats.lamps > _mark or n == null else 0
		"river_wash": return 1 if n == null or stats.washed > 0 and dirty < 0 else 0
	return 1
func stop() -> void: pass
