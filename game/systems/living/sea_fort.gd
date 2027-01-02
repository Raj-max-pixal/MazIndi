class_name SeaFort extends FunFair
## An old fort of red stone at the sea: walls you can walk on, four round bastions, cannons, and in the corner a white and red lighthouse with a turning beam. The stairs are real work, the view pays for it.
const H := 4.6
const A := 15.0                        # half the length of a wall
const LIGHT := Vector3(-8.0, 0, -8.0)
const LH := 24.0
const TALES := ["The Portuguese laid the first stone. Our people laid all the others.", "Three hundred years, and the sea still knocks every morning.", "This cannon has fired twice. Once at a ship, once for a wedding.", "In the month of May the stone is red like chilli powder."]
var beam: Node3D
var ball: Array = []                   # the cannon ball in the air: [node, place, speed]
var up := false
var _told := 0
static func place(f: Fair) -> void:
	if World.P == null or not World.P.sea or World.P.head.kind == "hill": return
	var dice := f._r.state; f._r.seed = hash(World.P.id) + 5501; var best := Vector3.INF; var near := INF; for q in [[60.0, 1200.0, 0.12, false], [60.0, 1900.0, 0.16, true], [300.0, 2600.0, 0.20, true], [300.0, 3000.0, 0.20, true]]:
		var p: Vector3 = f.free_land(21.0, q[0], q[1], q[2], q[3]); if p == Vector3.INF: continue
		var d := _shore(p); if d < near: near = d; best = p
	if best != Vector3.INF and near < 400.0: var t := Fair.Site.new(); t.kind = "seafort"; t.r = 21.0; t.fair = f; t.name_ = "Sea fort"; t.position = best; t.process_mode = Node.PROCESS_MODE_PAUSABLE; f.add_child(t); f.sites.append(t); f._level(t); StandEat._face(t); var n := SeaFort.new(); n.main = f.main; n.s = t; t.add_child(n); n._build()
	f._r.state = dice
static func _shore(p: Vector3) -> float:
	for d in range(20, 400, 20): for k in 16: var q := p + Vector3(sin(k * TAU / 16), 0, cos(k * TAU / 16)) * d; if maxf(absf(q.x), absf(q.z)) < World.P.R and World.P.height(q.x, q.z) < -0.3: return d
	return 999.0
static func at(m: Node) -> SeaFort:
	var t: Fair.Site = m.fair.site("seafort"); if t == null: return null
	for c in t.get_children(): if c is SeaFort: return c
	return null
