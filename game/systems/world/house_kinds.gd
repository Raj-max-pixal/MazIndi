class_name HouseKinds extends Node3D
## Houses of today, one of each kind in a town, whose door you may knock at: the white one with two floors and a paved yard, the low one with a car porch,
## the rich glass house with a garage for two cars, the family house of the south with red tiles, pillars and a lotus pond,
## and a building site: open floors, scaffolding, a tower crane that turns.
const KIND := {"white": ["The white house", 11.0], "porch": ["House with a car porch", 11.0], "glass": ["The glass house", 13.0], "tharavad": ["Family house with a pond", 14.0], "crane": ["Building site", 13.0], "mansion": ["The merchant's great house", 16.0], "engine": ["The old steam engine", 8.5]}
const MANSION := ["karaikudi", "thanjavur", "madurai", "kumbakonam", "tiruchirappalli"]
const HOST := {"white": "\"Come in, come in. The paint is still fresh, mind your sleeve.\"", "porch": "\"The bell never works. Come, the fan is on.\"", "glass": "\"Everybody asks who cleans the windows. We do not know either.\"", "mansion": "\"The pillars came by ship, the tiles from the next village, the mirrors from the other side of the world. The keys? Nobody has found all of them.\"", "tharavad": "\"My grandfather's grandfather was born in that room. Wash your feet and come.\""}
const WHITE := Color(0.90, 0.89, 0.86)
const WOOD := Color(0.36, 0.20, 0.11)
var main: Node
var s: Fair.Site
var kind := ""
var b := MeshBuilder.new()
var _body := StaticBody3D.new()
var _g := 0.0
var _jib: Node3D
var _hook: Node3D
var _t := 0.0
static func place(F: Fair) -> void:
	if World.P == null or World.P.head.kind in ["ruins", "island"]: return
	var south: bool = World.P.head.state in ["Kerala", "Tamil Nadu", "Karnataka", "Puducherry"]; var L := ["white", "porch"]; if south: L.append("tharavad")
	if World.P.head.kind != "village": L.append_array(["glass", "crane"])
	if World.P.id in MANSION: L.append_array(["mansion", "engine"])
	for k in L:
		if F.site(k): continue
		var R: float = KIND[k][1]; var dice := F._r.state; F._r.seed = hash(World.P.id + k) + 919; var at := Vector3.INF; for q in [[50.0, 700.0, 0.09], [60.0, 1600.0, 0.15], [60.0, 2600.0, 0.22]]: if at == Vector3.INF: at = F.free_land(R, q[0], q[1], q[2])
		F._r.state = dice; if at == Vector3.INF: continue
		var st := Fair.Site.new(); st.kind = k; st.r = R; st.fair = F; st.name_ = KIND[k][0]; st.position = at; st.process_mode = Node.PROCESS_MODE_PAUSABLE; F.add_child(st); F.sites.append(st); F._level(st); var h := HouseKinds.new(); h.main = F.main; h.s = st; h.kind = k; h.name = k; st.add_child(h); h._build()
func _y(x: float, z: float) -> float: var q := Basis(Vector3.UP, rotation.y) * Vector3(x, 0, z); return s.fair._y(s, q.x, q.z)
func _build() -> void:
	var P := World.P; var e := P.nearest(s.position, 9, 2); var to: Vector3 = (P.along(e[0], e[1])[0] - s.position) if e[0] >= 0 else Vector3.BACK; rotation.y = atan2(to.x, to.z); _body.collision_layer = 16; _body.collision_mask = 0; add_child(_body)
	var R: float = KIND[kind][1] * 0.72; _g = -INF; var lo := INF; for x in [-R, 0.0, R]: for z in [-R, 0.0, R]: _g = maxf(_g, _y(x, z)); lo = minf(lo, _y(x, z))
	_g += 0.10; b.xf = Transform3D(Basis(), Vector3(0, _g, 0)); var pave := {"crane": Color(0.42, 0.29, 0.18), "tharavad": Color(0.56, 0.38, 0.26), "mansion": Color(0.66, 0.54, 0.44), "engine": Color(0.46, 0.44, 0.41), "glass": Color(0.30, 0.29, 0.28)}.get(kind, Color(0.60, 0.57, 0.53)) as Color
	_box("ground" if kind == "crane" else "paving", Vector3(0, -0.60, 0), Vector3(R * 2.0, 1.2, R * 2.0), pave); var gy := _y(0, R + 0.9) - _g; b.quad("paving", Vector3(-1.7, gy - 0.05, R + 1.6), Vector3(1.7, gy - 0.05, R + 1.6), Vector3(1.7, 0.0, R - 0.01), Vector3(-1.7, 0.0, R - 0.01), pave)
	var rs := CollisionShape3D.new(); var cv := ConvexPolygonShape3D.new(); cv.points = PackedVector3Array([Vector3(-1.7, _g + gy - 0.05, R + 1.6), Vector3(1.7, _g + gy - 0.05, R + 1.6), Vector3(1.7, _g, R), Vector3(-1.7, _g, R), Vector3(-1.7, _g - 1.0, R), Vector3(1.7, _g - 1.0, R)]); rs.shape = cv; _body.add_child(rs)
	call("_" + kind, R); var m := MeshInstance3D.new(); m.mesh = b.commit(); m.visibility_range_end = 260; add_child(m)
	for ix in range(-15, 16): for iz in range(-15, 16): var q := s.position + Vector3(ix, 0, iz); var hx := roundi((q.x + P.R) / P.G); var hz := roundi((q.z + P.R) / P.G); if maxi(absi(ix), absi(iz)) < R + 2 and hx >= 0 and hz >= 0 and hx < P.N and hz < P.N: P.hard[hz * P.N + hx] = 16
# --- small words of the building language: everything in metres above the yard -------------------------
func _box(m: String, c: Vector3, z: Vector3, col: Color, faces := "fblrt", solid := true) -> void:
	b.box(m, c, z, col, faces); if not solid: return
	var q := CollisionShape3D.new(); var x := BoxShape3D.new(); x.size = z; q.shape = x; q.position = c + Vector3(0, _g, 0); _body.add_child(q)
func _deco(m: String, c: Vector3, z: Vector3, col: Color) -> void: b.box(m, c, z, col, "fblrtd")
## A window in a wall that looks to +z at the given place; turn: 0 front, 1 right side, -1 left side, 2 back.
func _win(p: Vector3, w: float, h: float, turn := 0, frame := Color(0.93, 0.93, 0.92), bars := true) -> void:
	var keep := b.xf; b.xf = keep * Transform3D(Basis(Vector3.UP, turn * PI / 2), p); b.box("glass", Vector3(0, 0, 0.015), Vector3(w, h, 0.03), Color(0.5, 0.55, 0.6), "f")
	for sd in [-1.0, 1.0]: _deco("paint", Vector3(sd * w / 2, 0, 0.05), Vector3(0.07, h + 0.07, 0.10), frame); _deco("paint", Vector3(0, sd * h / 2, 0.05), Vector3(w + 0.07, 0.07, 0.10), frame)
	_deco("paint", Vector3(0, 0, 0.04), Vector3(0.05, h, 0.07), frame); _deco("concrete", Vector3(0, h / 2 + 0.16, 0.22), Vector3(w + 0.4, 0.08, 0.46), WHITE.darkened(0.12)); if bars: for i in 5: _deco("metal", Vector3(0, -h / 2 + (i + 0.5) * h / 5, 0.085), Vector3(w, 0.018, 0.018), Color(0.16, 0.16, 0.18))
	b.xf = keep
