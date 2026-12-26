class_name Villa extends Node3D
## The house of a rich family: a high wall and an iron gate with a guard, a garden with a fountain, a wide drive with costly cars, and a large house of two floors.
## Two families, each with its own house: "villa" is white and new, "manor" has a red tiled roof and round columns. The families are invented.
## The guard opens the gate for those who have work here, who are asked in, or who look round the garden on Sunday. Nobody is ever just let in.
const WHO := {"villa": {"n": "Shalini Varadharajan", "h": "Varadharajan House", "look": "woman_sari", "top": Color(0.62, 0.10, 0.28), "bottom": Color(0.62, 0.10, 0.28), "guard": "Mahadevan", "does": "She builds water pumps. Every village well for a hundred kilometres has one."},
	"manor": {"n": "Dr Iqbal Merchant", "h": "Merchant Manor", "look": "man_kurta", "top": Color(0.94, 0.92, 0.86), "bottom": Color(0.94, 0.92, 0.86), "guard": "Bahadur", "does": "He sells spices to forty countries, and eats rice with lemon pickle."}}
const CARS := {"villa": [["rani", 5.4, 1.4, Color(0.03, 0.03, 0.04)], ["sport", 5.4, 7.0, Color(0.72, 0.03, 0.05)], ["luxury", 8.3, 4.2, Color(0.90, 0.90, 0.88)]], "manor": [["raja", 5.4, 1.4, Color(0.42, 0.05, 0.07)], ["luxury", 5.4, 7.0, Color(0.04, 0.07, 0.16)], ["rani", 8.3, 4.2, Color(0.86, 0.80, 0.62)]]}
const HALF := 10.4
const WORK := [["Wash the three cars", 180, "wipe", "The red one first. The red one is always first."], ["Water the garden", 120, "fill", "The roses drink more than the family."], ["Carry the shopping to the kitchen", 100, "haul", "Forty mangoes. For four people."]]
var F: Fair
var s: Fair.Site
var kind := "villa"
var W := {}
var top := 0.0
var down := 0.5
var stage := 0
var gate: Array = []                # the two leaves
var bar: CollisionShape3D
var guard: Interior.Person
var boss: Interior.Person
var gardener: Interior.Person
var _open := 0.0
var _hold := 0.0                    # how long the gate stays open
var _parked := false
var _body := StaticBody3D.new()
static func book() -> Dictionary: return GameState.more.get_or_add("villa", {"work": {}, "tea": {}, "trust": {}})
static func here(m: Node, k := "villa") -> Villa: var q: Fair.Site = m.fair.site(k); return q.get_node_or_null("villa") if q else null
static func make(F_: Fair, s_: Fair.Site) -> void: var v := Villa.new(); v.F = F_; v.s = s_; v.kind = s_.kind; v.W = WHO[v.kind]; v.name = "villa"; s_.add_child(v); v._plan()
func trust() -> int: return int(book().trust.get(kind, 0))
func at(x: float, z: float, y := 0.0) -> Vector3: return global_transform * Vector3(x, y, z)
func _plan() -> void:
	var P := World.P; var o := s.position; var yaw := 0.0; var e := P.nearest(o, 8, 3); if e[0] >= 0: var a: Array = P.along(e[0], e[1]); yaw = atan2(a[0].x - o.x, a[0].z - o.z)
	rotation.y = yaw; var B := Basis(Vector3.UP, yaw); var hi := -INF; for x in range(-10, 11, 4): for z in range(-10, 11, 4): var v := B * Vector3(x, 0, z); hi = maxf(hi, P.height(o.x + v.x, o.z + v.z) - o.y)
	top = hi + 0.12; position.y = top; var v := B * Vector3(0, 0, HALF + 1.8); down = maxf(0.12, top - (P.height(o.x + v.x, o.z + v.z) - o.y)); s.name_ = W.h
func _solid(c: Vector3, k: Vector3) -> CollisionShape3D: var q := CollisionShape3D.new(); var x := BoxShape3D.new(); x.size = k; q.shape = x; q.position = c; _body.add_child(q); return q
func _put(b: MeshBuilder, far_ := 150.0, par: Node3D = self) -> MeshInstance3D: var m := MeshInstance3D.new(); m.mesh = b.commit(); m.visibility_range_end = far_; par.add_child(m); return m

# --- built in four short steps, when somebody comes near --------------------------------------------------------------
func _build(n: int) -> void:
	match n:
		1: _ground()
		2: _house()
		3: _garden()
		4: _walls(); _people(); _spots()
