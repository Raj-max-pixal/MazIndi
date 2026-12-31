class_name BridgeStop extends Node3D
## In the shade of a bridge stand two of the traffic police with a barrier. They wave down whoever comes, you too: helmet or belt, papers, and off you go.
## Whoever drives past gets the photo and the bill on the phone.
const FINE := 200
const PAST := 500
const ASK := ["Licence. Papers. Slowly.", "Where from, where to?", "Horn works? Then do not use it.", "Insurance till when?", "Sir, that is a one-way."]
var main: Node
var here := Vector3.INF              # where one has to stop
var dir := Vector3.FORWARD           # the way the traffic comes along
var men: Array[Interior.Person] = []
var stats := {"stopped": 0, "cars": 0, "fined": 0, "past": 0}
var _root: Node3D
var _bub: Bubble
var _wave := false
var _rest := 0.0
var _car_t := 9.0
var _look := 0.0
func arrive() -> void:
	if _root: _root.queue_free()
	_root = null; men.clear(); here = Vector3.INF; _wave = false; _rest = 20.0; if World.P and World.P.head.kind in ["city", "town"]: _find()
## A street that runs through below a deck, nearest to the middle of the town: [edge, metres along it].
func _find() -> void:
	var P := World.P; var c: Vector3 = main.spawn_point(); var best := INF; var at := []; for e in P.elen.size():
		if not P.ebridge(e) or P.ecls(e) > 7: continue
		var k := 4.0; while k < P.elen[e]:
			var p: Vector3 = P.along(e, k)[0]; k += 8.0; if p.y - P.height(p.x, p.z) < 4.6 or p.distance_to(c) > best: continue
			for x in P.grid.get(Vector2i(floori(p.x / 50), floori(p.z / 50)), []):
				if x == e or P.ecls(x) > 6 or P.ebridge(x) or P.elen[x] < 24.0: continue
				var s := 8.0; while s < P.elen[x] - 8.0:
					var q: Array = P.along(x, s); var v: Vector3 = q[0]; if Vector2(v.x - p.x, v.z - p.z).length() < 2.5 and p.y - v.y > 4.4 and p.distance_to(c) < best: best = p.distance_to(c); at = [x, s, q]
					s += 2.0
	if at.is_empty(): return
	var d: Vector3 = ((at[2][1] as Vector3) * Vector3(1, 0, 1)).normalized(); dir = d; var left := -d.cross(Vector3.UP); var w: float = P.ewidth(at[0]) / 2.0; here = at[2][0] + left * w * 0.5; _root = Node3D.new(); _root.process_mode = Node.PROCESS_MODE_PAUSABLE; add_child(_root); var edge: Vector3 = at[2][0] + left * (w - 0.5)
	var b := MeshBuilder.new(); for i in 2:
		var p := DareRide.floor_(edge + d * (3.0 + i * 2.6)); b.xf = Transform3D(Basis(Vector3.UP, atan2(d.x, d.z)), p); for sd in [-0.7, 0.7]: b.box("metal", Vector3(sd, 0.55, 0), Vector3(0.06, 1.1, 0.06), Color(0.85, 0.70, 0.10), "fblrt"); b.box("metal", Vector3(sd, 0.03, 0), Vector3(0.06, 0.06, 0.6), Color(0.85, 0.70, 0.10), "fblrt")
		for y in [0.45, 0.95]: for k in 6: b.box("paint", Vector3(-0.62 + k * 0.25, y, 0), Vector3(0.25, 0.26, 0.04), Color(0.93, 0.72, 0.06) if k % 2 else Color(0.06, 0.06, 0.07), "fblrtd")
	b.xf = Transform3D(); var m := MeshInstance3D.new(); m.mesh = b.commit(); m.visibility_range_end = 120; _root.add_child(m); var white := {"top": Color(0.93, 0.93, 0.92), "bottom": Color(0.42, 0.33, 0.20), "skin": Npc.SKINS[1]}
	for i in 2: var n := Cast.person(_root, main, "man_formal", DareRide.floor_(edge + d * (-1.2 + i * 6.8) + left * 0.2 * i), atan2(-d.x, -d.z), "akimbo" if i else "", "Traffic police", white); n.player = null; n.rig.wear_cap(); men.append(n)
	_bub = Bubble.on(men[0], 2.1)
