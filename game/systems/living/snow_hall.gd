class_name SnowHall extends FunFair
## A hall full of snow in a hot city: a run for the sled, an igloo to sit in, a snowman, falling flakes and people who see snow for the first time.
const SNOW := {"ta": "பனி உலகம்", "ml": "മഞ്ഞു ലോകം", "kn": "ಹಿಮ ಲೋಕ", "te": "మంచు లోకం", "hi": "बर्फ़ की दुनिया"}
const HILL := 4.6
const Z0 := -7.3                       # the run begins
const Z1 := 2.6                        # and ends
const RUN := 4.4
const WHITE := Color(0.93, 0.96, 1.0)
var paid := -1
var bar: StaticBody3D
var flakes := CPUParticles3D.new()
var sled := Node3D.new()
var sliding := -1.0
var lane := 0.0
var runs := 0
var _inside := false
static func place(f: Fair) -> void:
	if World.P == null or World.P.head.kind != "city" or Snow.here() or World.P.id == "chennai_airport": return
	var dice := f._r.state; f._r.seed = hash(World.P.id) + 5501; var at := Vector3.INF; for q in [[80.0, 1000.0, 0.09, false], [80.0, 2200.0, 0.12, true]]: if at == Vector3.INF: at = f.free_land(13.0, q[0], q[1], q[2], q[3])
	if at != Vector3.INF: var t := Fair.Site.new(); t.kind = "snowhall"; t.r = 13.0; t.fair = f; t.name_ = "Snow hall"; t.position = at; t.process_mode = Node.PROCESS_MODE_PAUSABLE; f.add_child(t); f.sites.append(t); f._level(t); StandEat._face(t); var n := SnowHall.new(); n.main = f.main; n.s = t; t.add_child(n); n._build()
	f._r.state = dice
static func at(m: Node) -> SnowHall:
	var t: Fair.Site = m.fair.site("snowhall"); if t == null: return null
	for c in t.get_children(): if c is SnowHall: return c
	return null
