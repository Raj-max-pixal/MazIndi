class_name Stunts extends Node
## Two-wheelers: how the rider holds on, and what a brave one can do. Q lifts the front wheel, R stands the bike on its nose while braking, X stands up on the pegs.
## Keep the balance: held too long, it goes over backwards. K stretches out a leg: a rider beside you goes over.
const GRIP := {"trail": Vector3(0.325, 1.225, 0.350), "bike": Vector3(0.355, 1.115, 0.320), "police_bike": Vector3(0.355, 1.115, 0.320), "scooter": Vector3(0.280, 1.020, 0.400), "moped": Vector3(0.287, 1.040, 0.400), "escooter": Vector3(0.280, 1.020, 0.380), "vandi": Vector3(0.300, 1.050, 0.485), "cruiser": Vector3(0.370, 1.135, 0.255), "streetbike": Vector3(0.350, 1.105, 0.355), "racer": Vector3(0.350, 0.930, 0.330), "cycle": Vector3(0.290, 1.045, 0.290)}      # the middle of the rubber, measured on the models by tools/split_bars.py
var main: Node
var up := 0.0                      # metres on the back wheel
var nose := 0.0
var best := 0.0
var msg := 0.0
var stand := 0.0
var _boo := 0.0
var leg := 0.0                     # how far the leg is out: + left, - right
var _lt := -1.0
var _ls := 1.0
var _lc: TrafficCar
var _said := false
## Legs, back and hands of someone on this vehicle. {} for all that have a seat to lean on.
static func pose(k: String) -> Dictionary:
	if not GRIP.has(k): return {}
	var o := {"hand": GRIP[k], "th": 1.38, "sh": 1.50, "splay": 0.10, "lean": 0.24, "fwd": 0.12}
	match k:
		"bike", "police_bike", "streetbike": o.merge({"th": 1.12, "sh": 1.62, "splay": 0.24, "lean": 0.26, "fwd": 0.0 if k != "streetbike" else 0.06}, true)
		"racer": o.merge({"th": 1.22, "sh": 1.88, "splay": 0.22, "lean": 0.68, "fwd": 0.04}, true)
		"cruiser": o.merge({"th": 1.28, "sh": 1.12, "splay": 0.24, "lean": 0.04, "fwd": 0.0}, true)
		"cycle": o.merge({"th": 0.95, "sh": 1.15, "splay": 0.10, "lean": 0.42, "fwd": 0.06}, true)
	return o
## The line the front fork turns about: from the middle of the front wheel up to the head of the frame.
static func fork(k: String) -> Vector3: return Vector3(0, 1.0, {"cycle": -0.22, "scooter": -0.27, "moped": -0.27, "escooter": -0.29, "vandi": -0.29, "cruiser": -0.56}.get(k, -0.44)).normalized() if GRIP.has(k) else Vector3.UP
## Handlebar, fork and front wheel together, seen from the model.
static func turned(k: String, hub: Vector3, st: float, p: Vector3) -> Vector3: return hub + Basis(fork(k), st) * (p - hub)
static func two(v: Vehicle) -> bool: return v != null and is_instance_valid(v) and GRIP.has(v.kind)
func tricks() -> Dictionary:
	if not GameState.more.has("stunts"): GameState.more["stunts"] = {"wheelie": 0.0, "nose": 0.0, "falls": 0}
	return GameState.more["stunts"]
func _physics_process(dt: float) -> void:
	var v: Vehicle = main.player.vehicle if main.state == main.PLAY else null
	if not two(v) or v.driver == null or v.frozen or main.race.active(): _off(); return
	var q := GameInput.held("dodge_left") and v.kind != "cycle" or GameInput.held("dodge_left") and v.speed > 2.0; var r := GameInput.held("dodge_right"); var w := v.lift
	if q and v.speed > 3.0 and w >= 0.0: w += (1.05 + 0.35 * w) * dt
	elif r and w <= 0.0 and v.speed > (6.0 if w == 0.0 else 1.2): w = maxf(w - 1.5 * dt, -0.62); v.speed = move_toward(v.speed, 0, 7.5 * dt)
	else: w = move_toward(w, 0.0, (1.5 + absf(w) * 1.6) * dt)
	if w > 0.0 and GameInput.throttle() < -0.05: w = move_toward(w, 0.0, 2.2 * dt)      # the back brake brings it down
	v.lift = w
	if w > 1.12: v.lift = 0.0; tricks().falls += 1; _say("Too far back! Let Q go sooner."); _end(v); var f := Vector3(sin(v.rotation.y), 0, cos(v.rotation.y)); v.speed = maxf(v.speed, 10.5); v._crash(f); return
	if w > 0.16: up += absf(v.speed) * dt
	elif w < -0.16: nose += absf(v.speed) * dt
	elif up > 0.0 or nose > 0.0: _end(v)
	stand = move_toward(stand, 1.0 if GameInput.held("stance") and v.speed > 1.0 and not main.dare_ride.on() else 0.0, dt * 3.0)
	_legs(v, dt)
	if up > 6.0 or nose > 3.0: _boo -= dt; if _boo <= 0: _boo = 1.6; _crowd(v)
	if not _said and v.speed > 7.0: _said = true; if not GameState.more.get("knows_stunts", false): GameState.more["knows_stunts"] = true; main.hud.toast("Bike tricks", "Hold [Q]: front wheel up. Hold [R]: stand on the front wheel. Hold [X]: stand up. [K]: push with the leg. Let go in time.")
