class_name ClockTower extends FunFair
## The clock tower of a town: dressed stone below, a balcony, four white dials whose hands show the time of the game, a bell that counts the hours, and benches round the foot where people wait for each other.
const DIAL := 9.6
const SIDE := 1.72
static var _hand := []
var hands: Array = []
var bell := AudioStreamPlayer3D.new()
var _due := 0
var _next := 0.0
var _last := -1
static func place(f: Fair) -> void:
	if World.P == null or not World.P.head.kind in ["city", "town"]: return
	var dice := f._r.state; f._r.seed = hash(World.P.id) + 4409; var at := Vector3.INF; for q in [[20.0, 420.0, 0.10, true], [20.0, 1200.0, 0.16, true]]: if at == Vector3.INF: at = f.free_land(6.0, q[0], q[1], q[2], q[3])
	if at != Vector3.INF: var t := Fair.Site.new(); t.kind = "clock"; t.r = 6.0; t.fair = f; t.name_ = "Clock tower"; t.position = at; t.process_mode = Node.PROCESS_MODE_PAUSABLE; f.add_child(t); f.sites.append(t); f._level(t); StandEat._face(t); var n := ClockTower.new(); n.main = f.main; n.s = t; t.add_child(n); n._build()
	f._r.state = dice
static func at(m: Node) -> ClockTower:
	var t: Fair.Site = m.fair.site("clock"); if t == null: return null
	for c in t.get_children(): if c is ClockTower: return c
	return null