func inside(p: Vector3) -> bool: var q := to_local(p); return absf(q.x) < 9.0 and q.z > -9.5 and q.z < 7.0 and q.y > y - 1.0 and q.y < y + 9.0
func _build() -> void:
	wheel.free(); ring.free(); ship.free(); y = -INF; var low := INF
	for x in [-9.0, -4.5, 0.0, 4.5, 9.0]:
		for z in [-9.5, -5.0, 0.0, 5.0, 9.5]: y = maxf(y, _g(x, z)); low = minf(low, _g(x, z))
	y += 0.12; var b := MeshBuilder.new(); var out := Color(0.10, 0.30, 0.52); var ice := Color(0.62, 0.84, 0.96); var deep := y - low + 0.6
	b.box("concrete", Vector3(0, y - deep / 2, -1.25), Vector3(18.6, deep, 17.1), Color(0.60, 0.62, 0.66), "fblr"); b.box("plaster", Vector3(0, y - 0.05, -1.25), Vector3(18.0, 0.1, 16.5), WHITE, "t"); _solid(Vector3(0, y - 0.5, -1.25), Vector3(18.6, 1.0, 17.1), 1)
	_walls(b, out, ice); _run(b, ice); _igloo(b, ice)
	# the forecourt with a soft ramp down to the land
	var f0 := _g(-3.5, 11.0); b.quad("concrete", Vector3(-9.3, f0 - 0.05, 11.4), Vector3(9.3, f0 - 0.05, 11.4), Vector3(9.3, y + 0.01, 7.3), Vector3(-9.3, y + 0.01, 7.3), Color(0.66, 0.68, 0.72)); _slab([Vector3(-9.3, f0 - 0.05, 11.4), Vector3(9.3, f0 - 0.05, 11.4), Vector3(9.3, y, 7.3), Vector3(-9.3, y, 7.3)], -1.0)
	# snow lies in drifts along the walls, a snowman watches the run
	for q in [[-8.3, -3.0, 1.0], [-8.2, 3.5, 0.8], [0.6, 4.8, 0.6], [-1.0, -6.0, 0.9], [-5.2, 5.9, 0.6]]: b.xf = Transform3D(Basis.from_scale(Vector3.ONE * q[2] * 1.5), Vector3(q[0], y - 0.02, q[1])); Snow.heap(b)
	b.xf = Transform3D(Basis(Vector3.UP, 0.5), Vector3(-0.9, y, 0.8)); Snow.man(b, Color(0.82, 0.12, 0.14)); b.xf = Transform3D(); for q in [[-7.6, 0.4], [-3.4, -6.2], [-7.9, 6.0]]: _fir(b, Vector3(q[0], y, q[1]))
	_put(self, b, 260.0); _spots_(); _light_up(_bulb, self, 260.0)
	for p in [Vector3(-4.5, 6.2, -1.0), Vector3(4.5, 7.4, -3.5), Vector3(4.0, 5.6, 4.0)]: var l := OmniLight3D.new(); l.position = p + Vector3.UP * y; l.light_color = Color(0.72, 0.88, 1.0); l.light_energy = 2.2; l.omni_range = 12.0; l.shadow_enabled = false; l.distance_fade_enabled = true; l.distance_fade_begin = 45.0; l.distance_fade_length = 12.0; add_child(l)
	flakes.amount = 420; flakes.lifetime = 7.0; flakes.preprocess = 7.0; flakes.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; flakes.emission_box_extents = Vector3(8.6, 0.2, 7.8); flakes.direction = Vector3.DOWN; flakes.spread = 12.0; flakes.gravity = Vector3.ZERO; flakes.initial_velocity_min = 0.7; flakes.initial_velocity_max = 1.15; flakes.position = Vector3(0, y + 7.6, -1.25); flakes.local_coords = true
	var fm := QuadMesh.new(); fm.size = Vector2(0.045, 0.045); var mt := StandardMaterial3D.new(); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; mt.albedo_color = Color(0.95, 0.98, 1.0); fm.material = mt; flakes.mesh = fm; flakes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; flakes.emitting = false; flakes.visible = false; add_child(flakes)
	var sb := MeshBuilder.new(); sb.box("wood", Vector3(0, 0.17, 0), Vector3(0.52, 0.05, 1.15), Color(0.72, 0.18, 0.12), "fblrtd"); for x in [-0.22, 0.22]: sb.box("metal", Vector3(x, 0.07, 0.06), Vector3(0.04, 0.14, 1.25), Color(0.8, 0.82, 0.86), "fblrtd")
	_put(sled, sb, 60.0); add_child(sled); _rest()
func _slab(top: Array, down: float) -> void:
	var q := StaticBody3D.new(); q.collision_layer = 1; q.collision_mask = 0; var k := CollisionShape3D.new(); var cv := ConvexPolygonShape3D.new(); var L := PackedVector3Array(); for p in top: L.append(p); L.append(p + Vector3.UP * down)
	cv.points = L; k.shape = cv; q.add_child(k); add_child(q)