func _end(v: Vehicle) -> void:
	var T := tricks(); if up > 4.0: _score("wheelie", up, "Wheelie"); Sfx.at("hit", v.global_position, -16, 1.4); v._jolt(0.5)
	if nose > 2.0: _score("nose", nose, "On the front wheel")
	up = 0.0; nose = 0.0
func _score(k: String, m: float, t: String) -> void:
	var T := tricks(); var rec: bool = m > float(T[k]) + 0.5; if rec: T[k] = snappedf(m, 0.1)
	_say("%s: %d metres%s" % [t, roundi(m), "   Your best!" if rec else ""])
func _say(t: String) -> void: main.hud.toast("Stunt", t); best = up
func _off() -> void:
	if up > 0 or nose > 0 or stand > 0: up = 0.0; nose = 0.0; stand = 0.0
	_said = false; leg = 0.0; _lt = -1.0; _lc = null
## Another rider close beside you: [vehicle, side].
func beside(v: Vehicle) -> Array:
	for c in main.traffic.cars:
		if not is_instance_valid(c) or not c is TrafficCar or not c.kind in TrafficCar.TWO or c.wrecked or c.get_node_or_null("driver") == null: continue
		var q := v.to_local(c.global_position); if absf(q.z) < 1.7 and absf(q.x) > 0.3 and absf(q.x) < 2.3 and absf(q.y) < 1.0: return [c, signf(q.x)]
	return []
func _legs(v: Vehicle, dt: float) -> void:
	if _lt < 0.0:
		leg = 0.0; if not GameInput.just("kick") or stand > 0.3: return
		_lt = 0.0; var b := beside(v); _lc = b[0] if b.size() > 0 else null; _ls = b[1] if b.size() > 0 else -_ls; Sfx.play("swing", -6, 0.9); return
	var was := _lt; _lt += dt; leg = _ls * smoothstep(0.0, 0.16, _lt) * (1.0 - smoothstep(0.34, 0.56, _lt)); if _lt > 0.56: _lt = -1.0; leg = 0.0
	if was < 0.17 and _lt >= 0.17:
		if not is_instance_valid(_lc) or _lc.wrecked or v.to_local(_lc.global_position).length() > 2.7: return
		var c := _lc; _lc = null; var out := v.global_basis.x * _ls; Sfx.at("hit", c.global_position, -2, 0.8); var n: Npc = main.traffic.driver_out(c, main.player, true); c.knock(out * 3.2 + v.global_basis.z * clampf(v.speed, 0.0, 9.0) * 0.7, _ls * 0.9); c.wrecked = true; c.halted = 1e6
		if c._model: create_tween().tween_property(c._model, "rotation:z", -_ls * 1.25, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		n.global_position = c.global_position + out * 0.9; n.global_position.y = World.ground(n.global_position) + 0.1; n._fall(out * 3.0 + v.global_basis.z * minf(v.speed, 7.0) * 0.6, 2.0); tricks().legs = int(tricks().get("legs", 0)) + 1; main.traffic.crime("assault", main.player, c.global_position); v._jolt(0.35)
## People near turn, film and shout.
func _crowd(v: Vehicle) -> void:
	for n in main.traffic.people: if is_instance_valid(n) and n.state == "act" and n.named == "" and n.global_position.distance_to(v.global_position) < 18.0 and randf() < 0.5: n._start("film" if randf() < 0.4 else "watch", main.player, v.global_position); if randf() < 0.3: n.bark(["Super, nanba!", "Machan, look at that!", "Slowly, slowly!", "Somebody's mother is worried.", "Whistle podu!"].pick_random())
