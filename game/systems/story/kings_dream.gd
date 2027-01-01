class_name KingsDream extends Node3D
## An old man tells of the kings, and at night you are one of them: sword and shield, drums, elephants, a fort of red stone.
## Whoever is beaten kneels, lays his sword down and walks home. It is a dream, nobody bleeds.
const NEED := 14
const LIVE := 5                      # how many stand against you at the same time
const FRIENDS := 5
var main: Node
var area: Arena = null
var foes: Array[Foe] = []
var friends: Array = []              # [rig, position, foe, seconds]
var elephants: Array = []            # [animal, start, phase]
var beaten := 0
var called := 0
var stats := {"wins": 0, "blocked": 0, "hits": 0, "wake": 0}
var _t := 0.0
var _next := 0.0
var _hour := 0.0
var _hp := 100.0
var _end := -1.0
var _swing := false
var _horn := 6.0
var _crowd: MultiMeshInstance3D
class Foe extends CharacterBody3D:
	var K: KingsDream; var rig: CharacterRig; var hp := 3.0; var st := "come"; var t := 0.0; var gap := 0.0; var home := Vector3.ZERO; var side := 1.0; var boss := false
	func _init(k: KingsDream, p: Vector3, big: bool, i: int) -> void:
		K = k; boss = big; collision_layer = 4; collision_mask = 0; position = p; home = p; side = 1.0 if i % 2 else -1.0; gap = randf_range(0.8, 1.8); hp = 7.0 if big else 3.0
		rig = CharacterRig.make("man_kurta", Tales.col("man_kurta", i * 13 + 5, {"top": Color(0.42, 0.06, 0.08) if not big else Color(0.10, 0.09, 0.12), "bottom": Color(0.80, 0.70, 0.50), "accent": Color(0.85, 0.62, 0.20)})); add_child(rig); KingsDream.armour(rig, Color(0.50, 0.08, 0.10) if not big else Color(0.12, 0.10, 0.12), big); rig.hold("sword"); if big: rig.scale = Vector3.ONE * 1.12
		var c := CollisionShape3D.new(); var q := CapsuleShape3D.new(); q.radius = 0.30; q.height = 1.7; c.shape = q; c.position.y = 0.85; add_child(c)
	func on_punched(p: Node3D, power := 1.0, last := false) -> void:
		if st in ["kneel", "home"]: return
		if st == "guard" and not last and randf() < 0.7: rig.guard = 1.0; Sfx.at("lock", global_position, 0, 1.7); K.clash(global_position); return
		hp -= clampf(power, 0.8, 2.0) * (1.3 if last else 1.0); K.stats.hits += 1; Sfx.at("hit", global_position, -4, 1.1); Sfx.at("lock", global_position, -4, 1.4); K.clash(global_position); st = "reel"; t = 0.0; rig.play("stagger", 0.7); var d := (global_position - p.global_position) * Vector3(1, 0, 1); velocity = d.normalized() * (3.4 if last else 2.0)
		if hp <= 0: st = "kneel"; t = 0.0; rig.hold(""); collision_layer = 0; K.fell(self)
	func tick(dt: float, P: Player, turn: bool) -> void:
		t += dt; var d := (P.global_position - global_position) * Vector3(1, 0, 1); var L := d.length(); var f := d.normalized(); var v := Vector3.ZERO; rig.act = "shieldarm"
		match st:
			"come":
				if L > (2.1 if turn else 4.2): v = f * (3.2 if L > 8 else 1.9)
				else: v = f.cross(Vector3.UP) * side * 0.9; if t > 3.0: t = 0.0; side = -side
				if turn and L < 2.3: gap -= dt; if gap <= 0: st = "raise"; t = 0.0; rig.guard = 0.0
				elif L < 3.0 and randf() < dt * 0.5: st = "guard"; t = 0.0
			"guard": rig.act = "shieldup"; if t > 1.1: st = "come"; t = 0.0
			"raise":      # half a second in which the sword is up: time to lift the shield or to step back
				rig.wind = minf(1.0, t / 0.5); if t > (0.55 if not boss else 0.45): st = "blow"; t = 0.0; rig.wind = 0.0; rig.punch("R", "swing"); Sfx.at("swing", global_position, 0, 0.8)
			"blow":
				if t > 0.20 and t - dt <= 0.20 and L < 2.5: K.struck(self, 16.0 if boss else 9.0)
				if t > 0.8: st = "come"; t = 0.0; gap = randf_range(0.9, 2.0) * (0.7 if boss else 1.0)
			"reel": v = velocity * maxf(0.0, 1.0 - t * 2.0); if t > 0.75: st = "come"; t = 0.0; gap = maxf(gap, 0.5)
			"kneel": rig.act = "giveup" if t < 3.0 else "greet"; rig.crouch = clampf(t * 3.0, 0, 1) * (1.0 - clampf((t - 3.0) * 2.0, 0, 1)); if t > 4.2: st = "home"; t = 0.0
			"home": f = (home - global_position) * Vector3(1, 0, 1); f = f.normalized(); v = f * 1.7; rig.act = ""
		var p := global_position + v * dt
		if st != "home": for o in K.foes: if o != self and is_instance_valid(o) and o.st != "home": var g := (p - o.global_position) * Vector3(1, 0, 1); if g.length() < 1.0 and g.length() > 0.01: p += g.normalized() * (1.0 - g.length()) * 0.5
		if L < 0.9 and st != "home": p -= f * (0.9 - L)
		p.y = K.area.y(p.x, p.z); global_position = p; rotation.y = lerp_angle(rotation.y, atan2(f.x, f.z), 1 - exp(-8 * dt)); rig.speed = v.length() * (1.0 if st != "reel" else 0.0); rig.animate(dt)
