class_name DelhiDays extends Node3D
## Days in Delhi: a food cart that is not clean, waking up in hospital while it rains, a friend with a small white car,
## a rented room with a flowered sheet, and the night of lights with lamps, floor patterns, dancing and fireworks.
const TALK := ["Get in, get in! You look like yesterday's flat bread.", "I told you: eat where the drivers eat, not where the flies eat.", "The man who sold you that food also has your card number. He is not a cook.", "Look at the rain. In your south it rains warm, here it rains traffic."]
const LAMPS := 7
const DANCE := 6.0
var main: Node
var cart: Node3D = null
var lift: Vehicle = null             # the small white car
var rider: CharacterRig = null
var yard := Vector3.INF              # where the festival is
var party: Node3D = null
var lit := 0
var danced := 0.0
var sick := 0                        # 0 not yet, 1 eaten, 2 fell down
var slept := false
var tea := false
var _spots := {}
var _lights: Array = []
var _dancers: Array[CharacterRig] = []
var _boom := 0.0
var _t := 0.0
var _i := 0
var _bub: Bubble
var _path := PackedVector3Array()
var _s := 0.0
var _shell_: Node3D = null
func arrive() -> void: _clear(); _spots.clear(); yard = Vector3.INF; sick = 0; slept = false; tea = false
func _clear() -> void:
	for n in [cart, party, _shell_]: if is_instance_valid(n): n.queue_free()
	cart = null; party = null; _shell_ = null; _lights.clear(); _dancers.clear()
func tick() -> bool: return false
func spot(n: String) -> Vector3:
	if n == "yard": _yard(); return yard
	if _spots.has(n): return _spots[n]
	var P := World.P; var L: Life = main.life; var p: Vector3 = main.spawn_point()
	match n:
		"cart": var F := L.facilities("food"); p = P.roadside((Life.front(F[mini(1, F.size() - 1)], 3.0) if F.size() > 0 else p) + Vector3(9, 0, 5), 1.0, 1.0); p = _open_place(p)
		"door": var h := L.nearest("hospital", p); p = P.roadside(Life.front(h, 4.0) if not h.is_empty() else p, 1.0, -1.4)
		"room": p = _lane(p)
	_spots[n] = p; return p
## Beside the same street, but not under a tree and not on a slope.
func _open_place(p: Vector3) -> Vector3:
	var P := World.P; for i in 30:
		var q := P.roadside(p + Vector3(cos(i * 2.4), 0, sin(i * 2.4)) * i * 1.6, 1.0, 1.0); var good := absf(World.ground(q + Vector3(1.2, 0, 0)) - World.ground(q - Vector3(1.2, 0, 0))) < 0.25 and absf(World.ground(q + Vector3(0, 0, 1.2)) - World.ground(q - Vector3(0, 0, 1.2))) < 0.25
		for k in range(0, P.trees.size(), 5): if absf(P.trees[k] - q.x) < 2.6 and absf(P.trees[k + 2] - q.z) < 2.6 and P.trees[k + 4] > 0.0: good = false; break
		if good: return q
	return p
## A narrow lane for the room: the narrowest street that is near.
func _lane(c: Vector3) -> Vector3:
	var P := World.P; var best := P.roadside(c, 1.0, 0.8); var bw := 99.0
	for i in 40: var a := i * 2.4; var q := c + Vector3(cos(a), 0, sin(a)) * (50.0 + i * 5.0); var e := P.nearest(q, 6, 2); if e[0] >= 0 and P.ewidth(e[0]) > 2.0 and P.ewidth(e[0]) < bw: bw = P.ewidth(e[0]); best = P.roadside(q, 1.0, 0.8)
	return best
