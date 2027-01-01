class_name CrowdScenes extends Node3D
## Two film moments with many people.
## "One more photo!": after a selfie in the street the friends of the friend come running, and their friends too. Push them away with K and run.
## "The arch": with three stars or more men with sticks stand across the town arch. Raise the arm (the emote key) or use the horn: they know you, and make way.
const MORE := ["Me too! One photo!", "Brother, here, look here!", "Just one! For my sister!", "I came by bus for this!", "My phone is full, wait, wait!", "Everybody squeeze in!"]
const LOOKS := ["man_shirt", "man_tee", "man_shirt", "man_formal", "man_tee", "man_shirt", "man_tee", "man_shirt"]
var main: Node
var men: Array = []                 # [person, place in the ring, seconds on the ground]
var st := ""                        # come, ring, run, off
var pushed := 0
var stats := {"crowds": 0, "escaped": 0, "arch": 0}
var guard: Array = []               # the men at the arch: [person, where they stand, where they step aside to]
var gate_st := ""                   # block, open
var _t := 0.0
var _say := 0.0
var _all := 0.0                     # how long it has gone on already
var _slow := 0.0
var _bubs: Array = []
var _rest := 0.0
func arrive() -> void: _clear(); _gone(); _rest = 0.0
# --- one more photo -----------------------------------------------------------------------------------------------
func begin() -> bool:
	var H: HeroChoice = main.tales.hero; if st != "" or not H.calm(): return false
	var from: Vector3 = H._near(9.0, 16.0); if from == Vector3.INF: return false
	for i in LOOKS.size():
		var a := i * 2.4; var q := from + Vector3(cos(a), 0, sin(a)) * (0.7 + i * 0.22); q.y = World.ground(q); var w := Tales.who(self, null, q, 0.0, LOOKS[i], "", {"seed": i}); w.rig.hold("phone"); w.pace = 3.0 + 0.2 * (i % 4); men.append([w, TAU * i / LOOKS.size(), 0.0]); if i % 3 == 0: _bubs.append(Bubble.on(w, 2.05))
	st = "come"; _t = 0.0; _all = 0.0; pushed = 0; stats.crowds += 1; _speak(); return true
func _speak() -> void: _say = 2.4; if _bubs.size() > 0: var b: Bubble = _bubs.pick_random(); if is_instance_valid(b): b.put(MORE.pick_random(), 2.2); Voice.say(b.text, 40 + randi() % 6, false, randf_range(0.85, 1.15), false)
func _ring(dt: float) -> void:
	var P: Player = main.player; var p := P.global_position; _t += dt; _all += dt; _say -= dt; if _say <= 0.0 and st != "off": _speak()
	if P.vehicle or main.life.room or P.air:
		if st in ["ring", "run"]: stats.escaped += 1; GameState.count("fans"); GameState.toast.emit("Safe", "Behind the door it is quiet. Outside they compare their photos." if main.life.room else "Off you go. They wave after you.")
		_clear(); return
	var inside := 0; var far := 1e9
	for m in men:
		var w: Interior.Person = m[0]; var d := w.global_position.distance_to(p); far = minf(far, d); inside += int(d < 2.4 and m[2] <= 0.0)
		if m[2] > 0.0:
			m[2] -= dt; w.go = Vector3.INF; w.rig.down = move_toward(w.rig.down, 1.0 if m[2] > 1.2 else 0.0, dt * (4.0 if m[2] > 1.2 else 1.2)); w.rig.speed = 0.0
		elif st == "off": w.go = w.global_position + (w.global_position - p).normalized() * 14.0; w.pace = 1.4
		else:
			w.rig.down = move_toward(w.rig.down, 0.0, dt * 2.0); var a: float = m[1]; var to := p + Vector3(cos(a), 0, sin(a)) * (1.15 if st != "run" else 0.4); var far_ := Vector2(to.x - w.global_position.x, to.z - w.global_position.z).length(); w.pace = 4.6 if st == "run" else 3.2
			if far_ > 0.25: w.go = to
			else: w.go = Vector3.INF; w.rig.speed = 0.0; w.yaw = atan2(p.x - w.position.x, p.z - w.position.z); w.act = "selfie" if int(_t * 0.5 + a * 3.0) % 2 == 0 else "wave"
		w.global_position.y = lerpf(w.global_position.y, _floor(w.global_position), 1.0 - exp(-10.0 * dt))
		w.rig.rotation.x = -w.rig.down * PI / 2; w.act = "" if w.rig.down > 0.05 else w.act; w.set_process(w.rig.down < 0.05); if w.rig.down >= 0.05: w.rig.act = ""; w.rig.animate(dt); w.rig.position.y = 0.12 * w.rig.down
		for o in men:      # nobody stands inside another one
			if o == m: continue
			var g: Vector3 = (w.global_position - o[0].global_position) * Vector3(1, 0, 1); var l := g.length(); if l > 0.001 and l < 0.55: w.global_position += g / l * (0.55 - l) * 0.5
	if GameInput.just("kick") or GameInput.just("punch"): push()
	match st:
		"come": if inside >= 5: st = "ring"; _t = 0.0; GameState.toast.emit("One more photo!", "They are all around you. Push them away with [%s] and run." % GameInput.key_name(GameInput.key_of("kick")))
		"ring":
			if _all > 40.0: st = "run"; return
			P.velocity *= Vector3(1.0 - minf(1.0, inside * 0.9 * dt), 1, 1.0 - minf(1.0, inside * 0.9 * dt)); if inside <= 2 and _t > 0.6 or far > 3.0: st = "run"; _t = 0.0
		"run":
			if far > 20.0 or _t > 24.0 or _all > 40.0:
				st = "off"; _t = 0.0; stats.escaped += 1; GameState.count("fans"); GameState.toast.emit("Out of breath", "Eight men, no photo. Tomorrow they will tell it differently." if pushed > 0 else "They wave after you. Somebody did get a photo of your shoes.")
			elif _t > 3.0 and inside >= 5: st = "ring"; _t = 0.0
		"off": if _t > 9.0 or far > 40.0: _clear()
