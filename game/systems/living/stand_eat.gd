class_name StandEat extends Node3D
## The quick tiffin place of every city: pay at the cash desk, give the token at the steel counter, carry the plate to a high table and eat standing.
## People come, eat, wash their hands and go. Nobody sits, nobody waits long.
const H := 1.06                        # height of the tables
const TABLES := [Vector3(-2.3, 0, 1.3), Vector3(0.0, 0, 1.9), Vector3(2.3, 0, 1.3)]
const NAMES := {"ta": ["நின்று சாப்பிடலாம்", "Nalla Tiffin"], "ml": ["നിന്നു കഴിക്കാം", "Ruchi Tiffin"], "kn": ["ನಿಂತು ತಿನ್ನಿ", "Namma Darshini"], "te": ["నిలబడి తినండి", "Manchi Tiffin"], "hi": ["खड़े खड़े खाओ", "Jhatpat Khana"]}
const SOUTH := [["Two idli, one vada", 50, 0.35], ["Masala dosa", 70, 0.45], ["Pongal with sambar", 60, 0.45], ["Filter coffee", 20, 0.05]]
const NORTH := [["Chole bhature", 80, 0.50], ["Two samosa, green chutney", 40, 0.30], ["Poha with lemon", 45, 0.35], ["Ginger tea", 15, 0.05]]
const LOOKS := ["man_shirt", "woman_kurta", "man_tee", "woman_sari", "man_shirt", "man_veshti"]
const TALK := ["Token, token! Two dosa ready!", "One coffee, strong!", "Careful, hot plate!", "Chutney is there, take, take.", "Who ordered idli? Token forty-two!"]
var F: Fair
var s: Fair.Site
var main: Node
var y := 0.0                           # the floor
var token := []                        # the dish you paid for
var plate := []                        # the dish in your hand
var _pay: Fair.Spot
var _take: Fair.Spot
var _eat: Array[Fair.Spot] = []
var guests: Array = []                 # {p, table, side, st, t, way}
var eaten := 0
var _r := RandomNumberGenerator.new()
static func place(f: Fair) -> void:
	if World.P.head.kind in ["ruins", "island", "village"]: return
	var dice := f._r.state; f._r.seed = hash(World.P.id) + 4711; var at := Vector3.INF; for q in [[25.0, 300.0, 0.10], [25.0, 800.0, 0.14], [40.0, 1800.0, 0.20]]: if at == Vector3.INF: at = f.free_land(6.0, q[0], q[1], q[2])
	if at != Vector3.INF: var t := Fair.Site.new(); t.kind = "standeat"; t.r = 6.0; t.fair = f; t.name_ = "Stand-up tiffin"; t.position = at; t.process_mode = Node.PROCESS_MODE_PAUSABLE; f.add_child(t); f.sites.append(t); f._level(t); _face(t); var n := StandEat.new(); n.F = f; n.main = f.main; n.s = t; t.add_child(n); n._build()
	f._r.state = dice
static func here(m: Node) -> StandEat:
	var t: Fair.Site = m.fair.site("standeat"); if t == null: return null
	for c in t.get_children(): if c is StandEat: return c
	return null
## The open side looks to the nearest street.
static func _face(t: Fair.Site) -> void:
	var e := World.P.nearest(t.position, 8, 3); if e[0] < 0: return
	var d: Vector3 = World.P.along(e[0], e[1])[0] - t.position; t.rotation.y = atan2(d.x, d.z)
static func lang() -> String: return Local.LANG.get(World.P.head.get("state", ""), "hi") if World.P else "hi"
static func dishes() -> Array: return SOUTH if lang() in ["ta", "ml", "kn", "te"] else NORTH
func _floor() -> float:      # above every corner of the ground below it
	var h := -INF; for x in [-3.9, 0.0, 3.9]: for z in [-3.1, 0.0, 3.3]: var g: Vector3 = s.global_transform * Vector3(x, 0, z); h = maxf(h, World.P.height(g.x, g.z) - s.global_position.y)
	return h + 0.14
