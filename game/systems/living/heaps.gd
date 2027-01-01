class_name Heaps extends Node3D
## Rubbish heaps at the side of the street. Step into one and the foot comes up again: "Ugh!" Sweep one away, and it stays away for the day.
const MANY := 3
const FAR := 120.0
const UGH := ["Ugh! Disgusting!", "Ayyo! What is THAT?", "Yuck. That was soft.", "Chee! My new shoes!"]
const WHAT := ["Banana peel, old rice, and something with legs.", "It is warm. Why is it warm?", "Your shoe makes a new sound now.", "A cat looks at you. It had plans with that fish."]
const THANKS := ["At last somebody!", "My son should see this.", "God bless your back, child."]
var main: Node
var heaps: Array = []                # [node, place]
var stats := {"stepped": 0, "swept": 0}
var _t := 4.0
var _cd := 0.0
var _sweep := {}                     # {i, t}
var _r := RandomNumberGenerator.new()
static var _m: ArrayMesh
func _ready() -> void: _r.randomize()
func arrive() -> void:
	for q in heaps: if is_instance_valid(q[0]): q[0].queue_free()
	heaps.clear(); _t = 4.0; _sweep = {}
static func book() -> Dictionary:
	var B: Dictionary = GameState.more.get_or_add("heaps", {"day": GameState.day, "clean": []}); if int(B.day) != GameState.day: B.day = GameState.day; B.clean = []
	return B
## Was this corner swept today?
func swept(p: Vector3) -> bool:
	for q in book().clean: if q[0] == World.P.id and Vector2(q[1] - p.x, q[2] - p.z).length() < 30.0: return true
	return false
static func mesh() -> ArrayMesh:
	if _m: return _m
	var b := MeshBuilder.new(); var g := RandomNumberGenerator.new(); g.seed = 4; b.xf = Transform3D(Basis.from_scale(Vector3(1.0, 1.0, 0.72)), Vector3.ZERO); b.lathe("dirt", Vector3.ZERO, [Vector2(0.66, 0), Vector2(0.55, 0.03), Vector2(0.34, 0.09), Vector2(0.14, 0.13), Vector2(0, 0.135)], 11, Color(0.20, 0.16, 0.12))
	for i in 150:      # wrappers, peels, paper, leaves
		var a := g.randf() * TAU; var r := sqrt(g.randf()) * 0.78; var y := 0.135 * (1.0 - clampf(r / 0.66, 0.0, 1.0)) + 0.014 + g.randf() * 0.03; var s := g.randf_range(0.03, 0.10)
		b.xf = Transform3D(Basis.from_euler(Vector3(g.randf_range(-0.7, 0.7), g.randf() * TAU, g.randf_range(-0.7, 0.7))), Vector3(cos(a) * r, y, sin(a) * r * 0.72)); b.box("flat", Vector3.ZERO, Vector3(s * 1.5, 0.008, s), [Color(0.55, 0.42, 0.24), Color(0.70, 0.66, 0.58), Color(0.62, 0.14, 0.10), Color(0.36, 0.30, 0.20), Color(0.74, 0.60, 0.16), Color(0.24, 0.36, 0.14), Color(0.18, 0.32, 0.50), Color(0.80, 0.78, 0.72), Color(0.46, 0.34, 0.20)][i % 9], "fblrtd")
	for i in 3: b.xf = Transform3D(Basis.from_euler(Vector3(0, i * 2.1, 0)), Vector3(0.28 - i * 0.25, 0.14, 0.10 * i)); for k in 3: b.quad("flat", Vector3(0, 0.03, 0), Vector3(0.02, 0.03, 0.02), Vector3(0.10 * cos(k * 2.1) + 0.02, 0.0, 0.10 * sin(k * 2.1)), Vector3(0.10 * cos(k * 2.1), 0.0, 0.10 * sin(k * 2.1) - 0.02), Color(0.86, 0.70, 0.12), Color(0, 0, 0, 0))
	b.xf = Transform3D(Basis(Vector3.BACK, 1.45), Vector3(-0.30, 0.13, -0.22)); b.lathe("gloss", Vector3.ZERO, [Vector2(0.035, 0), Vector2(0.036, 0.15), Vector2(0.014, 0.20), Vector2(0, 0.21)], 9, Color(0.30, 0.52, 0.60)); b.xf = Transform3D()
	_m = b.commit(); return _m