func _door(p: Vector3, w := 1.1, h := 2.15, col := WOOD) -> void:
	_deco("wood", p + Vector3(0, h / 2, 0.03), Vector3(w, h, 0.06), col); for sd in [-1.0, 1.0]: _deco("wood", p + Vector3(sd * (w / 2 + 0.06), h / 2 + 0.05, 0.05), Vector3(0.12, h + 0.1, 0.12), col.darkened(0.25)); _deco("wood", p + Vector3(sd * w * 0.23, h * 0.70, 0.07), Vector3(w * 0.34, h * 0.36, 0.03), col.lightened(0.05)); _deco("wood", p + Vector3(sd * w * 0.23, h * 0.27, 0.07), Vector3(w * 0.34, h * 0.36, 0.03), col.lightened(0.05))
	_deco("wood", p + Vector3(0, h + 0.10, 0.05), Vector3(w + 0.24, 0.14, 0.14), col.darkened(0.25)); _deco("metal", p + Vector3(w * 0.38, h * 0.48, 0.10), Vector3(0.04, 0.16, 0.05), Color(0.80, 0.66, 0.36)); knock(p + Vector3(0, 0, 0.9))
func _rail(a: Vector3, c: Vector3, glass := false) -> void:
	var d := c - a; var L := d.length(); var along_x := absf(d.x) > absf(d.z); var m := (a + c) / 2; _box("metal", m + Vector3.UP * 0.98, Vector3(L if along_x else 0.05, 0.05, 0.05 if along_x else L), Color(0.70, 0.71, 0.73), "fblrtd", false); _wall_(m + Vector3.UP * 0.5, Vector3(L if along_x else 0.08, 1.0, 0.08 if along_x else L))
	if glass: _deco("pane", m + Vector3.UP * 0.50, Vector3(L if along_x else 0.02, 0.86, 0.02 if along_x else L), Color(0.75, 0.88, 0.90, 0.28)); return
	for i in int(L / 0.14) + 1: _deco("metal", a + d * (i * 0.14 / L) + Vector3.UP * 0.5, Vector3(0.02, 0.96, 0.02), Color(0.22, 0.22, 0.24))
func _wall_(c: Vector3, z: Vector3) -> void: var q := CollisionShape3D.new(); var x := BoxShape3D.new(); x.size = z; q.shape = x; q.position = c + Vector3(0, _g, 0); _body.add_child(q)
## The wall round the yard with a gate that stands open.
func _yard(R: float, col: Color, cap: Color, gate := 1.9, off := 0.0) -> void:
	var h := 1.35; for q in [[Vector3(0, h / 2, -R + 0.08), Vector3(R * 2, h, 0.16)], [Vector3(-R + 0.08, h / 2, 0), Vector3(0.16, h, R * 2)], [Vector3(R - 0.08, h / 2, 0), Vector3(0.16, h, R * 2)], [Vector3((-R + off - gate) / 2, h / 2, R - 0.08), Vector3(R + off - gate, h, 0.16)], [Vector3((R + off + gate) / 2, h / 2, R - 0.08), Vector3(R - off - gate, h, 0.16)]]:
		_box("plaster", q[0], q[1], col); _deco("concrete", q[0] + Vector3.UP * (h / 2 + 0.04), q[1] * Vector3(1, 0, 1) + Vector3(0.08, 0.08, 0.08), cap)
	for sd in [-1.0, 1.0]:
		_box("plaster", Vector3(off + sd * gate, 0.90, R - 0.08), Vector3(0.36, 1.8, 0.36), col.darkened(0.08)); _deco("lampw", Vector3(off + sd * gate, 1.92, R - 0.08), Vector3(0.20, 0.22, 0.20), Color(1.0, 0.86, 0.62)); var gx: float = off + sd * (gate - 0.2)
		for i in 9: _deco("metal", Vector3(gx, 0.72, R - 0.35 - i * 0.18), Vector3(0.025, 1.3, 0.025), Color(0.14, 0.14, 0.16))
		for y in [0.14, 0.75, 1.34]: _deco("metal", Vector3(gx, y, R - 1.05), Vector3(0.04, 0.05, 1.5), Color(0.14, 0.14, 0.16))
func _pot(x: float, z: float, r: RandomNumberGenerator, bloom := Color(0.86, 0.16, 0.34)) -> void:
	b.lathe("brick", Vector3(x, 0, z), [Vector2(0.13, 0), Vector2(0.20, 0.30), Vector2(0.23, 0.30), Vector2(0.23, 0.36), Vector2(0, 0.33)], 10, Color(0.62, 0.30, 0.18)); for i in 16: FishFarm.leaf(b, Vector3(x, 0.34, z), Vector3(cos(i * 2.4), 0.8 + r.randf() * 1.4, sin(i * 2.4)).normalized() * r.randf_range(0.25, 0.5), 0.05, 0.10, Color(0.13, 0.30, 0.08).lightened(0.1 * r.randf()), 0.3)
	for i in 5: _deco("cloth", Vector3(x + r.randf_range(-0.2, 0.2), 0.62 + r.randf() * 0.22, z + r.randf_range(-0.2, 0.2)), Vector3.ONE * 0.07, bloom)
func _tank(x: float, y: float, z: float) -> void: b.lathe("paint", Vector3(x, y, z), [Vector2(0.55, 0), Vector2(0.55, 0.9), Vector2(0.42, 1.08), Vector2(0.18, 1.14), Vector2(0, 1.14)], 14, Color(0.07, 0.07, 0.08))
func _car(k: String, x: float, z: float, yaw: float, c: Color) -> void: var m := Vehicle.model(k, c, false); m.position = Vector3(x, _g, z); m.rotation.y = yaw; add_child(m); var h: Vector3 = Vehicle.SPECS[k].size; var q := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = h; q.shape = bx; q.position = Vector3(x, _g + h.y / 2, z); q.rotation.y = yaw; _body.add_child(q)
func _who(x: float, z: float, yaw: float, look: String, act := "") -> Interior.Person: var q := Basis(Vector3.UP, rotation.y) * Vector3(x, 0, z); var n: Interior.Person = s.fair._man(s, q.x, q.z, rotation.y + yaw, look, act); n.position.y = _g; return n
## Whoever is at home opens: a room of this kind of house, a glass of water, a short talk.
func knock(p: Vector3) -> void:
	var q := Fair.Spot.new(); q.label = "Knock at the door"; q.f = _open.bind(p); q.position = p + Vector3(0, _g, 0); add_child(q)
func _open(p: Vector3) -> void:
	Sfx.play("step2", 0, 1.6); main.life.ask(KIND[kind][0], HOST.get(kind, ""), [["Come in", _in.bind(p)], ["Another time", main.life.close]])
func _in(p: Vector3) -> void:
	main.life.close(); var w := to_global(p + Vector3(0, _g, 0)); main.life.go_in({"t": "visit", "rk": {"glass": "grand", "tharavad": "heritage", "mansion": "heritage"}.get(kind, "family"), "p": [w.x, w.y, w.z], "yaw": global_rotation.y, "n": KIND[kind][0]}); if main.life.room: GameState.count("visit"); GameState.toast.emit(KIND[kind][0], "A glass of water is in your hand before you can say no.")
