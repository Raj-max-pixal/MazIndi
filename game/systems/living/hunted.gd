class_name Hunted extends Node
## A bag that others want. Carry it through the lanes on foot while two or three people run after you: the camera goes low and close behind your back,
## you hear their steps and shouts. Sprint, take corners, or turn round and fight. Bring it to the door and you are paid.
const FEE := 700
const SHOUT := ["Stop! That bag is ours!", "Take the left side!", "They cannot run for ever!", "Hey! Hey! Hold them!", "Give it here!"]
var main: Node
var men: Array = []
var wins := 0
var _wait := 240.0
var _t := 0.0
var _say := 2.0
var _late := 0.0
var _r := RandomNumberGenerator.new()
func on() -> bool: return main.tasks.job.get("k", "") == "hunted"
func _process(dt: float) -> void:
	if main.state != main.PLAY or World.P == null: return
	if on(): return
	if men.size() > 0: _over()
	_wait -= dt; if _wait > 0.0 or not (Settings.persist or main.street_life.auto): return
	_wait = 60.0; var h := GameState.hour; if (h < 15.0 and h > 2.0) or main.player.vehicle or not main.street_life._calm() or World.P.head.kind in ["ruins", "island"] or int(Settings.v.npcs) < 5 or GameState.day < int(GameState.more.get("hunted", 1)) or _r.randf() > 0.25: return
	GameState.more["hunted"] = GameState.day + 3; main.street_life.asking.ask("Unknown number", "You are quick on your feet, they say. A bag, one address, ₹%d. Do not stop, and do not look back." % FEE, func(yes: bool): if yes: begin())
## The address is a real door 180 to 480 m away.
func begin() -> bool:
	var T: Tasks = main.tasks; if T.busy() or main.player.vehicle: return false
	var f := T._shop(180, 480); if f.is_empty(): f = T._shop(80, 700)
	if f.is_empty(): GameState.toast.emit("Unknown number", "No. Too many eyes here. Another time."); return false
	var to := Life.front(f, 1.0); T.job = {"k": "hunted", "who": null, "title": "The bag", "pay": FEE, "left": -1.0, "f": f}; T._sign.hide(); main.missions._beam.hide(); main.missions._clear(); T._point(to); main.way = World.P.route(main.player.global_position, to); T._say("Run to %s. Do not let them catch you" % Life.title(f)); main.player.rig.hold("bag")
	_t = 0.0; _say = 1.0; _late = 0.0; men.clear(); for i in (3 if Settings.v.npcs >= 20 else 2): _add(i, 13.0)
	if men.is_empty(): T._end(false, "Nobody came. Strange."); return false
	main.cam.fly(2.35, 1.38); GameState.toast.emit("The bag", "Somebody has seen you. Run!"); Sfx.play("whistle", -10, 0.7); return true
## One of them comes out behind you, on ground where a person can stand.
func _add(i: int, back: float) -> void:
	var P: Player = main.player; for k in 14:
		var a := P.heading + PI + (k - 7) * 0.22; var q := P.global_position + Vector3(sin(a), 0, cos(a)) * (back + i * 1.6 + k * 0.4); if Nav.at(World.P, q) >= 0: continue
		q.y = World.ground(q + Vector3.UP) + 0.05; if absf(q.y - P.global_position.y) > 3.0: continue
		var b := Brain.make(_r.randi() & 0xffffff, World.P.head.state, "labourer"); b.job = "goon"; b.look = ["man_tee", "man_shirt"][_r.randi() % 2]; b.brave = 0.8; b.health = 55.0; var n: Npc = main.force.step_out(b, q); n.set_meta("keep", true); n._heading = P.heading; men.append(n); _after(n); return
func _after(n: Npc) -> void: n._leave(); n.target = main.player; n.state = "chase"; n._t = 30.0; n.rig.act = ""
func work(dt: float) -> void:
	var T: Tasks = main.tasks; var P: Player = main.player; _t += dt
	if P.vehicle: T._end(false, "On foot, they said. The bag is gone."); return
	if T._gap(T.job.to) < 3.0: wins += 1; GameState.count("hunted"); T._end(true, "The door opens, a hand takes the bag, the door closes."); return
	men = men.filter(func(n): return is_instance_valid(n)); var near := 0; var best := INF
	for n: Npc in men:
		if n.dead or n.state in ["down", "hurt", "flee", "held", "carried", "arrest"]: continue
		near += 1; var d := n.global_position.distance_to(P.global_position); best = minf(best, d); if n.state == "fight" and d > 4.0 or not n.state in ["chase", "fight"]: _after(n)
		n._t = maxf(n._t, 10.0); n.set_meta("sprint", 6.4 if d > 9.0 else 5.6)
		if d > 45.0: var a := P.heading + PI; var q := P.global_position + Vector3(sin(a), 0, cos(a)) * 17.0; if Nav.at(World.P, q) < 0: q.y = World.ground(q + Vector3.UP) + 0.05; n.global_position = q      # they know the short cuts
	if near == 0: _late += dt; if _late > 0.6 and not T.job.get("alone", false): T.job["alone"] = true; main.cam.follow_player(); GameState.toast.emit("Nobody behind you", "Now quickly to the door.")
	_say -= dt; if _say < 0.0 and near > 0 and best < 25.0: _say = _r.randf_range(2.5, 5.0); var L := men.filter(func(n): return n.state == "chase"); if L.size() > 0: L[_r.randi() % L.size()].bark(SHOUT[_r.randi() % SHOUT.size()])
	if P.rig.rag or GameState.health < 18.0: T._end(false, "They have the bag. You keep the bruises.")
func _over() -> void:
	for n in men: if is_instance_valid(n): n.remove_meta("keep"); n.remove_meta("sprint"); if n.state in ["chase", "fight"]: n._resume()
	men.clear(); if main.player.vehicle == null: main.cam.follow_player()
	if main.player.rig._held_n == "bag": main.player.rig.hold("")
