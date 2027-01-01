class_name RestStop extends StandEat
## The rest stop beside a hill road, open day and night: ginger tea from the black kettle, chocolate made in the back room, a fire to warm the hands, and a rail for the bikes.
const HILLS := ["munnar", "ooty", "kodaikanal", "darjeeling", "shimla", "manali", "srinagar", "gulmarg", "leh"]
const TREATS := [["Ginger tea", 20, 0.05], ["Maggi with vegetables", 60, 0.45], ["Bread omelette", 50, 0.40]]
const SWEET := [["walnut", "Walnut chocolate", 120], ["fig", "Fig and honey chocolate", 140], ["dark", "Dark chocolate with pepper", 110]]
const RIDERS := ["Six hours from home, and my hands are ice.", "Next bend is bad. Gravel. Go slow.", "First tea, then the pass.", "My chain sings. Is that good?", "You ride alone? Ride with us to the top."]
var bikes: Array = []
var warm := 0.0
static func place(f: Fair) -> void:
	if not World.P.id in HILLS: return
	var dice := f._r.state; f._r.seed = hash(World.P.id) + 815; var at := Vector3.INF; for q in [[30.0, 420.0, 0.14], [30.0, 1100.0, 0.20], [30.0, 2200.0, 0.30]]: if at == Vector3.INF: at = f.free_land(7.0, q[0], q[1], q[2])
	if at != Vector3.INF: var t := Fair.Site.new(); t.kind = "reststop"; t.r = 7.0; t.fair = f; t.name_ = "Riders' rest"; t.position = at; t.process_mode = Node.PROCESS_MODE_PAUSABLE; f.add_child(t); f.sites.append(t); f._level(t); _face(t); var n := RestStop.new(); n.F = f; n.main = f.main; n.s = t; t.add_child(n); n._build()
	f._r.state = dice
static func at(m: Node) -> RestStop:
	var t: Fair.Site = m.fair.site("reststop"); if t == null: return null
	for c in t.get_children(): if c is RestStop: return c
	return null