func _yard() -> void: if yard == Vector3.INF: yard = main.fair.free_land(9.0, 60, 900, 0.10, true); if yard == Vector3.INF: yard = World.P.roadside(main.spawn_point() + Vector3(40, 0, 30), 1.0, 5.0)
func _tell(t: String) -> void: main.missions.objective.emit(t, main.missions.mission().title)
func begin(s: Dictionary) -> void:
	_t = 0.0; match String(s.scene):
		"delhi_food": if sick != 2: sick = 0; _make_cart()
		"delhi_lift": _make_lift()
		"delhi_room": slept = false; tea = false
		"delhi_lights": _make_party(); lit = 0; danced = 0.0
func stop() -> void:
	if is_instance_valid(lift): var v := lift; main.get_tree().create_timer(60.0, false).timeout.connect(func(): if is_instance_valid(v) and main.player.vehicle != v: main.vehicles.erase(v); v.queue_free())
	lift = null; if is_instance_valid(rider): rider.queue_free()
	rider = null; if is_instance_valid(_shell_): _shell_.queue_free()
	for n in [cart, party]: if is_instance_valid(n): var o: Node3D = n; main.get_tree().create_timer(45.0, false).timeout.connect(func(): if is_instance_valid(o): o.queue_free())
	cart = null; party = null; _lights.clear(); _dancers.clear()
func step(s: Dictionary, dt: float) -> int:
	_t += dt; match String(s.scene):
		"delhi_food": return _food(dt)
		"delhi_lift": return _drive(s, dt)
		"delhi_room": return _room(s)
		"delhi_lights": return _festival(dt)
	return 1
# --- bad food ------------------------------------------------------------------------------------------------------
func _make_cart() -> void:
	if is_instance_valid(cart): cart.queue_free()
	cart = Node3D.new(); cart.process_mode = Node.PROCESS_MODE_PAUSABLE; add_child(cart); var p := spot("cart"); p.y = World.ground(p); var e := World.P.nearest(p, 8, 4); var d: Vector3 = (World.P.along(e[0], e[1])[0] - p) * Vector3(1, 0, 1); cart.global_position = p; cart.rotation.y = atan2(d.x, d.z); var b := MeshBuilder.new()
	b.box("wood", Vector3(0, 0.80, 0), Vector3(1.7, 0.10, 0.85), Color(0.30, 0.48, 0.62), "fblrtd"); b.box("rail", Vector3(0, 0.62, 0), Vector3(1.6, 0.26, 0.75), Color(0.55, 0.57, 0.58), "fblrd"); for x in [-0.62, 0.62]: for z in [-0.42, 0.42]: b.xf = Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(x, 0.27, z)); b.lathe("metal", Vector3.ZERO, [Vector2(0.27, -0.02), Vector2(0.27, 0.02), Vector2(0.21, 0.02), Vector2(0.21, -0.02)], 18, Color(0.08, 0.08, 0.08)); b.lathe("metal", Vector3.ZERO, [Vector2(0.04, -0.03), Vector2(0.04, 0.03), Vector2(0, 0.03)], 8, Color(0.5, 0.5, 0.5)); for k in 4: b.xf = Transform3D(Basis(Vector3.BACK, k * PI / 4), Vector3(x, 0.27, z)); b.box("metal", Vector3.ZERO, Vector3(0.44, 0.015, 0.015), Color(0.45, 0.45, 0.45), "fblrtd")
	b.xf = Transform3D(); for x in [-0.8, 0.8]: b.box("wood", Vector3(x, 1.5, -0.36), Vector3(0.04, 1.4, 0.04), Color(0.4, 0.3, 0.2), "fblr"); b.box("wood", Vector3(x, 1.4, 0.38), Vector3(0.04, 1.2, 0.04), Color(0.4, 0.3, 0.2), "fblr")
	b.box("cloth", Vector3(0, 2.12, 0), Vector3(2.0, 0.03, 1.3), Color(0.15, 0.32, 0.62), "fblrtd"); b.lathe("metal", Vector3(-0.42, 0.86, 0), [Vector2(0.10, 0), Vector2(0.27, 0.12), Vector2(0.25, 0.12), Vector2(0.0, 0.06)], 18, Color(0.10, 0.10, 0.10)); for i in 9: b.lathe("flat", Vector3(0.18 + (i % 3) * 0.17, 0.86, -0.22 + (i / 3) * 0.18), [Vector2(0.065, 0), Vector2(0.075, 0.03), Vector2(0.0, 0.07)], 8, Color(0.86, 0.62, 0.26))
	b.lathe("gloss", Vector3(0.72, 0.86, 0.15), [Vector2(0.09, 0), Vector2(0.10, 0.16), Vector2(0.0, 0.15)], 12, Color(0.32, 0.42, 0.14)); for i in 3: b.lathe("flat", Vector3(-0.1 + i * 0.3, 0.02, 0.75 - i * 0.1), [Vector2(0.09, 0), Vector2(0.10, 0.01), Vector2(0, 0.012)], 8, Color(0.75, 0.70, 0.55))
	Tales.mesh(cart, b, 160); var st := Tales.body(cart, 17); Tales.solid(st, Vector3(0, 0.7, 0), Vector3(1.8, 1.4, 0.9))
	var m := Tales.who(cart, main.player, Vector3(0, 0, -0.95), 0.0, "man_kurta", "stir"); _bub = Bubble.on(m, 2.0); _bub.put("Special price for the gentleman from the south!", 6.0); Tales.use(cart, Vector3(0.2, 0.1, 1.0), "Eat a plate · ₹60", _eat)