func _walls(b: MeshBuilder, out: Color, ice: Color) -> void:
	var H := 8.2; var W := [[Vector3(-9.15, 0, -1.25), Vector3(0.3, H, 16.5)], [Vector3(9.15, 0, -1.25), Vector3(0.3, H, 16.5)], [Vector3(0, 0, -9.65), Vector3(18.6, H, 0.3)], [Vector3(-7.4, 0, 7.15), Vector3(3.8, H, 0.3)], [Vector3(4.0, 0, 7.15), Vector3(10.6, H, 0.3)]]
	for w in W:
		var c: Vector3 = w[0] + Vector3.UP * (y + H / 2); b.box("metal", c, w[1], out, "fblrt"); _solid(c, w[1])
	b.box("metal", Vector3(-3.4, y + 5.6, 7.15), Vector3(4.2, 5.2, 0.3), out, "fbd"); _solid(Vector3(-3.4, y + 5.6, 7.15), Vector3(4.2, 5.2, 0.3)); _solid(Vector3(0, y + H + 0.2, -1.25), Vector3(18.6, 0.4, 17.1))
	# inside: an ice-blue skin, mountains painted round it
	for a in [[Vector3(-8.99, 0, 7.0), Vector3(-8.99, 0, -9.49)], [Vector3(-8.99, 0, -9.49), Vector3(8.99, 0, -9.49)], [Vector3(8.99, 0, -9.49), Vector3(8.99, 0, 7.0)]]:
		var p: Vector3 = a[0] + Vector3.UP * y; var q: Vector3 = a[1] + Vector3.UP * y; b.quad("flat", p, q, q + Vector3.UP * H, p + Vector3.UP * H, Color(0.36, 0.60, 0.86), Color(0.80, 0.90, 0.98)); var n := int(p.distance_to(q) / 2.6); var inw := (q - p).normalized().cross(Vector3.UP) * -0.015; if inw.dot(Vector3(0, 0, -1.25) - p) < 0.0: inw = -inw
		for i in n: var m := p.lerp(q, (i + 0.5) / n) + inw * (1 + i % 2); var d := (q - p).normalized() * (2.3 + (i * 7 % 5) * 0.22); var h := 2.6 + (i * 5 % 4) * 0.75; b.quad("flat", m - d, m + d, m + Vector3.UP * h, m + Vector3.UP * h, Color(0.46, 0.60, 0.76), Color(0.64, 0.76, 0.88)); b.quad("flat", m - d * 0.34 + Vector3.UP * h * 0.66 + inw * 0.4, m + d * 0.34 + Vector3.UP * h * 0.66 + inw * 0.4, m + Vector3.UP * h + inw * 0.4, m + Vector3.UP * h + inw * 0.4, WHITE)
	b.quad("flat", Vector3(-9, y + H, 7), Vector3(9, y + H, 7), Vector3(9, y + H, -9.5), Vector3(-9, y + H, -9.5), Color(0.24, 0.42, 0.66)); b.quad("flat", Vector3(-9, y + H - 0.02, -9.5), Vector3(9, y + H - 0.02, -9.5), Vector3(9, y + H - 0.02, 7), Vector3(-9, y + H - 0.02, 7), Color(0.66, 0.78, 0.92)); for i in 6: var z := 5.4 - i * 2.7; b.box("lampw", Vector3(-4.5, y + H - 0.08, z), Vector3(5.5, 0.06, 0.16), Color(0.85, 0.95, 1.0), "fblrd"); b.box("lampw", Vector3(4.5, y + H - 0.08, z), Vector3(5.5, 0.06, 0.16), Color(0.85, 0.95, 1.0), "fblrd")
	# outside: a white mountain line as the roof edge, icicles, the board
	for i in 9: var x := -8.0 + i * 2.0; var h := 1.1 + (i * 3 % 4) * 0.55; for sz in [7.32, -9.82]: b.quad("gloss", Vector3(x - 1.5, y + H, sz), Vector3(x + 1.5, y + H, sz), Vector3(x + 0.1, y + H + h, sz), Vector3(x - 0.1, y + H + h, sz), WHITE, ice); b.quad("gloss", Vector3(x + 1.5, y + H, sz - 0.02), Vector3(x - 1.5, y + H, sz - 0.02), Vector3(x - 0.1, y + H + h, sz - 0.02), Vector3(x + 0.1, y + H + h, sz - 0.02), WHITE, ice)
	b.box("gloss", Vector3(0, y + H, 7.36), Vector3(18.9, 0.34, 0.24), WHITE, "fblrtd"); for i in 44: var x := -9.2 + i * 0.43; b.lathe("gloss", Vector3(x, y + H - 0.16, 7.40), [Vector2(0.05, 0), Vector2(0.035, -0.18 - 0.07 * (i * 7 % 5)), Vector2(0, -0.34 - 0.11 * (i * 7 % 5))], 6, ice)
	b.box("signpaint", Vector3(3.9, y + 5.7, 7.40), Vector3(9.4, 2.4, 0.16), Color(0.03, 0.12, 0.30), "fblrtd"); _word(SNOW.get(StandEat.lang(), SNOW.hi), Vector3(3.9, y + 6.15, 7.50), 8.4, 1.2, Color(0.86, 0.96, 1.0), 220.0); _word("SNOW HALL  ·  −5 °C INSIDE", Vector3(3.9, y + 5.0, 7.50), 8.0, 0.50, Color(1.0, 0.86, 0.40), 180.0)
	for e in [4.55, 6.85]: bulbs(Vector3(-0.7, y + e, 7.52), Vector3(8.5, y + e, 7.52), 0.30, Color(0.55, 0.85, 1.0), 1)
	for x in [-5.45, -1.35]: b.box("gloss", Vector3(x, y + 1.5, 7.34), Vector3(0.34, 3.0, 0.5), WHITE, "fblrtd")
	b.box("gloss", Vector3(-3.4, y + 3.15, 7.34), Vector3(4.44, 0.34, 0.5), WHITE, "fblrtd")
	# the counter
	b.box("paint", Vector3(2.4, y + 0.40, 8.15), Vector3(2.6, 1.3, 0.7), Color(0.86, 0.93, 0.98), "fblrt"); b.box("gloss", Vector3(2.4, y + 1.08, 8.15), Vector3(2.8, 0.06, 0.85), out, "fblrtd"); _solid(Vector3(2.4, y + 0.5, 8.15), Vector3(2.6, 1.3, 0.7)); _word("TICKET ₹80  ·  SLED AS OFTEN AS YOU LIKE", Vector3(2.4, y + 0.62, 8.52), 2.4, 0.2, out, 40.0)
	for i in 5: b.xf = Transform3D(Basis(), Vector3(5.2 + i * 0.42, y + 1.05, 7.45)); b.lathe("cloth", Vector3.ZERO, [Vector2(0.17, -0.55), Vector2(0.19, -0.1), Vector2(0.15, 0.25), Vector2(0.06, 0.34), Vector2(0, 0.34)], 12, [Color(0.78, 0.14, 0.14), Color(0.94, 0.72, 0.10), Color(0.12, 0.44, 0.30), Color(0.34, 0.20, 0.55), Color(0.90, 0.44, 0.10)][i])
	b.xf = Transform3D(); b.box("metal", Vector3(6.05, y + 1.44, 7.45), Vector3(2.3, 0.04, 0.04), Color(0.7, 0.72, 0.76), "fblrtd")