func _ground() -> void:
	_body.collision_layer = 17; _body.collision_mask = 0; add_child(_body); var b := MeshBuilder.new(); var g := Color(0.23, 0.29, 0.13); var H := HALF
	b.box("plaster", Vector3(0, -1.6, 0), Vector3(H * 2 + 0.3, 3.18, H * 2 + 0.3), Color(0.60, 0.56, 0.50), "fblr"); _solid(Vector3(0, -1.5, 0), Vector3(H * 2 + 0.3, 3.0, H * 2 + 0.3))
	for i in 6: for k in 6: var x := -H + i * H / 3.0; var z := -H + k * H / 3.0; b.box("grass", Vector3(x + H / 6.0, -0.02, z + H / 6.0), Vector3(H / 3.0, 0.04, H / 3.0), g.lightened(0.05 * ((i + k) % 2)), "t")      # mown in squares
	# the drive: pale stone with a dark edge, from the gate to the door, and a place for three cars
	var st := Color(0.74, 0.68, 0.58); for q in [[Vector3(0, 0, 5.6), Vector3(3.6, 0.03, 9.6)], [Vector3(5.9, 0, 4.2), Vector3(8.6, 0.03, 9.0)]]:
		b.box("paving", q[0] + Vector3(0, 0.005, 0), q[1] + Vector3(0.3, 0, 0.3), st.darkened(0.45), "t"); b.box("paving", q[0] + Vector3(0, 0.02, 0), q[1], st, "tfblr")
	var L := 2.4; var a := atan2(down, L); b.xf = Transform3D(Basis(Vector3.RIGHT, a), Vector3(0, -down / 2, H + L / 2)); b.box("paving", Vector3(0, -0.10, 0), Vector3(3.4, 0.22, sqrt(L * L + down * down) + 0.1), st.darkened(0.1), "tflr"); b.xf = Transform3D()
	var q := _solid(Vector3(0, -down / 2 - 0.09, H + L / 2), Vector3(3.4, 0.2, sqrt(L * L + down * down) + 0.1)); q.rotation.x = a; _put(b)
func _glass(b: MeshBuilder, c: Vector3, w: float, h: float, lit: bool) -> void:
	b.box("pane" if not lit else "interior", c, Vector3(w, h, 0.04), Color(0.30, 0.42, 0.48) if not lit else Color(1.0, 0.82, 0.55), "f"); var k := Color(0.10, 0.10, 0.11) if kind == "villa" else Color(0.34, 0.18, 0.09)
	for x in [-w / 2, 0.0, w / 2]: b.box("paint", c + Vector3(x, 0, 0.03), Vector3(0.06, h + 0.06, 0.07), k, "flr")
	for y in [-h / 2, h / 2]: b.box("paint", c + Vector3(0, y, 0.03), Vector3(w + 0.06, 0.06, 0.07), k, "ftd")
	for i in 3: b.box("linen", c + Vector3(-w / 2 + 0.12 + i * 0.09, 0, 0.022), Vector3(0.09, h - 0.05, 0.004), Color(0.90, 0.86, 0.78) * (0.85 + 0.07 * i), "f")