# --- the houses ------------------------------------------------------------------------------------------
func _white(R: float) -> void:
	var r := RandomNumberGenerator.new(); r.seed = 5; _yard(R, WHITE.darkened(0.04), Color(0.34, 0.34, 0.36)); var C := Color(0.93, 0.92, 0.90); var Gy := Color(0.33, 0.34, 0.36)
	_box("plaster", Vector3(-0.4, 1.65, -2.4), Vector3(9.4, 3.3, 7.4), C); _box("concrete", Vector3(-0.2, 3.40, -2.1), Vector3(10.4, 0.24, 8.6), WHITE.darkened(0.06)); _box("plaster", Vector3(-1.3, 5.05, -3.0), Vector3(7.6, 3.1, 6.2), C); _box("concrete", Vector3(-1.3, 6.70, -2.7), Vector3(8.6, 0.22, 7.4), WHITE.darkened(0.06))
	_deco("plaster", Vector3(3.4, 5.0, -4.6), Vector3(1.9, 3.0, 2.6), Gy.lightened(0.08)); _deco("plaster", Vector3(1.55, 3.4, 1.36), Vector3(0.5, 6.8, 0.14), Gy)      # the grey stair tower and the stripe over the front
	for x in [-4.6, 0.95]: _box("plaster", Vector3(x, 1.65, 1.9), Vector3(0.34, 3.3, 0.34), Gy)
	_door(Vector3(0.1, 0.0, 1.31), 1.2, 2.3); _win(Vector3(-2.9, 1.7, 1.31), 1.9, 1.4); _win(Vector3(3.0, 1.7, 1.31), 1.6, 1.4); _win(Vector3(-3.2, 5.1, 0.11), 1.7, 1.5, 0, Color(0.14, 0.14, 0.16), false); _win(Vector3(0.3, 4.95, 0.11), 1.9, 2.2, 0, Color(0.14, 0.14, 0.16), false)
	for z in [-0.6, -4.0]: _win(Vector3(4.31, 1.7, z), 1.3, 1.3, 1); _win(Vector3(-5.11, 1.7, z), 1.3, 1.3, -1); _win(Vector3(-5.11, 5.1, z - 0.6), 1.3, 1.3, -1)
	_rail(Vector3(-5.2, 3.52, 2.05), Vector3(4.8, 3.52, 2.05), true); _rail(Vector3(-5.25, 3.52, 0.2), Vector3(-5.25, 3.52, 2.05), true); _rail(Vector3(4.85, 3.52, -3.2), Vector3(4.85, 3.52, 2.05), true); _tank(-3.4, 6.8, -4.6); _box("plaster", Vector3(1.0, 7.0, -5.5), Vector3(2.0, 0.6, 1.0), C, "fblrt", false)
	for q in [[-6.9, 6.6], [-6.9, 4.4], [6.9, 6.6], [-5.8, 2.4], [2.0, 2.3]]: _pot(q[0], q[1], r)
	_car("hatch", 5.2, 4.2, PI, Color(0.70, 0.08, 0.08)); _who(-1.6, 4.4, 0.0, "woman_kurta", "sweep")
func _porch(R: float) -> void:
	var r := RandomNumberGenerator.new(); r.seed = 9; var C := Color(0.86, 0.72, 0.50); var S := Color(0.52, 0.42, 0.34); _yard(R, C.lightened(0.15), Color(0.48, 0.20, 0.12), 1.9, 0.0); _box("plaster", Vector3(1.6, 1.6, -2.2), Vector3(10.0, 3.2, 7.6), C); _box("concrete", Vector3(1.6, 3.32, -2.0), Vector3(11.2, 0.26, 8.9), Color(0.90, 0.88, 0.84)); _deco("concrete", Vector3(1.6, 3.62, 2.36), Vector3(11.2, 0.36, 0.14), Color(0.48, 0.20, 0.12))
	_box("concrete", Vector3(-5.2, 2.92, 0.6), Vector3(4.6, 0.20, 6.4), Color(0.90, 0.88, 0.84)); for q in [[-7.2, 3.4], [-7.2, -2.2], [-3.5, 3.4]]: _box("brick", Vector3(q[0], 1.41, q[1]), Vector3(0.38, 2.82, 0.38), Color(0.60, 0.32, 0.22))
	_deco("brick", Vector3(4.4, 1.6, 1.66), Vector3(2.9, 3.18, 0.14), S); _win(Vector3(4.4, 1.7, 1.74), 1.7, 1.4); _win(Vector3(-1.9, 1.7, 1.61), 1.7, 1.4); _door(Vector3(0.9, 0.0, 1.61), 1.1, 2.15, Color(0.30, 0.15, 0.08)); for x in [-0.3, 2.3]: b.lathe("plaster", Vector3(x, 0, 2.2), [Vector2(0.22, 0), Vector2(0.22, 0.2), Vector2(0.14, 0.26), Vector2(0.13, 2.9), Vector2(0.22, 3.05), Vector2(0.22, 3.2)], 14, WHITE); _wall_(Vector3(x, 1.6, 2.2), Vector3(0.3, 3.2, 0.3))
	for z in [0.0, -3.6]: _win(Vector3(6.61, 1.7, z), 1.3, 1.3, 1)
	for i in 12: _deco("concrete", Vector3(-3.0 + i * 0.86, 3.80, -6.0), Vector3(0.10, 0.7, 0.10), WHITE)      # iron left standing for the next floor
	for i in 5: for sd in 2: _deco("metal", Vector3(-3.0 + i * 2.4 + sd * 0.12, 3.9, 1.2), Vector3(0.025, 0.9, 0.025), Color(0.40, 0.22, 0.14))
	_tank(4.9, 3.45, -4.4); _car("car", -5.4, 0.6, 0.0, Color(0.82, 0.83, 0.85)); for q in [[-2.8, 2.6], [6.9, 6.8], [4.4, 2.6], [-6.9, 6.9]]: _pot(q[0], q[1], r, Color(0.95, 0.60, 0.10))
	_who(1.0, 4.4, 0.0, "man_lungi", "akimbo")