func _eat() -> void:
	if sick != 0 or main.player.vehicle: return
	sick = 1; _t = 0.0; GameState.coins = maxi(0, GameState.coins - 60); main.player.play_act("eat", 4.0); _bub.put("Pay by card, sir? The machine needs the number twice.", 5.0); Sfx.play("coin", -8)
func _food(_dt: float) -> int:
	var P: Player = main.player; if sick == 2: return 1 if main.life.room == null else 0
	if sick == 0: main.missions.marker = spot("cart"); return 0
	if _t > 4.5 and _t < 9.0:
		_tell("Something is wrong with your stomach..."); if P._emote != "doubled": P._emote = "doubled"; Sfx.play("talk", -6, 0.6)
	elif _t >= 9.0: sick = 2; P._emote = ""; main.weather.set_rain(true, true); main.life.hospital("You fell down beside the cart.")
	return 0
# --- the friend with the small white car ---------------------------------------------------------------------------
func _make_lift() -> void:
	if is_instance_valid(lift): main.vehicles.erase(lift); lift.queue_free()
	var p := spot("door"); var e := World.P.nearest(p, 8, 4); var P := World.P; _path = PackedVector3Array(); var L: float = P.elen[e[0]]; var go := 1.0 if e[1] > L * 0.5 else -1.0; var n := int(clampf((e[1] if go > 0 else L - e[1]) - 2.0, 0.0, 34.0)); for i in range(n, -1, -1): var a := P.along(e[0], e[1] - go * i); var d: Vector3 = a[1] * go; var q: Vector3 = a[0] + d.cross(Vector3.DOWN) * clampf(P.ewidth(e[0]) / 2 - 1.2, 0.0, 2.2); q.y = World.ground(q); _path.append(q)
	var d0: Vector3 = P.along(e[0], e[1])[1] * go; _s = 0.0; lift = Vehicle.make("hatch", Transform3D(Basis(Vector3.UP, atan2(d0.x, d0.z)), _path[0] + Vector3.UP * 0.1), Color(0.93, 0.93, 0.91)); lift.process_mode = Node.PROCESS_MODE_PAUSABLE; main.add_child(lift); main.vehicles.append(lift); lift.set_physics_process(false); _i = 0
	var m: Npc = main.missions.people.get("Harpreet"); rider = CharacterRig.make(m.brain.look, m.rig.tints) if m else CharacterRig.make("man_shirt", Tales.col("man_shirt", 131)); Seats.put(lift, rider); _bub = Bubble.on(rider, 1.5)
