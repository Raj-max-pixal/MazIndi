class_name BoxRider extends Node3D
## The delivery rider with the yellow box: stand up on the bike, jump on the train, dance on its roof, and swim the last metres to a boat.
const ID := "031"
const STAND := 40.0                  # metres to ride standing
const DANCE := 5.0                   # seconds on the roof
var main: Node
var bike: Vehicle = null
var boat: Node3D = null
var stood := 0.0
var danced := 0.0
var _bag: BoneAttachment3D = null
var _start := Vector3.INF
var _sea := Vector3.INF
var _land := Vector3.INF
var _looked := false
var _slow := 0.0
var _mesh: ArrayMesh = null
var _man: CharacterRig = null
var _bub: Bubble
var _in := false
func arrive() -> void: _clear(); _start = Vector3.INF; _sea = Vector3.INF; _looked = false
func _clear() -> void:
	if is_instance_valid(boat): boat.queue_free()
	boat = null; if is_instance_valid(bike) and main.player.vehicle != bike: main.vehicles.erase(bike); bike.queue_free()
	bike = null
func tick() -> bool:
	if not is_instance_valid(boat) or not _in: return false
	if main.player.riding or main.life.room or main.player.global_position.distance_to(boat.global_position) > 4.6: return false
	main.hud.set_prompt("Hand over the food"); if GameInput.just("interact"): _in = false; GameState.count("box_done"); _bub.put("Hot! After a train and the sea it is still HOT!", 4.0); Sfx.play("coin", -4)
	return true
## Beside the kitchen, a few steps down the street.
func spot(n: String) -> Vector3:
	if n == "sea": _find(); return _land
	if _start == Vector3.INF:
		var F: Array = main.life.facilities("food"); var c: Vector3 = Life.front(F[0], 3.0) if F.size() > 0 else main.spawn_point(); _start = World.P.roadside(c + Vector3(7, 0, 4), 1.0, -0.9)
	return _start
## The nearest water that is deep enough to swim in, and a dry place on its shore.
func _find() -> void:
	if _looked: return
	_looked = true; if Sea.kind == 0: return
	var P := World.P; var c: Vector3 = main.spawn_point(); var W := main.tales.local.find() as Dictionary; if W.size() > 0: c = Hubs.at(W.line, W.to)[0]
	for r in range(30, int(P.R * 2.0), 15):
		var n := clampi(r / 6, 16, 90); for i in n:
			var p := c + Vector3(cos(TAU * i / n), 0, sin(TAU * i / n)) * r; if maxf(absf(p.x), absf(p.z)) > P.R - 70.0 or Sea.depth(p) < 1.7: continue
			var back := -Sea.out(p); if back.length() < 0.5: continue
			for k in range(1, 14):
				var q := p + back * k * 5.0; if Sea.depth(q) > 0.05: continue
				if k < 4 or P.height(q.x, q.z) - Sea.height(q) > 4.0 or P.has_chunk(P.chunk_of(q)) and P.corners_near(P.chunk_of(q), Vector2(q.x, q.z), 2.0) > 0: break
				_sea = p; _land = q + back * 3.0; _land.y = World.ground(_land); return
func begin(s: Dictionary) -> void:
	match String(s.scene):
		"box_ride":
			stood = 0.0; if is_instance_valid(bike): main.vehicles.erase(bike); bike.queue_free()
			var p := spot("bike"); var e := World.P.nearest(p, 8, 4); var d: Vector3 = World.P.along(e[0], e[1])[1]; bike = Vehicle.make("bike", Transform3D(Basis(Vector3.UP, atan2(d.x, d.z)), p + Vector3.UP * 0.1), Color(0.95, 0.74, 0.05)); bike.process_mode = Node.PROCESS_MODE_PAUSABLE; main.add_child(bike); main.vehicles.append(bike)
		"box_dance": danced = 0.0
		"box_swim": _find(); if _sea != Vector3.INF: _make_boat(); _in = true
func stop() -> void: _in = false
func _tell(t: String) -> void: main.missions.objective.emit(t, main.missions.mission().title)
func step(s: Dictionary, dt: float) -> int:
	var P: Player = main.player; var R: TrainRide = main.tales.train
	match String(s.scene):
		"box_ride":
			var v := P.vehicle; var up: float = main.stunts.stand if v != null and v == bike else 0.0
			if up > 0.8 and v.speed > 2.0: stood += v.speed * dt
			main.missions.marker = Vector3.INF if v == bike else (bike.global_position if is_instance_valid(bike) else spot("bike"))
			if not is_instance_valid(bike): begin(s)
			_tell("Take the yellow motorbike" if v != bike else "Hold [X] and ride standing: %d of %d m" % [mini(int(stood), int(STAND)), int(STAND)])
			if stood >= STAND: Tales.toast("Not one drop spilled", "The curry likes it when you stand."); main.get_tree().create_timer(25.0, false).timeout.connect(func(): if is_instance_valid(bike) and P.vehicle != bike: main.vehicles.erase(bike); bike.queue_free()); return 1
		"box_dance":
			if not main.tales.local._riding(): return main.tales.local._again()
			if R.st != "roof": _tell("Climb to the roof of the train with [SPACE]"); return 0
			if R.dance != "": danced += dt
			_tell("Dance on the roof with [%s]: %d of %d seconds" % [GameInput.key_name(GameInput.key_of("emote")), mini(int(danced), int(DANCE)), int(DANCE)]); if danced >= DANCE: Tales.toast("The whole train claps", "Somebody in coach three has filmed it."); GameState.count("roof_dance"); return 1
		"box_swim":
			if _sea == Vector3.INF or not _in: return 1
			main.missions.marker = boat.global_position; var d := P.global_position.distance_to(boat.global_position); _tell("%s    %d m" % [s.objective, int(d)]); if d < 70.0: _man.animate(dt)
			var y := Sea.height(boat.global_position); boat.global_position.y = lerpf(boat.global_position.y, y - 0.12, minf(1.0, dt * 3.0))
	return 0