func _build() -> void:
	_r.seed = hash(World.P.id) + 12; y = _floor(); var b := MeshBuilder.new(); var st := Color(0.80, 0.82, 0.84); var wall := Color(0.96, 0.90, 0.72); var red := Color(0.66, 0.10, 0.08)
	b.box("tile", Vector3(0, y - 0.45, 0.1), Vector3(8.0, 0.9, 6.6), Color(0.56, 0.42, 0.33), "fblrt")
	b.box("tile", Vector3(0, y + 1.5, -3.05), Vector3(8.0, 3.0, 0.14), Color(0.95, 0.95, 0.92), "fb"); for sx in [-1.0, 1.0]: b.box("plaster", Vector3(sx * 3.93, y + 1.5, -2.1), Vector3(0.14, 3.0, 2.0), wall, "fblr")
	for sx in [-3.85, 0.0, 3.85]: if sx != 0.0: b.lathe("metal", Vector3(sx, y, 3.2), [Vector2(0.06, 0), Vector2(0.06, 3.0)], 10, st)
	b.box("plaster", Vector3(0, y + 3.1, 0.15), Vector3(8.5, 0.2, 7.0), wall.lightened(0.1), "fblrtd"); b.box("plaster", Vector3(0, y + 3.1, 3.66), Vector3(8.52, 0.24, 0.05), red, "fblrtd")
	# --- the steel counter, the hot plate, the big pots, the cash desk
	b.box("metal", Vector3(0.7, y + 0.50, -1.15), Vector3(5.6, 1.0, 0.66), st.darkened(0.08), "fblr"); b.box("metal", Vector3(0.7, y + 1.02, -1.15), Vector3(5.8, 0.05, 0.80), st, "fblrtd"); b.box("tile", Vector3(0.7, y + 0.5, -0.81), Vector3(5.6, 0.72, 0.02), red, "f")
	b.box("wood", Vector3(-3.0, y + 0.55, -1.05), Vector3(1.2, 1.1, 0.7), Color(0.42, 0.25, 0.13), "fblrt"); b.box("gloss", Vector3(-3.0, y + 1.22, -1.15), Vector3(0.36, 0.24, 0.22), Color(0.10, 0.10, 0.11), "fblrt"); b.box("screen", Vector3(-3.0, y + 1.25, -1.265), Vector3(0.28, 0.14, 0.01), Color(0.3, 0.8, 0.5), "b"); b.lathe("metal", Vector3(-2.60, y + 1.10, -0.9), [Vector2(0.012, 0), Vector2(0.008, 0.16), Vector2(0, 0.16)], 6, st)
	for i in 5: b.box("linen", Vector3(-2.60, y + 1.115 + i * 0.008, -0.9), Vector3(0.09, 0.003, 0.06), Color(1, 0.94, 0.70), "fblrt")
	b.box("metal", Vector3(-0.6, y + 0.45, -2.55), Vector3(1.8, 0.9, 0.7), st.darkened(0.2), "fblrt"); b.box("metal", Vector3(-0.6, y + 0.93, -2.55), Vector3(1.6, 0.05, 0.62), Color(0.07, 0.07, 0.07), "fblrt"); for i in 2: b.lathe("cloth", Vector3(-0.98 + i * 0.75, y + 0.958, -2.55), [Vector2(0.27, 0), Vector2(0.26, 0.008), Vector2(0, 0.010)], 22, Color(0.93, 0.70, 0.36))
	for i in 3: b.lathe("metal", Vector3(1.0 + i * 0.75, y + 0.9, -2.6), [Vector2(0.24, 0), Vector2(0.28, 0.06), Vector2(0.28, 0.40), Vector2(0.30, 0.42), Vector2(0.18, 0.47), Vector2(0.03, 0.50), Vector2(0.0, 0.54)], 20, [st, Color(0.78, 0.55, 0.22), st][i])
	b.box("metal", Vector3(1.75, y + 0.45, -2.6), Vector3(2.4, 0.9, 0.66), st.darkened(0.2), "fblrt")
	for i in 7: b.lathe("gloss", Vector3(2.9, y + 1.05 + i * 0.014, -1.15), [Vector2(0.06, 0), Vector2(0.115, 0.012), Vector2(0, 0.010)], 18, Color(0.93, 0.94, 0.95))
	for i in 3: b.lathe("metal", Vector3(1.5 + i * 0.28, y + 1.045, -1.02), [Vector2(0.09, 0), Vector2(0.11, 0.10), Vector2(0.10, 0.10), Vector2(0.09, 0.07), Vector2(0, 0.07)], 16, st); b.lathe("cloth", Vector3(1.5 + i * 0.28, y + 1.12, -1.02), [Vector2(0.094, 0), Vector2(0, 0.012)], 14, [Color(0.93, 0.92, 0.86), Color(0.70, 0.18, 0.08), Color(0.35, 0.55, 0.20)][i])
	# --- high round tables with a foot ring; the basin; the bin
	for i in TABLES.size():
		var t: Vector3 = TABLES[i] + Vector3.UP * y; b.lathe("metal", t, [Vector2(0.26, 0), Vector2(0.26, 0.02), Vector2(0.035, 0.05), Vector2(0.035, H - 0.06), Vector2(0.12, H - 0.03)], 18, st.darkened(0.12)); b.lathe("metal", t, [Vector2(0.10, H - 0.03), Vector2(0.415, H - 0.03), Vector2(0.43, H - 0.015), Vector2(0.415, H), Vector2(0, H)], 28, st.darkened(0.38))
		for k in 12: var a := TAU * k / 12; var e := TAU * (k + 1) / 12; var p := Vector3(cos(a) * 0.22, 0.24, sin(a) * 0.22); var q := Vector3(cos(e) * 0.22, 0.24, sin(e) * 0.22); b.quad("metal", t + q - Vector3(0, 0.012, 0), t + p - Vector3(0, 0.012, 0), t + p + Vector3(0, 0.012, 0), t + q + Vector3(0, 0.012, 0), st)
		b.lathe("gloss", t + Vector3(0.02, H, 0.03), [Vector2(0.035, 0), Vector2(0.040, 0.10), Vector2(0.034, 0.10), Vector2(0, 0.08)], 12, Color(0.75, 0.10, 0.08) if i % 2 else Color(0.90, 0.90, 0.92))
		for k in 2: var d := -1.0 if k == 0 else 1.0; _dish(b, t + Vector3(d * 0.24, H, -0.02), i + k)
	b.box("tile", Vector3(3.55, y + 0.42, 0.1), Vector3(0.5, 0.84, 0.9), Color(0.90, 0.92, 0.93), "fblrt"); b.lathe("gloss", Vector3(3.52, y + 0.85, 0.1), [Vector2(0.20, 0), Vector2(0.22, 0.03), Vector2(0.17, 0.03), Vector2(0, -0.0)], 20, Color(0.97, 0.97, 0.97)); b.box("metal", Vector3(3.74, y + 1.06, 0.1), Vector3(0.04, 0.40, 0.04), st, "fblrt"); b.box("metal", Vector3(3.66, y + 1.22, 0.1), Vector3(0.18, 0.03, 0.03), st, "fblrtd")
	b.lathe("paint", Vector3(3.5, y, 2.6), [Vector2(0.20, 0), Vector2(0.24, 0.60), Vector2(0.21, 0.60), Vector2(0.18, 0.1), Vector2(0, 0.1)], 16, Color(0.10, 0.36, 0.20))
	# --- lamps, boards
	for x in [-2.4, 0.0, 2.4]: b.box("room_light", Vector3(x, y + 2.98, 0.9), Vector3(1.2, 0.05, 0.10), Color(1.0, 0.95, 0.82), "fblrd")
	b.box("room_light", Vector3(0.9, y + 2.30, -2.955), Vector3(4.4, 1.0, 0.03), Color(0.98, 0.93, 0.78) * 0.55, "f"); b.box("signpaint", Vector3(0, y + 3.62, 3.55), Vector3(8.0, 0.84, 0.10), red, "fblrt"); F._mesh(s, b)
	var n: Array = NAMES.get(lang(), NAMES.hi); _word(n[0], Vector3(-1.9, y + 3.62, 3.61), 3.7, 0.50, Color(1.0, 0.90, 0.45)); _word(n[1], Vector3(1.9, y + 3.74, 3.61), 3.5, 0.40, Color(1, 1, 0.95)); _word("STAND  ·  EAT  ·  GO", Vector3(1.9, y + 3.37, 3.61), 2.4, 0.17, Color(1.0, 0.85, 0.5))
	var D := dishes(); for i in D.size(): _word("%s   ₹%d" % [D[i][0], D[i][1]], Vector3(-0.1 + 2.1 * (i % 2), y + 2.50 - 0.42 * (i / 2), -2.93), 2.05, 0.25, Color(0.35, 0.05, 0.04))
	_word("CASH", Vector3(-3.0, y + 0.72, -0.69), 0.6, 0.18, Color(1, 0.9, 0.6)); _solid(Vector3(0, y - 0.45, 0.1), Vector3(8.0, 0.9, 6.6), 1); _solid(Vector3(0, y - 0.12, 3.6), Vector3(7.0, 0.16, 0.5), 1); _solid(Vector3(0.7, y + 0.6, -1.15), Vector3(5.7, 1.2, 0.7), 16); _solid(Vector3(-3.0, y + 0.6, -1.05), Vector3(1.2, 1.2, 0.7), 16); _solid(Vector3(0, y + 1.5, -3.05), Vector3(8.0, 3.0, 0.2), 16); _solid(Vector3(3.6, y + 0.5, 0.1), Vector3(0.5, 1.0, 0.9), 16)
	for sx in [-1.0, 1.0]: _solid(Vector3(sx * 3.93, y + 1.5, -2.1), Vector3(0.16, 3.0, 2.0), 16)
	for t in TABLES: _solid(t + Vector3.UP * (y + 0.55), Vector3(0.5, 1.1, 0.5), 16)
	for x in [-1.5, 1.5]: var l := OmniLight3D.new(); l.position = Vector3(x, y + 2.7, 0.4); l.light_color = Color(1.0, 0.90, 0.72); l.light_energy = 1.3; l.omni_range = 6.0; l.shadow_enabled = false; l.distance_fade_enabled = true; l.distance_fade_begin = 45.0; l.distance_fade_length = 15.0; add_child(l)
	Tales.smoke(self, Vector3(-0.6, y + 1.0, -2.5), Color(0.95, 0.95, 0.95, 0.20), 0.30, 8, 0.7)
	# --- who works here, who eats here
	for q in [[-3.0, -1.75, "man_shirt", "type"], [-0.6, -1.95, "man_veshti", "fill"], [1.7, -1.85, "man_tee", "fill"]]: var m := F._man(s, q[0], q[1], 0.0 if q[1] != -1.95 else PI, q[2], q[3], 0.0, {"top": Color(0.95, 0.95, 0.93)} if q[3] != "type" else {}); m.position.y = y
	for i in TABLES.size(): for k in 2: if i != 1 or k == 0: _guest(i, k)
	F._voice(s, s.folk[1], "|".join(TALK)); _pay = _spot_(Vector3(-3.0, y, -0.45), ask); _take = _spot_(Vector3(0.9, y, -0.45), fetch); for t in TABLES: _eat.append(_spot_(t + Vector3(0, y, 0.55), eat)); _labels()
