class_name TrainCome extends Node3D
## Coming to a town by train: you hang in the open door, the town goes by, the train slows, and you jump down on the platform.
const LEAD := 430.0                 # metres before the stop at which the picture opens
const WORDS := ["%s! %s is coming!", "Bags down, children by the hand. %s!", "Move, move, somebody has to get down here! %s!"]
var main: Node
var want := {}                      # {line, halt, way, s, car, side}
var T: Train = null
var stats := {"came": 0, "jumped": 0}
var _said := 0
var _t := 0.0
func arrive() -> void: pass
func tick() -> bool: return false
## Is there a line with a platform of this station (or else of another one in the town), and enough track before it? Then the journey ends on the train and not in front of the door.
func plan(f: Dictionary) -> bool:
	want = {}; if is_instance_valid(T): T.queue_free()
	T = null; main.hubs.busy_line = {}; var best := -9999.0
	for l in main.hubs.lines:
		if l.k != "rail": continue
		for h in l.halts:
			var d := Vector2(h.f.p[0] - f.p[0], h.f.p[2] - f.p[2]).length() if h.name != f.n else -2500.0      # this station before any other of the town
			var long := Train.metres(l, "rail"); var n := Train.long_(l, "rail"); if n < 2: continue
			for w in [1, -1]:
				var e: float = (h.s if w > 0 else l.len - h.s) + minf(long, h.len) / 2; var c := 2 if n > 2 else 1; var gap := 18.2 + (c - 1) * 22.0 + 10.7; var s0 := maxf(gap + 16.0, e - LEAD); s0 = _open_from(l, w, s0, e, gap, float(h.side)); var q := e - s0 - d * 0.3; if e - s0 < 90.0 or q <= best: continue
				best = q; want = {"line": l, "halt": h, "way": w, "s": s0, "car": c, "side": float(h.side) * w, "gap": gap}
	if want.is_empty(): return false
	var a := Hubs.at(want.line, want.s - want.gap if want.way > 0 else want.line.len - want.s + want.gap); GameState.position = a[0] + Vector3.UP.cross(a[1]).normalized() * float(want.halt.side) * 3.0 + Vector3.UP; GameState.yaw = atan2(a[1].x * want.way, a[1].z * want.way); return true
## Where the slope of a cutting stands close beside the door there is nothing to see: the picture opens after it, if enough way is left.
func _open_from(l: Dictionary, w: int, s0: float, e: float, gap: float, sd: float) -> float:
	var s := e - 20.0; while s > s0:
		var q := s - gap; var a := Hubs.at(l, q if w > 0 else l.len - q); var p: Vector3 = a[0] + Vector3.UP.cross(a[1]).normalized() * sd * 3.2; if World.P.height(p.x, p.z) > a[0].y + 1.6: break
		s -= 6.0
	return maxf(s0, s + 8.0) if e - s > 150.0 else s0
## The picture opens: the train runs and you stand in its door.
func start() -> void:
	if want.is_empty(): return
	var l: Dictionary = want.line; for t: Train in main.hubs.trains.duplicate(): if is_instance_valid(t) and t.L == l: main.hubs.trains.erase(t); t.queue_free()
	main.hubs.busy_line = l; T = Train.make(l, "rail", want.way); T._done = l.halts.filter(func(h): return h != want.halt); T.s = want.s; T.process_mode = Node.PROCESS_MODE_PAUSABLE; T.set_meta("duty", -8); T.set_meta("run", 0); main.hubs._root.add_child(T); T.speed = minf(T.top, sqrt(maxf(1.0, 1.5 * _left()))); T._place()
	var R: TrainRide = main.tales.train; var z := TrainRide.DOOR_Z; R.catch_([T, int(want.car), float(want.side), z]); R._t = 1.0; want = {}; stats.came += 1; _said = 0; _t = 0.0; var c: Transform3D = T.cars[R.c].global_transform; main.player.global_position = c * R.at; var out := c.basis.z - c.basis.x * R.side * 0.22; main.player.cam.pitch = -0.08; main.player.cam.yaw = atan2(out.x, out.z) + PI; main.world._tick = 0
func _left() -> float: return _stop() - T.s
func _stop() -> float:
	for h in T.L.halts: if not h in T._done or h == T.at_halt: return T._along(h.s) + minf(T.total if T.total > 0.0 else Train.metres(T.L, T.k), h.len) / 2
	return T.s
func _process(dt: float) -> void:
	if T == null: return
	if not is_instance_valid(T): T = null; return
	if main.state != main.PLAY: return
	_t += dt; var R: TrainRide = main.tales.train; var nm: String = World.P.head.name; var mine: bool = R.on() and R.T == T
	if _said < 1 and _t > 2.5: _said = 1; GameState.toast.emit(nm + " is coming", "Hold tight. [W] lean out, [E] sit in the door, [SPACE] climb to the roof.")
	elif mine and _said < 2 and T.at_halt.is_empty() and _left() < 150.0: _said = 2; var q: String = WORDS[randi() % 3]; q = q % ([nm, nm] if q.count("%s") == 2 else nm); main.hud.set_dialogue("A man behind you", q); Voice.say(q, 41, false, 1.0, true)
	elif mine and _said < 3 and T.speed < 7.0 and _t > 3.0: _said = 3; GameState.toast.emit("The platform", "[F]  Jump down. Or wait until the train stands.")
	elif not mine and _said < 9:
		_said = 9; if main.player.global_position.distance_to(Vector3(T.cars[R.c].global_position)) < 30.0: stats.jumped += 1; GameState.count("came_by_train"); GameState.toast.emit("Welcome to " + nm, "Out of the station, and the town is yours.")