## The run: a broad slope with a track between two banks of snow, a platform at the top and steps along the back wall.
func _run(b: MeshBuilder, ice: Color) -> void:
	var x0 := 2.2; var x1 := 8.4; var N := 14; var h := func(z: float) -> float: return y + _hill(z)
	for i in N:
		var za := lerpf(Z0, Z1, float(i) / N); var zb := lerpf(Z0, Z1, float(i + 1) / N); var ha: float = h.call(za); var hb: float = h.call(zb)
		b.quad("plaster", Vector3(x0, hb, zb), Vector3(x1, hb, zb), Vector3(x1, ha, za), Vector3(x0, ha, za), WHITE); b.quad("plaster", Vector3(x0, y, za), Vector3(x0, y, zb), Vector3(x0, hb, zb), Vector3(x0, ha, za), Color(0.78, 0.86, 0.94)); _slab([Vector3(x0, ha, za), Vector3(x1, ha, za), Vector3(x1, hb, zb), Vector3(x0, hb, zb)], -0.5)
		for x in [3.6, 7.0]: b.quad("gloss", Vector3(x, hb + 0.012, zb), Vector3(x + 0.10, hb + 0.012, zb), Vector3(x + 0.10, ha + 0.012, za), Vector3(x, ha + 0.012, za), ice)
		for x in [x0 + 0.15, x1 - 0.15]: b.xf = Transform3D(Basis.from_scale(Vector3(0.55, 0.8, 1.0)), Vector3(x, (ha + hb) / 2 - 0.05, (za + zb) / 2)); Snow.ball(b, Vector3(0, -0.3, 0), 0.42); b.xf = Transform3D()
	b.box("plaster", Vector3(5.3, y + HILL - 0.15, -8.4), Vector3(6.2, 0.3, 2.2), WHITE, "fblrt"); b.quad("plaster", Vector3(x0, y, -9.5), Vector3(x0, y, Z0), Vector3(x0, y + HILL, Z0), Vector3(x0, y + HILL, -9.5), Color(0.78, 0.86, 0.94)); _solid(Vector3(5.3, y + HILL / 2, -8.4), Vector3(6.2, HILL, 2.2), 1)
	# steps up to it
	var n := 24; for i in n: var t := float(i) / n; var xx := lerpf(-5.6, 2.2, t + 0.5 / n); var hh := HILL * (i + 1) / n; b.box("plaster", Vector3(xx, y + hh / 2, -8.7), Vector3(7.8 / n + 0.005, hh, 1.5), WHITE.darkened(0.02 + 0.03 * (i % 2)), "fblrt")
	_slab([Vector3(-5.75, y, -9.45), Vector3(-5.75, y, -7.95), Vector3(2.2, y + HILL, -7.95), Vector3(2.2, y + HILL, -9.45)], -0.35)
	for i in 9: var t := i / 8.0; var p := Vector3(lerpf(-5.5, 2.1, t), y + HILL * t, -7.9); b.box("wood", p + Vector3.UP * 0.5, Vector3(0.07, 1.0, 0.07), Color(0.44, 0.28, 0.16), "fblrt")
	_rail(b, Vector3(-5.5, y + 0.95, -7.9), Vector3(2.1, y + HILL + 0.95, -7.9))
	_solid(Vector3(8.7, y + 3.0, -2.3), Vector3(0.5, 6.0, 10.0))