func _drive(s: Dictionary, dt: float) -> int:
	if not is_instance_valid(lift): begin(s); return 0
	var P: Player = main.player; if P.vehicle != lift:
		main.missions.marker = lift.global_position; var end := float(_path.size() - 1); if _s < end and P.global_position.distance_to(_path[-1]) < 60.0:
			_s = minf(_s + clampf((end - _s) * 0.8, 0.8, 9.0) * dt, end); var i := mini(int(_s), _path.size() - 2); if i >= 0: lift.global_position = _path[i].lerp(_path[i + 1], _s - i) + Vector3.UP * 0.05
			if _s >= end: lift.set_physics_process(true); Sfx.at("horn_beep", lift.global_position, 2)
		elif _s >= end and not lift.is_physics_processing(): lift.set_physics_process(true)
		if _t > 4.0 and P.global_position.distance_to(lift.global_position) < 14.0: _t = 0.0; _bub.put("Get in! You drive, I talk." if _i < 1 else "Come back, the seat gets wet!", 3.0)
		_tell("Harpreet waits in the small white car. Get in"); return 0
	lift.set_physics_process(true); var to: Vector3 = main.missions.spot(s.to); main.missions.marker = to; _tell("%s    %d m" % [s.objective, int(Vector2(to.x - lift.global_position.x, to.z - lift.global_position.z).length())])
	if _t > 6.0 and _i < TALK.size(): _t = 0.0; main.missions._line("Harpreet", TALK[_i], 5.0); Voice.say(TALK[_i], 31, false, 1.0, true); _i += 1
	elif _t > 5.2 and _i > 0: main.missions.dialogue.emit("", "")
	if Vector2(to.x - lift.global_position.x, to.z - lift.global_position.z).length() < 16.0 and absf(lift.speed) < 1.0: main.missions.dialogue.emit("", ""); P.leave_vehicle(); return 1
	return 0
# --- the rented room -----------------------------------------------------------------------------------------------
func _room(s: Dictionary) -> int:
	var L: Life = main.life; var p := spot("room"); if L.room != null and L.room.kind == "rented":
		_tell("Lie down and sleep" if not slept else ("Make tea and flat bread" if not tea else "Go out into the morning")); return 0
	if slept and tea: return 1
	main.missions.marker = p; _tell(s.objective); if L.room == null and main.player.vehicle == null and main.player.global_position.distance_to(p) < 2.6:
		main.hud.say_prompt("[E]  Go up to the rented room"); if GameInput.just("interact"): L.go_in({"t": "rented", "rk": "rented", "n": "Rented room", "p": [p.x, p.y, p.z], "yaw": main.player.heading + PI})
	return 0
func used(what: String) -> void:
	var L: Life = main.life
	if what == "delhi_sleep":
		if slept: GameState.toast.emit("", "The sun is up. No more sleep."); return
		L._lie(L.room.bed, func(): L.skip(fposmod(6.6 - GameState.hour, 24.0), true); slept = true; GameState.toast.emit("Good morning", "The fan goes tak, tak, tak. Somebody sells onions under the window."))
	elif not slept: GameState.toast.emit("", "First sleep. The gas man says no cooking after ten.")
	elif not tea: L._do("stir", 4.0, func(): tea = true; L.eat(0.5, 20); GameState.toast.emit("Tea and flat bread", "The first is burnt, the second is a map of India, the third is round."), Vector3.INF, PI / 2, "Slowly, the milk wants to run away")