static func h(x: float, z: float) -> float:
	var r := Vector2(x, z).length(); return 0.5 * sin(x * 0.05) * cos(z * 0.06) + 0.12 * sin(x * 0.33 + z * 0.2) + smoothstep(130.0, 500.0, r) * 26.0 * (0.35 + 0.65 * absf(sin(x * 0.006 + 1.0) * cos(z * 0.007))) * float(z > -160 or absf(x) > 120)
func spot(_n: String) -> Vector3: return Vector3.INF
func arrive() -> void: area = null; foes.clear(); friends.clear(); elephants.clear()
func tick() -> bool: return area != null
## Breastplate, shoulder plates, a round shield on the left arm, a helmet with a plume. All of it hangs on the bones and is marked "worn".
static func armour(r: CharacterRig, cloth: Color, chief := false) -> void:
	var sk := r.skel; var J := func(n: String) -> Vector3: return sk.get_bone_global_rest(sk.find_bone(n)).origin
	var G := Color(0.90, 0.66, 0.24); var I := Color(0.55, 0.56, 0.60)
	var put := func(bone: String, b: MeshBuilder, x: Transform3D) -> void: var a := BoneAttachment3D.new(); a.bone_name = bone; a.set_meta("worn", true); sk.add_child(a); var m := MeshInstance3D.new(); m.mesh = b.commit(); m.transform = x; m.visibility_range_end = 90; a.add_child(m)
	var hb := MeshBuilder.new(); hb.lathe("metal", Vector3(0, 0.055, 0.005), [Vector2(0.118, 0.0), Vector2(0.120, 0.05), Vector2(0.100, 0.11), Vector2(0.055, 0.16), Vector2(0.018, 0.19), Vector2(0.010, 0.25), Vector2(0.0, 0.27)], 18, G if chief else I); hb.lathe("gold", Vector3(0, 0.055, 0.005), [Vector2(0.124, 0.0), Vector2(0.125, 0.025), Vector2(0.119, 0.03)], 18, Color.WHITE); hb.box("gold", Vector3(0, 0.03, 0.125), Vector3(0.018, 0.09, 0.010), Color.WHITE, "fblrtd")
	for k in 6: hb.box("cloth", Vector3(0, 0.30 + 0.02 * k, -0.015 * k), Vector3(0.018, 0.10, 0.03), cloth.lightened(0.15), "fblrtd")
	put.call("head", hb, Transform3D())
	var sh := MeshBuilder.new(); sh.lathe("paint", Vector3.ZERO, [Vector2(0.30, 0.0), Vector2(0.27, 0.035), Vector2(0.16, 0.075), Vector2(0.0, 0.09)], 24, cloth); sh.lathe("gold", Vector3.ZERO, [Vector2(0.315, -0.012), Vector2(0.315, 0.012), Vector2(0.285, 0.026)], 24, Color.WHITE); sh.lathe("wood", Vector3.ZERO, [Vector2(0.0, -0.008), Vector2(0.30, -0.006)], 20, Color(0.30, 0.20, 0.12)); sh.lathe("gold", Vector3(0, 0.075, 0), [Vector2(0.07, 0.0), Vector2(0.045, 0.035), Vector2(0.0, 0.05)], 14, Color.WHITE); for k in 4: sh.lathe("gold", Vector3(cos(k * PI / 2) * 0.17, 0.068, sin(k * PI / 2) * 0.17), [Vector2(0.03, 0.0), Vector2(0.0, 0.025)], 10, Color.WHITE)
	var d: Vector3 = (J.call("hand_L") - J.call("forearm_L")) as Vector3; var out := Vector3(1, 0, 0); out = (out - d.normalized() * out.dot(d.normalized())).normalized(); var y := out; var z := d.normalized(); put.call("forearm_L", sh, Transform3D(Basis(y.cross(z), y, z), d * 0.62 + out * 0.075))
	for s in ["L", "R"]: var p := MeshBuilder.new(); p.lathe("metal", Vector3(0, -0.02, 0), [Vector2(0.104, -0.03), Vector2(0.100, 0.02), Vector2(0.066, 0.075), Vector2(0.0, 0.094)], 14, G if chief else I); put.call("upperarm_" + s, p, Transform3D())
	var N: Vector3 = J.call("neck") - J.call("chest"); var b := MeshBuilder.new(); b.lathe("gold", N + Vector3(0, -0.16, 0.115), [Vector2(0.0, 0.0), Vector2(0.02, 0.0)], 18, Color.WHITE); b.xf = Transform3D(Basis(Vector3.RIGHT, PI / 2 - 0.12), N + Vector3(0, -0.20, 0.135)); b.lathe("metal", Vector3.ZERO, [Vector2(0.125, 0.0), Vector2(0.115, 0.018), Vector2(0.0, 0.034)], 20, G if chief else I); b.lathe("gold", Vector3(0, 0.026, 0), [Vector2(0.045, 0.0), Vector2(0.0, 0.018)], 12, Color.WHITE); put.call("chest", b, Transform3D())