func _rail(b: MeshBuilder, a: Vector3, c: Vector3) -> void:
	var d := c - a; b.xf = Transform3D(Basis(Vector3.BACK, atan2(d.y, d.x)), (a + c) / 2); b.box("wood", Vector3.ZERO, Vector3(d.length(), 0.08, 0.09), Color(0.44, 0.28, 0.16), "fblrtd"); b.xf = Transform3D()
static func _hill(z: float) -> float: var t := clampf((z - Z0) / (Z1 - Z0), 0.0, 1.0); return HILL * (1.0 - t) * (1.0 - t * 0.55) if t < 1.0 else 0.0
func _igloo(b: MeshBuilder, ice: Color) -> void:
	var c := Vector3(-5.9, y, -3.4); var r := 1.75; var q := StaticBody3D.new(); q.collision_layer = 16; q.collision_mask = 0; add_child(q)
	for k in 6:
		var a0 := PI / 2 * k / 6.0; var a1 := PI / 2 * (k + 1) / 6.0; var n := 18 - k * 2
		for i in n:
			var u := TAU * (i + 0.5 * (k % 2)) / n; var w := TAU * (i + 1 + 0.5 * (k % 2)) / n; if k < 3 and absf(wrapf((u + w) / 2 - PI / 2, -PI, PI)) < 0.42: continue
			var P := func(v: float, e: float, rr: float) -> Vector3: return c + Vector3(cos(v) * cos(e), sin(e), sin(v) * cos(e)) * rr
			var g := 0.012; var col := WHITE.lerp(ice, 0.10 + 0.22 * ((i * 5 + k * 3) % 4) / 3.0); b.quad("plaster", P.call(w - g, a0 + g, r), P.call(u + g, a0 + g, r), P.call(u + g, a1 - g, r), P.call(w - g, a1 - g, r), col); b.quad("plaster", P.call(u, a0, r - 0.2), P.call(w, a0, r - 0.2), P.call(w, a1, r - 0.2), P.call(u, a1, r - 0.2), ice.lerp(WHITE, 0.5))
			b.quad("plaster", P.call(w, a0, r - 0.01), P.call(u, a0, r - 0.01), P.call(u, a1, r - 0.01), P.call(w, a1, r - 0.01), ice.darkened(0.2))

	for i in 10:
		var u := TAU * i / 10.0; if absf(wrapf(u - PI / 2, -PI, PI)) < 0.5: continue
		var k := CollisionShape3D.new(); var x := BoxShape3D.new(); x.size = Vector3(1.0, 1.7, 0.2); k.shape = x; k.transform = Transform3D(Basis(Vector3.UP, PI / 2 - u), c + Vector3(cos(u) * (r - 0.1), 0.8, sin(u) * (r - 0.1))); q.add_child(k)
	for sx in [-0.72, 0.72]: b.box("plaster", c + Vector3(sx, 0.62, r + 0.05), Vector3(0.26, 1.26, 0.9), WHITE, "fblrt")
	b.box("plaster", c + Vector3(0, 1.36, r + 0.05), Vector3(1.7, 0.24, 0.9), WHITE, "fblrtd"); b.box("cloth", c + Vector3(0, 0.22, -0.85), Vector3(1.5, 0.42, 0.6), Color(0.56, 0.40, 0.26), "fblrt"); _solid(c + Vector3(0, 0.2, -0.85), Vector3(1.5, 0.42, 0.6))