## A small fishing boat at anchor, and a hungry fisherman in it.
func _make_boat() -> void:
	if is_instance_valid(boat): boat.queue_free()
	boat = Vehicle.model("fishing", Color(0.10, 0.45, 0.62), false) if ResourceLoader.exists("res://assets/vehicles/fishing.glb") else _hull(); add_child(boat); boat.global_position = _sea; boat.global_position.y = Sea.height(_sea) - 0.12; boat.rotation.y = 0.7; boat.process_mode = Node.PROCESS_MODE_PAUSABLE
	_man = CharacterRig.make("man_lungi", Tales.col("man_lungi", 23)); boat.add_child(_man); _man.position = Vector3(0, 0.35, 0.2); _man.act = "wave"; _man.until(90); _bub = Bubble.on(_man, 2.0); _bub.put("Here! Here! I am so hungry I look at the bait!", 6.0); var u := Tales.body(boat, 16); Tales.solid(u, Vector3(0, 0.2, 0), Vector3(1.4, 0.6, 4.6))
func _hull() -> Node3D:
	var n := Node3D.new(); var b := MeshBuilder.new(); var C := Color(0.10, 0.45, 0.62); var W := Color(0.92, 0.90, 0.82); var N := 12
	var half := func(k: float) -> float: return 0.86 * pow(maxf(0.0, 1.0 - pow(absf(k), 2.6)), 0.6) + 0.03
	for i in N:
		var a := -1.0 + 2.0 * i / N; var c := -1.0 + 2.0 * (i + 1) / N; var ya := 0.55 + 0.45 * a * a; var yc := 0.55 + 0.45 * c * c; var wa: float = half.call(a); var wc: float = half.call(c)
		for sd in [1.0, -1.0]:
			var A := Vector3(sd * wa, ya, a * 2.7); var B := Vector3(sd * wc, yc, c * 2.7); var D := Vector3(sd * wc * 0.55, -0.25, c * 2.3); var E := Vector3(sd * wa * 0.55, -0.25, a * 2.3); var up := Vector3(0, -0.14, 0)
			if sd > 0: b.quad("paint", E, D, B, A, C); b.quad("paint", A + up * 0.2, B + up * 0.2, D + Vector3(-0.06, 0.4, 0), E + Vector3(-0.06, 0.4, 0), W)
			else: b.quad("paint", D, E, A, B, C); b.quad("paint", B + up * 0.2, A + up * 0.2, E + Vector3(0.06, 0.4, 0), D + Vector3(0.06, 0.4, 0), W)
	b.box("wood", Vector3(0, 0.22, 0), Vector3(1.15, 0.08, 3.9), Color(0.48, 0.34, 0.20), "tb"); for z in [-1.3, 1.2]: b.box("wood", Vector3(0, 0.52, z), Vector3(1.45, 0.06, 0.30), Color(0.55, 0.40, 0.24), "fblrtd")
	Tales.mesh(n, b, 260); return n
# --- the box on the back -------------------------------------------------------------------------------------------
func _process(dt: float) -> void:
	_slow -= dt; if _slow > 0: return
	_slow = 0.4; var m: Dictionary = main.missions.mission(); var want: bool = main.state == main.PLAY and m.get("id", "") == ID and GameState.step >= 1 and GameState.step < m.steps.size() - 1 and main.missions.here(main.missions.step()); var r: CharacterRig = main.player.rig if main.player else null
	if is_instance_valid(_bag) and (not want or _bag.get_parent() != r.skel): _bag.queue_free(); _bag = null
	if want and not is_instance_valid(_bag): _bag = BoneAttachment3D.new(); _bag.bone_name = "chest"; r.skel.add_child(_bag); var o := MeshInstance3D.new(); o.mesh = box_mesh(); o.position = Vector3(0, 0.02, -0.30); _bag.add_child(o)
func box_mesh() -> ArrayMesh:
	if _mesh: return _mesh
	var b := MeshBuilder.new(); var Y := Color(0.98, 0.74, 0.02); var K := Color(0.07, 0.07, 0.08); b.box("cloth", Vector3.ZERO, Vector3(0.40, 0.44, 0.34), Y, "fblrtd"); b.box("cloth", Vector3(0, 0.205, 0), Vector3(0.412, 0.05, 0.352), K, "fblrt"); b.box("cloth", Vector3(0, -0.20, 0), Vector3(0.412, 0.04, 0.352), K, "fblrd"); b.box("signpaint", Vector3(0, 0.02, -0.174), Vector3(0.30, 0.05, 0.004), Color(0.96, 0.96, 0.92), "b")
	for x in [-0.13, 0.13]: b.box("cloth", Vector3(x, 0.03, 0.20), Vector3(0.045, 0.34, 0.06), K, "fblr")
	_mesh = b.commit(); return _mesh