func _build() -> void:
	_r.seed = hash(World.P.id) + 15; y = _floor(); var b := MeshBuilder.new(); var log_ := Color(0.42, 0.26, 0.14); var dk := Color(0.24, 0.14, 0.08); var tin := Color(0.50, 0.13, 0.10); var st := Color(0.80, 0.82, 0.84)
	b.box("ballast", Vector3(0, y - 0.45, 0.0), Vector3(8.2, 0.9, 6.6), Color(0.52, 0.49, 0.45), "fblr"); b.box("wood", Vector3(0, y - 0.03, 0.0), Vector3(8.2, 0.06, 6.6), log_.lightened(0.12), "t")
	# --- log walls behind and beside, posts in front, a steep tin roof with beams under it
	for i in 9: var h := 0.15 + i * 0.29; b.box("wood", Vector3(0, y + h, -3.05), Vector3(8.0, 0.27, 0.20), log_.darkened(0.08 * (i % 3)), "fbtd"); for sx in [-1.0, 1.0]: b.box("wood", Vector3(sx * 3.9, y + h, -1.9), Vector3(0.20, 0.27, 2.5), log_.darkened(0.08 * ((i + 1) % 3)), "lrtdf")
	for sx in [-3.9, 3.9]: b.box("wood", Vector3(sx, y + 1.35, 2.9), Vector3(0.16, 2.7, 0.16), dk, "fblr"); b.box("wood", Vector3(sx, y + 1.35, -0.65), Vector3(0.16, 2.7, 0.16), dk, "fblr")
	for z in [-3.05, -0.65, 2.9]: b.box("wood", Vector3(0, y + 2.74, z), Vector3(8.2, 0.18, 0.16), dk, "fblrtd")
	for k in [-1.0, 1.0]:
		var e := Vector3(0, y + 2.70, k * 3.75); var t := Vector3(0, y + 4.35, 0); for u in [[1.0, tin], [-1.0, tin.darkened(0.35)]]:
			var a := e + Vector3(-4.5, 0, 0); var c := e + Vector3(4.5, 0, 0); var d := t + Vector3(4.5, 0, 0); var g := t + Vector3(-4.5, 0, 0); var dn := Vector3(0, 0 if u[0] > 0 else -0.05, 0)
			if (k > 0) == (u[0] > 0): b.quad("metal", a + dn, c + dn, d + dn, g + dn, u[1])
			else: b.quad("metal", c + dn, a + dn, g + dn, d + dn, u[1])
		for i in 15: var x := -4.3 + i * 0.614; var m := (e + t) / 2 + Vector3(x, 0.03, 0); b.xf = Transform3D(Basis(Vector3.RIGHT, k * atan2(1.65, 3.75)), m); b.box("metal", Vector3.ZERO, Vector3(0.05, 0.05, 4.05), tin.darkened(0.12), "fblrt"); b.xf = Transform3D()
	for sx in [-3.95, 3.95]: for q in [[-3.0, 2.9]]: var g0 := Vector3(sx, y + 2.8, q[0]); var g1 := Vector3(sx, y + 2.8, q[1]); var gt := Vector3(sx, y + 4.2, 0); b.quad("wood", g0, g1, gt, gt, log_.darkened(0.15)); b.quad("wood", g1, g0, gt, gt, log_.darkened(0.3))
	# --- the counter: planks, glass jars, slabs of chocolate under a pane, the stove with the black kettle
	b.box("wood", Vector3(0.4, y + 0.5, -0.9), Vector3(5.8, 1.0, 0.6), log_, "fblr"); b.box("wood", Vector3(0.4, y + 1.02, -0.9), Vector3(6.1, 0.06, 0.78), dk, "fblrtd")
	for i in 10: b.box("wood", Vector3(-2.2 + i * 0.58, y + 0.5, -0.59), Vector3(0.03, 0.96, 0.02), dk, "flr")
	for i in 3:
		var x := -1.55 + i * 0.95; b.box("wood", Vector3(x, y + 1.08, -0.9), Vector3(0.84, 0.05, 0.52), log_.lightened(0.2), "fblrt"); for a in 4: for c in 3: b.box("gloss", Vector3(x - 0.29 + a * 0.19, y + 1.13, -1.06 + c * 0.16), Vector3(0.17, 0.05, 0.14), [Color(0.24, 0.11, 0.05), Color(0.36, 0.18, 0.08), Color(0.13, 0.06, 0.04)][i], "fblrt"); if (a + c) % 2 == 0: b.box("cloth", Vector3(x - 0.29 + a * 0.19, y + 1.165, -1.06 + c * 0.16), Vector3(0.05, 0.02, 0.04), [Color(0.72, 0.52, 0.30), Color(0.62, 0.24, 0.30), Color(0.05, 0.05, 0.05)][i], "fblrt")
		_word("%s  ₹%d" % [SWEET[i][1], SWEET[i][2]], Vector3(x, y + 0.84, -0.575), 0.82, 0.11, Color(1, 0.93, 0.76))
	for i in 4: var j := Vector3(1.45 + i * 0.24, y + 1.05, -1.02); b.lathe("gloss", j, [Vector2(0.085, 0), Vector2(0.095, 0.02), Vector2(0.095, 0.20), Vector2(0.06, 0.23)], 14, [Color(0.85, 0.60, 0.28), Color(0.80, 0.30, 0.16), Color(0.55, 0.34, 0.16), Color(0.92, 0.82, 0.58)][i]); b.lathe("paint", j + Vector3(0, 0.23, 0), [Vector2(0.07, 0), Vector2(0.07, 0.05), Vector2(0, 0.05)], 14, tin)
	b.box("metal", Vector3(2.85, y + 1.11, -0.9), Vector3(0.62, 0.12, 0.5), Color(0.12, 0.12, 0.13), "fblrt"); b.lathe("metal", Vector3(2.85, y + 1.17, -0.9), [Vector2(0.15, 0), Vector2(0.19, 0.05), Vector2(0.18, 0.16), Vector2(0.09, 0.24), Vector2(0.03, 0.26), Vector2(0.025, 0.30), Vector2(0, 0.30)], 20, Color(0.07, 0.07, 0.075)); b.box("metal", Vector3(2.62, y + 1.33, -0.9), Vector3(0.17, 0.035, 0.035), Color(0.07, 0.07, 0.075), "fblrtd")
	for i in 5: b.lathe("gloss", Vector3(2.25 + 0.09 * (i % 3), y + 1.05, -0.72 - 0.1 * (i / 3)), [Vector2(0.026, 0), Vector2(0.033, 0.085), Vector2(0.028, 0.085), Vector2(0, 0.07)], 10, Color(0.62, 0.36, 0.18))
	for k in 3: b.box("wood", Vector3(0, y + 1.1 + k * 0.5, -2.82), Vector3(6.8, 0.04, 0.28), dk, "fblrtd"); for i in 15: b.box("carton", Vector3(-3.1 + i * 0.44, y + 1.24 + k * 0.5, -2.82), Vector3(0.30, 0.24 - 0.05 * ((i + k) % 3), 0.18), Color.from_hsv(fposmod(0.03 + 0.13 * ((i * 7 + k * 3) % 8), 1.0), 0.62, 0.62), "flrt")
	# --- two benches at the fire, the rail with the bikes, a row of stones to the road
	for q in [[-2.55, 1.35, 0.0], [-0.75, 2.45, PI / 2]]: b.xf = Transform3D(Basis(Vector3.UP, q[2] + PI / 2), Vector3(q[0] - (0.55 if q[2] == 0.0 else 0.0), y, q[1])); b.box("wood", Vector3(0, 0.42, 0), Vector3(1.5, 0.07, 0.36), log_.lightened(0.08), "fblrtd"); for sx in [-0.6, 0.6]: b.box("wood", Vector3(sx, 0.2, 0), Vector3(0.1, 0.4, 0.3), dk, "fblr")
	b.xf = Transform3D(); b.lathe("metal", Vector3(-1.55, y, 1.35), [Vector2(0.16, 0), Vector2(0.20, 0.10), Vector2(0.42, 0.30), Vector2(0.44, 0.34), Vector2(0.38, 0.32), Vector2(0, 0.18)], 20, Color(0.16, 0.15, 0.15))
	for x in [1.2, 2.2, 3.2]: b.box("metal", Vector3(x, y + 1.9, 2.9), Vector3(0.02, 0.5, 0.02), dk, "fblr")
	for i in 7: b.lathe("ballast", Vector3(-3.9 + i * 1.3, y - 0.30, 3.5), [Vector2(0.2, 0), Vector2(0.18, 0.28), Vector2(0, 0.34)], 8, Color(0.92, 0.92, 0.90) if i % 2 else Color(0.72, 0.10, 0.08))
	b.box("signpaint", Vector3(0, y + 3.15, 3.60), Vector3(6.4, 0.86, 0.09), Color(0.10, 0.20, 0.13), "fblrt"); b.box("room_light", Vector3(0, y + 2.60, 1.2), Vector3(0.9, 0.05, 0.10), Color(1.0, 0.86, 0.58), "fblrd"); F._mesh(s, b)
	_word("RIDERS' REST", Vector3(0, y + 3.30, 3.66), 5.2, 0.46, Color(1.0, 0.86, 0.42)); _word("ginger tea  ·  home-made chocolate  ·  open day and night", Vector3(0, y + 2.92, 3.66), 5.8, 0.20, Color(0.95, 0.95, 0.88))
	_solid(Vector3(0, y - 0.45, 0), Vector3(8.2, 0.9, 6.6), 1); _solid(Vector3(0, y - 0.16, 3.5), Vector3(8.0, 0.16, 0.6), 1); _solid(Vector3(0.4, y + 0.6, -0.9), Vector3(6.0, 1.2, 0.7), 16); _solid(Vector3(0, y + 1.5, -3.05), Vector3(8.0, 3.0, 0.24), 16); for sx in [-1.0, 1.0]: _solid(Vector3(sx * 3.9, y + 1.5, -1.9), Vector3(0.24, 3.0, 2.5), 16)
	Outdoors.fire(self, Vector3(-1.55, y + 0.20, 1.35)); Tales.smoke(self, Vector3(2.62, y + 1.40, -0.9), Color(0.96, 0.96, 0.96, 0.26), 0.16, 10, 0.5)
	var l := OmniLight3D.new(); l.position = Vector3(0.8, y + 2.45, 0.2); l.light_color = Color(1.0, 0.82, 0.55); l.light_energy = 1.5; l.omni_range = 7.0; l.shadow_enabled = false; l.distance_fade_enabled = true; l.distance_fade_begin = 50.0; add_child(l)
	var wool := {"top": Color(0.48, 0.12, 0.14)}; var boss := F._man(s, 0.2, -1.75, 0.0, "woman_elder", "fill", 0.0, wool); boss.position.y = y; var boy := F._man(s, 2.5, -1.75, 0.0, "man_work", "fill", 0.0, {"top": Color(0.16, 0.26, 0.38)}); boy.position.y = y
	for q in [[-3.1, 1.35, PI / 2, 0.42], [-0.75, 2.45, PI * 1.2, 0.42]]: var m := F._man(s, q[0], q[1], q[2], ["man_tee", "woman_tee"][int(q[0] > -2)], "drink", 1.0, {"top": Color(0.08, 0.08, 0.09), "bottom": Color(0.14, 0.16, 0.20)}); m.position.y = y
	F._voice(s, boss, "Tea, tea! Sit near the fire!|Chocolate, from my own kitchen, try!|Where are you coming from? In this cold!|Open all night, my dear. The road does not sleep."); F._voice(s, s.folk[2], "|".join(RIDERS))
	for q in [["thump" if Vehicle.SPECS.has("thump") else "bike", 1.0, Color(0.06, 0.07, 0.07)], ["cruiser", 2.15, Color(0.10, 0.20, 0.14)], ["trail" if Vehicle.SPECS.has("trail") else "bike", 3.3, Color(0.75, 0.30, 0.06)]]:
		var v := Vehicle.model(q[0], q[2], false); add_child(v); v.position = Vector3(q[1], y + 0.02, 1.65); v.rotation = Vector3(0, PI + 0.22, 0.13); bikes.append(v); _solid(Vector3(q[1], y + 0.5, 1.65), Vector3(0.5, 1.0, 1.9), 16)
	_pay = _spot_(Vector3(2.5, y, -0.25), ask); _take = _spot_(Vector3(-0.6, y, -0.25), sweets); _eat.append(_spot_(Vector3(-1.45, y, 2.05), sit)); _pay.label = "Order tea or something hot"; _take.label = "Home-made chocolate"; _eat[0].label = "Warm yourself at the fire"; for q in [_pay, _take, _eat[0]]: q.hours = []