func _dish(b: MeshBuilder, p: Vector3, k: int) -> void:
	b.lathe("metal", p, [Vector2(0.09, 0), Vector2(0.125, 0.014), Vector2(0.115, 0.014), Vector2(0, 0.006)], 20, Color(0.84, 0.85, 0.87)); if k % 3 == 2: b.lathe("cloth", p + Vector3(0, 0.008, 0), [Vector2(0.095, 0), Vector2(0.09, 0.010), Vector2(0, 0.012)], 16, Color(0.88, 0.62, 0.28))
	else: for i in 2: b.lathe("linen", p + Vector3(-0.035 + 0.07 * i, 0.010, 0.015), [Vector2(0.038, 0), Vector2(0.042, 0.010), Vector2(0.020, 0.022), Vector2(0, 0.024)], 12, Color(0.97, 0.96, 0.92))
	b.lathe("metal", p + Vector3(0.03, 0.006, -0.07), [Vector2(0.026, 0), Vector2(0.032, 0.022), Vector2(0.027, 0.018), Vector2(0, 0.016)], 10, Color(0.72, 0.34, 0.10))
func _word(t: String, p: Vector3, w: float, h: float, c: Color) -> void:
	var l := Label3D.new(); l.text = t; l.font = Style.font(false, 700); l.font_size = 64; var z := l.font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 64); l.pixel_size = minf(w / maxf(1.0, z.x), h / maxf(1.0, z.y)); l.modulate = c; l.outline_size = 0; l.double_sided = false; l.position = p; l.visibility_range_end = 70.0; add_child(l)