func _glass(R: float) -> void:
	var r := RandomNumberGenerator.new(); r.seed = 14; var C := Color(0.92, 0.91, 0.89); var St := Color(0.34, 0.31, 0.28); _yard(R, Color(0.30, 0.29, 0.28), Color(0.80, 0.79, 0.76), 2.3, 3.4); var z0 := -3.4
	b.quad("glass", Vector3(-5.4, 0.1, z0 + 3.6), Vector3(0.6, 0.1, z0 + 3.6), Vector3(0.6, 3.3, z0 + 3.6), Vector3(-5.4, 3.3, z0 + 3.6), Color(0.5, 0.55, 0.6)); _box("plaster", Vector3(-2.4, 1.7, z0 - 0.3), Vector3(6.0, 3.4, 7.7), C); _box("brick", Vector3(-6.6, 3.4, z0 + 0.6), Vector3(1.2, 6.8, 7.6), St)
	_box("plaster", Vector3(4.6, 1.6, z0 - 0.3), Vector3(7.6, 3.2, 7.4), Color(0.24, 0.24, 0.25)); for x in [2.8, 6.4]:      # two garage doors
		for i in 9: _deco("paint", Vector3(x, 0.16 + i * 0.29, z0 + 3.45), Vector3(3.1, 0.26, 0.06), Color(0.62, 0.62, 0.63) if i % 2 else Color(0.56, 0.56, 0.58))
	_box("plaster", Vector3(1.2, 5.15, z0 + 0.9), Vector3(14.4, 3.3, 7.6), C); _box("concrete", Vector3(1.0, 6.95, z0 + 1.0), Vector3(15.8, 0.28, 9.0), WHITE); _deco("wood", Vector3(5.4, 5.15, z0 + 4.75), Vector3(4.2, 2.7, 0.10), WOOD.lightened(0.18)); for i in 22: _deco("wood", Vector3(3.4 + i * 0.19, 5.15, z0 + 4.84), Vector3(0.07, 2.7, 0.10), WOOD.lightened(0.08))
	b.quad("glass", Vector3(-5.6, 3.8, z0 + 4.72), Vector3(2.8, 3.8, z0 + 4.72), Vector3(2.8, 6.6, z0 + 4.72), Vector3(-5.6, 6.6, z0 + 4.72), Color(0.5, 0.55, 0.6)); for i in 5: _deco("metal", Vector3(-5.6 + i * 2.1, 5.2, z0 + 4.74), Vector3(0.06, 2.8, 0.08), Color(0.10, 0.10, 0.11)); _deco("metal", Vector3(-5.4 + i * 1.5, 1.7, z0 + 3.63), Vector3(0.06, 3.2, 0.08), Color(0.10, 0.10, 0.11))
	_deco("lampw", Vector3(1.2, 3.46, z0 + 4.66), Vector3(14.2, 0.05, 0.05), Color(1.0, 0.74, 0.42)); _deco("lampw", Vector3(1.0, 6.78, z0 + 5.44), Vector3(15.6, 0.05, 0.05), Color(1.0, 0.74, 0.42)); _deco("lampw", Vector3(-5.96, 3.4, z0 + 4.46), Vector3(0.05, 6.6, 0.05), Color(1.0, 0.74, 0.42)); _door(Vector3(-0.3, 0.0, z0 + 3.62), 1.4, 2.6, Color(0.26, 0.14, 0.08)); _rail(Vector3(-5.8, 3.5, z0 + 5.4), Vector3(2.9, 3.5, z0 + 5.4), true); _box("concrete", Vector3(-1.45, 3.42, z0 + 5.05), Vector3(8.8, 0.16, 0.9), WHITE)
	_deco("tile", Vector3(-5.4, 0.03, 5.6), Vector3(5.6, 0.10, 3.8), Color(0.88, 0.87, 0.84)); b.quad("pool", Vector3(-7.9, 0.10, 7.2), Vector3(-2.9, 0.10, 7.2), Vector3(-2.9, 0.10, 4.0), Vector3(-7.9, 0.10, 4.0), Color(0.30, 0.72, 0.80)); for x in [-1.6, 0.4]: for i in 26: FishFarm.leaf(b, Vector3(x, 0.05, 7.6), Vector3(cos(i * 2.4), 0.9, sin(i * 2.4)).normalized() * r.randf_range(0.5, 1.0), 0.05, 0.10, Color(0.10, 0.27, 0.09).lightened(0.1 * r.randf()), 0.5)
	_car("sport", 4.9, 4.6, 0.0, Color(0.06, 0.06, 0.07)); _who(1.2, 5.0, 0.0, "man_formal", "talk")
## A hipped roof: every side falls to its own eave.
func _hip(c: Vector3, w: float, d: float, h: float, over := 0.9, col := Color(0.60, 0.27, 0.17)) -> void:
	var x := w / 2 + over; var z := d / 2 + over; var k := maxf(0.0, x - z); var a := [c + Vector3(-x, 0, z), c + Vector3(x, 0, z), c + Vector3(x, 0, -z), c + Vector3(-x, 0, -z)]; var t1 := c + Vector3(-k, h, 0); var t2 := c + Vector3(k, h, 0)
	b.quad("rooftile", a[0], a[1], t2, t1, col); b.quad("rooftile", a[2], a[3], t1, t2, col); b.quad("rooftile", a[1], a[2], t2, t2, col.darkened(0.06)); b.quad("rooftile", a[3], a[0], t1, t1, col.darkened(0.06)); b.box("wood", c + Vector3(0, -0.04, 0), Vector3(x * 2, 0.08, z * 2), WOOD, "fblrd"); _deco("rooftile", c + Vector3(0, h + 0.03, 0), Vector3(k * 2 + 0.2, 0.14, 0.24), col.darkened(0.2))
func _tharavad(R: float) -> void:
	var r := RandomNumberGenerator.new(); r.seed = 21; var C := Color(0.93, 0.90, 0.82); var red := Color(0.42, 0.14, 0.09); var z0 := -4.4; _box("brick", Vector3(0, 0.28, z0 + 0.6), Vector3(15.0, 0.56, 9.2), Color(0.50, 0.26, 0.18)); _box("brick", Vector3(0, 0.14, z0 + 5.5), Vector3(3.4, 0.28, 0.7), Color(0.50, 0.26, 0.18)); b.box("gloss", Vector3(0, 0.57, z0 + 0.6), Vector3(14.8, 0.02, 9.0), red, "t")
	_box("plaster", Vector3(0, 2.0, z0 - 0.6), Vector3(12.6, 2.9, 6.2), C); _hip(Vector3(0, 3.45, z0 + 0.5), 13.4, 8.6, 2.7); _box("plaster", Vector3(0, 4.9, z0 - 0.4), Vector3(6.4, 2.2, 4.0), C, "fblrt", false); _hip(Vector3(0, 6.0, z0 - 0.4), 6.8, 4.4, 2.0, 0.8)
	for i in 8:
		var x := -6.6 + i * 1.886; if absf(x) < 0.5: continue
		b.lathe("wood", Vector3(x, 0.56, z0 + 4.55), [Vector2(0.19, 0), Vector2(0.19, 0.28), Vector2(0.12, 0.36), Vector2(0.10, 1.5), Vector2(0.13, 2.4), Vector2(0.20, 2.55), Vector2(0.20, 2.85)], 14, WOOD); _wall_(Vector3(x, 2.0, z0 + 4.55), Vector3(0.28, 2.9, 0.28))
	for sd in [-1.0, 1.0]:      # the front gable with carved wood, and the long seat of the veranda
		_deco("wood", Vector3(sd * 4.2, 1.02, z0 + 4.5), Vector3(4.6, 0.10, 0.46), WOOD.lightened(0.06)); _win(Vector3(sd * 4.3, 2.1, z0 + 2.51), 1.5, 1.3, 0, WOOD, true); _win(Vector3(sd * 2.0, 2.1, z0 + 2.51), 1.1, 1.3, 0, WOOD, true); _win(Vector3(sd * 1.9, 5.0, z0 + 1.61), 1.2, 1.0, 0, WOOD, true); _win(Vector3(sd * 6.31, 2.1, z0 - 0.6), 1.3, 1.3, int(sd), WOOD, true)
	var gz := z0 + 5.6; b.quad("wood", Vector3(-1.7, 3.6, gz), Vector3(1.7, 3.6, gz), Vector3(0, 5.3, gz), Vector3(0, 5.3, gz), WOOD.lightened(0.06)); for sd in [-1.0, 1.0]: var o := Vector3(sd * 2.0, 3.42, gz + 0.3); var p := Vector3(0, 5.45, gz + 0.3); var back := Vector3(0, 0, -3.6); var q := [p, o, o + back, p + back] if sd < 0 else [o, p, p + back, o + back]; b.quad("rooftile", q[0], q[1], q[2], q[3], Color(0.60, 0.27, 0.17)); b.quad("rooftile", q[1], q[0], q[3], q[2], Color(0.34, 0.17, 0.11))
	for i in 7: _deco("wood", Vector3(-1.2 + i * 0.4, 3.62 + (1.45 - absf(-1.2 + i * 0.4)) * 0.5, gz + 0.03), Vector3(0.05, (1.45 - absf(-1.2 + i * 0.4)) * 0.95, 0.04), WOOD.darkened(0.2))
	_door(Vector3(0, 0.56, z0 + 2.51), 1.3, 2.1, WOOD); b.lathe("gold", Vector3(-1.9, 0.0, 2.4), [Vector2(0.20, 0), Vector2(0.10, 0.10), Vector2(0.05, 0.2), Vector2(0.05, 0.9), Vector2(0.20, 1.0), Vector2(0, 1.02)], 14, Color(0.82, 0.60, 0.24)); _deco("bulb", Vector3(-1.9, 1.10, 2.4), Vector3(0.04, 0.10, 0.04), Color(1.0, 0.62, 0.22))
	var pz := 6.2; for i in 3: var k := 0.42 * i; for q in [[Vector3(4.4, 0.36 - i * 0.12, pz - 2.7 + k), Vector3(8.4 - k * 2, 0.12, 0.42)], [Vector3(4.4, 0.36 - i * 0.12, pz + 2.7 - k), Vector3(8.4 - k * 2, 0.12, 0.42)], [Vector3(0.4 + k, 0.36 - i * 0.12, pz), Vector3(0.42, 0.12, 5.0 - k * 2)], [Vector3(8.4 - k, 0.36 - i * 0.12, pz), Vector3(0.42, 0.12, 5.0 - k * 2)]]: _box("concrete", q[0] - Vector3.UP * 0.02, q[1] + Vector3(0, 0.05, 0), Color(0.42, 0.36, 0.30).darkened(0.10 * i), "fblrt", i == 0)
	b.quad("pool", Vector3(1.4, 0.08, pz + 1.8), Vector3(7.4, 0.08, pz + 1.8), Vector3(7.4, 0.08, pz - 1.8), Vector3(1.4, 0.08, pz - 1.8), Color(0.10, 0.24, 0.17))
	for i in 34: var x := r.randf_range(1.8, 7.0); var z := pz + r.randf_range(-1.5, 1.5); var a := r.randf_range(0.14, 0.27); b.lathe("gloss", Vector3(x, 0.095 + i * 0.0004, z), [Vector2(a, 0.012), Vector2(a * 0.6, 0.004), Vector2(0, 0.0)], 12, Color(0.12, 0.34, 0.12).lightened(0.12 * r.randf())); if i % 4 == 0: _lotus(Vector3(x, 0.24, z), r)
	for q in [[-8.4, 7.6], [-6.4, 8.4], [-8.6, 3.0], [8.6, 0.6]]: _pot(q[0], q[1], r, Color(0.95, 0.88, 0.80))
	_who(-3.4, 2.6, 0.2, "woman_sari", "sweep"); _who(-6.0, 5.6, 1.2, "man_veshti", "greet")