func _fir(b: MeshBuilder, p: Vector3) -> void:
	b.lathe("wood", p, [Vector2(0.10, 0), Vector2(0.07, 0.6), Vector2(0, 0.6)], 8, Color(0.30, 0.20, 0.12)); for i in 4: var r := 0.95 - i * 0.2; var h := 0.45 + i * 0.52; b.lathe("plaster", p + Vector3.UP * h, [Vector2(r, 0), Vector2(r * 0.45, 0.45), Vector2(0.03, 0.85), Vector2(0, 0.85)], 11, Color(0.10, 0.28, 0.18)); b.lathe("plaster", p + Vector3.UP * (h + 0.10), [Vector2(r * 0.86, 0), Vector2(r * 0.42, 0.40), Vector2(0.03, 0.80), Vector2(0, 0.80)], 11, WHITE)
func _high(x: float, z: float, yy: float, l: String, f: Callable) -> void: var q := Fair.Spot.new(); q.label = l; q.f = f; q.position = Vector3(x, yy, z); add_child(q)
func _spots_() -> void:
	bar = StaticBody3D.new(); bar.collision_layer = 16; bar.collision_mask = 0; var k := CollisionShape3D.new(); var x := BoxShape3D.new(); x.size = Vector3(4.0, 2.6, 0.2); k.shape = x; bar.add_child(k); bar.position = Vector3(-3.4, y + 1.3, 7.15); var bb := MeshBuilder.new(); bb.box("gloss", Vector3(0, -0.35, 0), Vector3(3.9, 0.10, 0.08), Color(0.86, 0.12, 0.10), "fblrtd"); _put(bar, bb, 80.0); add_child(bar)
	_high(2.4, 9.2, y - 0.1, "Snow hall: ticket for today  ·  ₹80", ticket); _high(5.3, -8.0, y + HILL, "Down on the sled", slide); _high(-5.9, -3.6, y + 0.1, "Sit in the igloo", igloo); _high(-0.6, 1.9, y, "Arm around the snowman", hug)
	var w := _man(2.4, 7.62, 0.0, "woman_kurta"); w.position.y = y; w.set_meta("float", 1); s.fair._voice(s, w, "Snow, real snow! Eighty rupees.|Outside thirty eight, inside minus five.|Last week a man came for the cold alone. He slept in the igloo.")
	for q in [[-2.2, 2.6, 2.6, "man_shirt", "phone", "So this is snow. It is louder than I thought.|My mother will not believe the picture."], [-3.0, 3.1, -0.9, "woman_sari", "", "I have put my hand in. It bites!|At home we have only the fridge for this."], [1.9, 3.9, 2.4, "man_tee", "cheer", "Go, go! Faster!|I went nine times. My trousers are ice."]]:
		var p := _man(q[0], q[1], q[2], q[3], q[4]); p.position.y = y; p.set_meta("float", 1); s.fair._voice(s, p, q[5])
