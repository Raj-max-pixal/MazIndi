class_name StandCrowd extends Fair.Site
## Life at a bus stand: people sit on the benches and wait between the bays, some walk up and down the platform, a conductor calls the towns,
## and where there is free ground beside the yard stand a fruit cart, a tea stall, steel barriers and a tall lamp mast.
## Built one piece per frame when you come near, taken away when you leave.
const LOOK := ["man_shirt", "man_veshti", "woman_sari", "man_tee", "woman_kurta", "woman_elder", "man_veshti", "woman_salwar", "man_lungi", "woman_tee"]
var main: Node
var q: Array                       # the bays: n, x, y, z, yaw
var towns: Array = []
var stalls := 0
var done := false
var _pace: Array = []              # [person, one end, the other end, where to]
var _lamp: OmniLight3D
var _w := 0.0
var _cart: Node3D
func _exit_tree() -> void: if is_instance_valid(_cart): _cart.queue_free()
static func make(m: Node, bays: Array, T: Array) -> StandCrowd:
	var c := StandCrowd.new(); c.main = m; c.fair = m.fair; c.q = bays; c.towns = T; c.kind = "stand"; c.process_mode = Node.PROCESS_MODE_PAUSABLE; c.position = Vector3(bays[1], bays[2], bays[3]); c.r = 12.0; m.fair.add_child(c); c._build(); return c
func _here(x: float, z: float) -> Vector3: return Basis(Vector3.UP, q[4]) * Vector3(x, 0, z)
## Free ground: no street, no house, level, dry.
func _free(x: float, z: float, r_: float) -> bool:
	for k in 9:
		var a := k * TAU / 8.0; var o := (Vector3(cos(a), 0, sin(a)) * r_ if k < 8 else Vector3.ZERO); var p := global_position + _here(x, z) + o
		if World.P.on_road(p, 0.4) or Nav.at(World.P, p) >= 0 or absf(World.P.height(p.x, p.z) - World.P.height(global_position.x + _here(x, z).x, global_position.z + _here(x, z).z)) > 0.35 or World.P.land_at(p.x, p.z) in [3, 8]: return false
	return true
func _person(x: float, z: float, y: float, turn: float, look := "", act := "", sit := 0.0, tint := {}) -> Interior.Person:
	var p := _here(x, z); var m := fair._man(self, p.x, p.z, q[4] + turn, look, act, sit, tint); m.position.y = y; return m
