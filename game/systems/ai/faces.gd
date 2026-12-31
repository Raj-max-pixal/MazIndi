class_name Faces extends Node
## The two to four people nearest to you have a living face: they blink, their lips move when they call something, and what they say shows on them.
## The heavy part is worked out beside the game, one head at a time, so that nothing jerks when somebody comes near.
const NEAR := 7.5
const FAR := 10.5
var main: Node
var live: Array = []                # faces given by this node
var _t := 0.0
var _job := -1
var _q := {}
var _m: ArrayMesh
func most() -> int: return 0 if Settings.v.npcs < 9 or main.state != main.PLAY else (2 if Settings.v.npcs < 20 else (3 if Settings.v.npcs < 34 else 4))
func _process(dt: float) -> void:
	if _job >= 0 and WorkerThreadPool.is_task_completed(_job): WorkerThreadPool.wait_for_task_completion(_job); _job = -1; if is_instance_valid(_m): Face.build(_m, _q)
	_t -= dt; if _t > 0.0 or World.P == null: return
	_t = 0.3; live = live.filter(func(f): return is_instance_valid(f) and not f.is_queued_for_deletion() and is_instance_valid(f.rig)); var k := most(); var cam := get_viewport().get_camera_3d(); if cam == null: return
	var eye := cam.global_position; for f: Face in live.duplicate(): if (k == 0 or f.rig.global_position.distance_to(eye) > FAR) and not f.talking() and f != main.film._face: live.erase(f); f.off()
	if live.size() >= k: return
	var best: CharacterRig = null; var bd := NEAR; var look := -cam.global_basis.z
	for n in main.traffic.people:
		if not is_instance_valid(n) or n.rig == null or n.rig.head == null or not n.rig.visible or not n.rig.tints.has("who"): continue
		var d: Vector3 = n.global_position + Vector3.UP * 1.5 - eye; var l := d.length(); if l < bd and d.dot(look) > 0.0 and Face.of(n.rig) == null: bd = l; best = n.rig
	if best == null: return
	if Face.made(best):
		var f := Face.on(best); if f: live.append(f)
	elif _job < 0:
		_m = best.head.mesh as ArrayMesh; if _m == null: return
		_q = Face.take(_m); if _q.is_empty(): return
		_job = WorkerThreadPool.add_task(Face.work_out.bind(_q))
func _exit_tree() -> void: if _job >= 0: WorkerThreadPool.wait_for_task_completion(_job); _job = -1
