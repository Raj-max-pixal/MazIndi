class_name Jam extends Node3D
## A real traffic jam at rush hour: a lorry has broken down on a wide road, rows of vehicles stand behind it in both directions, engines hum, horns answer each other,
## people lean out of the windows. Walk between them, run over the roofs, or go to the lorry and send the traffic past it by hand. Standing vehicles cost almost nothing: they do not think.
const KINDS := ["car", "hatch", "auto", "raja", "taxi", "suv", "auto", "kutti", "sedan", "van", "bus", "raja", "hatch", "auto", "lorry", "rani", "milk"]
const SMALL := ["scooter", "moped", "bike", "vandi", "escooter"]
const SAY := ["What is happening in front?", "Twenty minutes in the same place!", "Hello! Move a little!", "I should have taken the train.", "Switch the engine off, it will take time.", "Every evening the same.", "Is anybody directing up there?"]
var main: Node
var rows: Array = []                # the vehicles that stand here
var head: TrafficCar = null         # the lorry at the front
var e := -1
var left := 0.0
var cleared := 0
var over := 0                       # roofs you have run over in this jam
var _smoke: CPUParticles3D
var _hum := AudioStreamPlayer3D.new()
var _t := 60.0
var _say := 3.0
var _seen := {}
func _ready() -> void: _smoke = VehicleFx.puff(26, 2.4, 0.4, 2.4, Color(0.62, 0.62, 0.64, 0.40)); add_child(_smoke); _hum.unit_size = 7.0; _hum.volume_db = -12.0; add_child(_hum)
func on() -> bool: return rows.size() > 0
static func rush(h: float) -> bool: return h > 8.0 and h < 10.5 or h > 16.5 and h < 19.5
func arrive() -> void: rows.clear(); head = null; e = -1; _smoke.emitting = false; _hum.stop(); _t = 90.0
## A wide road near p that can hold a jam, or -1.
func road(p: Vector3, near := 45.0) -> int:
	var P := World.P; var best := -1; var bw := 0.0; var c := Vector2i(floori(p.x / 50), floori(p.z / 50))
	for x in range(-3, 4): for z in range(-3, 4): for q: int in P.grid.get(c + Vector2i(x, z), []):
		if P.ewidth(q) < 8.0 or P.elen[q] < 65.0 or P.ebridge(q) or P.ecls(q) > 5 or P.low.has(q): continue
		var d: float = P.along(q, P.elen[q] / 2)[0].distance_to(p); if d < near or d > 190.0: continue
		var v := P.ewidth(q) + minf(P.elen[q], 120.0) * 0.05; if v > bw: bw = v; best = q
	return best
func start(q: int) -> void:
	var P := World.P; var T: Traffic = main.traffic; e = q; left = 210.0; over = 0; _seen.clear(); var L := P.elen[e]; var w := P.ewidth(e); var most := clampi(int(Settings.v.traffic * 2.2), 10, 48); var r := RandomNumberGenerator.new(); r.randomize()
	for c in T.cars.duplicate(): if c.e == e and c != main.player.get_parent(): T.cars.erase(c); c.queue_free()
	var one := P.eoneway(e); var half := w if one else w / 2; var lanes := 2 if half >= 5.6 else 1; var n := 0
	var R := []; for d in ([1] if one else [1, -1]): for ln in lanes: R.append([d, ln, 0.0])
	var deep := minf(L - 14.0, float(most) / R.size() * 6.0); for u in R: u[2] = (L if u[0] == 1 else deep + 14.0) - (7.0 if u[1] == 0 else 9.5)      # both directions stand in the same stretch, close together
	for i in 60:
		var o: Array = R[i % R.size()]; var d: int = o[0]; var s: float = o[2]; if s < 9.0 or n >= most: continue
		var k: String = "lorry" if n == 0 else KINDS[r.randi() % KINDS.size()]; if half < 4.6 and k in ["bus", "lorry"] and n > 0: k = "auto"
		if not Vehicle.SPECS.has(k): k = "car"
		var z: float = Vehicle.SPECS[k].size.z; if s < z + 1.0: o[2] = 0.0; continue
		var c := _put(k, d, s - z / 2, (0.0 if lanes == 1 else (half * 0.22 if o[1] == 0 else -half * 0.24)), r); n += 1; if head == null: head = c
		if lanes == 1 and half > 4.2 and r.randf() < 0.55: _put(SMALL[r.randi() % SMALL.size()], d, s - z * r.randf_range(0.2, 0.8), half / 2 - 0.55 if r.randf() < 0.6 else -half / 2 + 0.6, r)
		o[2] = s - z - r.randf_range(0.7, 1.5)
	if head == null and rows.size() > 0: head = rows[0]
	if head: _smoke.global_position = head.global_position + head.global_basis.z * head.size.z * 0.45 + Vector3.UP * 1.3; _smoke.emitting = true; _hum.global_position = P.along(e, L / 2)[0] + Vector3.UP; _hum.stream = Sfx.stream("engine_bus"); if _hum.stream: _hum.play()
	GameState.toast.emit("Traffic jam", "A lorry has broken down on %s. Go around, over the roofs, or help." % World.place_name(_smoke.global_position))
