class_name SeaFight extends Node3D
## Two men push a woman's sundal cart into the sea because she does not pay them. Step between: hands, knees and feet, on wet sand.
## One falls on the sand, the other backwards into the waves. Then the cart has to come out of the water again.
const SAY := ["No money, no place on this beach!", "Push, push! Let the fish buy her sundal!"]
const OW := ["My stomach... who kicks like that?", "Water in my nose! Salt water!", "Enough, brother, enough."]
var main: Node
var p := Vector3.INF                 # where the cart ends up, in knee-deep water
var out := Vector3.ZERO
var st := ""                         # push, fight, pull
var men: Array[Npc] = []
var cart: Node3D = null
var gone := 0.0                      # how far it has been pushed, metres
var stats := {"down": 0, "wet": 0, "sand": 0, "saved": 0}
var _set: Node3D = null
var _seller: Interior.Person = null
var _bub: Bubble = null
var _looked := false
var _t := 0.0
var _hurt: Array = []                # [npc, seconds, sits]
const ROLL := 9.0                    # from the dry sand to the water

func arrive() -> void: _clear(); p = Vector3.INF; _looked = false
func tick() -> bool:
	if st != "pull" or main.player.vehicle or main.player.global_position.distance_to(cart.global_position) > 2.3: return false
	main.hud.set_prompt(""); main.hud.say_prompt("Hold [E]  Pull the cart out"); return true
## Depth of the quiet sea at a place, without waves.
static func still(q: Vector3) -> float: return -World.P.height(q.x, q.z)
func spot(_n: String) -> Vector3: _find(); return Vector3.INF if p == Vector3.INF else land(ROLL + 2.5)
## A point x metres from the water place towards the land.
func land(x: float) -> Vector3: var q := p - out * x; q.y = World.ground(q); return q
func _find() -> void:
	if _looked: return
	_looked = true; if Sea.kind != 1: return
	var P := World.P; var c: Vector3 = main.spawn_point()
	for r in range(40, int(P.R * 2.0), 14):
		var n := clampi(r / 6, 16, 110); for i in n:
			var q := c + Vector3(cos(TAU * i / n), 0, sin(TAU * i / n)) * r; if maxf(absf(q.x), absf(q.z)) > P.R - 90.0: continue
			var d := Sea.field(q).x; if d < 1.0 or d > 16.0: continue
			var o := Sea.out(q); if o.length() < 0.5: continue
			for k in 24: var w: float = still(q); if absf(w - 0.28) < 0.05: break
			else: q += o * clampf((0.28 - w) * 6.0, -3.0, 3.0)
			if absf(still(q) - 0.28) > 0.1 or not _open(q, o): continue
			p = Vector3(q.x, World.ground(q), q.z); out = o; return
## Free sand all the way: no wall, no street, no steep bank.
func _open(q: Vector3, o: Vector3) -> bool:
	var P := World.P; for x in [0.0, 4.0, 8.0, 12.0, 16.0]:
		var a: Vector3 = q - o * x; if P.on_road(a, 2.0) or P.corners_near(P.chunk_of(a), Vector2(a.x, a.z), 3.0) > 0 or Nav.at(P, a) >= 0: return false
		if absf(P.height(a.x, a.z) - P.height(q.x, q.z)) > 0.4 + x * 0.16: return false
	return still(q - o * 9.0) < -0.1
func begin(_s: Dictionary) -> void:
	_find(); if p == Vector3.INF: return
	_clear(); _set = Node3D.new(); _set.process_mode = Node.PROCESS_MODE_PAUSABLE; add_child(_set); cart = _cart(); _set.add_child(cart); gone = ROLL * 0.45; _place(); st = "push"; _t = 0.0; stats = {"down": 0, "wet": 0, "sand": 0, "saved": 0}
	var side := out.cross(Vector3.UP); _seller = Cast.person(_set, main, "woman_sari", land(ROLL + 0.5) + side * 2.4, atan2(out.x, out.z), "", "Selvi", {"top": Color(0.72, 0.12, 0.20), "bottom": Color(0.93, 0.66, 0.12)}); _seller.act = "pray"; _bub = Bubble.on(_seller, 1.95)
	for i in 2:
		var n: Npc = main.missions.person(["man_lungi", "man_tee"][i], _at(i)); n.named = ""; n.brain.health = [62.0, 88.0][i]; n.state = "puppet"; men.append(n)