func lay(at: Vector3) -> Node3D:
	var n := Node3D.new(); add_child(n); n.global_position = at; n.rotation.y = _r.randf() * TAU; var m := MeshInstance3D.new(); m.mesh = mesh(); m.visibility_range_end = 70.0; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.add_child(m); n.scale = Vector3.ONE * _r.randf_range(0.85, 1.25)
	for i in 2: var w := MeshInstance3D.new(); w.mesh = Props.mesh("trash"); w.position = Vector3(-0.42 + i * 0.25, 0.0, -0.34 - i * 0.12); w.rotation.y = i * 1.9; w.scale = Vector3.ONE * (0.9 - i * 0.2); w.visibility_range_end = 60.0; n.add_child(w)
	var f := CPUParticles3D.new(); f.amount = 7; f.lifetime = 1.6; f.local_coords = true; f.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE; f.emission_sphere_radius = 0.45; f.position.y = 0.42; f.gravity = Vector3.ZERO; f.direction = Vector3.UP; f.spread = 180.0; f.initial_velocity_min = 0.25; f.initial_velocity_max = 0.7; f.orbit_velocity_min = 0.0; f.tangential_accel_min = -3.0; f.tangential_accel_max = 3.0; var q := BoxMesh.new(); q.size = Vector3(0.012, 0.010, 0.016); q.material = Mats.get_mat("flat"); f.mesh = q; f.color = Color(0.03, 0.03, 0.03); f.visibility_range_end = 14.0; f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.add_child(f)
	heaps.append([n, at]); return n
func near(r := 1.35) -> int:
	var p: Vector3 = main.player.global_position; var b := -1; var bd := r; for i in heaps.size(): var d := p.distance_to(heaps[i][1]); if d < bd: bd = d; b = i
	return b
func tick() -> bool:
	if main.player.vehicle or _sweep.size() > 0: return _sweep.size() > 0
	var i := near(); if i < 0 or _cd > 17.0: return false
	main.hud.set_prompt(""); main.hud.say_prompt("[E]  Sweep it away"); if GameInput.just("interact"): sweep(i)
	return true
func sweep(i: int) -> void: _sweep = {"i": i, "t": 3.2}; main.player.play_act("sweep", 3.2); main.player.velocity = Vector3.ZERO; Sfx.play("swing", -14, 0.5)
func _process(dt: float) -> void:
	if main == null or World.P == null or main.state != main.PLAY: return
	_cd = maxf(0.0, _cd - dt); var P: Player = main.player
	if _sweep.size() > 0:
		_sweep.t -= dt; var n: Node3D = heaps[_sweep.i][0]; n.scale = n.scale.move_toward(Vector3.ONE * 0.05, dt * 0.36)
		if P.global_position.distance_to(heaps[_sweep.i][1]) > 2.2: _sweep = {}; return
		if _sweep.t <= 0.0: var at: Vector3 = heaps[_sweep.i][1]; book().clean.append([World.P.id, at.x, at.z]); n.queue_free(); heaps.remove_at(_sweep.i); _sweep = {}; stats.swept += 1; GameState.count("heap"); _thank(at)
		return
	if not P.vehicle and _cd <= 0.0 and P.is_on_floor() and P.pace() > 0.6: var i := near(0.62); if i >= 0: _step(i)
	_t -= dt; if _t > 0.0: return
	_t = 2.5; var p := P.global_position; for i in range(heaps.size() - 1, -1, -1): if heaps[i][1].distance_to(p) > FAR: heaps[i][0].queue_free(); heaps.remove_at(i)
	if heaps.size() >= MANY or p.y > 1500.0 or not World.P.head.kind in ["city", "town"] or main.life.room != null: return
	var q: Vector3 = main.finds._place(p, 16.0, 80.0, 0.45); if q != Vector3.INF and not swept(q) and not heaps.any(func(h): return h[1].distance_to(q) < 35.0): lay(q)
## The foot comes up, shakes, and everybody near laughs or turns away.
func _step(i: int) -> void:
	_cd = 20.0; stats.stepped += 1; var P: Player = main.player; var k := _r.randi() % UGH.size(); P.velocity = Vector3.ZERO; P.rig.kick(); P._kick_hit = true; var B: Dictionary = main.body.book(); B.dirt = minf(1.0, B.dirt + 0.18)
	var she: bool = People.fem(String(P.rig.tints.get("who", {}).get("k", "man"))); Sfx.play("splash", -16, 0.45); Voice.say(UGH[k], 71 if she else 40, she, 1.0, true); GameState.toast.emit(UGH[k], WHAT[k]); GameState.count("yuck")
	for n in get_tree().get_nodes_in_group("npc"): if n is Npc and n.state in ["act", "stand", "walk"] and n.global_position.distance_to(heaps[i][1]) < 9.0 and _r.randf() < 0.5: n.bark(["Ha ha! Watch your step!", "Every day somebody.", "Wash it before you come near me."][_r.randi() % 3], 2.2); break
func _thank(at: Vector3) -> void:
	GameState.toast.emit("Clean corner", "It stays like this until tomorrow. You are allowed to be proud."); Sfx.play("complete", -14)
	for n in get_tree().get_nodes_in_group("npc"): if n is Npc and n.state in ["act", "stand", "walk"] and n.global_position.distance_to(at) < 14.0: n.bark(THANKS[_r.randi() % THANKS.size()], 2.6); n.brain.opinion = minf(1.0, n.brain.opinion + 0.25); return