func ticket() -> void:
	if paid == GameState.day: GameState.toast.emit("Ticket", "Yours is good for the whole day."); return
	if not main.life.pay(80, "Snow hall"): return
	paid = GameState.day; Sfx.play("coin", -6); _gate(); GameState.count("snowhall"); GameState.toast.emit("Snow hall", "Come in! Steps at the back lead up to the sled.")
func _gate() -> void: var open := paid == GameState.day; bar.visible = not open; bar.collision_layer = 0 if open else 16
func igloo() -> void: main.life.close(); main.life._do("", 60.0, func(): pass, to_global(Vector3(-5.9, y + 0.02, -4.05)), global_rotation.y, "[F]  Stand up"); main.life.busy["sit"] = 1.0; GameState.toast.emit("In the igloo", "No wind, no horn, no phone signal.")
func hug() -> void: main.life.close(); main.life._do("pose", 5.0, func(): GameState.energy = minf(1.0, GameState.energy + 0.04), to_global(Vector3(-0.35, y, 0.95)), global_rotation.y + 0.4, "[F]  Enough")
func _rest() -> void: sled.transform = Transform3D(Basis(), Vector3(5.3, y + HILL, Z0 - 0.5))
func slide() -> void:
	if sliding >= 0.0 or main.player.carrying: return
	main.life.close(); main.life._do("hands", RUN + 0.4, _end, Vector3.INF, global_rotation.y, "A D  steer"); main.life.busy["sit"] = 1.0; main.life.busy["sled"] = true; main.life.busy["back"] = to_global(Vector3(5.3, y + 0.1, 5.4)); main.life.busy["back_yaw"] = global_rotation.y; sliding = 0.0; lane = 0.0; Sfx.play("whoosh", -6); _carry_sled()
func _end() -> void: sliding = -1.0; runs += 1; _rest(); GameState.count("sled"); GameState.energy = minf(1.0, GameState.energy + 0.05); GameState.toast.emit("Down!", ["Snow in the collar. Again?", "Your hands are red and you laugh.", "That was faster than the city bus."][runs % 3])
func way(t: float) -> Vector3: var u := clampf(t / RUN, 0.0, 1.0); var z := lerpf(Z0 - 0.5, 5.0, u * u * (1.9 - 0.9 * u)); return Vector3(5.3 + lane, y + _hill(z), z)
func _carry_sled() -> void:
	var p := way(sliding); var q := way(sliding + 0.08); var d := q - p; var pitch := atan2(-d.y, maxf(0.001, d.z)); sled.transform = Transform3D(Basis(Vector3.UP, 0.0) * Basis(Vector3.RIGHT, pitch), p + Vector3.UP * 0.02); var g := to_global(p + Vector3.UP * 0.16); main.life.busy.at = g; main.life.busy.yaw = global_rotation.y; main.player.global_position = g; main.player.heading = global_rotation.y
func _process(dt: float) -> void:
	if not s.visible or main.life.room:
		if flakes.emitting: flakes.emitting = false; flakes.visible = false
		return
	var near: bool = main.player.global_position.distance_to(global_position) < 30.0; if near != flakes.emitting: flakes.emitting = near; flakes.visible = near
	if paid >= 0 and paid != GameState.day: paid = -1; _gate()
	var now := inside(main.player.global_position); if now != _inside: _inside = now; Sfx.play("wind", -14) if now and ResourceLoader.exists("res://assets/audio/wind.wav") else null
	if sliding < 0.0: return
	if not main.life.busy.has("sled"): sliding = -1.0; _rest(); return
	sliding += dt; lane = clampf(lane + -GameInput.move_vector().x * 2.4 * dt, -2.0, 2.0); _carry_sled()