func clash(p: Vector3) -> void:
	var s := WaterFx.drops(10, 0.35); var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = Color(1.0, 0.8, 0.4); s.material_override = m; s.one_shot = true; s.emitting = false; area.add_child(s); s.global_position = p + Vector3.UP * 1.3; s.emitting = true; get_tree().create_timer(1.0, false).timeout.connect(s.queue_free)
func struck(f: Foe, n: float) -> void:
	var P: Player = main.player; if P._dodge > 0.0: return
	if P.rig.guard > 0.5: stats.blocked += 1; P.rig.guard = 1.0; Sfx.play("lock", 2, 1.5); clash(P.global_position); f.st = "reel"; f.t = 0.2; f.velocity = (f.global_position - P.global_position).normalized() * 1.6; f.rig.play("stagger", 0.6); return
	Sfx.play("hit", -2, 0.9); P.rig.flinch(); P.rig.play("stagger", 0.45); _hp -= n
func fell(_f: Foe) -> void:
	beaten += 1; if beaten in [5, 10]: Sfx.play("cheer", -4); GameState.toast.emit("They give way", "%d more" % (NEED - beaten))
# --- the field --------------------------------------------------------------------------------------------------------
func open() -> void:
	var P: Player = main.player; if P.arms and P.arms.id != "": P.arms.take("")
	area = Arena.open(main, h, Color(0.52, 0.42, 0.24), Color(0.68, 0.56, 0.34), 0.0); area.enter(0, 46, PI); _hour = GameState.hour; GameState.hour = 6.9; _hp = 100.0; beaten = 0; called = 0; _t = 0.0; _next = 5.0; _end = -1.0; foes.clear(); friends.clear(); elephants.clear()
	armour(P.rig, Color(0.08, 0.20, 0.48), true); P.rig.hold("sword"); P.shield = true
	Sway.off(P.rig); for i in P.rig.mesh.mesh.get_surface_count():
		var n: String = P.rig.mesh.mesh.surface_get_material(i).resource_name; var m := P.rig.mesh.get_surface_override_material(i) as StandardMaterial3D; if m == null or not n in ["top", "bottom"]: continue
		m = m.duplicate(); m.albedo_texture = null; m.albedo_color = Color(0.10, 0.20, 0.52) if n == "top" else Color(0.92, 0.86, 0.70); P.rig.mesh.set_surface_override_material(i, m)
	_fort(); _host()
	for i in FRIENDS: var r := CharacterRig.make("man_kurta", Tales.col("man_kurta", i * 7 + 2, {"top": Color(0.10, 0.22, 0.50), "bottom": Color(0.90, 0.85, 0.72), "accent": Color(0.90, 0.66, 0.24)})); area.add_child(r); armour(r, Color(0.08, 0.22, 0.50)); r.hold("sword"); r.until(120); var p := area.at(-7.0 + i * 3.5, 50 + (i % 2) * 2.0); r.global_position = p; r.rotation.y = PI; friends.append([r, p, i * 1.7])
	for i in 3: var a := Animal.make("elephant"); area.add_child(a); _howdah(a, i == 1); elephants.append([a, Vector2(-26 + i * 26, -34 - 6 * (i % 2)), i * 2.1])
	Sfx.play("conch", 0); GameState.toast.emit("You are the king", "Left mouse: sword.  X: hold the shield up.  Q and R: step aside."); Voice.say("My king! They are at the gate. Lead us!", 21, false, 1.2, true)