func _build() -> void:
	var n: int = q[0]; var W := n * BusStand.BAY; var L := BusStand.DEEP + BusStand.ROOF; var zc := -L / 2 + BusStand.ROOF / 2; var r_ := RandomNumberGenerator.new(); r_.seed = hash("%d %d" % [int(q[1]), int(q[3])]); var g := func(x: float, z: float) -> float: var v := _here(x, z); return World.P.height(global_position.x + v.x, global_position.z + v.z) - global_position.y
	var top: float = g.call(0.0, zc); for x in [-W / 2, W / 2]: top = maxf(top, g.call(x, zc))
	var y := top + 0.18; var wait := func() -> bool: await get_tree().process_frame; return is_inside_tree() and not is_queued_for_deletion()
	# on the benches, never two alike side by side
	for i in n:
		for k in 2:
			if r_.randf() < 0.32: continue
			_person(-W / 2 + BusStand.BAY * (i + 0.5) + (k - 0.5) * 1.1 + r_.randf_range(-0.1, 0.1), zc - 0.84, y, 0.0, LOOK[(i * 2 + k * 3 + r_.randi() % 2) % LOOK.size()], ["", "phone", "talk", ""][(i + k) % 4], 1.0); if not await wait.call(): return
	# standing in small groups at the edge of the platform
	for i in mini(n + 2, 9):
		var x := -W / 2 + 0.9 + i * (W - 1.8) / (mini(n + 2, 9) - 1); if i % 3 == 2: x -= 0.9
		_person(x, zc + 0.95 + r_.randf_range(-0.15, 0.15), y, [0.4, -0.5, 1.3][i % 3], LOOK[(i * 3 + 1) % LOOK.size()], ["look", "talk", "phone", "", "talk", "wave"][i % 6]); if not await wait.call(): return
	for i in 2:
		var a := _here(-W / 2 + 0.8, zc + 0.15 + i * 0.35); var c := _here(W / 2 - 0.8, zc + 0.15 + i * 0.35); var m := _person(-W * 0.2 + i * W * 0.4, zc + 0.15 + i * 0.35, y, PI / 2, LOOK[(i * 5 + 3) % LOOK.size()]); m.pace = 1.0 + 0.15 * i; _pace.append([m, Vector3(a.x, y, a.z), Vector3(c.x, y, c.z), i]); if not await wait.call(): return
	var T := towns if towns.size() > 1 else ["Town", "Market"]; var con := _person(W / 2 - 1.0, zc + 1.25, y, 0.3, "man_work", "wave", 0.0, {"top": Color(0.48, 0.38, 0.22), "bottom": Color(0.42, 0.33, 0.20)}); fair._voice(self, con, "%s, %s! Leaving now!|Move inside, move inside!|Change ready, change ready!|%s, two seats left!" % [T[0], T[1], T[0]])
	if not await wait.call(): return
	# beside the yard, where the ground is free
	var b := MeshBuilder.new(); var body := StaticBody3D.new(); body.collision_layer = 17; body.collision_mask = 0; add_child(body); var at_ := []
	for c in [[W / 2 + 3.0, 2.0], [-W / 2 - 3.0, 2.0], [W / 2 + 3.0, -3.0], [-W / 2 - 3.0, -3.0], [W * 0.3, L / 2 + 4.0], [-W * 0.3, L / 2 + 4.0]]: if at_.size() < 2 and _free(c[0], c[1], 1.7): at_.append(c)
	for i in at_.size():
		var x: float = at_[i][0]; var z: float = at_[i][1]; var face: float = -signf(x) * PI / 2 if absf(x) > W / 2 else 0.0; var h: float = g.call(x, z); var yaw: float = q[4] + face; var p := _here(x, z) + Vector3.UP * h; b.xf = Transform3D(Basis(Vector3.UP, yaw), p); stalls += 1
		if i == 0: var fc := Carts.make(main, global_position + p, yaw, -2 - int(absf(q[1])), 0); _cart = fc
		else: _tea(b); _flex(b, p, yaw, r_)
		var cs := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = Vector3(1.9, 1.0, 0.95); cs.shape = bx; cs.transform = Transform3D(Basis(Vector3.UP, yaw), p + Vector3.UP * 0.5); if i > 0: body.add_child(cs)
		else: cs.free()
		var B := Basis(Vector3.UP, yaw); var put := func(o: Vector3, t: float, look: String, act: String) -> void: var v := p + B * o; var m := fair._man(self, v.x, v.z, yaw + t, look, act); m.position.y = World.P.height(global_position.x + v.x, global_position.z + v.z) - global_position.y
		if i > 0: put.call(Vector3(0.2, 0, -0.95), 0.0, "man_shirt", "")
		put.call(Vector3(-0.5, 0, 1.25), PI, "woman_sari" if i == 0 else "man_veshti", "point" if i == 0 else "talk"); if not await wait.call(): return
		put.call(Vector3(0.6, 0, 1.45), PI + 0.5, "man_tee" if i == 0 else "man_shirt", "look" if i == 0 else "drink"); if i == 1: put.call(Vector3(1.5, 0, 1.1), PI + 1.2, "man_lungi", "drink")
		if i == 0: if not await wait.call(): return
		if i == 0: continue
		var sp := Fair.Spot.new(); sp.label = "Buy tea"; sp.f = (func(): main.store.open(["tea"], "Tea stall")); sp.hours = [6, 22]; sp.position = p + B * Vector3(0, 0, 1.0); add_child(sp)
		if not await wait.call(): return
	b.xf = Transform3D(); var fence := false
	for k in 2:      # yellow barriers at the way out, only on open ground
		var x := (W / 2 + 1.6) * (1 if k else -1); var z := L / 2 - 1.0; if not _free(x, z, 0.9): continue
		fence = true; b.xf = Transform3D(Basis(Vector3.UP, q[4]), _here(x, z) + Vector3.UP * float(g.call(x, z)))
		for e in 2: for s in [-0.9, 0.9]: b.box("metal", Vector3(s, 0.5, e * 0.02), Vector3(0.05, 1.0, 0.05), Color(0.85, 0.66, 0.08), "fblr")
		for v in [0.35, 0.95]: b.box("metal", Vector3(0, v, 0), Vector3(1.85, 0.05, 0.05), Color(0.85, 0.66, 0.08), "fbtd")
		for s in 7: b.box("metal", Vector3(-0.68 + s * 0.227, 0.65, 0), Vector3(0.025, 0.6, 0.025), Color(0.12, 0.12, 0.12) if s % 2 else Color(0.85, 0.66, 0.08), "fblr")
	for x in [W / 2 + 1.3, -W / 2 - 1.3]:      # the mast
		var z := -L / 2 + 0.6; if not _free(x, z, 0.7): continue
		var p := _here(x, z) + Vector3.UP * float(g.call(x, z)); b.xf = Transform3D(Basis(Vector3.UP, q[4]), p); b.lathe("concrete", Vector3.ZERO, [Vector2(0.42, 0), Vector2(0.42, 0.35), Vector2(0.2, 0.4)], 12, Color(0.66, 0.65, 0.62)); b.lathe("metal", Vector3(0, 0.35, 0), [Vector2(0.15, 0), Vector2(0.07, 13.0)], 10, Color(0.62, 0.64, 0.66)); b.lathe("metal", Vector3(0, 13.2, 0), [Vector2(0.7, 0), Vector2(0.75, 0.08), Vector2(0.7, 0.16)], 14, Color(0.4, 0.42, 0.44))
		for s in 6: var a := s * TAU / 6; b.box("bulb", Vector3(cos(a) * 0.72, 13.1, sin(a) * 0.72), Vector3(0.34, 0.12, 0.34), Color(0.95, 0.97, 1.0), "fblrd")
		var cs := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = Vector3(0.6, 4.0, 0.6); cs.shape = bx; cs.position = p + Vector3.UP * 2.0; body.add_child(cs)
		_lamp = OmniLight3D.new(); _lamp.position = p + Vector3.UP * 11.0; _lamp.omni_range = 26.0; _lamp.light_color = Color(0.94, 0.96, 1.0); _lamp.light_energy = 0.0; _lamp.shadow_enabled = false; _lamp.distance_fade_enabled = true; _lamp.distance_fade_begin = 90; _lamp.distance_fade_length = 30; add_child(_lamp); break
	b.xf = Transform3D(); if stalls > 0 or fence or _lamp: fair._mesh(self, b)
	done = true
