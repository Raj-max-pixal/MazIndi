class_name BusRide extends Node3D
## The town buses of the street, for real: get in at the front door while one stands or crawls, pay the conductor, sit at a window and see the
## town go by until you ring the bell. The driver's seat is free for you too: as a job with stops and passengers (BusRun), or you simply take the bus.
const KINDS := ["bus", "coach", "tourer"]
const FARE := 10
const CALLS := ["Move inside, move inside!", "Tickets, tickets! Who has not got one?", "Hold the bar, there is a speed breaker.", "Bag on your lap, please.", "Right, right! Driver, go!", "Change, give me change. Everybody has a hundred rupees."]
var main: Node
var bus: TrafficCar = null
var seat := Vector3.ZERO
var rung := false                    # the bell has rung: out at the next halt
var far := 0.0
var _say := 8.0
var _was := Vector3.ZERO
var _layer := 2
var _v0 := 0.0
var stats := {"in": 0, "out": 0}
func on() -> bool: return bus != null
func _near() -> TrafficCar:
	var p: Vector3 = main.player.global_position; var best: TrafficCar = null; var bd := 2.4
	for c in main.traffic.cars: if c.kind in KINDS and not c.wrecked and c.speed < 3.0: var d: float = main._gap(c, p); if d < bd: bd = d; best = c
	return best
func offer() -> Dictionary:
	if on() or main.player.vehicle != null: return {}
	var c := _near(); if c == null: return {}
	return {"label": "Get in the bus and sit  ·  ₹%d" % FARE, "call": board.bind(c), "price": 0}
func board(c: TrafficCar) -> void:
	if GameState.coins < FARE: GameState.toast.emit("Conductor", "Ten rupees, please. No money, no ride."); return
	GameState.coins -= FARE; var P: Player = main.player; bus = c; rung = false; far = 0.0; _say = 5.0; _was = c.global_position; c.halted = maxf(c.halted, 1.5); seat = Vector3(0.72, _floor(c), c.size.z * 0.12)
	P.resting = []; P.velocity = Vector3.ZERO; P.riding = self; _layer = P.collision_layer; P.collision_layer = 0; P.rig.hold(""); P.rig.act = ""; P.rig.speed = 0.0; P.cam.fly(9.5, 3.4); P.cam.pitch = -0.16; P.cam.yaw = c.rotation.y + PI; _v0 = c.rotation.y
	main.signs.around(null); P.set_meta("aboard", c); _sit(); P.cam.snap(); P.reset_physics_interpolation(); Sfx.play("coin", -6); stats.in += 1; GameState.count("bus_rides"); GameState.toast.emit("In the bus", "Window seat. Look around with the mouse. F rings the bell and you get out.")
func _floor(c: TrafficCar) -> float: return 0.75 if c.kind == "bus" else 0.95
func _sit() -> void:
	var P: Player = main.player; var x := bus.get_global_transform_interpolated() if bus.is_inside_tree() else bus.global_transform; P.global_position = x * seat; P.heading = bus.rotation.y; P.rig.rotation = Vector3(0, bus.rotation.y, 0); P.rig.position = Vector3.ZERO; P.rig.sit = 1.0
func _process(dt: float) -> void:
	if bus == null: return
	if not is_instance_valid(bus) or bus.is_queued_for_deletion() or bus.wrecked: _leave(true); return
	var P: Player = main.player; if P.vehicle != null or main.life.room != null: bus = null; P.riding = null; P.remove_meta("aboard"); P.collision_layer = _layer; return
	_sit(); P.rig.animate(dt); far += bus.global_position.distance_to(_was); _was = bus.global_position; P.cam.yaw += wrapf(bus.rotation.y - _v0, -PI, PI); _v0 = bus.rotation.y
	if bus.halted > 0.0 and bus.halted < 0.2 and not rung and bus.speed < 0.1: _say = minf(_say, 1.0)
	_say -= dt; if _say <= 0.0 and bus.speed > 1.0: _say = randf_range(14.0, 26.0); var t: String = CALLS[randi() % CALLS.size()]; bus.say(t); Voice.say(t, 41, false, 1.0, true)
	if rung: bus.halted = maxf(bus.halted, 0.6); if bus.speed < 0.25 and bus._curve.is_empty(): _leave()
## The line under the picture, and the bell.
func tick() -> bool:
	if bus == null: return false
	main.hud.set_prompt(""); main.hud.say_prompt("The bus stops. One moment ..." if rung else "%s     [F]  Ring the bell and get out" % (("To " + String(bus.line.ends[bus.heading_to])) if bus.line.size() > 0 else "Town bus"))
	if GameInput.just("vehicle") or GameInput.just("interact"): if not rung: rung = true; Sfx.play("ui", -4)
	return true
func _leave(hard := false) -> void:
	var P: Player = main.player; var b := bus; bus = null; P.remove_meta("aboard"); P.collision_layer = _layer; P.rig.sit = 0.0; P.rig.position = Vector3.ZERO; P.riding = null
	var at := P.global_position; if is_instance_valid(b): at = b.to_global(Vector3(b.size.x / 2 + 0.75, 0.0, b.size.z * 0.34)); b.halted = maxf(b.halted, 2.5)
	at.y = World.ground(at) + 0.1; P.teleport(at, P.heading); P.cam.follow_player(); P.cam.snap(); stats.out += 1; main.hud.say_prompt("")
	if not hard: GameState.toast.emit("Out of the bus", "%d metres for ₹%d. Cheaper than petrol." % [int(far), FARE])
## At a stop or in the bus station: take over the wheel for a shift.
func drive() -> void:
	main.life.close(); var f: Dictionary = main.life.nearest("bus", main.player.global_position); if main.life.shift.size() > 0: GameState.toast.emit("You are at work already", "Finish that shift first."); return
	main.life.start_job("bus", f if not f.is_empty() else {"t": "bus", "n": "Town bus", "p": [main.player.global_position.x, main.player.global_position.y, main.player.global_position.z]})