func _build() -> void:
	wheel.free(); ring.free(); ship.free(); y = -INF; var lo := INF; for x in [-16.0, -8.0, 0.0, 8.0, 16.0]: for z in [-16.0, -8.0, 0.0, 8.0, 16.0]: y = maxf(y, _g(x, z)); lo = minf(lo, _g(x, z))
	var b := MeshBuilder.new(); var R := Color(0.66, 0.27, 0.18); var D := Color(0.50, 0.20, 0.14); var C := Color(0.84, 0.72, 0.58); var deep := y - lo + 1.0; b.box("ground", Vector3(0, y - deep / 2 + 0.03, 0), Vector3(A * 2, deep, A * 2), Color(0.66, 0.52, 0.36), "t"); _solid(Vector3(0, y - 0.97, 0), Vector3(A * 2, 2.0, A * 2), 1)
	var wall := func(c: Vector3, sx: float, sz: float) -> void:
		b.box("stone", Vector3(c.x, y + H / 2 - deep / 2, c.z), Vector3(sx, H + deep, sz), R, "fblr"); b.box("stone", Vector3(c.x, y + H, c.z), Vector3(sx, 0.06, sz), C, "t"); b.box("stone", Vector3(c.x, y + 0.3, c.z), Vector3(sx + 0.24, 0.6, sz + 0.24), D, "fblrt"); _solid(Vector3(c.x, y + H / 2 - deep / 2, c.z), Vector3(sx, H + deep, sz), 17)
	wall.call(Vector3(0, 0, -A), A * 2, 2.6); wall.call(Vector3(-A, 0, 0), 2.6, A * 2); wall.call(Vector3(A, 0, 0), 2.6, A * 2); for sx in [-1.0, 1.0]: wall.call(Vector3(sx * 9.0, 0, A), 13.4, 2.6)
	# battlements on the outer edge, a low curb inside
	for a in 4:
		var B := Basis(Vector3.UP, a * PI / 2); b.xf = Transform3D(B, Vector3.ZERO); for i in 19: var x := -A + 1.4 + i * 1.52; b.box("stone", Vector3(x, y + H + 0.42, A + 1.05), Vector3(0.98, 0.9, 0.5), R.lightened(0.05 * (i % 2)), "fblrt")
		b.box("stone", Vector3(0, y + H + 0.10, A + 1.05), Vector3(A * 2, 0.22, 0.5), D, "fbt"); var c := B * Vector3(0, y + H + 0.5, A + 1.05); var z := B * Vector3(A * 2, 1.0, 0.5); _solid(c, z.abs())
		b.xf = Transform3D()
	for sx in [-1.0, 1.0]: for sz in [-1.0, 1.0]:      # round bastions in the corners
		var c := Vector3(sx * A, y - deep, sz * A); b.lathe("stone", c, [Vector2(4.5, 0), Vector2(4.1, deep + 0.6), Vector2(3.7, deep + H), Vector2(3.95, deep + H + 0.12), Vector2(3.95, deep + H + 0.32), Vector2(3.7, deep + H + 0.32)], 26, R); b.lathe("stone", c, [Vector2(3.75, deep + H + 0.02), Vector2(0, deep + H + 0.03)], 26, C); var q := StaticBody3D.new(); q.collision_layer = 17; q.collision_mask = 0; var cs := CollisionShape3D.new(); var cy := CylinderShape3D.new(); cy.radius = 3.9; cy.height = H + deep; cs.shape = cy; q.position = Vector3(sx * A, y + H / 2 - deep / 2, sz * A); q.add_child(cs); add_child(q)
		for i in 20: var a := TAU * i / 20; var d := Vector3(sin(a), 0, cos(a)); if d.x * sx > -0.35 and d.z * sz > -0.35: b.xf = Transform3D(Basis(Vector3.UP, a), Vector3(sx * A, y + H + 0.45, sz * A) + d * 3.6); b.box("stone", Vector3.ZERO, Vector3(0.72, 0.95, 0.42), R.lightened(0.05 * (i % 2)), "fblrt"); b.xf = Transform3D(); var e := Vector3(sx * A, y + H + 0.5, sz * A) + d * 3.6; _solid(e, Vector3(1.1, 1.0, 1.1))
	# the gate: a deep arch between two round towers, and its name
	b.box("stone", Vector3(0, y + H + 0.1, A), Vector3(4.7, 1.9, 2.8), R, "fblrtd"); _solid(Vector3(0, y + H + 0.1, A), Vector3(4.7, 1.9, 2.8), 17); for i in 12: var p := PI * i / 12; var q := PI * (i + 1) / 12; for zz in [A + 1.42, A - 1.42]: var f := 1.0 if zz > A else -1.0; var u := Vector3(cos(p) * 2.3 * f, y + 3.0 + sin(p) * 1.05, zz); var v := Vector3(cos(q) * 2.3 * f, y + 3.0 + sin(q) * 1.05, zz); b.quad("stone", v, u, Vector3(u.x, y + H + 0.3, zz), Vector3(v.x, y + H + 0.3, zz), D)
	for sx in [-1.0, 1.0]: b.lathe("stone", Vector3(sx * 3.3, y - deep, A + 1.1), [Vector2(1.2, 0), Vector2(1.1, deep + H + 1.6), Vector2(1.35, deep + H + 1.75), Vector2(1.35, deep + H + 2.1), Vector2(0.9, deep + H + 2.5), Vector2(0, deep + H + 3.3)], 18, R.lightened(0.04)); _solid(Vector3(sx * 3.3, y + 3, A + 1.1), Vector3(2.0, 6.5, 2.0))
	_word(Names_.of(World.P.head.name), Vector3(0, y + H + 0.35, A + 1.45), 3.6, 0.5, Color(1.0, 0.90, 0.66), 120.0)
	# the stairs inside go up to the western wall
	var n := 16; for i in n: b.box("stone", Vector3(-A + 2.2, y + H * (i + 0.5) / n / 1.0 - H / 2, 9.0 - i * 0.55), Vector3(1.8, H, 0.55), C.darkened(0.06 * (i % 2)), "fblrt")
	var r := StaticBody3D.new(); r.collision_layer = 1; r.collision_mask = 0; var rc := CollisionShape3D.new(); var rb := BoxShape3D.new(); var L := Vector2(n * 0.55, H).length(); rb.size = Vector3(1.8, 0.3, L + 0.4); rc.shape = rb; r.transform = Transform3D(Basis(Vector3.RIGHT, atan2(H, n * 0.55)), Vector3(-A + 2.2, y + H / 2 - 0.10, 9.25 - n * 0.55 / 2)); r.add_child(rc); add_child(r); _solid(Vector3(-A + 2.2, y + H / 4, 3.0), Vector3(1.8, H / 2, 3.6))
	_lighthouse(b); _cannons(b)
	# the small museum in the yard: three boards and a shaded bench
	for i in 3: var x := 4.0 + i * 2.6; b.box("wood", Vector3(x, y + 1.35, -10.5), Vector3(2.0, 1.3, 0.08), Color(0.30, 0.19, 0.11), "fblrtd"); b.box("linen", Vector3(x, y + 1.35, -10.45), Vector3(1.8, 1.1, 0.02), Color(0.94, 0.90, 0.78), "f"); for e in [-0.8, 0.8]: b.box("wood", Vector3(x + e, y + 0.4, -10.5), Vector3(0.08, 0.9, 0.08), Color(0.30, 0.19, 0.11), "fblr")
	for q in [["1690", "Walls of laterite, two and a half metres thick", 4.0], ["1781", "Forty days of siege. The well never ran dry", 6.6], ["1913", "The first lamp of the lighthouse: coconut oil", 9.2]]: _word(q[0], Vector3(q[2], y + 1.62, -10.43), 1.0, 0.30, Color(0.50, 0.14, 0.08), 40.0); _word(q[1], Vector3(q[2], y + 1.20, -10.43), 1.66, 0.12, Color(0.16, 0.12, 0.10), 25.0)
	var g := _man(3.0, 8.0, 0.4, "man_veshti", "talk"); g.position.y = y; s.fair._voice(s, g, "|".join(TALES)); for q in [[6.6, -8.6, PI, "woman_kurta", "selfie"], [9.0, -8.8, PI, "man_shirt", ""], [-2.0, 2.0, 2.0, "woman_sari", "lookup"]]: var p := _man(q[0], q[1], q[2], q[3], q[4]); p.position.y = y
	_spot(3.0, 9.6, "Ask the watchman about the fort", tell); _spot(LIGHT.x, LIGHT.z + 3.9, "Climb the lighthouse, 112 steps · ₹10", climb); _put(self, b, 800.0)