func _house() -> void:
	var b := MeshBuilder.new(); var new_ := kind == "villa"; var wall := Color(0.94, 0.93, 0.90) if new_ else Color(0.93, 0.84, 0.62); var trim := Color(0.33, 0.22, 0.14) if new_ else Color(0.97, 0.95, 0.90); var Z := -3.2; var w := 15.0; var d := 6.2
	b.box("marble", Vector3(-1.5, 0.22, Z - d / 2 + 0.7), Vector3(w + 0.6, 0.44, d + 1.6), Color(0.88, 0.86, 0.82), "tfblr"); _solid(Vector3(-1.5, 0.22, Z - d / 2 + 0.7), Vector3(w + 0.6, 0.44, d + 1.6))
	for f in 2:
		var y := 0.44 + f * 3.3; var ww := w if f == 0 or not new_ else 11.0; var x0 := -1.5 if f == 0 or not new_ else -3.5; b.box("plaster", Vector3(x0, y + 1.65, Z - d / 2), Vector3(ww, 3.3, d), wall.darkened(0.04 * f), "fblr", true); b.box("plaster", Vector3(x0, y + 3.26, Z - d / 2), Vector3(ww + (1.5 if new_ else 0.3), 0.22, d + (1.7 if new_ else 0.3)), trim if new_ else wall.lightened(0.2), "fblrtd")
		for x in ([-6.6, 4.0] if f == 0 else [-6.6, -3.4, -0.6] + ([] if new_ else [3.6])): _glass(b, Vector3(x, y + 1.55, Z + 0.02), 2.4, 2.3 if new_ else 1.7, true)
	_solid(Vector3(-1.5, 3.8, Z - d / 2), Vector3(w, 6.8, d))
	# the door, tall, two leaves, brass
	for sx in [-0.62, 0.62]:
		b.box("wood", Vector3(-1.5 + sx, 1.74, Z + 0.04), Vector3(1.20, 2.6, 0.08), Color(0.26, 0.13, 0.07), "flrt", true); for k in 4: b.box("wood", Vector3(-1.5 + sx, 0.86 + k * 0.62, Z + 0.09), Vector3(0.84, 0.46, 0.03), Color(0.34, 0.18, 0.09), "flrtd", true)
		b.box("gold", Vector3(-1.5 + sx * 0.22, 1.65, Z + 0.14), Vector3(0.05, 0.6, 0.05), Color(0.90, 0.70, 0.36), "flrtd")
	_mesh_steps(b, Vector3(-1.5, 0, Z + 1.6), 4.2)
	if new_:
		for i in 14: b.box("wood", Vector3(1.1 + i * 0.16, 2.1, Z + 0.10), Vector3(0.08, 3.3, 0.12), Color(0.48, 0.28, 0.15), "flr")      # wooden slats
		b.box("plaster", Vector3(-1.5, 3.62, Z + 1.0), Vector3(5.4, 0.20, 2.3), trim, "fblrtd"); for sx in [-4.0, 1.0]: b.box("marble", Vector3(sx, 2.0, Z + 1.9), Vector3(0.34, 3.1, 0.34), Color(0.90, 0.89, 0.86), "fblr"); _solid(Vector3(sx, 2.0, Z + 1.9), Vector3(0.4, 3.1, 0.4))
		b.box("frost", Vector3(-1.5, 4.24, Z + 2.1), Vector3(5.3, 0.95, 0.03), Color(0.75, 0.90, 0.92), "fb"); b.box("rail", Vector3(-1.5, 4.74, Z + 2.1), Vector3(5.4, 0.05, 0.05), Color(0.8, 0.8, 0.82), "fblrtd")
		for i in 5: b.box("gloss", Vector3(-7.0 + i * 1.5, 7.55, Z - 3.6), Vector3(1.35, 0.05, 1.7), Color(0.05, 0.08, 0.16), "fblrt")      # the sun makes the light
	else:
		for sx in [-6.0, -3.6, 0.6, 3.0]: b.lathe("marble", Vector3(sx, 0.44, Z + 1.35), [Vector2(0.30, 0), Vector2(0.30, 0.14), Vector2(0.21, 0.24), Vector2(0.18, 2.8), Vector2(0.26, 2.95), Vector2(0.30, 3.2)], 18, Color(0.96, 0.95, 0.92)); _solid(Vector3(sx, 2.0, Z + 1.35), Vector3(0.45, 3.2, 0.45))
		b.box("plaster", Vector3(-1.5, 3.74, Z + 0.9), Vector3(10.6, 0.24, 2.0), Color(0.96, 0.95, 0.90), "fblrtd"); for i in 32: b.lathe("marble", Vector3(-6.6 + i * 0.33, 3.86, Z + 1.75), [Vector2(0.05, 0), Vector2(0.07, 0.2), Vector2(0.03, 0.42), Vector2(0.06, 0.62)], 8, Color(0.96, 0.95, 0.92))
		b.box("marble", Vector3(-1.5, 4.53, Z + 1.75), Vector3(10.6, 0.10, 0.18), Color(0.96, 0.95, 0.92), "fblrtd"); var y0 := 7.05; var rt := Color(0.62, 0.24, 0.15); var ex := w / 2 + 0.7; var ez := d / 2 + 0.7; var c := Vector3(-1.5, 0, Z - d / 2); var rx := ex - 2.6
		b.quad("rooftile", c + Vector3(-ex, y0, ez), c + Vector3(ex, y0, ez), c + Vector3(rx, y0 + 2.1, 0), c + Vector3(-rx, y0 + 2.1, 0), rt); b.quad("rooftile", c + Vector3(ex, y0, -ez), c + Vector3(-ex, y0, -ez), c + Vector3(-rx, y0 + 2.1, 0), c + Vector3(rx, y0 + 2.1, 0), rt)
		b.quad("rooftile", c + Vector3(ex, y0, ez), c + Vector3(ex, y0, -ez), c + Vector3(rx, y0 + 2.1, 0), c + Vector3(rx, y0 + 2.1, 0), rt.darkened(0.1)); b.quad("rooftile", c + Vector3(-ex, y0, -ez), c + Vector3(-ex, y0, ez), c + Vector3(-rx, y0 + 2.1, 0), c + Vector3(-rx, y0 + 2.1, 0), rt.darkened(0.1))
	for sx in [-3.3, 0.3]: b.box("lampw", Vector3(sx, 2.5, Z + 0.12), Vector3(0.14, 0.34, 0.12), Color(1.0, 0.88, 0.62), "fblrtd")
	_put(b)
	var l := Label3D.new(); l.text = W.h; l.font = Style.font(false, 700); l.font_size = 64; l.outline_size = 0; l.pixel_size = minf(0.0046, 1.36 / maxf(1.0, l.font.get_string_size(l.text, HORIZONTAL_ALIGNMENT_CENTER, -1, 64).x)); l.modulate = Color(0.88, 0.68, 0.32); l.position = Vector3(2.75, 1.45, HALF + 0.22); l.visibility_range_end = 45; add_child(l)