func _solid(c: Vector3, d: Vector3, layer: int) -> void:
	var q := StaticBody3D.new(); q.collision_layer = layer; q.collision_mask = 0; var k := CollisionShape3D.new(); var x := BoxShape3D.new(); x.size = d; k.shape = x; q.position = c; q.add_child(k); add_child(q)
func _spot_(p: Vector3, f: Callable) -> Fair.Spot: var q := Fair.Spot.new(); q.f = f; q.position = p; q.hours = [1]; add_child(q); return q
func _labels() -> void:
	_pay.label = "Buy a token" if token.is_empty() and plate.is_empty() else ""; _take.label = "Give the token: " + String(token[0]).to_lower() if token.size() > 0 else ""; for q in _eat: q.label = "Eat here, standing" if plate.size() > 0 else ""
# --- the player ---------------------------------------------------------------------------------------------------
func ask() -> void:
	var o := []; for d in dishes(): o.append(["%s · ₹%d" % [d[0], d[1]], buy.bind(d)])
	o.append(["Nothing", main.life.close]); main.life.ask("Cash desk", "Tell me. Money first, then the token, then the plate. No chairs, no waiting.", o)
func buy(d: Array) -> void:
	main.life.close(); if not main.life.pay(int(d[1]), "Stand-up tiffin"): return
	token = d; Sfx.play("coin", -8); GameState.toast.emit("Token %d" % _r.randi_range(11, 98), "%s. Give it at the steel counter." % d[0]); _labels()