func _fort() -> void:
	var b := MeshBuilder.new(); var R := Color(0.62, 0.30, 0.20); var Z := -112.0; var y := h(0, Z) - 1.0
	for i in 9:
		var x := -88.0 + i * 22.0; var H := 13.0; if i != 4: b.box("sandstone", Vector3(x, y + H / 2, Z), Vector3(22.0, H, 5.0), R, "fblrt")
		b.lathe("sandstone", Vector3(x - 11, y, Z + 1.0), [Vector2(5.0, 0), Vector2(4.2, 15), Vector2(4.8, 16), Vector2(4.8, 18.5), Vector2(0, 18.6)], 16, R * 0.95)
		if i != 4: for k in 9: b.box("sandstone", Vector3(x - 9.6 + k * 2.4, y + H + 0.7, Z + 2.2), Vector3(1.4, 1.5, 0.6), R * 1.08, "fblrt")
	b.box("sandstone", Vector3(0, y + 12.5, Z), Vector3(22.0, 5.0, 5.4), R * 1.05, "fblrtd"); for s in [-1.0, 1.0]: b.box("sandstone", Vector3(s * 8.0, y + 5.0, Z), Vector3(6.0, 10.2, 5.6), R, "fblr"); b.lathe("plaster", Vector3(s * 7.5, y + 15.0, Z), [Vector2(3.0, 0), Vector2(3.0, 3), Vector2(3.6, 3.2), Vector2(3.2, 5.0), Vector2(0.4, 7.0), Vector2(0.0, 8.4)], 16, Color(0.88, 0.72, 0.52))
	for s in [-1.0, 1.0]: b.box("wood", Vector3(s * 2.55, y + 5.0, Z - 0.5), Vector3(4.9, 10.0, 0.5), Color(0.28, 0.17, 0.10), "fb"); for k in 12: b.box("metal", Vector3(s * (1.2 + 1.3 * (k % 3)), y + 1.5 + 2.2 * (k / 3), Z - 0.2), Vector3(0.3, 0.3, 0.3), Color(0.35, 0.35, 0.37), "fblrt")
	for i in 14:      # banners on both sides of the field
		var s := -1.0 if i < 7 else 1.0; var z := -44.0 + (i % 7) * 15.0; var x := s * 34.0; var c := Color(0.52, 0.07, 0.09) if z < 0 else Color(0.08, 0.22, 0.52); var g := h(x, z); b.lathe("wood", Vector3(x, g, z), [Vector2(0.06, 0), Vector2(0.04, 6.4)], 6, Color(0.36, 0.25, 0.15)); b.quad("cloth", Vector3(x, g + 4.0, z), Vector3(x + 1.5, g + 4.3, z + 0.2), Vector3(x + 1.5, g + 6.0, z + 0.2), Vector3(x, g + 6.3, z), c); b.quad("cloth", Vector3(x + 1.5, g + 4.3, z + 0.2), Vector3(x, g + 4.0, z), Vector3(x, g + 6.3, z), Vector3(x + 1.5, g + 6.0, z + 0.2), c)
	Tales.mesh(area, b, 1200)
## The two armies behind: one simple figure drawn many times, not moving more than the wind.
func _host() -> void:
	for side in 2: _army(side)