func _mesh_steps(b: MeshBuilder, c: Vector3, w: float) -> void:
	for i in 3: b.box("marble", c + Vector3(0, 0.07 + 0.147 * i, 0.75 - i * 0.28), Vector3(w, 0.147, 0.30), Color(0.92, 0.90, 0.87).darkened(0.03 * i), "ftlr")
	var q := _solid(c + Vector3(0, 0.16, 0.42), Vector3(w, 0.1, 1.25)); q.rotation.x = 0.42
func _garden() -> void:
	var b := MeshBuilder.new(); var r := RandomNumberGenerator.new(); r.seed = hash(World.P.id + kind); var hedge := Color(0.12, 0.30, 0.10)
	for q in [[Vector3(-2.15, 0.28, 5.4), Vector3(0.45, 0.56, 8.6)], [Vector3(-6.2, 0.35, 9.6), Vector3(7.6, 0.70, 0.55)], [Vector3(-9.6, 0.35, 3.4), Vector3(0.55, 0.70, 11.0)]]:
		b.box("leaf_solid", q[0], q[1], hedge, "fblrt", true); _solid(q[0], q[1]); var n := int((q[1].x + q[1].z) * 7.0); for i in n: var p: Vector3 = q[0] + Vector3(r.randf_range(-0.5, 0.5) * q[1].x, q[1].y * r.randf_range(-0.2, 0.52), r.randf_range(-0.5, 0.5) * q[1].z); b.lathe("leaf_solid", p, [Vector2(0, -0.05), Vector2(0.11, 0.02), Vector2(0, 0.10)], 5, hedge.lightened(r.randf() * 0.22))
	# a round basin with three bowls, water runs over
	var f := Vector3(-6.0, 0, 4.6); var m := Color(0.92, 0.90, 0.86); b.lathe("marble", f, [Vector2(1.55, 0), Vector2(1.60, 0.42), Vector2(1.72, 0.46), Vector2(1.72, 0.54), Vector2(1.42, 0.54), Vector2(1.40, 0.10)], 28, m); b.lathe("glass", f + Vector3(0, 0.40, 0), [Vector2(1.42, 0), Vector2(0, 0.001)], 28, Color(0.35, 0.60, 0.66, 0.8)); b.lathe("marble", f, [Vector2(0.24, 0.3), Vector2(0.16, 0.6), Vector2(0.14, 1.0), Vector2(0.75, 1.16), Vector2(0.78, 1.24), Vector2(0.14, 1.12), Vector2(0.10, 1.6), Vector2(0.42, 1.72), Vector2(0.44, 1.79), Vector2(0.08, 1.72), Vector2(0.06, 1.95), Vector2(0, 2.02)], 22, m); _solid(f + Vector3(0, 0.35, 0), Vector3(2.9, 0.9, 2.9))
	var w := MeshBuilder.new(); for i in 10: var a := TAU * i / 10; WaterFx.jet(w, f + Vector3(cos(a) * 0.74, 1.24, sin(a) * 0.74), Vector3(cos(a) * 0.5, 0.2, sin(a) * 0.5), 0.42, 0.02, 0.07, false, true)
	for i in 6: var a := TAU * i / 6; WaterFx.jet(w, f + Vector3(0, 2.0, 0), Vector3(cos(a) * 0.55, 2.2, sin(a) * 0.55), 0.62, 0.015, 0.05, false, true)
	add_child(WaterFx.node(w, 55.0)); var snd := AudioStreamPlayer3D.new(); snd.stream = Sfx.stream("rain"); snd.volume_db = -22; snd.unit_size = 2.0; snd.max_distance = 16; snd.position = f + Vector3.UP; snd.autoplay = true; add_child(snd)
	# flower beds, stone lamps, a swing seat, pots beside the door
	var col := [Color(0.90, 0.10, 0.22), Color(0.98, 0.72, 0.10), Color(0.95, 0.94, 0.90), Color(0.78, 0.24, 0.62)]
	for bed in [Vector3(-6.0, 0, 7.9), Vector3(-6.0, 0, 1.3)]:
		b.box("flat", bed + Vector3(0, 0.05, 0), Vector3(4.6, 0.10, 0.9), Color(0.22, 0.14, 0.09), "fblrt"); for i in 46: var p: Vector3 = bed + Vector3(r.randf_range(-2.2, 2.2), 0.10, r.randf_range(-0.38, 0.38)); var h := r.randf_range(0.22, 0.42); b.box("leaf_solid", p + Vector3(0, h / 2, 0), Vector3(0.10, h, 0.10), hedge.lightened(0.1), "fblr"); b.lathe("cloth", p + Vector3(0, h, 0), [Vector2(0, -0.02), Vector2(0.075, 0.03), Vector2(0, 0.07)], 7, col[int((p.x - bed.x + 2.2) / 1.1) % 4])
	for q in [Vector3(-2.6, 0, 9.4), Vector3(-2.6, 0, 1.2), Vector3(2.2, 0, 9.4), Vector3(-9.0, 0, 9.0)]: b.lathe("marble", q, [Vector2(0.14, 0), Vector2(0.06, 0.14), Vector2(0.05, 1.5), Vector2(0.12, 1.6)], 12, m); b.lathe("lampw", q + Vector3(0, 1.6, 0), [Vector2(0.10, 0), Vector2(0.16, 0.16), Vector2(0, 0.32)], 14, Color(1.0, 0.90, 0.68))
	var sw := Vector3(-7.4, 0, -0.9); for sx in [-0.95, 0.95]: for sz in [-0.4, 0.4]: b.xf = Transform3D(Basis(Vector3.RIGHT, -sz * 0.45), sw + Vector3(sx, 1.0, sz)); b.box("rail", Vector3.ZERO, Vector3(0.06, 2.1, 0.06), Color(0.86, 0.85, 0.80), "fblr")
	b.xf = Transform3D(); b.box("cloth", sw + Vector3(0, 2.08, 0), Vector3(2.2, 0.06, 1.3), Color(0.82, 0.72, 0.50), "fblrtd"); b.box("wood", sw + Vector3(0, 0.50, 0), Vector3(1.6, 0.07, 0.5), Color(0.45, 0.27, 0.14), "fblrtd"); b.box("linen", sw + Vector3(0, 0.80, -0.22), Vector3(1.6, 0.5, 0.10), Color(0.24, 0.42, 0.40), "fblrtd", true); _solid(sw + Vector3(0, 0.4, 0), Vector3(1.7, 0.8, 0.6))
	for sx in [-4.4, 1.4]: b.lathe("gloss", Vector3(sx, 0.44, -1.9), [Vector2(0.20, 0), Vector2(0.30, 0.45), Vector2(0.33, 0.50), Vector2(0.27, 0.50), Vector2(0, 0.42)], 18, Color(0.16, 0.30, 0.34)); for i in 14: var a := i * 2.4; b.box("leaf_solid", Vector3(sx + cos(a) * 0.16, 1.25 + 0.03 * i, -1.9 + sin(a) * 0.16), Vector3(0.12, 0.7 - 0.03 * i, 0.12), hedge.lightened(0.02 * i), "fblrt", true)
	_put(b, 110.0); for q in [["neem", Vector3(-8.2, -0.1, 6.6), 0.72], ["palm", Vector3(9.4, -0.1, -0.6), 0.9]]: if true: var t := MeshInstance3D.new(); t.mesh = Props.mesh(q[0]); t.position = q[1]; t.scale = Vector3.ONE * float(q[2]); add_child(t); _solid(q[1] + Vector3(0, 1.2, 0), Vector3(0.4, 2.4, 0.4))