class Names_:
	static func of(n: String) -> String: return n.to_upper() + " FORT"
func _lighthouse(b: MeshBuilder) -> void:
	var o := Vector3(LIGHT.x, y, LIGHT.z); var n := 8
	for i in n: var t0 := float(i) / n; var t1 := float(i + 1) / n; b.lathe("plaster", o, [Vector2(lerpf(2.5, 1.45, t0), t0 * LH), Vector2(lerpf(2.5, 1.45, t1), t1 * LH)], 28, Color(0.96, 0.95, 0.92) if i % 2 else Color(0.78, 0.10, 0.08))
	b.lathe("plaster", o, [Vector2(2.9, 0), Vector2(2.9, 0.5), Vector2(2.5, 0.5)], 28, Color(0.90, 0.88, 0.82)); b.box("paint", o + Vector3(0, 1.15, 2.42), Vector3(1.1, 2.2, 0.16), Color(0.10, 0.30, 0.22), "fblrt"); for i in 4: b.box("flat", o + Vector3(0, 5.0 + i * 5.2, lerpf(2.5, 1.45, (5.0 + i * 5.2) / LH) - 0.02), Vector3(0.55, 1.0, 0.10), Color(0.10, 0.14, 0.20), "fblrt")
	b.lathe("concrete", o, [Vector2(1.45, LH - 0.7), Vector2(2.35, LH - 0.1), Vector2(2.35, LH + 0.1), Vector2(0, LH + 0.1)], 28, Color(0.94, 0.93, 0.90)); for i in 24: var a := TAU * i / 24; var d := Vector3(sin(a), 0, cos(a)); b.box("metal", o + d * 2.25 + Vector3(0, LH + 0.6, 0), Vector3(0.04, 1.0, 0.04), Color(0.80, 0.12, 0.10), "fblr")
	for h in [0.6, 1.1]: for i in 24: var a := TAU * i / 24; var e := TAU * (i + 1) / 24; TempleKit._limb(b, o + Vector3(sin(a) * 2.25, LH + h, cos(a) * 2.25), o + Vector3(sin(e) * 2.25, LH + h, cos(e) * 2.25), 0.025, 0.025, 5, Color(0.80, 0.12, 0.10), "metal")
	for i in 8: var a := TAU * i / 8; b.box("metal", o + Vector3(sin(a) * 1.0, LH + 1.2, cos(a) * 1.0), Vector3(0.07, 2.2, 0.07), Color(0.14, 0.15, 0.16), "fblr")
	b.lathe("gloss", o, [Vector2(1.3, LH + 2.3), Vector2(1.25, LH + 2.45), Vector2(0.7, LH + 3.0), Vector2(0.12, LH + 3.3), Vector2(0.05, LH + 4.2), Vector2(0, LH + 4.3)], 20, Color(0.78, 0.10, 0.08)); b.lathe("bulb", o, [Vector2(0.0, LH + 0.9), Vector2(0.34, LH + 1.0), Vector2(0.42, LH + 1.35), Vector2(0.34, LH + 1.7), Vector2(0, LH + 1.8)], 14, Color(1.0, 0.95, 0.75)); var c := StaticBody3D.new(); c.collision_layer = 17; c.collision_mask = 0; var cs := CollisionShape3D.new(); var cy := CylinderShape3D.new(); cy.radius = 2.3; cy.height = LH; cs.shape = cy; c.position = o + Vector3(0, LH / 2 + 0.1, 0); c.add_child(cs); add_child(c)
	for i in 12: var a := TAU * i / 12; _solid(o + Vector3(sin(a) * 2.35, LH + 0.8, cos(a) * 2.35), Vector3(0.5, 1.4, 0.5), 17)
	beam = Node3D.new(); beam.position = o + Vector3(0, LH + 1.35, 0); add_child(beam); var m := MeshBuilder.new(); for k in 2: var f := 1.0 if k == 0 else -1.0; for i in 10: var a := TAU * i / 10; var e := TAU * (i + 1) / 10; m.quad("flat", Vector3(cos(a) * 0.35, sin(a) * 0.35, 0.5 * f), Vector3(cos(e) * 0.35, sin(e) * 0.35, 0.5 * f), Vector3(cos(e) * 6.0, sin(e) * 4.0 - 2.0, 120.0 * f), Vector3(cos(a) * 6.0, sin(a) * 4.0 - 2.0, 120.0 * f), Color.WHITE)
	var q := MeshInstance3D.new(); q.mesh = m.commit(); q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; q.material_override = Mats.shader("shader_type spatial; render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled; varying float l; void vertex(){ l=abs(VERTEX.z)/120.0; } void fragment(){ float e=pow(abs(dot(normalize(NORMAL),VIEW)),1.6); ALBEDO=vec3(1.0,0.93,0.72)*0.22*pow(1.0-l,1.7)*e; }"); q.visibility_range_end = 900.0; beam.add_child(q)