func _build() -> void:
	wheel.free(); ring.free(); ship.free(); y = -INF; for x in [-4.0, 0.0, 4.0]: for z in [-4.0, 0.0, 4.0]: y = maxf(y, _g(x, z))
	var b := MeshBuilder.new(); var k: Array = [[Color(0.72, 0.36, 0.26), Color(0.90, 0.84, 0.72)], [Color(0.86, 0.80, 0.66), Color(0.96, 0.94, 0.88)], [Color(0.60, 0.56, 0.50), Color(0.86, 0.82, 0.74)], [Color(0.93, 0.90, 0.84), Color(0.34, 0.50, 0.62)]][absi(hash(World.P.id)) % 4]; var st: Color = k[0]; var tr: Color = k[1]
	b.lathe("stone", Vector3(0, y - 0.9, 0), [Vector2(4.6, 0), Vector2(4.6, 1.05), Vector2(4.3, 1.05), Vector2(4.3, 1.22), Vector2(4.0, 1.22), Vector2(4.0, 1.39), Vector2(0, 1.39)], 8, Color(0.74, 0.70, 0.64)); _solid(Vector3(0, y - 0.10, 0), Vector3(7.6, 1.0, 7.6), 1); y += 0.49
	var box := func(h0: float, h1: float, w: float, c: Color, m := "sandstone") -> void: b.box(m, Vector3(0, y + (h0 + h1) / 2, 0), Vector3(w * 2, h1 - h0, w * 2), c, "fblrtd")
	box.call(0.0, 0.5, 2.0, tr); box.call(0.5, 5.2, SIDE, st); box.call(5.2, 5.45, 2.0, tr); box.call(5.45, 7.9, SIDE - 0.08, st); box.call(7.9, 8.15, 1.95, tr); box.call(8.15, 11.1, SIDE, tr); box.call(11.1, 11.4, 2.05, st); box.call(13.9, 14.2, 1.85, tr)
	for sx in [-1.0, 1.0]: for sz in [-1.0, 1.0]:
		for h in 9: b.box("sandstone", Vector3(sx * SIDE, y + 0.75 + h * 0.52, sz * SIDE), Vector3(0.34, 0.40, 0.34), tr, "fblrtd")
		b.box("sandstone", Vector3(sx * 1.35, y + 12.65, sz * 1.35), Vector3(0.46, 2.5, 0.46), tr, "fblr"); b.lathe("gloss", Vector3(sx * 1.6, y + 14.2, sz * 1.6), [Vector2(0.20, 0), Vector2(0.26, 0.15), Vector2(0.16, 0.42), Vector2(0.03, 0.65), Vector2(0, 0.85)], 10, tr)
	b.lathe("gloss", Vector3(0, y + 14.2, 0), [Vector2(1.55, 0), Vector2(1.62, 0.20), Vector2(1.45, 0.85), Vector2(0.95, 1.45), Vector2(0.35, 1.80), Vector2(0.16, 2.1), Vector2(0.10, 2.9), Vector2(0, 3.3)], 20, st.lightened(0.1)); b.lathe("gold", Vector3(0, y + 12.15, 0), [Vector2(0.50, 0), Vector2(0.52, 0.06), Vector2(0.36, 0.30), Vector2(0.30, 0.62), Vector2(0.10, 0.74), Vector2(0, 0.74)], 18, Color(0.80, 0.58, 0.26)); b.box("wood", Vector3(0, y + 13.0, 0), Vector3(2.7, 0.18, 0.18), Color(0.30, 0.20, 0.12), "fblrtd")
	if _hand.is_empty(): for q in [[0.72, 0.085], [1.06, 0.055]]: var h := MeshBuilder.new(); h.box("flat", Vector3(0, q[0] * 0.40, 0), Vector3(q[1], q[0] * 1.15, 0.02), Color(0.05, 0.05, 0.07), "fblrtd"); h.box("flat", Vector3(0, q[0] * 0.80, 0), Vector3(q[1] * 1.9, q[0] * 0.18, 0.018), Color(0.05, 0.05, 0.07), "fblrtd"); _hand.append(h.commit())
	for a in 4:
		var B := Basis(Vector3.UP, a * PI / 2); b.xf = Transform3D(B, Vector3.ZERO); var z := SIDE + 0.01
		for v in [[1.28, 0.05, tr.darkened(0.45)], [1.18, 0.07, Color(0.97, 0.95, 0.88)]]: var c := Vector3(0, y + DIAL, z + v[1]); for i in 32: var p := TAU * i / 32; var q := TAU * (i + 1) / 32; b.quad("lampw" if v[1] > 0.06 else "flat", c, c + Vector3(cos(p), sin(p), 0) * v[0], c + Vector3(cos(q), sin(q), 0) * v[0], c, v[2] if v[1] < 0.06 else v[2] * 0.86)
		for i in 12: var p := TAU * i / 12; b.xf = Transform3D(B, Vector3.ZERO) * Transform3D(Basis(Vector3.BACK, p), Vector3(0, y + DIAL, z + 0.085)); b.box("flat", Vector3(0, 1.00, 0), Vector3(0.075 if i % 3 == 0 else 0.04, 0.24 if i % 3 == 0 else 0.15, 0.01), Color(0.05, 0.05, 0.07), "f")
		b.xf = Transform3D(B, Vector3.ZERO); _bow(b, y + 1.0, 1.9, 0.72, z, Color(0.16, 0.11, 0.08)); _bow(b, y + 5.9, 1.0, 0.42, z - 0.08, Color(0.10, 0.12, 0.16))
		for x in [-1.0, 1.0]: b.box("sandstone", Vector3(x * 0.95, y + 2.0, z + 0.03), Vector3(0.14, 3.0, 0.1), tr, "flrt")
		b.xf = Transform3D()
		for i in 2: var m := MeshInstance3D.new(); m.mesh = _hand[i]; m.transform = Transform3D(B, B * Vector3(0, y + DIAL, z + 0.10 + i * 0.022)); m.visibility_range_end = 320.0; add_child(m); hands.append([m, i, B])
		var be := B * Vector3(0, 0, 3.15); b.xf = Transform3D(B, be + Vector3(0, y, 0)); b.box("wood", Vector3(0, 0.44, 0), Vector3(1.7, 0.07, 0.42), Color(0.44, 0.28, 0.16), "fblrtd"); for x in [-0.7, 0.7]: b.box("stone", Vector3(x, 0.20, 0), Vector3(0.14, 0.42, 0.36), tr, "fblr")
		b.xf = Transform3D()
	_solid(Vector3(0, y + 7.0, 0), Vector3(SIDE * 2, 14.0, SIDE * 2)); _put(self, b, 700.0); bell.stream = load("res://assets/audio/temple_bell.wav"); bell.max_distance = 260.0; bell.unit_size = 22.0; bell.volume_db = -4.0; bell.position = Vector3(0, y + 12.0, 0); add_child(bell)
	for q in [[0, -0.45, "man_shirt", "phone"], [1, 0.4, "woman_kurta", ""], [3, -0.3, "man_veshti", "read"]]: var B := Basis(Vector3.UP, q[0] * PI / 2); var c := B * Vector3(q[1], 0, 3.15); var p := _man(c.x, c.z, q[0] * PI / 2, q[2], q[3]); p.sit = 1.0; p.position.y = y; p.set_meta("float", 1); p.player = null
	_spot(0.0, 4.3, "Sit under the clock", func(): main.life.close(); main.life._do("", 60.0, func(): pass, to_global(Vector3(0.5, y, 3.15)), global_rotation.y, "[F]  Stand up"); main.life.busy["sit"] = 1.0); _hands(); _last = int(GameState.hour)
func _bow(b: MeshBuilder, y0: float, h: float, w: float, z: float, c: Color) -> void:
	b.quad("flat", Vector3(-w, y0 - 0.5, z + 0.02), Vector3(w, y0 - 0.5, z + 0.02), Vector3(w, y0 + h, z + 0.02), Vector3(-w, y0 + h, z + 0.02), c); for i in 10: var p := PI * i / 10; var q := PI * (i + 1) / 10; var m := Vector3(0, y0 + h, z + 0.02); b.quad("flat", m, m + Vector3(cos(p), sin(p), 0) * w, m + Vector3(cos(q), sin(q), 0) * w, m, c)
func _hands() -> void:
	for q in hands: q[0].basis = q[2] * Basis(Vector3.BACK, -TAU * (GameState.hour / 12.0 if q[1] == 0 else fposmod(GameState.hour, 1.0)))
func _process(dt: float) -> void:
	if not s.visible: return
	_hands(); var h := int(GameState.hour); if h != _last: _last = h; _due = h % 12 if h % 12 != 0 else 12; _next = 0.0
	if _due > 0: _next -= dt; if _next <= 0.0: _next = 1.9; _due -= 1; bell.play()