func _walls() -> void:
	var b := MeshBuilder.new(); var H := HALF; var wc := Color(0.90, 0.87, 0.80) if kind == "villa" else Color(0.72, 0.36, 0.24); var cap := Color(0.70, 0.66, 0.60); var gw := 1.95
	for q in [[Vector3(0, 1.1, -H), Vector3(H * 2, 2.2, 0.24)], [Vector3(-H, 1.1, 0), Vector3(0.24, 2.2, H * 2)], [Vector3(H, 1.1, 0), Vector3(0.24, 2.2, H * 2)], [Vector3(-(H + gw) / 2, 1.1, H), Vector3(H - gw, 2.2, 0.24)], [Vector3((H + gw) / 2, 1.1, H), Vector3(H - gw, 2.2, 0.24)]]: b.box("plaster", q[0], q[1], wc, "fblr", true); b.box("plaster", q[0] + Vector3(0, 1.14, 0), Vector3(q[1].x + 0.14, 0.10, q[1].z + 0.14), cap, "fblrtd"); _solid(q[0] + Vector3(0, 0.6, 0), q[1] + Vector3(0, 1.2, 0))
	for i in 14: var x := -H + 0.9 + i * 1.5; if absf(x) > gw + 0.5: b.box("lampw", Vector3(x, 2.36, H), Vector3(0.12, 0.16, 0.12), Color(1.0, 0.90, 0.66), "fblrt")
	for sx in [-gw, gw]: b.box("marble", Vector3(sx, 1.35, H), Vector3(0.62, 2.7, 0.62), Color(0.88, 0.86, 0.82), "fblrt", true); b.box("marble", Vector3(sx, 2.76, H), Vector3(0.78, 0.12, 0.78), cap, "fblrtd"); b.lathe("lampw", Vector3(sx, 2.82, H), [Vector2(0.10, 0), Vector2(0.22, 0.22), Vector2(0, 0.44)], 16, Color(1.0, 0.90, 0.68)); _solid(Vector3(sx, 1.35, H), Vector3(0.62, 2.7, 0.62))
	# the box of the guard
	b.box("plaster", Vector3(3.6, 1.15, 9.0), Vector3(1.5, 2.3, 1.5), wc.lightened(0.1), "blr"); b.box("plaster", Vector3(3.6, 0.45, 9.75), Vector3(1.5, 0.9, 0.08), wc.lightened(0.1), "fb"); b.box("plaster", Vector3(3.6, 2.36, 9.0), Vector3(1.9, 0.12, 1.9), cap, "fblrtd"); b.box("flat", Vector3(3.6, 1.2, 8.3), Vector3(1.4, 2.2, 0.02), Color(0.22, 0.22, 0.21), "f"); _solid(Vector3(3.6, 1.15, 9.0), Vector3(1.5, 2.3, 1.5))
	b.box("gold", Vector3(2.75, 1.45, H + 0.14), Vector3(1.5, 0.42, 0.04), Color(0.14, 0.10, 0.06), "fblrtd"); _put(b)
	for sx in [-1.0, 1.0]:      # two leaves of black iron with gilded points
		var n := Node3D.new(); n.position = Vector3(sx * (gw - 0.33), 0.04, H); var g := MeshBuilder.new(); var iron := Color(0.05, 0.05, 0.055); var L := gw - 0.35
		for y in [0.10, 1.05, 2.0]: g.box("metal", Vector3(-sx * L / 2, y, 0), Vector3(L, 0.05, 0.05), iron, "fblrtd")
		for i in 9: var x: float = -sx * (0.03 + (L - 0.06) * i / 8.0); var h: float = 2.1 + 0.28 * (i / 8.0); g.box("metal", Vector3(x, h / 2, 0), Vector3(0.03, h, 0.03), iron, "fblr"); g.lathe("gold", Vector3(x, h, 0), [Vector2(0.02, 0), Vector2(0.035, 0.04), Vector2(0, 0.13)], 6, Color(0.88, 0.68, 0.32))
		for i in 20: var a := TAU * i / 20; g.xf = Transform3D(Basis(Vector3.BACK, a), Vector3(-sx * L * 0.5 + cos(a) * 0.32, 1.52 + sin(a) * 0.32, 0.03)); g.box("gold", Vector3.ZERO, Vector3(0.03, 0.104, 0.02), Color(0.88, 0.68, 0.32), "fblrtd")
		g.xf = Transform3D()
		_put(g, 150.0, n); add_child(n); gate.append(n)
	bar = _solid(Vector3(0, 1.1, H), Vector3(gw * 2 - 0.6, 2.4, 0.2))