func _lotus(p: Vector3, r: RandomNumberGenerator) -> void:
	_deco("flat", p - Vector3.UP * 0.08, Vector3(0.015, 0.18, 0.015), Color(0.16, 0.32, 0.10)); for ring in 2: for i in 7: var a := i * TAU / 7 + ring * 0.45; var d := Vector3(cos(a), 0, sin(a)); var w := Vector3(-d.z, 0, d.x) * 0.032; var o := 0.11 - ring * 0.045; var tip := p + d * o + Vector3.UP * (0.07 + ring * 0.05); var m := p + d * o * 0.6 + Vector3.UP * 0.03; b.quad("cloth", p - w * 0.3, m + w, tip, m - w, Color(0.93, 0.50, 0.64).lightened(0.25 * r.randf())); b.quad("cloth", m - w, tip, m + w, p - w * 0.3, Color(0.96, 0.66, 0.74))
	_deco("cloth", p + Vector3.UP * 0.04, Vector3(0.035, 0.035, 0.035), Color(0.92, 0.76, 0.20))
func _crane(R: float) -> void:
	main.fair._spot(s, 0.0, R - 1.2, "Carry bricks for an hour · ₹180", bricks, [7, 18])
	var r := RandomNumberGenerator.new(); r.seed = 31; var C := Color(0.56, 0.54, 0.51); var fl := 5; for f in fl + 1:
		if f > 0: _box("concrete", Vector3(-2.4, f * 3.1, -2.6), Vector3(11.0, 0.26, 10.0), C, "fblrtd")
		if f == fl: break
		for ix in 4: for iz in 3: _box("concrete", Vector3(-7.4 + ix * 3.33, f * 3.1 + 1.5, -7.1 + iz * 4.5), Vector3(0.38, 3.0, 0.38), C.darkened(0.05), "fblr", f < 2)
		if f < 2: for iz in 2: _box("brick", Vector3(-7.4, f * 3.1 + 1.5, -4.85 + iz * 4.5), Vector3(0.2, 2.9, 4.1), Color(0.60, 0.30, 0.20)); _deco("brick", Vector3(-5.74 + iz * 3.33, f * 3.1 + 1.0, 1.9), Vector3(2.9, 1.9 - 0.7 * iz, 0.2), Color(0.60, 0.30, 0.20))
		for i in 12: _deco("wood", Vector3(-7.6 + r.randf() * 10.4, f * 3.1 + 1.5, -7.0 + r.randf() * 8.8), Vector3(0.07, 3.0, 0.07), Color(0.52, 0.38, 0.22))      # props under the fresh floor
	for ix in 4: for iz in 3: for k in 4: _deco("metal", Vector3(-7.4 + ix * 3.33 + (0.12 if k % 2 else -0.12), fl * 3.1 + 0.6, -7.1 + iz * 4.5 + (0.12 if k > 1 else -0.12)), Vector3(0.025, 1.1, 0.025), Color(0.40, 0.20, 0.12))
	for i in 8: _deco("wood", Vector3(-7.7 + i * 1.55, 7.5, 3.6), Vector3(0.08, 15.0, 0.08), Color(0.58, 0.44, 0.24)); _deco("wood", Vector3(-7.7 + i * 1.55, 7.5, 2.75), Vector3(0.08, 15.0, 0.08), Color(0.54, 0.40, 0.22))
	for k in 9: _deco("wood", Vector3(-2.3, 1.6 + k * 1.55, 3.64), Vector3(11.2, 0.07, 0.07), Color(0.60, 0.46, 0.26)); if k % 2: _deco("wood", Vector3(-2.3, 1.5 + k * 1.55, 3.18), Vector3(11.0, 0.05, 0.8), Color(0.50, 0.36, 0.20))
	_deco("cloth", Vector3(-5.1, 9.2, 3.72), Vector3(4.6, 6.2, 0.02), Color(0.10, 0.36, 0.22))      # green net
	var T := Vector3(6.6, 0, -4.6); var Ye := Color(0.90, 0.62, 0.06); _box("concrete", T + Vector3(0, 0.3, 0), Vector3(2.6, 0.6, 2.6), C); var H := 27.0; for sx in [-0.7, 0.7]: for sz in [-0.7, 0.7]: _box("paint", T + Vector3(sx, H / 2, sz), Vector3(0.14, H, 0.14), Ye, "fblr")
	for i in 18: var y := i * 1.5 + 0.8; for sd in 4: var B := Basis(Vector3.UP, sd * PI / 2); var a := T + Vector3(0, y, 0) + B * Vector3(-0.7, 0, 0.7); var c := T + Vector3(0, y + 1.5, 0) + B * Vector3(0.7, 0, 0.7); var u := (c - a).normalized().cross(B * Vector3.BACK).normalized() * 0.035; b.quad("paint", a - u, c - u, c + u, a + u, Ye); b.quad("paint", a + u, c + u, c - u, a - u, Ye)
	var j := MeshBuilder.new(); j.box("glass", Vector3(1.1, 0.3, 0.6), Vector3(1.2, 1.6, 1.4), Color(0.5, 0.55, 0.6), "fblrtd"); j.box("paint", Vector3(0, 0.0, 0), Vector3(1.8, 0.4, 1.8), Ye, "fblrtd"); j.box("paint", Vector3(0, 2.6, 0), Vector3(0.3, 5.0, 0.3), Ye, "fblrt"); for q in [[Vector3(-0.5, 0.6, 9.5), 20.0], [Vector3(0.5, 0.6, 9.5), 20.0], [Vector3(0, 1.6, 9.5), 20.0], [Vector3(-0.5, 0.6, -4.0), 7.0], [Vector3(0.5, 0.6, -4.0), 7.0]]: j.box("paint", q[0], Vector3(0.12, 0.12, q[1]), Ye, "fblrtd")
	for i in 20: for sd in [-0.5, 0.5]: var a := Vector3(sd, 0.6, i); var c := Vector3(0, 1.6, i + 0.5); var d := Vector3(sd, 0.6, i + 1.0); for q in [[a, c], [c, d]]: var u: Vector3 = (q[1] - q[0]).normalized().cross(Vector3.RIGHT).normalized() * 0.03; j.quad("paint", q[0] - u, q[1] - u, q[1] + u, q[0] + u, Ye); j.quad("paint", q[0] + u, q[1] + u, q[1] - u, q[0] - u, Ye)
	j.box("concrete", Vector3(0, 0.2, -6.6), Vector3(1.4, 1.8, 1.2), C, "fblrtd"); for q in [Vector3(0, 1.6, 17.0), Vector3(0, 0.8, -7.0)]: var a := Vector3(0, 5.0, 0); var u := Vector3(0.025, 0, 0); j.quad("wire", a - u, a + u, q + u, q - u, Color(0.1, 0.1, 0.1))
	j.box("beacon", Vector3(0, 5.2, 0), Vector3.ONE * 0.22, Color(1, 0.1, 0.05), "fblrt"); _jib = Node3D.new(); _jib.position = T + Vector3(0, H + _g, 0); var jm := MeshInstance3D.new(); jm.mesh = j.commit(); jm.visibility_range_end = 420; _jib.add_child(jm); add_child(_jib); var hk := MeshBuilder.new(); hk.box("wire", Vector3(0, -4.0, 0), Vector3(0.04, 8.0, 0.04), Color(0.1, 0.1, 0.1), "fblr"); hk.box("metal", Vector3(0, -8.1, 0), Vector3(0.3, 0.4, 0.2), Color(0.7, 0.1, 0.05), "fblrtd"); hk.box("metal", Vector3(0, -9.1, 0), Vector3(1.2, 0.14, 3.0), Color(0.42, 0.28, 0.20), "fblrtd"); _hook = MeshInstance3D.new(); _hook.mesh = hk.commit(); _jib.add_child(_hook)
	for q in [[4.6, 5.2, 1.5, Color(0.66, 0.52, 0.34)], [7.0, 3.6, 1.1, Color(0.42, 0.41, 0.40)]]: b.lathe("ground", Vector3(q[0], 0, q[1]), [Vector2(q[2], 0), Vector2(q[2] * 0.62, q[2] * 0.36), Vector2(q[2] * 0.22, q[2] * 0.60), Vector2(0, q[2] * 0.64)], 16, q[3]); _wall_(Vector3(q[0], q[2] * 0.2, q[1]), Vector3(q[2], q[2] * 0.5, q[2]))
	for i in 24: _deco("brick", Vector3(1.4 + (i % 6) * 0.26, 0.09 + (i / 12) * 0.18, 6.6 + ((i / 6) % 2) * 0.26), Vector3(0.24, 0.16, 0.24), Color(0.62, 0.30, 0.19))
	for i in 10: _deco("cloth", Vector3(-1.4 + (i % 5) * 0.42, 0.12 + (i / 5) * 0.2, 6.9), Vector3(0.40, 0.18, 0.62), Color(0.56, 0.55, 0.52))
	b.quad("ground", Vector3(2.6, 0.03, R), Vector3(6.4, 0.03, R), Vector3(6.4, 0.03, -2.0), Vector3(2.6, 0.03, -2.0), Color(0.30, 0.20, 0.12)); for q in [[-3.0, 5.6, "man_work", "sweep"], [2.2, 5.4, "man_work", "carry"], [-6.4, 6.4, "man_work", "talk"], [-5.6, 6.0, "man_formal", "akimbo"], [4.4, 3.2, "man_work", "dig"]]: _who(q[0], q[1], randf() * 6.0, q[2], q[3])
	s.fair._sign(s, "BUILDING SITE · HELMET PLEASE", (Basis(Vector3.UP, rotation.y) * Vector3(-5.4, 0, R + 0.5)).x, (Basis(Vector3.UP, rotation.y) * Vector3(-5.4, 0, R + 0.5)).z, rotation.y, 2.6)
