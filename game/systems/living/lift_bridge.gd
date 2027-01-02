class_name LiftBridge extends FunFair
## The black lifting bridge of a harbour town: a way out over the water to a round pier head. Two steel towers hold the middle piece; a bell, the barrier, then it goes up with its weights coming down, a boat passes, and it comes back. Who stands on it rides along.
const Z0 := 18.0                       # here the moving piece begins
const Z1 := 38.0
const END := 54.0
const UP := 8.5
const ROUND := 95.0                    # seconds from one lifting to the next
const INK := Color(0.055, 0.060, 0.070)
var deck := 0.0
var sea := 0.0
var span := AnimatableBody3D.new()
var weights: Array = []
var bars: Array = []
var boat := Node3D.new()
var high := 0.0
var t := 60.0
var bell := AudioStreamPlayer3D.new()
var _ting := 0.0
static func place(f: Fair) -> void:
	if World.P == null or not World.P.sea or Sea.kind <= 0: return
	var P := World.P; var dice := f._r.state; f._r.seed = hash(P.id) + 6607; var c: Vector3 = f.main.spawn_point(); var best := Vector3.INF; var dir := Vector3.ZERO; var tries := 0
	for i in 2600:
		var a := f._r.randf() * TAU; var d := lerpf(60.0, 2400.0, float(i) / 2600); var p := c + Vector3(cos(a), 0, sin(a)) * d; if maxf(absf(p.x), absf(p.z)) > P.R - 90.0: continue
		p.y = P.height(p.x, p.z); if p.y < 0.35 or p.y > 3.2: continue
		var o := Sea.out(p); if o.length() < 0.5 or Sea.depth(p + o * 9.0) < 0.05 or Sea.depth(p) > -0.2: continue
		var w := Sea.height(p + o * 30.0); if p.y - w > 3.2: continue
		var ok := not Arrive.inside(P, p) and not P.on_road(p, 1.0) and not f.sites.any(func(s_): return Vector2(s_.position.x - p.x, s_.position.z - p.z).length() < s_.r + 14.0); var side := Vector3.UP.cross(o)
		for z in [14.0, 22.0, 30.0, 38.0, 46.0, 54.0, 60.0]: for x in [-9.0, 0.0, 9.0]: if ok and Sea.depth(p + o * z + side * x) < 0.5: ok = false
		for z in [-9.0, -5.0, 0.0]: for x in [-2.5, 2.5]: if ok and (Arrive.inside(P, p + o * z + side * x) or P.height(p.x + o.x * z, p.z + o.z * z) < w + 0.2): ok = false
		if ok and (tries > 14 or _reach(P, p, f)): best = p; dir = o; break
		if ok: tries += 1
	f._r.state = dice; if best == Vector3.INF: return
	var t_ := Fair.Site.new(); t_.kind = "liftbridge"; t_.r = 4.0; t_.fair = f; t_.name_ = "Harbour bridge"; t_.position = best; t_.rotation.y = atan2(dir.x, dir.z); t_.process_mode = Node.PROCESS_MODE_PAUSABLE; f.add_child(t_); f.sites.append(t_); var n := LiftBridge.new(); n.main = f.main; n.s = t_; t_.add_child(n); n._build()
## Can people walk there from the next street?
static func _reach(P: Place, p: Vector3, f: Fair) -> bool:
	var e := P.nearest(p, 8, 3); if e[0] < 0: return false
	var m: Vector3 = P.along(e[0], e[1])[0]; var d := (Vector2(m.x, m.z) - Vector2(p.x, p.z)).normalized() * 4.4
	return not Plot.way(P, p + Vector3(d.x, 0, d.y), f.sites.map(func(z): return [Vector2(z.position.x, z.position.z), z.r]), 1500).is_empty()
static func at(m: Node) -> LiftBridge:
	var q: Fair.Site = m.fair.site("liftbridge"); if q == null: return null
	for c in q.get_children(): if c is LiftBridge: return c
	return null