# --- the night of lights -------------------------------------------------------------------------------------------
func _make_party() -> void:
	if is_instance_valid(party): party.queue_free()
	_yard(); _lights.clear(); _dancers.clear(); party = Node3D.new(); party.process_mode = Node.PROCESS_MODE_PAUSABLE; add_child(party); party.global_position = yard; var b := MeshBuilder.new(); var r := RandomNumberGenerator.new(); r.seed = 3
	var gy := func(x: float, z: float) -> float: return World.P.height(yard.x + x, yard.z + z) - yard.y
	b.lathe("concrete", Vector3(0, 0.02, 0), [Vector2(3.5, -0.3), Vector2(3.5, 0.03), Vector2(0, 0.035)], 36, Color(0.52, 0.42, 0.36))
	var C := [Color(0.95, 0.25, 0.45), Color(1.0, 0.72, 0.10), Color(0.15, 0.65, 0.60), Color(0.55, 0.25, 0.75), Color(0.98, 0.98, 0.95)]      # the floor pattern in coloured powder
	for q in [[3.05, 24, 0, 0.42], [2.62, 24, 2, 0.26], [2.15, 16, 1, 0.42], [1.62, 16, 3, 0.30], [1.15, 10, 0, 0.36], [0.70, 8, 1, 0.26], [0.30, 6, 2, 0.17]]:
		for i in int(q[1]):
			var a: float = TAU * i / q[1]; var o := Vector3(cos(a), 0, sin(a)); var sd := Vector3(-o.z, 0, o.x); var R: float = q[0]; var w: float = q[3]; var y := Vector3(0, 0.062, 0); b.quad("flat", o * (R - w) + y, o * R - sd * w * 0.6 + y, o * (R + w) + y, o * R + sd * w * 0.6 + y, C[q[2]]); b.quad("flat", o * R + sd * w * 0.6 + y, o * (R + w) + y, o * R - sd * w * 0.6 + y, o * (R - w) + y, C[q[2]]); b.lathe("flat", o * R + Vector3(0, 0.063, 0), [Vector2(w * 0.22, 0), Vector2(0, 0.006)], 8, C[4])
	for i in 8:      # poles with chains of lamps and marigold
		var a := TAU * i / 8; var a2 := TAU * (i + 1) / 8; var p := Vector3(cos(a) * 7.0, 0, sin(a) * 7.0); p.y = gy.call(p.x, p.z); var p2 := Vector3(cos(a2) * 7.0, 0, sin(a2) * 7.0); p2.y = gy.call(p2.x, p2.z); b.lathe("wood", p, [Vector2(0.05, -0.2), Vector2(0.04, 3.8)], 7, Color(0.45, 0.32, 0.2)); var t := p + Vector3(0, 3.7, 0); var t2 := p2 + Vector3(0, 3.7, 0)
		for k in 16: var u := (k + 0.5) / 16.0; var c := t.lerp(t2, u) - Vector3(0, 0.6 * sin(PI * u), 0); b.lathe("bulb", c, [Vector2(0, 0), Vector2(0.045, 0.05), Vector2(0, 0.10)], 6, [Color(0.60, 0.26, 0.04), Color(0.60, 0.03, 0.03), Color(0.03, 0.20, 0.62), Color(0.05, 0.36, 0.06)][k % 4])
		for k in 11: b.lathe("flat", t - Vector3(0, 0.12 + k * 0.10, 0), [Vector2(0, -0.055), Vector2(0.065, 0), Vector2(0, 0.055)], 7, Color(1.0, 0.55, 0.05) if k % 3 else Color(1.0, 0.80, 0.10))
	for i in LAMPS: var a := TAU * i / LAMPS + 0.2; var p := Vector3(cos(a) * 4.3, 0, sin(a) * 4.3); p.y = gy.call(p.x, p.z) + 0.02; b.lathe("wood", p, [Vector2(0.10, 0), Vector2(0.16, 0.06), Vector2(0.13, 0.06), Vector2(0, 0.035)], 14, Color(0.62, 0.30, 0.18)); _lights.append([p, false]); Tales.use(party, p + Vector3(0, 0.1, 0), "Light the lamp", _light_.bind(i))
	Tales.mesh(party, b, 240); var l := OmniLight3D.new(); l.position.y = 3.4; l.omni_range = 12; l.light_energy = 1.7; l.light_color = Color(1.0, 0.78, 0.52); party.add_child(l)
	var n := clampi(int(Settings.v.npcs * 0.4), 7, 12); for i in n:
		var a := TAU * i / n + 0.5; var k: String = ["woman_sari", "man_kurta", "woman_kurta", "man_shirt", "woman_salwar", "man_tee"][i % 6]; var c := CharacterRig.make(k, Tales.col(k, i * 7 + 3)); party.add_child(c); c.position = Vector3(cos(a) * 5.6, 0, sin(a) * 5.6); c.position.y = gy.call(c.position.x, c.position.z); c.rotation.y = atan2(-cos(a), -sin(a)); c.act = ["dance_garba", "clap", "dance_bhangra", "dance", "dance_garba", "clap"][i % 6]; c.until(80); _dancers.append(c)
	var au := AudioStreamPlayer3D.new(); au.stream = Sfx.stream("song_beat"); au.unit_size = 7; au.max_distance = 70; au.volume_db = -5; au.position.y = 2; party.add_child(au); au.finished.connect(au.play); au.play()