func fetch() -> void:
	if token.is_empty(): return
	var d := token; token = []; _labels(); main.life._do("talk", 2.0, func(): plate = d; main.player.rig.hold("glass" if float(d[2]) < 0.1 else "plate"); Sfx.play("click", -10, 1.3); GameState.toast.emit(d[0], "Hot. Carry it to one of the high tables."); _labels(), Vector3.INF, s.rotation.y + PI, "He calls your number")
func eat() -> void:
	if plate.is_empty(): return
	var d := plate; var tea := float(d[2]) < 0.1; main.life._do("drink" if tea else "eat", 4.5, func():
		plate = []; eaten += 1; main.player.rig.hold(""); main.life.eat(float(d[2]), 15.0); Living.book().thirst = maxf(0.0, Living.thirst() - (0.35 if tea else 0.15)); GameState.count("standeat"); _labels(), Vector3.INF, s.rotation.y + PI, "Standing, like everybody")
# --- the others ---------------------------------------------------------------------------------------------------
func _at(t: int, k: int) -> Vector3: return TABLES[t] + Vector3((-0.66 if k == 0 else 0.66), y, 0)
func _guest(t: int, k: int) -> void:
	var p := F._man(s, 0, 0, PI / 2 if k == 0 else -PI / 2, LOOKS[_r.randi() % LOOKS.size()], "eat"); p.position = _at(t, k); guests.append({"p": p, "table": t, "side": k, "st": "eat", "t": _r.randf_range(8.0, 45.0), "way": []})
func _process(dt: float) -> void:
	if not s.visible: return
	for g in guests:
		var p: Interior.Person = g.p; if g.way.size() > 0:
			if p.go == Vector3.INF: var w: Vector3 = g.way.pop_front(); p.go = w
			continue
		if p.go != Vector3.INF: continue
		g.t -= dt; if g.t > 0: continue
		match g.st:
			"eat": g.st = "wash"; g.t = 3.0; p.act = ""; g.way = [_aisle(g), Vector3(3.0, y, 0.1)]
			"wash": p.yaw = PI / 2; p.act = "wipe"; g.st = "go"; g.t = 3.0
			"go": p.act = ""; g.st = "away"; g.t = 0.2; g.way = [Vector3(3.15, y, 2.2), Vector3(3.0, y, 3.3)]
			"away": p.visible = false; g.st = "come"; g.t = _r.randf_range(3.0, 9.0)
			"come":      # somebody else, by the other side, first to the counter
				_dress(g); g.st = "order"; g.t = 2.5; g.p.position = Vector3(-3.3, y, 3.3); g.way = [Vector3(-3.3, y, 0.1), Vector3(-0.2 + g.side * 0.8, y, -0.30)]
			"order": p.yaw = PI; p.act = "talk"; g.st = "carry"; g.t = 2.0
			"carry": p.act = ""; p.rig.hold("plate"); g.st = "stand"; g.t = 0.0; g.way = [_aisle(g), _at(g.table, g.side)]
			"stand": p.yaw = PI / 2 if g.side == 0 else -PI / 2; p.act = "eat"; p.rig.hold(""); g.st = "eat"; g.t = _r.randf_range(22.0, 50.0)
func _aisle(g: Dictionary) -> Vector3: var a := _at(g.table, g.side); return Vector3(a.x, y, 0.1)
func _dress(g: Dictionary) -> void:
	var old: Interior.Person = g.p; s.folk.erase(old); old.queue_free(); var p := F._man(s, 0, 0, 0.0, LOOKS[_r.randi() % LOOKS.size()]); g.p = p