func _process(dt: float) -> void:
	if here == Vector3.INF or main.state != main.PLAY: return
	var P: Player = main.player; var far := P.global_position.distance_to(here); _root.visible = far < 130.0 and not main.life.room; if far > 90.0 or main.life.room: _wave = false; return
	_rest -= dt; _look -= dt; var v: Vehicle = P.vehicle; men[0].act = "hail" if _wave or _look > 0.0 else ""
	_car_t -= dt; if _car_t < 0.0 and not _wave: _car_t = randf_range(14.0, 24.0); _one_car()
	if v == null or v is Boat or v is Aeroplane or v.kind in ["police", "police_bike", "ambulance", "fire_engine", "cycle", "horse", "camel", "bullock"]: _wave = false; return
	var q := v.global_position - here; var ahead := -q.dot(dir); var on_way: bool = absf(q.dot(dir.cross(Vector3.UP))) < 7.0 and absf(q.y) < 3.0
	if not _wave:
		if _rest < 0.0 and on_way and ahead > 8.0 and ahead < 34.0 and v.global_basis.z.dot(dir) > 0.5 and v.speed > 2.0 and main.traffic.law.stars() == 0 and main.tasks.job.is_empty(): _wave = true; Sfx.at("whistle", men[0].global_position, 2); _bub.put("Stop! To the side!", 3.0)
		return
	main.hud.say_prompt("Traffic police: stop beside them"); if ahead < -14.0: _past(v); return
	if ahead > 60.0 or not on_way and ahead > 20.0: _wave = false; _rest = 60.0; return      # turned round before: that is allowed
	if absf(ahead) < 9.0 and absf(v.speed) < 0.6: _check(v)
func _one_car() -> void:
	for c in main.traffic.cars:
		var q: Vector3 = here - c.global_position; if q.length() < 24.0 and q.dot(dir) > 5.0 and c.global_basis.z.dot(dir) > 0.6: c.halted = maxf(c.halted, 5.0); stats.cars += 1; _look = 4.0; Sfx.at("whistle", men[0].global_position, -4); _bub.put(ASK[randi() % ASK.size()], 3.5); return
## What is missing on you and your vehicle.
func faults(v: Vehicle) -> Array:
	var o := []; if v.size.x < 1.0 and not Wardrobe.helmet(): o.append("no helmet")
	if v.size.x > 1.0 and v.kind != "auto" and v.kind != "tractor" and not (v.has_meta("st") and v.get_meta("st").get("belt", false)): o.append("no seat belt")
	return o
func _check(v: Vehicle) -> void:
	_wave = false; _rest = 420.0; stats.stopped += 1; if v.get("stolen"): _bub.put("This number is on our list!", 3.0); main.traffic.law.add("theft", true); return
	var o := faults(v); if o.is_empty(): _bub.put("All in order. Go, and drive slowly.", 3.5); GameState.toast.emit("Traffic police", "Papers fine, everything fastened. A short salute."); Deeds.add(1); return
	main.life.ask("Traffic police", "\"%s. You know what that costs. Two hundred.\"" % ", ".join(o).capitalize(), [["Pay ₹%d" % FINE, _pay], ["I will put it on now, promise", _beg]])
func _pay() -> void: main.life.close(); if main.life.pay(FINE, "Fine"): stats.fined += 1; _bub.put("Here is the receipt. Next!", 3.0)
func _beg() -> void:
	main.life.close(); if randf() < 0.4: _bub.put("Today I believe you. Only today.", 3.0)
	else: Phone.msg("Traffic police", "Fine of ₹%d by post. Drive safely." % FINE); GameState.coins = maxi(0, GameState.coins - FINE); stats.fined += 1; _bub.put("The promise is free, the bill comes home.", 3.0)
func _past(_v: Vehicle) -> void:
	_wave = false; _rest = 300.0; stats.past += 1; Sfx.at("whistle", men[0].global_position, 4, 1.2); _bub.put("Hey! HEY! Write the number!", 3.0); GameState.coins = maxi(0, GameState.coins - PAST); Phone.msg("Traffic police", "You did not stop below the bridge. Photo of your number plate, ₹%d." % PAST); GameState.toast.emit("A photo of your plate", "₹%d for driving past." % PAST)