func _cannons(b: MeshBuilder) -> void:
	for q in [[-5.0, 0], [0.0, 1], [5.0, 2], [10.0, 3]]:
		var o := Vector3(q[0], y + H + 0.03, -A + 0.1); for sx in [-0.42, 0.42]: for z in [-0.35, 0.45]: var k := b.xf; b.xf = Transform3D(Basis(Vector3.BACK, PI / 2), o + Vector3(sx + 0.05, 0.28, z)); b.lathe("wood", Vector3.ZERO, [Vector2(0, 0), Vector2(0.27, 0), Vector2(0.27, 0.10), Vector2(0, 0.10)], 14, Color(0.34, 0.20, 0.11)); b.xf = k
		b.box("wood", o + Vector3(0, 0.48, 0.05), Vector3(0.62, 0.22, 1.25), Color(0.44, 0.27, 0.15), "fblrtd"); var k := b.xf; b.xf = Transform3D(Basis(Vector3.RIGHT, -PI / 2 + 0.06), o + Vector3(0, 0.82, 0.75)); b.lathe("metal", Vector3.ZERO, [Vector2(0, -0.14), Vector2(0.07, -0.12), Vector2(0.05, -0.04), Vector2(0.20, 0), Vector2(0.23, 0.10), Vector2(0.20, 0.35), Vector2(0.17, 1.2), Vector2(0.14, 2.0), Vector2(0.18, 2.08), Vector2(0.17, 2.2), Vector2(0.10, 2.2), Vector2(0.09, 1.9), Vector2(0, 1.9)], 18, Color(0.10, 0.12, 0.11)); b.xf = k
	for i in 10: TempleKit._ball(b, Vector3(2.5 + (i % 4) * 0.25 - (0.12 if i > 3 else 0.0) * 0.0, y + H + 0.14 + (0.22 if i > 5 else 0.0), -A + 0.9 + 0.25 * ((i / 4) % 2)), Vector3.ONE * 0.13, Color(0.08, 0.09, 0.09), 10, "metal")
	var s_ := Fair.Spot.new(); s_.label = "Fire the old cannon · ₹50"; s_.f = fire; s_.position = Vector3(0, y + H + 0.1, -A + 1.15); add_child(s_)