func _build() -> void:
	wheel.free(); ring.free(); ship.free(); sea = Sea.height(to_global(Vector3(0, 0, 28))) - s.global_position.y; deck = maxf(maxf(_g(0, 0), _g(0, -4)) + 0.12, sea + 1.9); var b := MeshBuilder.new(); var W := Color(0.46, 0.34, 0.24)
	# the ramp from the land, then planks on black piles
	var g0 := _g(0, -9.0); var L := Vector2(9.0, deck - g0).length(); var a := atan2(deck - g0, 9.0); b.xf = Transform3D(Basis(Vector3.RIGHT, -a), Vector3(0, (deck + g0) / 2 - 0.12, -4.5)); b.box("wood", Vector3.ZERO, Vector3(3.6, 0.24, L + 0.3), W, "fblrtd"); b.xf = Transform3D(); var r := StaticBody3D.new(); r.collision_layer = 1; r.collision_mask = 0; var rc := CollisionShape3D.new(); var rb := BoxShape3D.new(); rb.size = Vector3(3.6, 0.3, L + 0.4); rc.shape = rb; r.transform = Transform3D(Basis(Vector3.RIGHT, -a), Vector3(0, (deck + g0) / 2 - 0.15, -4.5)); r.add_child(rc); add_child(r)
	for q in [[0.0, Z0], [Z1, END]]:
		_planks(b, q[0], q[1], W); _solid(Vector3(0, deck - 0.2, (q[0] + q[1]) / 2), Vector3(3.6, 0.4, q[1] - q[0]), 1); _rails(b, q[0] + 0.1, q[1] - 0.1, deck)
		var z: float = q[0] + 1.0; while z < q[1]: for x in [-1.6, 1.6]: b.lathe("metal", Vector3(x, sea - 4.0, z), [Vector2(0.17, 0), Vector2(0.17, deck - sea + 3.7)], 10, INK); _solid(Vector3(x, (sea + deck) / 2 - 1.5, z), Vector3(0.4, deck - sea + 3.0, 0.4)); z += 5.6
	for z in [Z0 - 0.7, Z1 + 0.7]: _mast(b, z)
	b.box("metal", Vector3(0, deck + 13.6, (Z0 + Z1) / 2), Vector3(0.3, 0.4, Z1 - Z0 + 1.4), INK, "fblrtd"); for x in [-2.35, 2.35]: TempleKit._limb(b, Vector3(x, deck + 14.0, Z0 - 0.7), Vector3(x, deck + 14.0, Z1 + 0.7), 0.05, 0.05, 6, INK, "metal")
	# the head of the pier
	b.lathe("concrete", Vector3(0, sea - 4.0, END + 4.4), [Vector2(4.8, 0), Vector2(4.8, deck - sea + 3.9), Vector2(5.0, deck - sea + 3.9), Vector2(5.0, deck - sea + 4.0), Vector2(0, deck - sea + 4.0)], 30, Color(0.62, 0.60, 0.56)); var h := StaticBody3D.new(); h.collision_layer = 17; h.collision_mask = 0; var hc := CollisionShape3D.new(); var cy := CylinderShape3D.new(); cy.radius = 5.0; cy.height = deck - sea + 4.0; hc.shape = cy; h.position = Vector3(0, (deck + sea) / 2 - 2.0, END + 4.4); h.add_child(hc); add_child(h)
	for i in 26: var p := TAU * i / 26; var q := TAU * (i + 1) / 26; var u := Vector3(sin(p) * 4.7, deck, END + 4.4 - cos(p) * 4.7); var v := Vector3(sin(q) * 4.7, deck, END + 4.4 - cos(q) * 4.7); if u.z > END + 0.3 and v.z > END + 0.3: for y_ in [0.55, 1.05]: TempleKit._limb(b, u + Vector3.UP * y_, v + Vector3.UP * y_, 0.025, 0.025, 5, INK, "metal"); b.box("metal", u + Vector3.UP * 0.55, Vector3(0.05, 1.1, 0.05), INK, "fblr"); _solid((u + v) / 2 + Vector3.UP * 0.6, Vector3(0.9, 1.2, 0.9) * Vector3(1, 1, 1) * 0.6 + Vector3(0, 0.5, 0))
	b.lathe("metal", Vector3(0, deck, END + 4.4), [Vector2(0.22, 0), Vector2(0.12, 0.5), Vector2(0.06, 0.7), Vector2(0.05, 4.2)], 12, INK); for i in 4: var d := Vector3(sin(i * PI / 2), 0, cos(i * PI / 2)); TempleKit._limb(b, Vector3(0, deck + 3.9, END + 4.4), Vector3(0, deck + 4.2, END + 4.4) + d * 0.7, 0.03, 0.03, 6, INK, "metal"); TempleKit._ball(b, Vector3(0, deck + 4.05, END + 4.4) + d * 0.7, Vector3.ONE * 0.16, Color(1.0, 0.86, 0.60), 12, "lampw"); b.xf = Transform3D(Basis(Vector3.UP, i * PI / 2), Vector3(0, deck, END + 4.4)); b.box("wood", Vector3(0, 0.45, 2.3), Vector3(1.6, 0.06, 0.4), W, "fblrtd"); b.box("metal", Vector3(0, 0.22, 2.3), Vector3(1.3, 0.44, 0.06), INK, "fblr"); b.xf = Transform3D()
	_word("HARBOUR BRIDGE", Vector3(0, deck + 5.35, Z0 - 1.06), 3.2, 0.42, Color(0.96, 0.84, 0.50), 130.0); _put(self, b, 700.0); _span(W); _boat()
	for q in [[0.9, END + 7.0, 0.3, "man_tee", "selfie"], [-1.4, END + 6.6, -0.4, "woman_kurta", "lookup"], [1.2, 9.0, PI / 2, "man_lungi", ""]]: var m := _man(q[0], q[1], q[2], q[3], q[4]); m.position.y = deck; m.set_meta("float", 1); m.player = null
	bell.stream = load("res://assets/audio/temple_bell.wav"); bell.pitch_scale = 1.7; bell.volume_db = -8.0; bell.max_distance = 110.0; bell.position = Vector3(0, deck + 3, Z0); add_child(bell); _pose()
