class_name Soak extends Node3D
## A rainy day in the street: a wheel goes through a puddle and brown water stands up like a wall on both sides; whoever is next to it gets wet and says so.
## People without an umbrella run, a bag or a hand over the head. Nothing here works while it is dry, except in the holes that always hold water.
const MANY := 3
const CRY := ["Ayyo! My white shirt!", "Hey! Do you have no eyes?", "Slowly, slowly! People are walking here!", "Again! The third time today.", "My bag! My papers!", "Come back and wash this!"]
var main: Node
var walls := 0
var wetted := 0
var _pool: Array = []
var _k := 0
var _t := 0.0
var _slow := 0.0
var _last := {}                   # vehicle -> when it splashed
func _ready() -> void:
	for i in MANY: _pool.append([_sheet(1.0), _sheet(-1.0)])
func _sheet(x: float) -> CPUParticles3D:
	var p := VehicleFx.puff(56, 1.0, 0.30, 1.10, Color(0.50, 0.42, 0.31, 0.80)); var g := Gradient.new(); g.offsets = PackedFloat32Array([0, 0.65, 1]); g.colors = PackedColorArray([Color(0.66, 0.58, 0.45, 0.92), Color(0.68, 0.61, 0.50, 0.65), Color(0.60, 0.54, 0.44, 0.0)]); p.color_ramp = g; p.one_shot = true; p.explosiveness = 0.86; p.gravity = Vector3(0, -8.5, 0); p.spread = 17; p.direction = Vector3(x, 1.7, -0.1); p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; p.emission_box_extents = Vector3(0.05, 0.03, 0.9); add_child(p); return p
## A wall of water at p, thrown by something that drives along z with speed s.
func wall(p: Vector3, z: Vector3, s: float, wide: float) -> void:
	walls += 1; var q: Array = _pool[_k]; _k = (_k + 1) % MANY; var b := Basis(Vector3.UP, atan2(z.x, z.z)); var k := clampf(s / 14.0, 0.4, 1.25)
	for i in 2: var e: CPUParticles3D = q[i]; e.global_transform = Transform3D(b, p + b * Vector3((wide / 2) * (1 if i == 0 else -1), 0.10, 0)); e.initial_velocity_min = 3.2 * k; e.initial_velocity_max = 7.4 * k; e.restart(); e.emitting = true
	Sfx.at("splash", p, lerpf(-14.0, -4.0, minf(1.0, k)), 0.75); var r := wide / 2 + 1.0 + 1.3 * k
	for n in main.traffic.people:
		if not is_instance_valid(n) or n.state == "down" or n.global_position.distance_squared_to(p) > r * r: continue
		wetted += 1; n.rig.flinch(); if randf() < 0.75: n.bark(CRY[randi() % CRY.size()])
	var P: Player = main.player
	if P.vehicle == null and P.riding == null and P.global_position.distance_to(p) < r: P.rig.flinch(); wetted += 1; GameState.toast.emit("Soaked", "Brown water from head to foot. A wash would help."); GameState.more["muddy"] = GameState.day
func _process(dt: float) -> void:
	_t -= dt; if _t > 0 or main.state != main.PLAY or World.P == null or main.life.room: return
	_t = 0.08; var rain: bool = Weather.rain > 0.25; var now := Time.get_ticks_msec(); var me: Vector3 = main.player.global_position
	if rain:
		var L: Array = main.traffic.cars.filter(func(c): return is_instance_valid(c) and c.speed > 4.5 and c.global_position.distance_squared_to(me) < 2500.0); if main.player.vehicle and main.player.vehicle.is_on_street() and absf(main.player.vehicle.speed) > 6.5: L.append(main.player.vehicle)
		for c in L:
			if now - int(_last.get(c, -9999)) < 1300 or not World.P.on_road(c.global_position, 0.3): continue
			var z: Vector3 = c.global_basis.z; var w: float = (c.spec.size if c is Vehicle else c.size).x; if WaterFx.puddle(c.global_position + z.cross(Vector3.UP) * w * 0.4): _last[c] = now; wall(c.global_position, z, absf(c.speed), w)
		if _last.size() > 40: _last.clear()
	_slow -= dt + 0.08; if _slow > 0: return
	_slow = 1.0
	for n in main.traffic.people:
		var run: bool = Weather.rain > 0.35 and n.rig._held_n in ["", "bag", "phone"] and n.rig.haul == "" and n.state in ["go", "commute", "act"] and not "elder" in n.brain.look and n.brain.job != "retired"
		if run and not n.has_meta("dry_speed"): n.set_meta("dry_speed", n.speed); n.speed = minf(3.3, n.speed * 2.1); n.rig.act = "roof" if n.rig.act == "" and n.brain.id % 2 == 0 else n.rig.act
		elif not run and n.has_meta("dry_speed"): n.speed = n.get_meta("dry_speed"); n.remove_meta("dry_speed"); n.rig.act = "" if n.rig.act == "roof" else n.rig.act