func tell() -> void: main.hud.caption("Watchman", TALES[_told % TALES.size()], 5.0); _told += 1; if _told == TALES.size(): GameState.count("fortlore")
func climb() -> void:
	main.life.close(); if not main.life.pay(10, "Lighthouse"): return
	main.hud.fade_to(func(): main.player.teleport(to_global(Vector3(LIGHT.x, y + LH + 0.15, LIGHT.z + 1.75)), global_rotation.y); main.player.cam.yaw = global_rotation.y + PI; up = true; GameState.energy = maxf(0.05, GameState.energy - 0.06); GameState.count("lighthouse"); GameState.toast.emit("112 steps", "Your knees say no, your eyes say yes. [E] takes you down again.")) if main.hud.has_method("fade_to") else _top()
	if get_node_or_null("down") == null: var q := Fair.Spot.new(); q.name = "down"; q.label = "Down the stairs"; q.f = func(): main.life.close(); up = false; main.player.teleport(to_global(Vector3(LIGHT.x, y + 0.2, LIGHT.z + 4.2)), global_rotation.y); q.position = Vector3(LIGHT.x, y + LH + 0.1, LIGHT.z + 1.75); add_child(q)
func _top() -> void: main.player.teleport(to_global(Vector3(LIGHT.x, y + LH + 0.15, LIGHT.z + 1.75)), global_rotation.y); main.player.cam.yaw = global_rotation.y + PI; up = true; GameState.energy = maxf(0.05, GameState.energy - 0.06); GameState.count("lighthouse"); GameState.toast.emit("112 steps", "Your knees say no, your eyes say yes.")
func fire() -> void:
	main.life.close(); if not ball.is_empty() or not main.life.pay(50, "Old cannon"): return
	var o := Vector3(0, y + H + 1.0, -A - 1.5); Sfx.at("shot_big", to_global(o), 8, 0.55); var b := MeshBuilder.new(); TempleKit._ball(b, Vector3.ZERO, Vector3.ONE * 0.13, Color(0.08, 0.08, 0.08), 10, "metal"); var m := _put(self, b, 500.0); m.position = o; ball = [m, o, Vector3(0, 9.0, -42.0)]; for i in 5: main.arms.puff(to_global(o + Vector3(randf_range(-0.4, 0.4), randf_range(-0.2, 0.4), -0.5 * i)), Color(0.85, 0.84, 0.80), 1.4 + 0.4 * i)
	main.arms.flash(to_global(o)); GameState.count("cannon")
func _process(dt: float) -> void:
	if not s.visible: return
	beam.visible = World.night > 0.15; if beam.visible: beam.rotation.y = fposmod(beam.rotation.y + dt * 0.55, TAU)
	if ball.is_empty(): return
	ball[2] += Vector3(0, -9.8, 0) * dt; ball[1] += ball[2] * dt; ball[0].position = ball[1]; var g := to_global(ball[1]); var w := Sea.height(g); if g.y < maxf(World.P.height(g.x, g.z), w):
		if w > World.P.height(g.x, g.z) + 0.1: Sfx.at("splash", g, 4); for i in 6: main.arms.puff(g + Vector3(randf_range(-0.8, 0.8), 0.5 + i * 0.5, randf_range(-0.8, 0.8)), Color(0.92, 0.96, 1.0), 1.6)
		else: for i in 4: main.arms.puff(g + Vector3(randf_range(-0.5, 0.5), 0.3, 0), Color(0.62, 0.50, 0.36), 1.3)
		ball[0].queue_free(); ball = []