func ask() -> void:
	var o := []; for d in TREATS: o.append(["%s · ₹%d" % [d[0], d[1]], buy.bind(d)])
	o.append(["Nothing", main.life.close]); main.life.ask("Tea maker", "Cold hands? I see it from here. What can I make you?", o)
func buy(d: Array) -> void:
	main.life.close(); if not main.life.pay(int(d[1]), "Riders' rest"): return
	var tea := float(d[2]) < 0.1; Sfx.play("coin", -8); main.player.rig.hold("glass" if tea else "plate"); main.life._do("drink" if tea else "eat", 4.5, func(): main.player.rig.hold(""); main.life.eat(float(d[2]), 15.0); Living.book().thirst = maxf(0.0, Living.thirst() - (0.35 if tea else 0.05)); GameState.energy = minf(1.0, GameState.energy + 0.08); GameState.count("reststop"), Vector3.INF, s.rotation.y + PI, "Steam in the cold air")
func sweets() -> void:
	var o := []; for d in SWEET: o.append(["%s · ₹%d" % [d[1], d[2]], choc.bind(d)])
	o.append(["Only looking", main.life.close]); main.life.ask("Grandmother of the house", "My mother's recipe. The cocoa grows below in the valley. Put a box in your bag, for home.", o)
func choc(d: Array) -> void:
	main.life.close(); if not main.life.pay(int(d[2]), "Home-made chocolate"): return
	Goods.give("choc_" + d[0]); Sfx.play("coin", -8); GameState.count("chocolate"); GameState.toast.emit(d[1], "It is in your bag. Eat it, or give it to somebody you love.")
func sit() -> void:
	var L: Life = main.life; var p := s.to_global(Vector3(-0.75, y + 0.02, 2.05)); var c := s.to_global(Vector3(-1.55, y, 1.35)); L.busy = {"act": "", "left": 9.0, "sit": 1.0, "at": p, "yaw": atan2(c.x - p.x, c.z - p.z), "line": "The fire cracks. Somewhere below a lorry changes gear.", "done": func(): GameState.energy = minf(1, GameState.energy + 0.08); main.living.heal(6); GameState.count("firewarm"); L.skip(0.4)}; L._hold_player()
func _process(_dt: float) -> void: pass