func _put(k: String, d: int, s: float, lat: float, r: RandomNumberGenerator) -> TrafficCar:
	var T: Traffic = main.traffic; var c := TrafficCar.make(k, Brain.make(r.randi() & 0xffffff, World.P.head.state, "driver")); c.mgr = T; T.add_child(c); c.start(e, d, 0.5); c.s = s; c.lat = lat; c._lat_to = lat; c.speed = 0.0; c.jammed = true; var a := c.at(s); c.global_position = a[0]; c.rotation.y = atan2(a[1].x, a[1].z) + r.randf_range(-0.05, 0.05); T.cars.append(c); rows.append(c)
	if k in ["car", "hatch", "sedan", "suv", "raja", "taxi", "van"] and r.randf() < 0.4: _leaner(c, r)
	return c
## Somebody who has had enough and puts head and arm out of the window.
func _leaner(c: TrafficCar, r: RandomNumberGenerator) -> void:
	if Vehicle.SPECS[c.kind].seat == null: return
	var at := Vehicle.seat_xf(c.kind); var g := CharacterRig.make(["man_shirt", "man_tee"][r.randi() % 2], {"skin": Npc.SKINS[r.randi() % 4], "top": Npc.LOOKS.man_shirt.top[r.randi() % 5]}); var sd := -signf(at.origin.x) if at.origin.x != 0.0 else 1.0
	g.transform = Transform3D(Basis(Vector3.BACK, -sd * 0.34) * at.basis, Vector3(sd * (c.size.x / 2 - 0.46), at.origin.y + 0.05, at.origin.z - 0.05)); c.add_child(g); g.sit = 1; g.name = "leaner"; g.lite.visibility_range_end = 45; TrafficCar._settle(g)
func clear_up(by_hand: bool) -> void:
	if not on(): return
	left = 0.0; _smoke.emitting = false; _hum.stop(); var L := World.P.elen[e]
	for c in rows: if is_instance_valid(c): c.jammed = false; c.halted = (L - c.s) * 0.14 + randf(); c._lat_to = c.lat; var g: Node = c.get_node_or_null("leaner"); if g: g.queue_free()
	rows.clear(); head = null; e = -1; _t = randf_range(200, 420)      # each keeps the row it stands in: two rows that turn into one lane at once would lock each other
	if by_hand: cleared += 1; Deeds.add(3); GameState.count("favour"); GameState.toast.emit("The road is free", "Horns, but happy ones. Forty people get home in time.")
func _process(dt: float) -> void:
	if main.state != main.PLAY or World.P == null: return
	if not on():
		_t -= dt; if _t > 0: return
		_t = 25.0; if World.P.head.kind != "city" or not rush(GameState.hour) or main.life.room or main.tasks.busy() or main.missions._on or main.race.active() or main.traffic.closed or main.traffic.law.stars() > 0 or randf() > 0.35 or Settings.v.traffic < 3: return
		var q := road(main.player.global_position); if q >= 0: start(q)
		return
	rows = rows.filter(func(c): return is_instance_valid(c)); left -= dt; if rows.is_empty() or left <= 0.0 or not is_instance_valid(head): clear_up(false); return
	_say -= dt; if _say < 0.0:
		_say = randf_range(1.6, 4.0); var c: TrafficCar = rows[randi() % rows.size()]; main.traffic.honk(c); if randf() < 0.5 and c.global_position.distance_to(main.player.global_position) < 22.0: c.say(SAY[randi() % SAY.size()])
	var P: Player = main.player; if P.vehicle == null and P.is_on_floor():
		for c in rows: if not _seen.has(c) and P.global_position.y > c.global_position.y + c.size.y * 0.6 and Vector2(P.global_position.x - c.global_position.x, P.global_position.z - c.global_position.z).length() < c.size.z * 0.55:
			_seen[c] = true; over += 1; if randf() < 0.6: c.say(["Hey! That is my roof!", "Get down from there!", "The paint! The paint!"][randi() % 3])
			if over == 6: GameState.toast.emit("Over the roofs", "Six in a row, without touching the road.")
func tick() -> bool:
	if not on() or not is_instance_valid(head) or main.player.vehicle != null: return false
	var q: Vector3 = head.global_position + head.global_basis.z * (head.size.z / 2 + 1.0); if q.distance_to(main.player.global_position) > 4.5: return false
	main.hud.set_prompt("Send the traffic past the lorry"); if GameInput.just("interact"): main.life._do("wave", 7.0, clear_up.bind(true), Vector3.INF, head.rotation.y + PI, "This way! One after the other! You wait!")
	return true