func _process(dt: float) -> void:
	if _jib == null or not s.visible: return
	_t += dt; _jib.rotation.y = 0.9 + sin(_t * 0.045) * 1.5; _hook.position = Vector3(0, 0.6, 11.0 + sin(_t * 0.08) * 5.0); _hook.rotation.x = sin(_t * 1.1) * 0.03

## The house of a trading family of a hundred years ago: two floors behind two rows of pillars, stucco flowers in five colours, a crown on the roof, and its own gate.
func _mansion(R: float) -> void:
	var r := RandomNumberGenerator.new(); r.seed = 41; var C := Color(0.90, 0.80, 0.58); var W_ := Color(0.93, 0.91, 0.85); var B := Color(0.18, 0.44, 0.56); var Rd := Color(0.66, 0.16, 0.12); var G := Color(0.20, 0.48, 0.30); var z0 := -4.6; var L := 19.0
	_box("paving", Vector3(0, 0.36, z0 + 0.4), Vector3(L + 1.0, 0.72, 11.6), Color(0.70, 0.50, 0.38)); for i in 3: _box("paving", Vector3(0, 0.60 - i * 0.24, z0 + 6.4 + i * 0.36), Vector3(4.4 + i * 0.5, 0.24, 0.37), Color(0.72, 0.56, 0.46))
	for i in 38: for k in 5: _deco("tile", Vector3(-9.25 + i * 0.5, 0.725, z0 + 3.9 + k * 0.5), Vector3(0.48, 0.012, 0.48), [Color(0.70, 0.22, 0.14), Color(0.90, 0.84, 0.70), Color(0.16, 0.34, 0.42)][(i + k) % 3])      # the hand made tiles
	_box("plaster", Vector3(0, 2.62, z0 - 1.2), Vector3(L, 3.8, 8.4), C); _box("plaster", Vector3(0, 6.45, z0 - 1.6), Vector3(L - 2.0, 3.5, 7.6), C.lightened(0.10)); _box("concrete", Vector3(0, 4.62, z0 + 0.3), Vector3(L + 0.9, 0.26, 12.0), W_); _box("concrete", Vector3(0, 8.30, z0 - 0.5), Vector3(L - 0.8, 0.26, 10.0), W_)
	for fl in 2:
		var y := 0.72 if fl == 0 else 4.75; var h := 3.77 if fl == 0 else 3.42; var z := z0 + 5.7 if fl == 0 else z0 + 4.0; var n := 10 if fl == 0 else 9; var w := L - 0.6 if fl == 0 else L - 2.6; for i in n:
			var x := -w / 2 + i * w / (n - 1); if fl == 0 and absf(x) < 0.6: continue
			b.lathe("plaster", Vector3(x, y, z), [Vector2(0.30, 0), Vector2(0.30, 0.20), Vector2(0.20, 0.32), Vector2(0.175, h * 0.5), Vector2(0.155, h - 0.62)], 16, W_); b.lathe("plaster", Vector3(x, y + h - 0.62, z), [Vector2(0.16, 0), Vector2(0.24, 0.08), Vector2(0.20, 0.16), Vector2(0.32, 0.40)], 16, B); _deco("plaster", Vector3(x, y + h - 0.12, z), Vector3(0.70, 0.24, 0.62), W_); b.lathe("plaster", Vector3(x, y + 0.42, z), [Vector2(0.195, 0), Vector2(0.215, 0.05), Vector2(0.195, 0.10)], 16, Rd); _wall_(Vector3(x, y + h / 2, z), Vector3(0.4, h, 0.4))
			if i < n - 1:      # scalloped arches between the pillars
				var x1 := x + w / (n - 1); for k in 7: var t := (k + 0.5) / 7.0; var d := 0.50 * absf(t - 0.5) * 2.0; _deco("plaster", Vector3(lerpf(x + 0.18, x1 - 0.18, t), y + h - 0.10 - d / 2, z), Vector3((w / (n - 1) - 0.36) / 7.0, 0.2 + d, 0.14), [G, C.lightened(0.2)][k % 2] if k in [0, 6] else C.lightened(0.15))
		if fl == 1: _rail(Vector3(-w / 2, y, z + 0.05), Vector3(w / 2, y, z + 0.05)); for i in 46: b.lathe("plaster", Vector3(-w / 2 + (i + 0.5) * w / 46.0, y, z), [Vector2(0.05, 0), Vector2(0.09, 0.22), Vector2(0.045, 0.45), Vector2(0.08, 0.66), Vector2(0.05, 0.85)], 8, W_ if i % 2 else B.lightened(0.35))
	for i in 7:
		var x := -7.8 + i * 2.6; var gl := [Color(0.76, 0.14, 0.12), Color(0.95, 0.74, 0.14), Color(0.12, 0.48, 0.32), Color(0.14, 0.32, 0.62)]
		if i != 3: _win(Vector3(x, 2.6, z0 + 3.01), 1.1, 1.9, 0, Color(0.10, 0.34, 0.28))
		_win(Vector3(x, 6.4, z0 + 2.21), 1.1, 1.8, 0, Color(0.10, 0.34, 0.28)); for k in 4: _deco("gloss", Vector3(x - 0.42 + k * 0.28, 7.52, z0 + 2.24), Vector3(0.25, 0.34, 0.04), gl[(k + i) % 4]); if i != 3: _deco("gloss", Vector3(x - 0.42 + k * 0.28, 3.78, z0 + 3.04), Vector3(0.25, 0.30, 0.04), gl[(k + i + 1) % 4])
	_door(Vector3(0, 0.72, z0 + 3.01), 1.7, 2.7, Color(0.24, 0.12, 0.06)); for i in 12: b.lathe("gold", Vector3(-0.7 + (i % 4) * 0.46, 1.3 + (i / 4) * 0.72, z0 + 3.10), [Vector2(0.05, 0), Vector2(0.03, 0.05), Vector2(0, 0.06)], 8, Color(0.86, 0.66, 0.30))
	for i in 44: b.lathe("plaster", Vector3(-8.9 + i * 0.414, 8.42, z0 + 4.2), [Vector2(0.06, 0), Vector2(0.11, 0.20), Vector2(0.05, 0.42), Vector2(0.09, 0.58)], 8, W_ if i % 2 else Rd.lightened(0.2)); _deco("concrete", Vector3(0, 9.06, z0 + 4.2), Vector3(L - 0.9, 0.14, 0.30), W_)
	for i in 5: var w := 5.6 - i * 1.05; _deco("plaster", Vector3(0, 9.4 + i * 0.52, z0 + 4.2), Vector3(w, 0.52, 0.34 - i * 0.03), [B, C.lightened(0.2), Rd, C.lightened(0.2), G][i])      # the crown in the middle
	for q in [[0.0, 12.0], [-3.1, 9.12], [3.1, 9.12], [-8.8, 9.12], [8.8, 9.12]]: b.lathe("gold" if q[0] == 0.0 else "plaster", Vector3(q[0], q[1], z0 + 4.2), [Vector2(0.10, 0), Vector2(0.24, 0.16), Vector2(0.18, 0.36), Vector2(0.06, 0.44), Vector2(0.10, 0.54), Vector2(0, 0.80)], 12, Color(0.92, 0.70, 0.30) if q[0] == 0.0 else W_)
	for sd in [-1.0, 1.0]: for k in 3: _deco("plaster", Vector3(sd * (1.5 + k * 0.5), 9.75 + 0.2 * (2 - k), z0 + 4.42), Vector3(0.36, 0.5 + 0.2 * (2 - k), 0.12), [Color(0.90, 0.55, 0.20), Color(0.30, 0.55, 0.40), Color(0.80, 0.30, 0.40)][k])
	# the gate to the street: two towers of plaster, an arch, a peacock-blue field above
	var gz := R - 0.4; for sd in [-1.0, 1.0]:
		_box("plaster", Vector3(sd * 2.6, 2.2, gz), Vector3(1.3, 4.4, 1.0), C); _deco("plaster", Vector3(sd * 2.6, 2.3, gz + 0.52), Vector3(0.8, 3.0, 0.06), B.lightened(0.15)); _deco("concrete", Vector3(sd * 2.6, 4.5, gz), Vector3(1.6, 0.22, 1.3), W_); b.lathe("plaster", Vector3(sd * 2.6, 4.6, gz), [Vector2(0.42, 0), Vector2(0.62, 0.35), Vector2(0.50, 0.75), Vector2(0.14, 1.0), Vector2(0.18, 1.12), Vector2(0, 1.45)], 14, Rd.lightened(0.15))
		_box("plaster", Vector3(sd * (3.25 + (R - 3.25) / 2), 0.8, gz), Vector3(R - 3.25, 1.6, 0.24), C.lightened(0.1)); _deco("concrete", Vector3(sd * (3.25 + (R - 3.25) / 2), 1.66, gz), Vector3(R - 3.25, 0.12, 0.36), W_)
	for k in 11: var t := (k + 0.5) / 11.0; var d := 1.0 - sqrt(maxf(0.0, 1.0 - pow((t - 0.5) * 2.0, 2.0))); _deco("plaster", Vector3(lerpf(-1.95, 1.95, t), 4.35 - d * 0.75, gz), Vector3(0.36, 0.5 + d * 1.5, 0.7), W_ if k % 2 else C.lightened(0.15))
	_wall_(Vector3(0, 4.6, gz), Vector3(3.9, 0.7, 0.7)); _deco("plaster", Vector3(0, 5.15, gz), Vector3(4.2, 0.7, 0.6), B); _deco("plaster", Vector3(0, 5.75, gz), Vector3(2.4, 0.5, 0.5), Rd)
	for q in [[-4.6, 5.2], [4.6, 5.2], [-9.6, 7.0], [9.6, 7.0], [-2.6, 3.0], [2.6, 3.0]]: _pot(q[0], q[1], r, Color(0.95, 0.56, 0.08))
	_car("raja", 7.4, 5.6, PI, Color(0.90, 0.88, 0.80)); _who(-3.2, 4.4, 0.2, "man_veshti", "greet"); _who(5.0, 3.6, -0.6, "woman_sari", "sweep")