func _army(side: int) -> void:
	var cloth := Color(0.50, 0.09, 0.10) if side == 0 else Color(0.12, 0.24, 0.52); var b := MeshBuilder.new(); b.lathe("cloth", Vector3.ZERO, [Vector2(0.14, 0.0), Vector2(0.20, 0.5), Vector2(0.17, 0.95), Vector2(0.24, 1.32), Vector2(0.10, 1.46)], 7, cloth); b.lathe("flat", Vector3(0, 1.44, 0), [Vector2(0.07, 0), Vector2(0.10, 0.08), Vector2(0.09, 0.16)], 7, Color(0.48, 0.32, 0.22)); b.lathe("metal", Vector3(0, 1.58, 0), [Vector2(0.115, 0), Vector2(0.09, 0.09), Vector2(0.0, 0.20)], 7, Color(0.60, 0.60, 0.62)); b.box("wood", Vector3(-0.30, 1.35, 0.12), Vector3(0.035, 2.7, 0.035), Color(0.40, 0.28, 0.16), "fblr"); b.lathe("metal", Vector3(-0.30, 2.68, 0.12), [Vector2(0.05, 0), Vector2(0.0, 0.26)], 5, Color(0.75, 0.76, 0.80)); b.lathe("gold", Vector3(0.18, 0.95, 0.20), [Vector2(0.0, 0.0), Vector2(0.25, 0.01), Vector2(0.0, 0.03)], 9, Color.WHITE)
	var mesh_ := b.commit(); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = mesh_; mm.instance_count = 130; var g := RandomNumberGenerator.new(); g.seed = 40 + side
	for i in 130: var x := -42.0 + (i % 26) * 3.35 + g.randf_range(-0.4, 0.4); var z := (-62.0 - (i / 26) * 2.6 if side == 0 else 74.0 + (i / 26) * 2.6) + g.randf_range(-0.4, 0.4); mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, (0.0 if side == 0 else PI) + g.randf_range(-0.15, 0.15)).scaled(Vector3.ONE * g.randf_range(0.94, 1.06)), Vector3(x, h(x, z), z)))
	var m := MultiMeshInstance3D.new(); m.multimesh = mm; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; area.add_child(m); m.name = "host%d" % side
func _howdah(a: Animal, chief: bool) -> void:
	var b := MeshBuilder.new(); var C := Color(0.55, 0.07, 0.10); b.lathe("cloth", Vector3(0, 1.62, -0.15), [Vector2(0.80, -0.35), Vector2(0.79, 0.35), Vector2(0.62, 0.72), Vector2(0.30, 0.90), Vector2(0.0, 0.95)], 20, C); b.lathe("gold", Vector3(0, 1.28, -0.15), [Vector2(0.815, 0.0), Vector2(0.81, 0.08)], 20, Color.WHITE); b.box("wood", Vector3(0, 2.72, -0.30), Vector3(1.1, 0.40, 0.9), Color(0.55, 0.30, 0.12), "fblrt"); b.box("gold", Vector3(0, 2.92, -0.30), Vector3(1.16, 0.05, 0.96), Color.WHITE, "fblr")
	for x in [-0.5, 0.5]: for z in [-0.7, 0.1]: b.lathe("gold", Vector3(x, 2.9, z), [Vector2(0.025, 0), Vector2(0.02, 1.1)], 6, Color.WHITE)
	b.lathe("cloth", Vector3(0, 3.95, -0.30), [Vector2(0.85, 0.0), Vector2(0.6, 0.35), Vector2(0.0, 0.70)], 8, C, Color(0.92, 0.62, 0.2)); var m := Tales.mesh(a, b, 400); m.scale = Vector3(1, 1, 1.35); var r := CharacterRig.make("man_kurta", Tales.col("man_kurta", 61, {"top": Color(0.86, 0.62, 0.16) if chief else Color(0.42, 0.06, 0.08)})); r.position = Vector3(0, 1.76, 0.80); r.sit = 1.0; r.astride = 1.0; r.act = "rein"; a.add_child(r); r.animate(0.3); r.animate(0.3); r.until(140)
