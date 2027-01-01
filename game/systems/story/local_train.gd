class_name LocalTrain extends Node3D
## The mission in Mumbai: race beside the local train on a motorbike, jump into its door, sit on the roof, duck under the bridge, and step down when it slows.
var main: Node
var way := {}                       # {line, from, to, side}: where one can ride beside the track
var T: Train = null
var bike: Vehicle = null
var _t := 0.0
var _go := false
var _mark := 0
var _say := 0.0
func arrive() -> void: way = {}; T = null; bike = null
func tick() -> bool: return false
## The longest stretch beside a track with nothing in the way.
func find() -> Dictionary:
	if way.size() > 0: return way
	for tight in [true, false]: way = _search(tight); if way.size() > 0 and way.to - way.from > 150: break
	return way
func _search(tight: bool) -> Dictionary:
	var P := World.P; var best := {}; var bl := 0.0
	for l in main.hubs.lines:
		if l.k != "rail" or l.len < 260: continue
		for sd in [-1.0, 1.0]:
			var a := -1.0; var n := int(l.len / 8.0)
			for i in n + 1:
				var s := i * 8.0; var ok := i < n and s > 12.0
				if ok: var h := Hubs.at(l, s); var p: Vector3 = h[0] + Vector3.UP.cross(h[1]).normalized() * sd * 4.3; var k := P.chunk_of(p); var y := P.height(p.x, p.z); ok = absf(y - h[0].y) < 1.7 and Sea.depth(p) < 0.1 and (not P.has_chunk(k) or P.corners_near(k, Vector2(p.x, p.z), 2.4) == 0) and not l.halts.any(func(q): return q.side == sd and absf(q.s - s) < q.len / 2 + 6)
				if ok and tight: var g := Hubs.at(l, s); var w: Vector3 = g[0] + Vector3.UP.cross(g[1]).normalized() * sd * 4.6; ok = not main.hubs.lines.any(func(o): return o.k == "rail" and o != l and Hubs.project(o, w)[1] < 3.6)      # not between two tracks
				if ok: if a < 0: a = s
				elif a >= 0: if s - a > bl: bl = s - a; best = {"line": l, "from": a, "to": s, "side": sd}
				if not ok: a = -1.0
	return best
func spot(_n: String) -> Vector3:
	var w := find(); if w.is_empty(): return Vector3.INF
	var h := Hubs.at(w.line, w.from + 14.0); var p: Vector3 = h[0] + Vector3.UP.cross(h[1]).normalized() * w.side * 4.6; p.y = World.ground(p); return p
func begin(s: Dictionary) -> void:
	_t = 0.0; _say = 0.0; match String(s.scene):
		"train_race":
			_go = false; stop(); var w := find(); if w.is_empty(): return
			if is_instance_valid(T): T.queue_free()
			T = Train.make(w.line, "rail", 1); T._done = w.line.halts.duplicate(); T.s = maxf(w.from + 2.0, minf(Train.metres(w.line, "rail") + 4.0, w.line.len * 0.4)); T.process_mode = Node.PROCESS_MODE_PAUSABLE; T.set_meta("duty", -7); T.set_meta("run", 0); main.hubs._root.add_child(T); T.top = 10.5; T.speed = 0.0; T._hold = 1e9
			var h := Hubs.at(w.line, w.from + 18.0); var p: Vector3 = h[0] + Vector3.UP.cross(h[1]).normalized() * w.side * 4.6; p.y = World.ground(p) + 0.1
			if is_instance_valid(bike): main.vehicles.erase(bike); bike.queue_free()
			bike = Vehicle.make("bike", Transform3D(Basis(Vector3.UP, atan2(h[1].x, h[1].z)), p), Color(0.05, 0.05, 0.06)); bike.process_mode = Node.PROCESS_MODE_PAUSABLE; main.add_child(bike); main.vehicles.append(bike); _mark = main.tales.train.stats.caught
		"train_duck": _mark = main.tales.train.stats.ducked
func stop() -> void: pass
func _riding() -> bool: return is_instance_valid(T) and main.tales.train.on() and main.tales.train.T == T
func _tell(t: String) -> void: main.missions.objective.emit(t, main.missions.mission().title)
func step(s: Dictionary, dt: float) -> int:
	_t += dt; var R: TrainRide = main.tales.train; var P: Player = main.player
	match String(s.scene):
		"train_race":
			if way.is_empty(): return 1
			if not is_instance_valid(T): return -1
			if _riding(): T.top = 13.0; main.traffic.law.clear(); main.get_tree().create_timer(9.0, false).timeout.connect(func(): if is_instance_valid(bike) and P.vehicle != bike: main.vehicles.erase(bike); bike.queue_free()); Tales.toast("What a jump!", "The police jeeps stay behind."); return 1
			if not _go and not is_instance_valid(bike): begin(s); return 0
			main.missions.marker = T.cars[mini(1, T.cars.size() - 1)].global_position
			if not _go:
				if P.vehicle == bike and P.global_position.distance_to(bike.home.origin) < 60: _go = true; T._hold = 0.0; Sfx.at("horn_bus", T.cars[0].global_position, 4, 0.62); Tales.toast("Go! Go!", "Stay close beside the train. Press [E] at an open door."); if s.get("police", true): var L: Law = main.traffic.law; L.heat = 2.4; L._seen = 12; L._note(); main.traffic._dispatch()
				return 0
			var pos := Hubs.project(way.line, P.global_position); var gone: float = T.s - T.total - float(pos[0]); if gone > 45.0 or T.s > T.L.len + T.total * 0.5 or P.vehicle == null and _t > 60.0: Tales.toast("The train is gone", "Another one comes. Go back to the bike.", true); return -1
			_say -= dt; if _say <= 0: _say = 1.0; _tell("%s    %d m" % [s.objective, maxi(0, int(T.near(P.global_position)))])
		"train_roof":
			if not _riding(): return _again()
			if R.st == "roof" and R.sitting: _mark += 1; if _t > 4.0: return 1
		"train_duck":
			if not _riding(): return _again()
			if R.stats.ducked > _mark or R.bars.get(T.L, []).is_empty() and _t > 12.0: return 1
			if _t > 5.0 and R.ahead() == INF and R._ahead == INF: return 1      # no more bridges on this line
		"train_home":
			if not is_instance_valid(T): return 1
			if _riding(): T.top = 3.4
			else: main.tales.train.stats["home"] = 1; var old := T; T = null; old.top = 14.0; return 1
	return 0
## Fell off too early: from the bike again.
func _again() -> int:
	Tales.toast("You are not on the train", "Take the bike and catch the next one.", true); GameState.step = _race_step(); return -1
func _race_step() -> int:
	var m: Dictionary = main.missions.mission(); for i in m.steps.size(): if m.steps[i].get("scene", "") == "train_race": return i
	return GameState.step
