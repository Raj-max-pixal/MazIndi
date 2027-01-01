class_name Struck
## People in a scene (a proposal, a quarrel, a wedding guest, a man at his stall) are figures without a body for the physics. A fist finds them here:
## the one who is hit becomes a full person who fights back, runs or falls, and the scene breaks up around them.
static func hit(main: Node, P: Player, power: float, last: bool) -> bool:
	var f := Vector3(sin(P.heading), 0, cos(P.heading)); var best: Interior.Person = null; var bd := 1.75
	for q in P.get_tree().get_nodes_in_group("figures"):
		if not q is Interior.Person or not q.is_visible_in_tree() or q.has_meta("safe"): continue
		var w: Vector3 = q.global_position - P.global_position; if absf(w.y) > 1.4: continue
		w.y = 0.0; var d := w.length(); if d < bd and (d < 0.45 or w.normalized().dot(f) > 0.45): bd = d; best = q
	if best == null and _beast(main, P, power): return true
	if best == null or not grown(best): return false
	Sfx.play("hit", -3); if P.arms: P.arms.used()
	if main.life.room: _indoors(main, best); return true
	var n := awake(main, best); if n == null: return false
	n.on_punched(P, power, last); WeddingRow.begin(main, best, n); P.hit_something.emit(n); return true
## A fist or a stick also reaches an animal. Your own pet is never hit.
static func _beast(main: Node, P: Player, power: float) -> bool:
	var f := Vector3(sin(P.heading), 0, cos(P.heading)); var best: Pets.Beast = null; var bd := 99.0
	for b in main.pets.strays:
		if not is_instance_valid(b) or b.hp <= 0 or b.own.size() > 0 or b.kind == "parrot": continue
		var w: Vector3 = b.global_position - P.global_position; if absf(w.y) > 1.4: continue
		w.y = 0.0; var d: float = w.length() - b.half * 0.7; if d < minf(1.35, bd) and (d < 0.3 or w.normalized().dot(f) > 0.4): bd = d; best = b
	if best == null: return false
	Sfx.play("hit", -5, 1.1); if P.arms: P.arms.used()
	best.hurt(P, 17.0 * power); P.hit_something.emit(best); return true
static func grown(q: Interior.Person) -> bool: return not q.has_meta("child") and q.rig != null and q.rig.scale.y > 0.85 and q.scale.y > 0.85
## The figure steps out of its scene as a full person, in the same clothes and with the same face.
static func awake(main: Node, q: Interior.Person) -> Npc:
	var look := str(q.rig.get_meta("look", "")); if not Npc.LOOKS.has(look): return null
	var b := Brain.make(randi() & 0xffffff, World.P.head.state, "home maker" if look.begins_with("woman") else "labourer"); b.look = look; b.tints = q.rig.tints; var at := q.global_position; var yaw := q.rotation.y
	if not b.tints.has("who") or not b.tints.who.has("m"): b.tints = {}
	var n: Npc = main.force.step_out(b, at); n._heading = yaw; n.rotation.y = 0.0; n.set_meta("keep", true); n.get_tree().create_timer(90.0, false).timeout.connect(func(): if is_instance_valid(n): n.remove_meta("keep"))
	_leave_scene(q, main.player.global_position); q.remove_from_group("figures"); q.set_meta("safe", true)
	for c in q.get_children(): if c is Node3D: c.hide()
	return n
static func _leave_scene(q: Node, from: Vector3) -> void:
	var p := q.get_parent()
	if p is Scenes.Act: p.gone(p.to_local(from))
	elif p is Pairs.Stage: p._gone()
	elif p and p.has_method("struck"): p.struck(q)
static func _indoors(main: Node, q: Interior.Person) -> void:
	q.rig.flinch(); q.act = "cower"; var k := int(q.get_meta("hits", 0)) + 1; q.set_meta("hits", k); q.get_tree().create_timer(4.0, false).timeout.connect(func(): if is_instance_valid(q) and q.act == "cower": q.act = "")
	var b: Bubble = q.get_meta("bub") if q.has_meta("bub") else Bubble.on(q, 1.95); q.set_meta("bub", b); b.put(["Aiyo! Are you mad?", "Somebody call the police!", "Get out of here!", "Stop it! I did nothing!"][randi() % 4], 3.0)
	main.traffic.crime("assault", main.player, q.global_position)
## Pushing against something for some seconds without getting on: the key that frees you is named.
class Free extends Node:
	var main: Node; var _t := 0.0; var _was := Vector3.ZERO; var _told := 0.0
	func _process(dt: float) -> void:
		_told -= dt; if main.state != main.PLAY: return
		if GameInput.just("unstuck"): out(); return
		var P: Player = main.player; var b: Node3D = P.vehicle if P.vehicle else P; var push: bool = GameInput.enabled and GameInput.move_vector().length() > 0.4 and not P.riding and not P.air and P.resting.is_empty() and main.life.busy.is_empty()
		if not push or b.global_position.distance_to(_was) > 0.6: _was = b.global_position; _t = 0.0; return
		_t += dt; if _t > 2.5 and _told < 0.0: _told = 20.0; GameState.toast.emit("Stuck?", "Press F7: you stand on the street again.")
	func out() -> void:
		var P: Player = main.player; main.watch.free_keys(); if main.life.room: main.life.go_out(); return
		if P.vehicle:      # the vehicle comes along: onto the nearest road, along it
			var v: Vehicle = P.vehicle; var e: Array = World.P.nearest(v.global_position, 7, 2); if v is Boat or v is Aeroplane or e[0] < 0: P.leave_vehicle(); return
			var q: Array = World.P.along(e[0], e[1]); v.speed = 0.0; v.velocity = Vector3.ZERO; v.global_transform = Transform3D(Basis(Vector3.UP, atan2(q[1].x, q[1].z)), q[0] + q[1].cross(Vector3.UP).normalized() * -minf(1.5, World.P.ewidth(e[0]) * 0.25) + Vector3.UP * 0.5); v.reset_physics_interpolation(); return
		var why: String = main.arrive.bring_out(); if why != "": GameState.toast.emit("Not now", why)