## A printed banner on the stall: friends, drawn from numbers, who wish somebody well.
func _flex(b: MeshBuilder, p: Vector3, yaw: float, r_: RandomNumberGenerator) -> void:
	var keep := b.xf; var col: Color = [Color(0.10, 0.34, 0.66), Color(0.86, 0.16, 0.20), Color(0.98, 0.74, 0.12)][r_.randi() % 3]; var o := Vector3(0, 0.95, -0.55); b.xf = keep * Transform3D(Basis(), o)
	for sd in [-1.68, 1.68]: b.box("metal", Vector3(sd, 1.2, -0.05), Vector3(0.06, 4.3, 0.06), Color(0.42, 0.42, 0.44), "fblrt")
	b.box("cloth", Vector3(0, 2.35, 0), Vector3(3.5, 2.0, 0.05), col, "fb"); b.box("cloth", Vector3(0, 3.10, 0.03), Vector3(3.5, 0.40, 0.02), Color(0.98, 0.95, 0.86), "f"); Revel.faces(b, r_, 10); b.xf = keep
	var w: String = {"Tamil Nadu": "பிறந்தநாள் வாழ்த்துகள்", "Kerala": "ജന്മദിനാശംസകൾ", "Karnataka": "ಹುಟ್ಟುಹಬ್ಬದ ಶುಭಾಶಯಗಳು", "Andhra Pradesh": "పుట్టినరోజు శుభాకాంక్షలు", "Telangana": "పుట్టినరోజు శుభాకాంక్షలు"}.get(World.P.head.state, "जन्मदिन की शुभकामनाएँ")
	var l := Label3D.new(); l.text = w; l.font = Style.font(false, 800); l.font_size = 60; l.pixel_size = minf(0.005, 3.2 / maxf(1.0, l.font.get_string_size(w, HORIZONTAL_ALIGNMENT_LEFT, -1, 60).x)); l.modulate = Color(0.72, 0.06, 0.10); l.outline_size = 0; l.visibility_range_end = 60; l.transform = Transform3D(Basis(Vector3.UP, yaw), p) * Transform3D(Basis(), o + Vector3(0, 3.10, 0.05)); add_child(l)
static func _shade(b: MeshBuilder, c: Vector3, col: Color) -> void:      # a big umbrella with eight panels, every second one lighter
	b.box("metal", c + Vector3(0, 1.1, 0), Vector3(0.04, 2.3, 0.04), Color(0.75, 0.75, 0.76), "fblr")
	for i in 8:
		var a0 := i * TAU / 8; var a1 := (i + 1) * TAU / 8; var o := c + Vector3(0, 2.55, 0); var p0 := c + Vector3(cos(a0) * 1.25, 2.08, sin(a0) * 1.25); var p1 := c + Vector3(cos(a1) * 1.25, 2.08, sin(a1) * 1.25); var k := col if i % 2 else col.lightened(0.16)
		b.quad("cloth", p1, p0, o, o, k); b.quad("cloth", p0, p1, o, o, k.darkened(0.25)); b.quad("cloth", p1 - Vector3(0, 0.16, 0), p0 - Vector3(0, 0.16, 0), p0, p1, k); b.quad("cloth", p0 - Vector3(0, 0.16, 0), p1 - Vector3(0, 0.16, 0), p1, p0, k.darkened(0.2))
