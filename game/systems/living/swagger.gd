class_name Swagger extends Node
## Style on two wheels and beside them. Two steps away from the bike the helmet comes off and is thrown aside; it is back on your head for the next ride.
## [U] while you ride: up on the saddle, arms out. Steer softly: a hard bend throws you down. [U] again, or too slow, and you sit.
var main: Node
var tall := 0.0                    # 0 sitting, 1 standing on the saddle
var _want := false
var _rode := false
var _from := Vector3.INF
var _off_t := -1.0
var _cap := ""                     # what was on your head before the helmet
var _shake := 0.0
var _yaw := 0.0
var _body: RigidBody3D
var _gone := 0.0
var stats := {"thrown": 0, "stood": 0.0, "fell": 0}
func toggle() -> bool:
	var v: Vehicle = main.player.vehicle; if not Stunts.two(v) or v.speed < 2.5 or main.race.active() or main.dare_ride.on(): return false
	_want = not _want; _shake = 0.0; _yaw = v.rotation.y; if _want: GameState.toast.emit("Standing on the saddle", "Arms out, small bends only. U: sit down."); GameState.count("saddle")
	return true
func _process(dt: float) -> void:
	if main.state != main.PLAY: return
	var P: Player = main.player; var v: Vehicle = P.vehicle; var two := Stunts.two(v)
	_balance(v if two else null, dt); _lid(P, two, dt)
	if _body and is_instance_valid(_body): _gone -= dt; if _gone <= 0.0: _body.queue_free(); _body = null
func _balance(v: Vehicle, dt: float) -> void:
	if v == null: _want = false; tall = 0.0; return
	if _want and (v.speed < 1.6 or v.frozen or absf(v.lift) > 0.1): _want = false
	tall = move_toward(tall, 1.0 if _want else 0.0, dt * 1.8); var turn := absf(wrapf(v.rotation.y - _yaw, -PI, PI)) / maxf(dt, 0.001) * v.speed; _yaw = v.rotation.y
	if tall < 0.7: _shake = 0.0; return
	stats.stood += dt; _shake = clampf(_shake + (dt * 1.6 if turn > 5.5 else -dt * 0.9), 0.0, 1.0)
	if _shake >= 1.0: _want = false; tall = 0.0; _shake = 0.0; stats.fell += 1; GameState.toast.emit("Off you go", "That bend was too sharp for somebody who stands."); v.speed = maxf(v.speed, 10.5); v._crash(Vector3(sin(v.rotation.y), 0, cos(v.rotation.y)))
## The pose for Player._ride: feet on the saddle, arms out, the body sways against the bend.
func pose(r: CharacterRig, v: Vehicle) -> void:
	if tall <= 0.02: return
	var k := smoothstep(0.0, 1.0, tall); r.ride = {}; r.sit = 1.0 - k; r.crouch = 0.55 * (1.0 - absf(2.0 * k - 1.0)) + 0.12; r.act = "tightrope"; r.position += v.basis * Vector3(0, 0.72 * k, -0.04); r.lean = sin(Time.get_ticks_msec() * 0.003) * 0.12 + _shake * sin(Time.get_ticks_msec() * 0.02) * 0.7

# --- the helmet -------------------------------------------------------------------------------------------------
func _lid(P: Player, two: bool, dt: float) -> void:
	if two and not _rode:
		_rode = true; _from = Vector3.INF; _off_t = -1.0; var id := String(GameState.more.get("ride_lid", ""))
		if not Wardrobe.helmet() and id != "" and Goods.count(id) > 0: _cap = String(GameState.worn.get("cap", "")); GameState.worn["cap"] = id; Goods.dress(P)
		if _body and is_instance_valid(_body): _body.queue_free(); _body = null
	elif not two and _rode and P.vehicle == null and P.rig.rag == null: _rode = false; _from = P.global_position if Wardrobe.helmet() else Vector3.INF
	if _from != Vector3.INF and _off_t < 0.0 and P.vehicle == null and P.is_on_floor() and P.rig.rag == null and P.global_position.distance_to(_from) > 1.5: _off_t = 0.55; P.rig.act = "hair"; if P.velocity.length() < 0.3: P.play_act("hair", 0.55)
	if _off_t >= 0.0: _off_t -= dt; if _off_t < 0.0: _from = Vector3.INF; throw(P)
func throw(P: Player) -> void:
	var id := String(GameState.worn.get("cap", "")); if not Wardrobe.helmet(): return
	GameState.more["ride_lid"] = id; GameState.worn["cap"] = _cap if _cap != "" and Goods.count(_cap) > 0 else ""; Goods.dress(P); stats.thrown += 1
	var q: Dictionary = Goods.info(id); var r := P.rig; var sk := r.skel; var hb := sk.find_bone("head"); var H := sk.get_bone_global_rest(hb).origin; var b := MeshBuilder.new(); Wardrobe.gear(q.m, b, func(n: String) -> Vector3: return sk.get_bone_global_rest(sk.find_bone(n)).origin, Wardrobe.eyes(r) - H, q.c)
	if _body and is_instance_valid(_body): _body.queue_free()
	var m := MeshInstance3D.new(); m.mesh = b.commit(); var c: Vector3 = m.mesh.get_aabb().get_center(); m.position = -c; _body = RigidBody3D.new(); _body.mass = 1.3; _body.collision_layer = 0; _body.collision_mask = 17; _body.process_mode = Node.PROCESS_MODE_PAUSABLE; var s := CollisionShape3D.new(); var sp := SphereShape3D.new(); sp.radius = 0.125; s.shape = sp; _body.add_child(s); _body.add_child(m)
	_body.linear_damp = 0.25; _body.angular_damp = 2.2; var pm := PhysicsMaterial.new(); pm.bounce = 0.35; pm.friction = 0.8; _body.physics_material_override = pm; _body.contact_monitor = true; _body.max_contacts_reported = 1; _body.body_entered.connect(func(_o): if is_instance_valid(_body) and _body.linear_velocity.length() > 0.8: Sfx.at("hit", _body.global_position, -14, 1.7))
	main.add_child(_body); var side := Vector3(cos(P.heading), 0, -sin(P.heading)); _body.global_position = P.global_position + Vector3.UP * 1.55 + side * 0.35; _body.linear_velocity = side * 2.6 + Vector3.UP * 1.6 + P.velocity * 0.5; _body.angular_velocity = Vector3(5, 2, -7); _gone = 50.0