func _light_(i: int) -> void:
	if _lights.is_empty() or _lights[i][1]: return
	_lights[i][1] = true; lit += 1; main.player.play_act("kneel", 1.0); Sfx.play("coin", -14, 1.6); var m := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(0.16, 0.26); m.mesh = q; m.position = _lights[i][0] + Vector3(0, 0.17, 0); m.material_override = _flame(); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; party.add_child(m)
static var _fm: ShaderMaterial
static func _flame() -> ShaderMaterial:
	if _fm == null: _fm = Mats.shader("shader_type spatial; render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled; void vertex(){ MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0],vec4(0.0,1.0,0.0,0.0),INV_VIEW_MATRIX[2],MODEL_MATRIX[3]); } void fragment(){ vec2 p=vec2((UV.x-0.5)*2.0+sin(TIME*9.0+UV.y*5.0)*0.10*(1.0-UV.y),1.0-UV.y); float w=0.62*sqrt(max(p.y,0.0))*(1.0-p.y)*2.0; float a=smoothstep(w,w*0.3,abs(p.x))*step(0.02,p.y); ALBEDO=mix(vec3(1.0,0.35,0.05),vec3(1.0,0.92,0.55),a)*a*1.4; }")
	return _fm
func _festival(dt: float) -> int:
	if not is_instance_valid(party): begin({"scene": "delhi_lights"}); return 0
	var P: Player = main.player; var d := P.global_position.distance_to(yard); main.missions.marker = yard; if lit > 0 and DayNight.dark(): GameState.hour = minf(GameState.hour, DayNight.DAWN - 0.4)      # the night lasts as long as the feast
	if lit == 0 and not DayNight.dark():
		_tell("The feast begins when it is dark. Come to the square"); if d < 14.0: main.life._blink(); main.life.skip(fposmod(DayNight.DUSK + 0.2 - GameState.hour, 24.0))
		return 0
	if d < 90.0:
		for c in _dancers: c.animate(dt)
		_boom -= dt; if _boom <= 0.0: _boom = randf_range(1.2, 2.8) if lit < LAMPS else 0.8; main.fair.fireworks(yard + Vector3(randf_range(-35, 35), 0, randf_range(-35, 35)))
	if lit < LAMPS: _tell("Light the lamps around the floor pattern: %d of %d" % [lit, LAMPS] if d < 16.0 else "Follow the fireworks to the square    %d m" % int(d)); return 0
	if P._emote.begins_with("dance") and d < 9.0: danced += dt
	_tell("Dance with everybody, press [%s]: %d of %d seconds" % [GameInput.key_name(GameInput.key_of("emote")), mini(int(danced), int(DANCE)), int(DANCE)]); if danced >= DANCE: for i in 5: main.fair.fireworks(yard + Vector3(randf_range(-20, 20), 0, randf_range(-20, 20)))
	if danced >= DANCE: GameState.count("lights_feast"); return 1
	return 0