func _planks(b: MeshBuilder, z0: float, z1: float, c: Color) -> void:
	var n := int((z1 - z0) / 0.5); for i in n: b.box("wood", Vector3(0, deck - 0.05, z0 + (i + 0.5) * (z1 - z0) / n), Vector3(3.6, 0.10, (z1 - z0) / n - 0.03), c.darkened(0.16 * absf(sin(i * 12.9))), "fblrtd")
	for x in [-1.7, 1.7]: b.box("metal", Vector3(x, deck - 0.28, (z0 + z1) / 2), Vector3(0.16, 0.40, z1 - z0), INK, "fblrtd")
func _rails(b: MeshBuilder, z0: float, z1: float, y0: float) -> void:
	for x in [-1.75, 1.75]:
		for h in [0.55, 1.05]: TempleKit._limb(b, Vector3(x, y0 + h, z0), Vector3(x, y0 + h, z1), 0.026, 0.026, 6, INK, "metal")
		var n := int((z1 - z0) / 1.5); for i in n + 1: b.box("metal", Vector3(x, y0 + 0.52, lerpf(z0, z1, float(i) / n)), Vector3(0.06, 1.1, 0.06), INK, "fblrt")
		if y0 == deck: _solid(Vector3(x, y0 + 0.6, (z0 + z1) / 2), Vector3(0.12, 1.2, z1 - z0))
func _mast(b: MeshBuilder, z: float) -> void:
	for x in [-2.35, 2.35]:
		for dz in [-0.45, 0.45]: b.box("metal", Vector3(x, (sea - 4.0 + deck + 14.0) / 2, z + dz), Vector3(0.24, deck + 18.0 - sea, 0.24), INK, "fblrt")
		for i in 9: var y0 := deck - 0.2 + i * 1.55; TempleKit._limb(b, Vector3(x, y0, z - 0.45), Vector3(x, y0 + 1.55, z + 0.45), 0.045, 0.045, 5, INK, "metal"); TempleKit._limb(b, Vector3(x, y0, z + 0.45), Vector3(x, y0 + 1.55, z - 0.45), 0.045, 0.045, 5, INK, "metal"); b.box("metal", Vector3(x, y0, z), Vector3(0.14, 0.14, 0.9), INK, "fblrtd")
		_solid(Vector3(x, deck + 2.0, z), Vector3(0.5, 12.0, 1.2)); var k := b.xf; b.xf = Transform3D(Basis(Vector3.BACK, PI / 2), Vector3(x + 0.1, deck + 14.1, z)); b.lathe("metal", Vector3.ZERO, [Vector2(0, 0), Vector2(0.62, 0), Vector2(0.66, 0.03), Vector2(0.58, 0.10), Vector2(0.66, 0.17), Vector2(0.62, 0.20), Vector2(0, 0.20)], 22, INK.lightened(0.10)); b.xf = k
	for y0 in [deck + 5.0, deck + 9.5, deck + 13.6]: b.box("metal", Vector3(0, y0, z), Vector3(4.9, 0.5, 0.30), INK, "fblrtd")
	for i in 2: var q: float = [deck + 5.25, deck + 9.75][i]; TempleKit._limb(b, Vector3(-2.3, q, z), Vector3(2.3, q + 3.8, z), 0.05, 0.05, 5, INK, "metal"); TempleKit._limb(b, Vector3(2.3, q, z), Vector3(-2.3, q + 3.8, z), 0.05, 0.05, 5, INK, "metal")
	for x in [-2.35, 2.35]: TempleKit._ball(b, Vector3(x, deck + 15.0, z), Vector3.ONE * 0.16, Color(1.0, 0.25, 0.12), 10, "bulb")