## Black, red wheels, brass: the engine that once pulled the mail stands beside the street and shines.
func _engine(_R: float) -> void:
	var K := Color(0.045, 0.045, 0.05); var Rd := Color(0.62, 0.07, 0.05); var Br := Color(0.90, 0.68, 0.30); _box("concrete", Vector3(0, 0.25, 0), Vector3(3.4, 0.5, 11.6), Color(0.56, 0.53, 0.48)); for sd in [-0.84, 0.84]: _deco("rail", Vector3(sd, 0.57, 0), Vector3(0.08, 0.14, 11.4), Color(0.40, 0.30, 0.26))
	for i in 16: _deco("wood", Vector3(0, 0.50, -5.4 + i * 0.72), Vector3(2.4, 0.06, 0.24), Color(0.30, 0.22, 0.16))
	var keep := b.xf; var ln := func(m: String, at: Vector3, prof: Array, seg: int, c: Color, axis: Basis) -> void: b.xf = keep * Transform3D(axis, at); b.lathe(m, Vector3.ZERO, prof, seg, c); b.xf = keep
	var Z := Basis(Vector3.RIGHT, PI / 2); var X := Basis(Vector3.BACK, -PI / 2); ln.call("gloss", Vector3(0, 2.35, -0.9), [Vector2(0, 0), Vector2(0.80, 0), Vector2(0.80, 4.3), Vector2(0.72, 4.36), Vector2(0.30, 4.46), Vector2(0, 4.48)], 28, K, Z); for i in 5: ln.call("gold", Vector3(0, 2.35, -0.7 + i * 0.95), [Vector2(0.80, 0), Vector2(0.822, 0.01), Vector2(0.822, 0.06), Vector2(0.80, 0.07)], 28, Br, Z)
	b.lathe("gloss", Vector3(0, 3.05, 2.75), [Vector2(0.24, 0), Vector2(0.20, 0.2), Vector2(0.20, 0.85), Vector2(0.30, 1.05), Vector2(0.27, 1.12), Vector2(0, 1.05)], 18, K); b.lathe("gold", Vector3(0, 3.10, 1.2), [Vector2(0.30, 0), Vector2(0.30, 0.30), Vector2(0.20, 0.48), Vector2(0, 0.54)], 18, Br); b.lathe("gloss", Vector3(0, 3.10, 0.1), [Vector2(0.24, 0), Vector2(0.24, 0.24), Vector2(0.12, 0.40), Vector2(0, 0.42)], 18, K)
	_box("gloss", Vector3(0, 2.55, -1.85), Vector3(2.5, 2.7, 1.9), K); _deco("gloss", Vector3(0, 4.0, -1.95), Vector3(2.8, 0.14, 2.5), K); for sd in [-1.0, 1.0]: _deco("glass", Vector3(sd * 1.26, 3.0, -1.8), Vector3(0.03, 0.7, 0.9), Color(0.5, 0.55, 0.6)); _deco("glass", Vector3(sd * 0.95, 3.35, -0.88), Vector3(0.34, 0.5, 0.03), Color(0.5, 0.55, 0.6)); _deco("paint", Vector3(sd * 1.27, 2.1, -1.85), Vector3(0.02, 0.46, 1.2), Rd)
	_deco("gloss", Vector3(0, 1.42, 0.6), Vector3(2.1, 0.12, 5.4), K); _box("paint", Vector3(0, 1.10, 3.45), Vector3(2.5, 0.42, 0.18), Rd); for sd in [-0.75, 0.75]: ln.call("metal", Vector3(sd, 1.10, 3.54), [Vector2(0.07, 0), Vector2(0.07, 0.34), Vector2(0.21, 0.36), Vector2(0.21, 0.42), Vector2(0, 0.44)], 14, Color(0.3, 0.3, 0.32), Z)
	for i in 5: _deco("paint", Vector3(-0.8 + i * 0.4, 0.80, 3.70), Vector3(0.07, 0.34, 0.5), Rd)
	ln.call("gold", Vector3(0, 2.75, 3.50), [Vector2(0.20, 0), Vector2(0.20, 0.24), Vector2(0.17, 0.26), Vector2(0, 0.22)], 16, Br, Z); _deco("lampw", Vector3(0, 2.75, 3.76), Vector3(0.24, 0.24, 0.03), Color(1.0, 0.85, 0.6))
	for sd in [-1.0, 1.0]:
		for i in 3:      # large wheels with spokes, a rod along them
			var c := Vector3(sd * 0.92, 1.24, -0.6 + i * 1.42); ln.call("paint", c, [Vector2(0.60, -0.06), Vector2(0.62, -0.06), Vector2(0.62, 0.06), Vector2(0.50, 0.06), Vector2(0.50, -0.06)], 26, Rd, X); ln.call("gloss", c, [Vector2(0, -0.09), Vector2(0.12, -0.09), Vector2(0.12, 0.10), Vector2(0, 0.10)], 14, K, X); for k in 6: b.xf = keep * Transform3D(Basis(Vector3.RIGHT, k * PI / 6), c); b.box("paint", Vector3.ZERO, Vector3(0.05, 1.06, 0.06), Rd, "fblrtd")
			b.xf = keep
		_deco("metal", Vector3(sd * 1.05, 1.05, 0.82), Vector3(0.05, 0.10, 3.1), Color(0.70, 0.70, 0.72)); ln.call("gloss", Vector3(sd * 1.02, 1.20, 2.55), [Vector2(0, 0), Vector2(0.27, 0), Vector2(0.27, 0.8), Vector2(0, 0.8)], 16, K, Z)
	_box("gloss", Vector3(0, 2.0, -4.2), Vector3(2.4, 1.6, 2.5), K); _deco("ballast", Vector3(0, 2.84, -4.2), Vector3(2.1, 0.12, 2.2), Color(0.06, 0.06, 0.06)); for sd in [-1.0, 1.0]: for z in [-5.0, -3.5]: ln.call("paint", Vector3(sd * 0.88, 0.98, z), [Vector2(0, -0.06), Vector2(0.36, -0.06), Vector2(0.36, 0.06), Vector2(0, 0.06)], 18, Rd, X)
	_wall_(Vector3(0, 1.9, 0.9), Vector3(1.9, 2.8, 5.0)); var q := Fair.Spot.new(); q.label = "Look at the old engine"; q.position = Vector3(2.6, _g, 1.0); q.f = func(): Sfx.play("whistle", -4, 0.55); GameState.toast.emit("The old steam engine", "Forty years it pulled the night mail. Somebody polishes the brass every Friday, nobody knows who."); GameState.count("engine")
	add_child(q); _who(2.7, 3.4, -PI / 2, "man_shirt", "film")
## A job by the hour: bricks on the head, three times a day, then the back says no.
func bricks() -> void:
	var B: Dictionary = GameState.more.get_or_add("bricks", {"day": -1, "n": 0}); if int(B.day) != GameState.day: B.day = GameState.day; B.n = 0
	if int(B.n) >= 3: GameState.toast.emit("Enough for today", "The foreman looks at your back. \"Tomorrow, brother.\""); return
	if GameState.energy < 0.12: GameState.toast.emit("Too tired", "Eat and sleep first. Bricks wait."); return
	var P: Player = main.player; P.rig.hold("load"); main.life._do("load", 7.0, func(): P.rig.hold(""); B.n = int(B.n) + 1; GameState.hour = fmod(GameState.hour + 1.0, 24.0); GameState.coins += 180; main.life.note("Building site", 180); GameState.energy = maxf(0.0, GameState.energy - 0.10); Body.book().dirt = minf(1.0, Body.book().dirt + 0.12); Sfx.play("coin", -6); GameState.toast.emit("₹180", "Forty bricks up, forty bricks less. Your shirt is red now."))