# --- people -----------------------------------------------------------------------------------------------------------
func _man(look: String, x: float, z: float, a: float, act: String, n: String, tint := {}, sit := 0.0) -> Interior.Person: var q := Cast.person(self, F.main, look, at(x, z), a, act, n, tint); q.position = Vector3(x, 0.02, z); q.rotation.y = a; q.sit = sit; s.folk.append(q); return q
func _people() -> void:
	guard = _man("man_formal", 4.0, HALF + 0.75, 0.0, "fold", W.guard, {"top": Color(0.24, 0.30, 0.42), "bottom": Color(0.10, 0.11, 0.15), "plain": true}); guard.position.y = -down * 0.3
	gardener = _man("man_lungi", -4.0, 6.7, -1.2, "fill", "Gardener", {}); _man("man_work", 4.0, 4.1, PI / 2, "wipe", "Driver", {"top": Color(0.93, 0.93, 0.92), "bottom": Color(0.16, 0.17, 0.22), "plain": true})
	boss = _man(W.look, -4.6, 0.2, 0.4, "", W.n, {"top": W.top, "bottom": W.bottom, "accent": Color(0.90, 0.72, 0.30)}); s.call_ = "Mind the roses, please!|The red car first.|Has the fish man been here?"; s.bub = Bubble.on(gardener, 2.0)