func _at(i: int) -> Vector3: var q := cart.global_position - out * 1.0 + out.cross(Vector3.UP) * (0.45 if i else -0.45); q.y = World.ground(q); return q
func _place() -> void: var q := land(ROLL - gone); var u := (q + out * 0.7 - (q - out * 0.7)) * Vector3(1, 0, 1); u.y = World.ground(q + out * 0.7) - World.ground(q - out * 0.7); cart.global_transform = Transform3D(Basis.looking_at(-u.normalized()), q)
func stop() -> void: _clear()
func _clear() -> void:
	if is_instance_valid(_set): _set.queue_free()
	_set = null; cart = null; _seller = null; _bub = null; st = ""; for n in men: if is_instance_valid(n): n.queue_free()
	men.clear(); _hurt.clear()
func step(_s: Dictionary, dt: float) -> int:
	if p == Vector3.INF or cart == null: return 1
	var P: Player = main.player; _t += dt; var d := P.global_position.distance_to(cart.global_position)
	match st:
		"push":
			if d < 55.0: gone = minf(ROLL, gone + dt * 0.75); _place()      # they wait until somebody can see it
			for i in men.size():
				var n := men[i]; if not is_instance_valid(n): continue
				if n.state == "puppet": n.global_position = _at(i); n._heading = atan2(out.x, out.z); n.rotation.y = n._heading; n.rig.act = "haul"
				elif n.state != "puppet": st = "fight"      # somebody was hit already
			if _t > 3.0 and d < 40.0: _t = 0.0; var i := randi() % 2; if is_instance_valid(men[i]) and men[i].state == "puppet": men[i].bark(SAY[i], 2.4)
			elif _t > 1.5 and _t - dt <= 1.5 and d < 40.0: _bub.put(["Leave my cart! I have two children!", "Somebody, please!"][randi() % 2], 1.6)
			if d < 4.2 and not P.vehicle or st == "fight": _go()
		"fight":
			var up := 0; var busy := 0
			for n in men: if is_instance_valid(n) and n.state == "fight": busy += 1
			for n in men:
				if not is_instance_valid(n) or n.has_meta("beat"): continue
				if n.dead or n.state == "down" and n.brain.health <= 0: _beaten(n); continue
				up += 1; if n.state in ["stand", "act", "talk", "puppet"] and busy < 2 and P.global_position.distance_to(n.global_position) < 14.0 and not P.vehicle: busy += 1; n.state = "act"; n.rig.act = ""; n._start("fight", P, P.global_position)
			if up == 0: st = "pull"; _seller.act = "wave"; _bub.put("You hit like a wave! Quick, the cart, before it floats away!", 4.0); main.missions.objective.emit("Pull the cart out of the water (hold E)", main.missions.mission().title)
		"pull":
			var near_ := d < 2.3 and not P.vehicle; var on := near_ and GameInput.held("interact")
			if on: gone = maxf(0.0, gone - dt * 1.7); _place(); var q := cart.global_position - out * 1.25; q.y = World.ground(q); P.global_position = P.global_position.lerp(q, minf(1.0, dt * 9.0)); P.velocity = Vector3.ZERO; P.heading = atan2(out.x, out.z); P.rig.act = "haul"
			elif P.rig.act == "haul": P.rig.act = ""
			if gone <= 0.0: P.rig.act = ""; stats.saved = 1; GameState.count("sundal_saved"); _seller.act = "greet"; GameState.more["beach_fed"] = true; main.life.eat(0.35, 6); Tales.toast("Selvi's sundal", "Hot, with coconut and raw mango. She will not take your money."); st = "done"; _t = 0.0
		"done": if _t > 2.5: return 1
	_rest(dt); return 0
func _go() -> void:
	st = "fight"; _seller.act = "cower"; for n in men: if is_instance_valid(n) and n.state == "puppet": n.state = "act"; n.rig.act = ""
	main.missions.objective.emit("Stop the two men", main.missions.mission().title); main.fight._say("Left mouse: fist     K: kick     E: grab, then knee")
func _beaten(n: Npc) -> void:
	n.set_meta("beat", 1); n._t = 60.0; stats.down += 1; GameState.count("goon"); if stats.down == 2 and still(n.global_position) > -0.35: n._slide += out * 2.4      # the wave takes his feet away
	_hurt.append([n, 0.0, false, false])
## Whoever is beaten falls: sand flies up or the water does. After that he sits there and holds his stomach.
func _rest(dt: float) -> void:
	for q in _hurt:
		var n = q[0]; if not is_instance_valid(n): continue
		q[1] += dt; if not q[3] and q[1] > 0.45:
			q[3] = true; var at: Vector3 = n.global_position; var wet := Sea.wade(at) > 0.03 or still(at) > 0.02
			if wet: stats.wet += 1; var fx := WaterFx.drops(70, 0.8); fx.one_shot = true; fx.emitting = false; _set.add_child(fx); fx.global_position = Vector3(at.x, Sea.height(at), at.z); fx.emitting = true; Sfx.at("splash", at, 0, 0.8)
			else: stats.sand += 1; var s := VehicleFx.puff(22, 0.9, 0.3, 1.2, Color(0.86, 0.74, 0.54, 0.5)); s.one_shot = true; s.emitting = false; _set.add_child(s); s.global_position = at + Vector3.UP * 0.1; s.emitting = true; Sfx.at("hit", at, -4, 0.5)
		if not q[2] and q[1] > 3.2 and not n.dead: q[2] = true; n.brain.health = maxf(n.brain.health, 12.0); n.state = "act"; n.action = "sit_ground"; n.goal = n.global_position; n.e = -1; n._t = 90.0; n.fi.erase("by"); n.bark(OW[randi() % OW.size()], 3.0)
