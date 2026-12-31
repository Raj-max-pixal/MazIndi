class_name LunchRun extends Node
## Steel lunch boxes tied in red cloth, four doors, one hot meal. By cycle, auto or on foot. The faster and the fewer bumps, the better the medal.
const DOORS := 4
const FROM := "Lunch box kitchen"
var main: Node
var auto := false
var got := {}                  # {stops, names, i, t, par, dent, v, home}
var _t := 20.0
var _r := RandomNumberGenerator.new()
static func book() -> Dictionary: return GameState.more.get_or_add("lunch", {"next": 1, "best": 0, "runs": 0})
func _ready() -> void: _r.randomize()
func _process(dt: float) -> void:
	if main.state != main.PLAY or not World.P or not (Settings.persist or auto): return
	_t -= dt; if _t > 0.0: return
	_t = 5.0; var h := GameState.hour; if h > 10.0 and h < 14.0 and GameState.day >= int(book().next) and main.street_life._calm() and _r.randf() < 0.05: book().next = GameState.day + 1; message()
func message() -> void: main.street_life.asking.ask(FROM, "Our rider has a flat tyre. Four lunch boxes, four hungry people. Can you take them round? They like it hot.", func(yes: bool) -> void:
	if not yes: Phone.msg(FROM, "Then they eat biscuits today."); return
	if not begin(): Phone.msg(FROM, "Leave it, the tyre is mended."))
## Four doors, each a walk or a short ride from the one before.
func begin() -> bool:
	if main.tasks.busy(): return false
	var P := World.P; var at: Vector3 = main.player.global_position; var stops: Array[Vector3] = []; var names := []; var way := 0.0; var used := {}
	for lim in [[110.0, 330.0], [60.0, 620.0], [30.0, 1100.0]]:
		if stops.size() == DOORS: break
		at = main.player.global_position; stops.clear(); names.clear(); used.clear(); way = 0.0
		for k in DOORS:
			var o: Array = P.head.get("facilities", []).filter(func(f): var d: float = Life.at(f).distance_to(at); return d > lim[0] and d < lim[1] and not used.has(Life.title(f)) and P.nearest(Life.at(f), 11, 2)[0] >= 0 and not stops.any(func(q): return q.distance_to(Life.at(f)) < 50.0)); var ok := false
			for i in 6:
				if o.is_empty() or ok: break
				var f: Dictionary = o[_r.randi() % o.size()]; o.erase(f); var to := Life.front(f, 1.6); var w := P.route(at, to); if w.size() < 2: continue
				for z in range(1, w.size()): way += w[z].distance_to(w[z - 1])
				used[Life.title(f)] = true; stops.append(to); names.append(Life.title(f)); at = to; ok = true
			if not ok: break
	if stops.size() < DOORS: return false
	got = {"stops": stops, "names": names, "i": 0, "t": 0.0, "par": 30.0 + 12.0 * DOORS + way / 5.5, "dent": 0.0, "v": 0.0, "wet": 0.0}
	main.tasks.job = {"k": "lunch", "who": null, "title": "Lunch-box run", "pay": 0, "left": -1.0}; main.tasks._sign.hide(); main.missions._beam.hide(); main.missions._clear(); main.player.rig.hold("lunchbox"); _next(); return true
func _next() -> void:
	main.tasks._point(got.stops[got.i]); main.way = World.P.route(main.player.global_position, got.stops[got.i]); main.tasks._say("Lunch box %d of %d: %s" % [got.i + 1, DOORS, got.names[got.i]])
## Called by Tasks every step.
func work(dt: float) -> void:
	var P: Player = main.player; if got.is_empty(): main.tasks._end(false, "The kitchen is closed."); return
	got.t += dt; got.wet = maxf(0.0, got.wet - dt); main.missions.time_left = maxf(0.0, got.par * 1.6 - got.t); var v: float = P.vehicle.speed if P.vehicle else 0.0
	if P.rig.rag and got.wet <= 0.0: _dent(30.0, 4.0)
	elif P.vehicle and (P.vehicle.get("bumped_") == true or absf(v - got.v) > 30.0 * dt + 0.8) and got.wet <= 0.0: P.vehicle.bumped_ = false; _dent(clampf(absf(v - got.v) * 4.0, 8.0, 30.0), 1.2)
	got.v = v; if P.vehicle == null and P._emote == "" and P.rig._held_n == "": P.rig.hold("lunchbox")
	if got.t > got.par * 1.6 + 60.0: done(); main.tasks._end(false, "They have eaten something else."); return
	var d: float = Vector2(P.global_position.x - got.stops[got.i].x, P.global_position.z - got.stops[got.i].z).length()
	if not (P.vehicle == null and d < 2.8 or P.vehicle != null and d < 7.0 and P.pace() < 1.5) or P.rig.rag: return
	got.i += 1; Sfx.play("coin", -8, 0.9 + 0.1 * got.i); if got.i < DOORS: GameState.toast.emit(got.names[got.i - 1], ["Ah! It is still warm.", "My mother's cooking. I can smell it.", "Put it there. Thank you, thank you."][_r.randi() % 3]); _next(); return
	_finish()
func _dent(n: float, wait: float) -> void: got.dent = minf(100.0, got.dent + n); got.wet = wait; Sfx.play("metal", -8, 1.3); GameState.toast.emit("Careful!", "The boxes jump. Something red runs out.")
func _finish() -> void:
	var medal := 3 if got.t <= got.par and got.dent < 15.0 else (2 if got.t <= got.par * 1.5 and got.dent < 50.0 else 1); var B := book(); var old := int(B.best); B.best = maxi(old, medal); B.runs = int(B.runs) + 1; var pay: int = [0, 160, 280, 450][medal]; GameState.count("lunch")
	main.missions.result = {"time": float(got.t), "par": float(got.par), "hurt": float(got.dent), "medal": medal, "better": medal > old and old > 0}; done(); main.tasks.job.pay = pay; main.tasks._end(true, "Four empty boxes come back tomorrow."); main.hud.mission_done("Lunch-box run", pay)
func done() -> void:
	if main.player.rig._held_n == "lunchbox": main.player.rig.hold("")
	got = {}