func _spot(x: float, z: float, label: String, f: Callable) -> void: var q := Fair.Spot.new(); q.label = label; q.f = f; q.position = Vector3(x, 0, z); add_child(q)
func _spots() -> void:
	_spot(3.7, HALF + 1.3, "Talk to %s at the gate" % W.guard, ask); _spot(-4.4, 0.9, "Talk to %s" % W.n, talk); _spot(-1.5, -2.0, "Go into the house", go_in); _spot(-7.4, -0.2, "Sit on the swing", swing); _spot(1.0, 8.7, "Ask for the gate to be opened", func(): let(8.0))
func let(secs: float) -> void: _hold = maxf(_hold, secs); Sfx.at("lock", at(0, HALF), -8)
func ask() -> void:
	var L: Life = F.main.life; var B := book(); var k := kind; var did: bool = int(B.work.get(k, -1)) == GameState.day; var j: Array = WORK[(GameState.day + (1 if k == "manor" else 0)) % WORK.size()]; var o := []
	if not did: o.append(["%s · ₹%d" % [j[0], j[1]], func(): L.close(); let(14.0); work(j)])
	if trust() >= 2: o.append(["%s asked me to come" % W.n, func(): L.close(); let(14.0); GameState.toast.emit(W.guard, "\"Yes, your name is in the book. Straight on, then the steps.\"")])
	if GameState.day % 7 == 6 or Fair.festival(GameState.day) != "": o.append(["I would like to see the garden", func(): L.close(); let(14.0); GameState.toast.emit(W.guard, "\"Today the garden is open for everybody. Please do not feed the fountain.\"")])
	o.append(["Whose house is this?", func(): L.close(); GameState.toast.emit(W.h, W.does)]); o.append(["Nothing, thank you", L.close])
	L.ask(W.guard, "Good day. Name, purpose, time. I write everything down, also the crows." if trust() < 2 else "Ah, it is you. The family likes you. The dog also likes you, and the dog likes nobody.", o)
func work(j: Array) -> void:
	var L: Life = F.main.life; book().work[kind] = GameState.day; var p: Vector3 = {"wipe": at(3.6, 5.2), "fill": at(-4.4, 5.6), "haul": at(-0.4, 0.2)}[j[2]]; L._blink(); L.player.teleport(p + Vector3.UP * 0.1, global_rotation.y + PI / 2)
	L._do(j[2], 6.0, func(): GameState.coins += int(j[1]); L.note(j[0], int(j[1])); GameState.count("villa_work"); book().trust[kind] = trust() + 1; Sfx.play("coin", -8); GameState.toast.emit("Done · ₹%d" % j[1], j[3] + (" %s wants to meet you: come again tomorrow." % W.n if trust() == 2 else "")), Vector3.INF, INF, j[0])
	L.busy.at = p + Vector3.UP * 0.05