## Both arms forward: the two nearest before you go down on their back. They are not hurt.
func push() -> int:
	var P: Player = main.player; var f := Vector3(sin(P.heading), 0, cos(P.heading)); var L := men.filter(func(m): var d: Vector3 = m[0].global_position - P.global_position; return m[2] <= 0.0 and d.length() < 2.3 and d.normalized().dot(f) > -0.25)
	L.sort_custom(func(a, b): return a[0].global_position.distance_squared_to(P.global_position) < b[0].global_position.distance_squared_to(P.global_position)); var n := 0
	for m in L.slice(0, 2): m[2] = 3.4; n += 1; var d: Vector3 = ((m[0].global_position - P.global_position) * Vector3(1, 0, 1)).normalized(); m[0].global_position += d * 0.5; m[0].rotation.y = atan2(-d.x, -d.z); m[0].yaw = m[0].rotation.y
	if n > 0: pushed += n; Sfx.play("hit", -10, 1.2); if st == "ring": st = "run"; _t = 0.0
	return n
func _clear() -> void:
	for m in men: if is_instance_valid(m[0]): m[0].queue_free()
	men.clear(); _bubs.clear(); st = ""; _t = 0.0
func _floor(p: Vector3) -> float: var g := World.surface(p + Vector3.UP * 0.5, 0.8, 3.0); return g if g != INF and absf(g - p.y) < 1.2 else World.ground(p)
# --- the men at the arch ------------------------------------------------------------------------------------------
func _gate(dt: float) -> void:
	var G: TownGate = main.gate; var P: Player = main.player; if G.n == null or not is_instance_valid(G.n): _gone(); return
	var d := P.global_position.distance_to(G.n.global_position); _rest -= dt
	if gate_st == "":
		if _rest <= 0.0 and main.traffic.law.stars() >= 3 and d > 45.0 and d < 170.0 and main.life.room == null and not P.air: block()
		return
	_t += dt; if d > 230.0 or main.traffic.law.stars() == 0 and d > 60.0: _gone(); return
	for g in guard: var w: Interior.Person = g[0]; w.global_position.y = World.ground(w.global_position)
	if gate_st == "block":
		for c in main.traffic.cars: var h: Vector3 = G.n.global_position - c.global_position; if h.length() < 16.0 and h.dot(c.global_basis.z) > 0.0: c.halted = maxf(c.halted, 1.0)
		if d < 34.0: main.hud.say_prompt("Raise your arm [%s] or use the horn" % GameInput.key_name(GameInput.key_of("emote")))
		if d < 34.0 and (GameInput.just("emote") or GameInput.just("horn")): way()
		elif d < 3.5: way()      # nobody is run over here: they jump aside by themselves
		var v: Vehicle = P.vehicle; if v and gate_st == "block" and d < 12.0 and absf(v.speed) > 6.0: way()
	elif _t > 14.0 and d > 40.0: _gone()
func block() -> void:
	var G: TownGate = main.gate; gate_st = "block"; _t = 0.0; var W: float = G.W - 0.9; var n := 9
	for i in n:
		var x := lerpf(-W, W, i / float(n - 1)); var at := G.n.to_global(Vector3(x, 0, 0.4 * (i % 2))); var side := signf(x) if absf(x) > 0.2 else 1.0; var off := G.n.to_global(Vector3(side * (G.W + 1.6 + absf(x) * 0.25), 0, 1.0 + absf(x) * 0.8)); at.y = World.ground(at); off.y = World.ground(off)
		var w := Tales.who(self, null, at, 0.0, ["man_lungi", "man_shirt", "man_veshti"][i % 3], "akimbo", {"seed": i + 20}); w.rig.hold("lathi"); var f: Vector3 = main.player.global_position - at; w.yaw = atan2(f.x, f.z); w.rotation.y = w.yaw; guard.append([w, at, off])
	var b := Bubble.on(guard[4][0], 2.1); b.put("Stop! Nobody passes our arch!", 5.0); guard[4].append(b)
func way() -> void:
	if gate_st != "block": return
	gate_st = "open"; _t = 0.0; stats.arch += 1; main.hud.say_prompt(""); var P: Player = main.player; if not P.vehicle: P.play_act("wave", 1.6)
	for g in guard: g[0].go = g[2]; g[0].pace = 4.0; g[0].act = ""
	if guard.size() > 4 and guard[4].size() > 3: guard[4][3].put("It is you? Make way, make way!", 4.0)
	Voice.say("Make way, make way!", 47, false, 0.9, false)
func _gone() -> void:
	for g in guard: if is_instance_valid(g[0]): g[0].queue_free()
	if gate_st == "block": main.hud.say_prompt("")
	guard.clear(); gate_st = ""; _rest = 90.0
func _process(dt: float) -> void:
	if World.P == null or main.state != main.PLAY: return
	if st != "": _ring(dt)
	_gate(dt)