func _span(c: Color) -> void:
	span.collision_layer = 1; span.collision_mask = 0; span.sync_to_physics = true; var k := CollisionShape3D.new(); var x := BoxShape3D.new(); x.size = Vector3(3.6, 0.4, Z1 - Z0 - 0.06); k.shape = x; k.position = Vector3(0, deck - 0.2, (Z0 + Z1) / 2); span.add_child(k)
	for sx in [-1.75, 1.75]: var w := CollisionShape3D.new(); var y_ := BoxShape3D.new(); y_.size = Vector3(0.12, 1.2, Z1 - Z0 - 0.1); w.shape = y_; w.position = Vector3(sx, deck + 0.6, (Z0 + Z1) / 2); span.add_child(w)
	var b := MeshBuilder.new(); _planks(b, Z0 + 0.03, Z1 - 0.03, c); var keep := deck; _rails2(b); deck = keep; var n := 8; var st := (Z1 - Z0) / n
	for sx in [-1.95, 1.95]:
		b.box("metal", Vector3(sx, deck + 2.5, (Z0 + Z1) / 2), Vector3(0.16, 0.18, Z1 - Z0 - 0.2), INK, "fblrtd"); for i in n: var z := Z0 + 0.1 + i * (st - 0.02); b.box("metal", Vector3(sx, deck + 1.2, z), Vector3(0.12, 2.6, 0.12), INK, "fblr"); TempleKit._limb(b, Vector3(sx, deck - 0.1 if i % 2 else deck + 2.5, z), Vector3(sx, deck + 2.5 if i % 2 else deck - 0.1, z + st), 0.05, 0.05, 5, INK, "metal")
	var m := _put(span, b, 700.0); m.name = "deck"; add_child(span)
	for z in [Z0 - 0.7, Z1 + 0.7]: for sx in [-2.35, 2.35]: var w := MeshBuilder.new(); w.box("concrete", Vector3.ZERO, Vector3(0.46, 2.2, 0.62), Color(0.34, 0.34, 0.33), "fblrtd"); var q := _put(self, w, 400.0); q.position = Vector3(sx, 0, z); weights.append(q)
	for z in [Z0 - 1.6, Z1 + 1.6]:
		var n_ := StaticBody3D.new(); n_.collision_layer = 0; n_.collision_mask = 0; var kc := CollisionShape3D.new(); var kb := BoxShape3D.new(); kb.size = Vector3(3.5, 1.4, 0.2); kc.shape = kb; kc.position = Vector3(1.7, 0.1, 0); n_.add_child(kc); var w := MeshBuilder.new()
		for i in 7: w.box("gloss", Vector3(0.25 + i * 0.5, 0, 0), Vector3(0.5, 0.11, 0.07), Color(0.86, 0.10, 0.08) if i % 2 == 0 else Color(0.95, 0.95, 0.93), "fblrtd")
		_put(n_, w, 200.0); n_.position = Vector3(-1.72, deck + 0.95, z); add_child(n_); bars.append(n_)
func _rails2(b: MeshBuilder) -> void:
	for x in [-1.75, 1.75]: for h in [0.55, 1.05]: TempleKit._limb(b, Vector3(x, deck + h, Z0 + 0.1), Vector3(x, deck + h, Z1 - 0.1), 0.026, 0.026, 6, INK, "metal")
func _boat() -> void:      # the town's own ferry, or a house boat in Kerala
	var m: Node3D = (load("res://assets/vehicles/%s.glb" % ("houseboat" if World.P.head.get("state", "") == "Kerala" else "ferry")) as PackedScene).instantiate(); boat.add_child(m); boat.visible = false; add_child(boat)
func _pose() -> void:
	span.position.y = high; for w in weights: w.position.y = deck + 12.4 - high
func state() -> String: return "down" if t < ROUND - 42.0 else ("bell" if t < ROUND - 36.0 else ("up" if t < ROUND - 26.0 else ("open" if t < ROUND - 11.0 else "sink")))
func _physics_process(dt: float) -> void:
	if not s.visible: return
	t += dt; if t > ROUND: t -= ROUND
	var k := state(); var shut := k != "down"
	for q in bars: q.rotation.z = lerp_angle(q.rotation.z, 0.0 if shut else 1.45, 1.0 - exp(-3.0 * dt)); q.collision_layer = 16 if shut else 0
	high = {"down": 0.0, "bell": 0.0, "up": UP * smoothstep(0.0, 1.0, (t - ROUND + 36.0) / 10.0), "open": UP, "sink": UP * smoothstep(1.0, 0.0, (t - ROUND + 11.0) / 10.0)}[k]; _pose()
	if shut and k != "open": _ting -= dt; if _ting <= 0.0: _ting = 1.1; bell.play()
	boat.visible = k in ["up", "open", "sink"]; if boat.visible: var u := (t - (ROUND - 36.0)) / 36.0; var x := lerpf(-70.0, 70.0, u); boat.position = Vector3(x, 0, (Z0 + Z1) / 2); boat.position.y = Sea.height(to_global(boat.position)) - s.global_position.y; boat.rotation = Vector3(sin(t * 1.3) * 0.02, PI / 2, sin(t * 0.9) * 0.03)
func _process(_dt: float) -> void: pass