func _process(dt: float) -> void:
	if area == null: return
	if Arena.now != area or not is_instance_valid(area): _wake(); return
	var P: Player = main.player; _t += dt; GameState.hour = 6.9 + minf(_t / 400.0, 0.5); _horn -= dt; if _horn <= 0: _horn = randf_range(9, 16); Sfx.play(["conch", "elephant", "crowd"][randi() % 3], -9, randf_range(0.8, 1.0))
	if P.rig._held_n != "sword": P.rig.hold("sword")
	# the sword reaches further than a fist
	var sw := P.rig.punching() and P.rig._punch > 0.35; var F := Vector3(sin(P.heading), 0, cos(P.heading))
	if sw and not _swing:
		for f in foes: if is_instance_valid(f) and not f.st in ["kneel", "home"]: var g := (f.global_position - P.global_position) * Vector3(1, 0, 1); if g.length() > 1.25 and g.length() < 2.4 and g.normalized().dot(F) > 0.55: f.on_punched(P, 1.0, false); break
	_swing = sw; var up := foes.filter(func(f): return is_instance_valid(f) and not f.st in ["kneel", "home"]); _next -= dt
	if called < NEED and up.size() < LIVE and _next <= 0: _next = 1.6; var big := called == NEED - 1; var a := randf_range(-10.0, 10.0); var f := Foe.new(self, area.at(clampf(P.global_position.x + a, -40, 40), minf(P.global_position.z - 17.0, 30.0)) - area.global_position, big, called); called += 1; area.add_child(f); foes.append(f); if big: Tales.toast("Their captain", "He is strong. Lift the shield when his sword goes up.")
	up.sort_custom(func(x, y): return x.global_position.distance_squared_to(P.global_position) < y.global_position.distance_squared_to(P.global_position))
	for f in foes.duplicate():
		if not is_instance_valid(f): foes.erase(f); continue
		f.tick(dt, P, up.find(f) < 2 and up.find(f) >= 0); if f.st == "home" and f.t > 9.0: foes.erase(f); f.queue_free()
	for i in friends.size():
		var q: Array = friends[i]; var r: CharacterRig = q[0]; q[2] += dt; var to := P.global_position + Vector3(-5.6 + i * 2.8, 0, 3.4 + (i % 2)); var g := (to - r.global_position) * Vector3(1, 0, 1); var go := g.length() > 1.2; if go: var p := r.global_position + g.limit_length(3.4 * dt); p.y = area.y(p.x, p.z); r.global_position = p
		r.rotation.y = lerp_angle(r.rotation.y, atan2(g.x, g.z) if go else PI, 1 - exp(-6 * dt)); r.speed = 3.4 if go else 0.0; r.act = "" if go else ("cheer" if _end > 0 or fmod(q[2], 11.0) < 2.0 else "shieldarm"); r.animate(dt)
	for q in elephants:
		var a: Animal = q[0]; q[2] += dt; var x: float = q[1].x + 9.0 * sin(q[2] * 0.12); var z: float = q[1].y; var v := 9.0 * 0.12 * cos(q[2] * 0.12); a.position = area.at(x, z) - area.global_position; a.rotation.y = lerp_angle(a.rotation.y, PI / 2 * signf(v) if _end < 0 else 0.0, 1 - exp(-1.2 * dt)); a.speed = absf(v); a.act = "sit" if _end > 0 else ""; a.animate(dt)
	_hp = minf(100.0, _hp + 2.2 * dt); GameState.health = clampf(_hp, 20.0, 100.0)
	if _hp <= 12.0: stats.wake += 1; Tales.toast("You sit up in bed", "Your heart is drumming. Close your eyes, the dream goes on.", true); _again = true; Arena.shut(); _wake(); return
	if beaten >= NEED and _end < 0: _end = 7.0; Sfx.play("conch", 2); Sfx.play("cheer", 2); Tales.toast("The field is yours", "Their elephants kneel. The gate of the fort opens.")
	if _end > 0: _end -= dt; if _end <= 0: stats.wins += 1; _won = true; Arena.shut(); _wake()
var _again := false
var _won := false
func _wake() -> void:
	if area == null: return
	area = null; foes.clear(); friends.clear(); elephants.clear(); var P: Player = main.player; GameState.hour = _hour; GameState.health = 100.0; P.shield = false; P.rig.hold(""); P.rig.act = ""; Goods.dress(P)
	if _won: Sfx.play("ring_old", -8); GameState.toast.emit("You wake up", "The clock rings. On your arm there is a red stripe, as if from a shield.")
func begin(_s: Dictionary) -> void: _won = false; _again = false; open()
func step(s: Dictionary, _dt: float) -> int:
	if _won: _won = false; return 1
	if _again or area == null: _again = false; return -1
	main.missions.marker = foes[-1].global_position if foes.size() > 0 and is_instance_valid(foes[-1]) else area.at(0, 20); main.missions.objective.emit("%s   %d of %d    Strength %d" % [s.objective, beaten, NEED, int(_hp)], main.missions.mission().title); return 0
func stop() -> void:
	if area: Arena.shut(); _wake()