## The cart without its fruit, see Carts.
static func cart(b: MeshBuilder, col: Color) -> void:
	b.box("wood", Vector3(0, 0.80, 0), Vector3(1.9, 0.08, 0.95), Color(0.45, 0.30, 0.17), "fblrtd"); for z in [-0.46, 0.46]: b.box("wood", Vector3(0, 0.88, z), Vector3(1.9, 0.12, 0.04), Color(0.16, 0.42, 0.62), "fblrt")
	for x in [-0.65, 0.65]:
		for z in [-0.40, 0.40]: var keep := b.xf; b.xf = keep * Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(x, 0.30, z)); b.lathe("metal", Vector3(0, -0.02, 0), [Vector2(0.0, 0), Vector2(0.30, 0), Vector2(0.30, 0.04), Vector2(0.0, 0.04)], 16, Color(0.10, 0.10, 0.11)); b.lathe("metal", Vector3(0, -0.025, 0), [Vector2(0.0, 0), Vector2(0.09, 0), Vector2(0.09, 0.05), Vector2(0.0, 0.05)], 10, Color(0.62, 0.62, 0.64)); b.xf = keep
		b.box("wood", Vector3(x, 0.55, 0), Vector3(0.07, 0.5, 0.7), Color(0.38, 0.25, 0.14), "fblr")
	Shops.bananas(b, Vector3(-0.80, 1.45, -0.42), true); Shops.bananas(b, Vector3(0.80, 1.45, -0.42), true); for x in [-0.80, 0.80]: b.box("wood", Vector3(x, 1.35, -0.46), Vector3(0.04, 1.1, 0.04), Color(0.45, 0.30, 0.17), "fblr")
	_shade(b, Vector3(0, 0.0, -0.35), col)
func _tea(b: MeshBuilder) -> void:
	b.box("metal", Vector3(0, 0.45, 0), Vector3(1.8, 0.86, 0.80), Color(0.60, 0.63, 0.66), "fblr"); b.box("metal", Vector3(0, 0.90, 0), Vector3(1.9, 0.05, 0.92), Color(0.78, 0.80, 0.82), "fblrt"); b.box("signpaint", Vector3(0, 0.50, 0.41), Vector3(1.6, 0.5, 0.01), Color(0.70, 0.14, 0.10), "f")
	Shops.pot(b, Vector3(-0.55, 0.92, -0.05), 0.17); Shops.pot(b, Vector3(-0.12, 0.92, -0.1), 0.13, Color(0.70, 0.50, 0.22, 0.6), 1); for i in 6: b.lathe("glass", Vector3(0.22 + (i % 3) * 0.10, 0.925, 0.12 + (i / 3) * 0.10), [Vector2(0.026, 0), Vector2(0.034, 0.10)], 8, Color(0.62, 0.36, 0.16))
	for i in 3: b.lathe("gloss", Vector3(0.62 + (i % 2) * 0.17, 0.925, -0.22 + i * 0.16), [Vector2(0.07, 0), Vector2(0.075, 0.16), Vector2(0.06, 0.18), Vector2(0.0, 0.18)], 10, [Color(0.80, 0.55, 0.22), Color(0.72, 0.38, 0.16), Color(0.86, 0.72, 0.42)][i])
	b.lathe("gloss", Vector3(1.15, 0.0, -0.45), [Vector2(0.0, 0), Vector2(0.16, 0.0), Vector2(0.17, 0.08), Vector2(0.17, 0.42), Vector2(0.10, 0.52), Vector2(0.05, 0.56), Vector2(0.0, 0.56)], 12, Color(0.72, 0.12, 0.10)); _shade(b, Vector3(0, 0, -0.35), Color(0.10, 0.28, 0.62))
func _process(dt: float) -> void:
	super(dt); if not visible: return
	for w in _pace: var m: Interior.Person = w[0]; if m.go == Vector3.INF: w[3] = 1 - w[3]; m.go = w[1 + w[3]]
	_w -= dt; if _w > 0: return
	_w = 0.9; if _lamp: var on := smoothstep(0.3, 0.75, World.night) * float(not fair.cut); _lamp.light_energy = 3.2 * on; _lamp.visible = on > 0.02