func talk() -> void:
	var L: Life = F.main.life; var o := [["A beautiful garden", func(): L.close(); GameState.toast.emit(W.n, "\"My mother planted the first rose. I only pay the water bill.\"")], ["How does one get so rich?", func(): L.close(); GameState.toast.emit(W.n, "\"Get up early, sell something people need, and do not buy three cars. I made the last mistake for you.\"")]]
	if int(book().tea.get(kind, -1)) != GameState.day: o.append(["May I ask for something for the school?", func(): L.close(); book().tea[kind] = GameState.day; Deeds.add(3); book().trust[kind] = trust() + 1; GameState.toast.emit(W.n, "\"Thirty benches and a roof that does not leak. It will be there on Monday. And do not write my name on it.\"")])
	o.append(["Good day", L.close]); L.ask(W.n, W.does + " \"Did %s write you down? Then you exist.\"" % W.guard, o)
func swing() -> void: var L: Life = F.main.life; L._do("", 5.0, func(): L.player.stamina = 1.0; GameState.energy = minf(1, GameState.energy + 0.05); GameState.toast.emit("The swing", "It creaks. Rich or poor, all swings creak."), Vector3.INF, INF, "Slowly, to and fro"); L.busy["sit"] = 1.0; L.busy.at = at(-7.4, -0.55, 0.05); L.busy.yaw = global_rotation.y
## Inside: the hall with the stair and the glass rail (the villa of rooms_new.gd), without other people's beds and cupboards.
func go_in() -> void:
	var L: Life = F.main.life; if trust() < 2: GameState.toast.emit(W.n, "\"The garden, yes. The house is for people we know. Work here a little, then we know you.\""); return
	var p := at(-1.5, -3.2); L.go_in({"t": "visit", "rk": "villa", "n": W.h, "p": [p.x, p.y, p.z], "yaw": global_rotation.y, "col": {}}); if L.room == null: return
	L.out_at = at(-1.5, -1.9, 0.6); L.room.spots = L.room.spots.filter(func(q): return q[1] in ["exit", "tv", "wash", "piano"]); L.room._spot(Vector3(2.4, 0, 3.2), "rich_tea", "Tea at the long table", kind); var w: Dictionary = {"top": W.top, "bottom": W.bottom, "accent": Color(0.90, 0.72, 0.30)}; var q := L.room._who(Vector3(4.4, 0, 4.7), PI, W.look, "", 0.0, w); q.player = L.player
static func at_spot(main: Node, q: Array) -> bool:
	if q[1] != "rich_tea": return false
	var L: Life = main.life; L._do("drink", 4.0, func(): main.living.drink(0.4); GameState.hunger = maxf(0, GameState.hunger - 0.25); GameState.toast.emit("Tea at the long table", ["Six kinds of biscuits. You count them, they count you.", "The cup is so thin that you hold it like a bird.", "They ask what you want to become. You say: a guest."][GameState.day % 3])); return true

# --- every frame ------------------------------------------------------------------------------------------------------
func _process(dt: float) -> void:
	if not is_inside_tree() or F.main.player == null: return
	if not s.visible: return
	if stage < 4: stage += 1; _build(stage); return
	if not _parked and F.main.player.global_position.distance_to(global_position) < 80: _parked = true; _park()
	_hold = maxf(0.0, _hold - dt); var P: Vector3 = to_local(F.main.player.global_position); if _open > 0.5 and Vector2(P.x, P.z - HALF).length() < 2.6: _hold = maxf(_hold, 1.0)
	var want := 1.0 if _hold > 0.0 else 0.0; if _open != want: _open = move_toward(_open, want, dt * 0.7); for i in 2: gate[i].rotation.y = _open * 1.45 * (1.0 if i == 0 else -1.0)
	bar.disabled = _open > 0.6; var day := GameState.hour > 6.0 and GameState.hour < 19.5; for q in [boss, gardener]: if q.visible and not day: q.visible = false
func _park() -> void:
	var M: Node = F.main; for q in CARS[kind]:
		var p := at(q[1], q[2], 0.35); if M.vehicles.any(func(v): return is_instance_valid(v) and v.global_position.distance_to(p) < 1.5): continue
		var v := Vehicle.make(q[0], Transform3D(Basis(Vector3.UP, global_rotation.y + PI / 2), p), q[3]); M.add_child(v); M.vehicles.append(v)