func _cart() -> Node3D:
	var n := Node3D.new(); var b := MeshBuilder.new(); var w := Color(0.20, 0.46, 0.62)
	b.box("wood", Vector3(0, 0.78, 0), Vector3(1.0, 0.07, 1.5), Color(0.50, 0.33, 0.18), "fblrtd"); for s in [-1.0, 1.0]: b.box("paint", Vector3(s * 0.48, 0.62, 0), Vector3(0.04, 0.30, 1.5), w, "fblrtd"); b.box("paint", Vector3(0, 0.62, s * 0.73), Vector3(1.0, 0.30, 0.04), Color(0.90, 0.68, 0.14), "fblrtd")
	for x in [-0.53, 0.53]: for z in [-0.45, 0.45]: b.xf = Transform3D(Basis(Vector3.BACK, PI / 2), Vector3(x + 0.02, 0.27, z)); b.lathe("cloth", Vector3.ZERO, [Vector2(0.20, 0), Vector2(0.27, 0), Vector2(0.27, 0.04), Vector2(0.20, 0.04), Vector2(0.20, 0)], 18, Color(0.07, 0.07, 0.07)); b.box("metal", Vector3.ZERO, Vector3(0.42, 0.02, 0.02), Color(0.6, 0.6, 0.6)); b.box("metal", Vector3.ZERO, Vector3(0.02, 0.02, 0.42), Color(0.6, 0.6, 0.6)); b.xf = Transform3D()
	for x in [-0.44, 0.44]: for z in [-0.66, 0.66]: b.box("metal", Vector3(x, 1.38, z), Vector3(0.025, 1.2, 0.025), Color(0.55, 0.55, 0.56), "fblr")
	for i in 6: b.box("cloth", Vector3(-0.50 + i * 0.20, 1.99, 0), Vector3(0.20, 0.03, 1.72), [Color(0.88, 0.14, 0.14), Color(0.96, 0.95, 0.90)][i % 2], "fblrtd"); b.box("cloth", Vector3(-0.50 + i * 0.20, 1.92, 0.86), Vector3(0.20, 0.13, 0.012), [Color(0.88, 0.14, 0.14), Color(0.96, 0.95, 0.90)][i % 2], "fb")
	b.lathe("rail", Vector3(-0.15, 0.82, 0.25), [Vector2(0.16, 0), Vector2(0.30, 0.16), Vector2(0.31, 0.17), Vector2(0.27, 0.15), Vector2(0, 0.13)], 20, Color(0.72, 0.73, 0.74)); b.lathe("cloth", Vector3(-0.15, 0.94, 0.25), [Vector2(0.25, 0), Vector2(0.16, 0.10), Vector2(0, 0.14)], 16, Color(0.80, 0.66, 0.38))
	for i in 5: b.lathe("cloth", Vector3(0.28, 0.82, -0.55 + i * 0.19), [Vector2(0.03, 0), Vector2(0.06, 0.13), Vector2(0, 0.11)], 9, Color(0.90, 0.88, 0.80))
	for i in 3: b.lathe("cloth", Vector3(-0.28 + i * 0.19, 0.82, -0.45), [Vector2(0.02, 0), Vector2(0.07, 0.05), Vector2(0.055, 0.14), Vector2(0, 0.17)], 10, Color(0.42, 0.62, 0.16))
	b.box("paint", Vector3(0, 0.60, 0.755), Vector3(0.86, 0.22, 0.01), Color(0.96, 0.94, 0.88), "f"); Tales.mesh(n, b); var l := Label3D.new(); l.text = "செல்வி சுண்டல்"; l.font = Style.font(false, 800); l.font_size = 64; l.outline_size = 0; l.pixel_size = 0.0016; l.modulate = Color(0.68, 0.08, 0.08); l.shaded = true; l.position = Vector3(0, 0.60, 0.764); l.visibility_range_end = 50; n.add_child(l)
	Tales.solid(Tales.body(n, 16), Vector3(0, 0.7, 0), Vector3(1.1, 1.4, 1.6)); return n
