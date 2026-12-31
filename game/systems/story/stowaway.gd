class_name Stowaway extends Node3D
## The river rider of the holy city: a box for the far bank, a fast boat, and half way the canvas moves. Somebody sits under it.
## Hide them and the river police turns round; then there is only one way left: over the edge, and swim across the brown water.
const FEE := 900
const TALK := ["Please, no noise! I only want to the other bank.", "My uncle thinks I am at the lesson.", "I can pay... with this mango.", "They have seen us!"]
var main: Node
var stage := 0
var wins := 0
var boat: Boat
var cop: Node3D
var guest: CharacterRig
var path: PackedVector3Array = []
var to := Vector3.ZERO
var bank := Vector3.ZERO
var hid := false
var _start := Vector3.ZERO
var _asked := false
var _near := 0.0
var _say := 0.0
var _cv := 0.0
var _swam := 0.0
var _wait := 0.0
var _bub: Bubble
var _cover: MeshInstance3D
var _crew: Array = []
func on() -> bool: return main.tasks.job.get("k", "") == "stowaway"
func arrive() -> void: _over()
func place(R: RiverSteps) -> void:
	if R.n == null: return
	var q := Fair.Spot.new(); q.label = "A box for the far bank · speed boat"; q.f = begin; q.position = Vector3(R.low.x - 6.0, R.low.y + 0.1, R.low.z); R.n.add_child(q)
## Down the middle of the river, bend for bend.
func _river(p: Vector3, d: Vector3, n: int) -> PackedVector3Array:
	var o := PackedVector3Array(); for i in n:
		var f := p + d * 14.0; var a := d.cross(Vector3.UP); var best := f; var bs := -INF; for k in range(-9, 10): var q := f + a * k * 5.0; if maxf(absf(q.x), absf(q.z)) < World.P.R - 60.0 and Sea.depth(q) > 1.6 and Sea.field(q).x - absf(k) * 0.8 > bs: bs = Sea.field(q).x - absf(k) * 0.8; best = q
		if bs == -INF: break
		d = ((best - p) * Vector3(1, 0, 1)).normalized(); p = best; o.append(p)
	return o
func begin() -> bool:
	var T: Tasks = main.tasks; var R: RiverSteps = main.tales.river; if T.busy() or R.n == null: return false
	var o := R.n.global_basis.z; var p := R.at(R.low.x, 0.0, R.end_z); var k := 0; while Sea.depth(p) < 1.3 and k < 60: p += o; k += 1
	p += o * 3.0; if Sea.depth(p) < 1.0: return false
	path = PackedVector3Array(); for sd in [-1.0, 1.0]: var w := _river(p, o.cross(Vector3.UP) * sd, 18); if w.size() > path.size(): path = w
	if path.size() < 9: GameState.toast.emit("Boatman", "The water is too low today."); return false
	to = path[path.size() - 1]; bank = Vector3.INF; var stop := to; var best := INF; for g in 24:
		var a := Vector3(cos(g * TAU / 24.0), 0, sin(g * TAU / 24.0)); for m in range(4, 700, 2):
			var q := to + a * float(m); if maxf(absf(q.x), absf(q.z)) > World.P.R - 40.0: break
			if Sea.depth(q) >= 0.3: continue
			var c := float(m) - 1.1 * (q - R.at(0, 0, 0)).dot(o); if c < best: best = c; bank = q + a * 2.0; stop = q - a * minf(34.0, m * 0.5)      # rather on the other side than below the steps
			break
	if bank == Vector3.INF: return false
	to = stop; path.append(to)
	_start = p; boat = _boat(p, atan2(o.x, o.z)); main.vehicles.append(boat); _cargo(); stage = 1; hid = false; _asked = false; _near = 0.0; _cv = 0.0; _swam = 0.0
	T.job = {"k": "stowaway", "who": null, "title": "The river rider", "pay": FEE, "left": -1.0}; T._sign.hide(); main.missions._beam.hide(); main.missions._clear(); T._point(boat.global_position); T._say("Take the speed boat at the steps"); return true
func _boat(p: Vector3, yaw: float) -> Boat: var b := Boat.new(); b.kind = "boat"; b.spec = Vehicle.SPECS["boat"]; b.size = b.spec.size; b.transform = Transform3D(Basis(Vector3.UP, yaw), Vector3(p.x, Sea.height(p), p.z)); b.home = b.transform; b._model = Vehicle.model("boat", Color.WHITE); b.add_child(b._model); main.add_child(b); return b
func _cargo() -> void:
	var b := MeshBuilder.new(); b.box("cloth", Vector3(0, 0.34, 0), Vector3(1.0, 0.62, 1.3), Color(0.14, 0.26, 0.20), "fblrt"); b.box("cloth", Vector3(0.05, 0.68, 0.1), Vector3(0.7, 0.10, 0.9), Color(0.17, 0.30, 0.23), "fblrt"); _cover = MeshInstance3D.new(); _cover.mesh = b.commit(); _cover.position = Vector3(0, 0.35, -1.5); boat.add_child(_cover); _bub = Bubble.on(boat, 2.4)
func _show() -> void:
	guest = CharacterRig.make("man_tee", {"skin": Npc.SKINS[2], "top": Color(0.86, 0.62, 0.10), "bottom": Color(0.20, 0.24, 0.34)}); boat.add_child(guest); guest.position = Vector3(0, 0.30, -1.5); guest.sit = 1.0; guest.animate(0.2); _cover.scale = Vector3(1.1, 0.35, 1.1); _bub.put(TALK[0], 4.0); Sfx.play("step2", -4)
	main.street_life.asking.ask("Under the canvas", "\"Please! Hide me. Only to the other bank.\" Behind you a police boat turns its light on. Hide them?", func(yes: bool): _choose(yes))
func _choose(yes: bool) -> void:
	if stage != 2: return
	hid = yes; stage = 3; if yes: _police(); main.tasks._point(to); main.tasks._say("Full speed, down the river!"); _cover.scale = Vector3.ONE; guest.visible = false
	else: main.tasks._point(_start); main.tasks._say("Bring them back to the steps")
func _police() -> void:
	cop = Node3D.new(); cop.process_mode = Node.PROCESS_MODE_PAUSABLE; main.add_child(cop); cop.add_child(Vehicle.model("boat", Color.WHITE)); var f := boat.global_basis.z; var a := f.cross(Vector3.UP); var p := boat.global_position - f * 42.0; for d in [f * 45.0, -a * 40.0, a * 40.0, -f * 42.0]: if Sea.depth(boat.global_position + d) > 1.2: p = boat.global_position + d
	cop.global_position = Vector3(p.x, Sea.height(p), p.z); _crew.clear(); for i in 2: var g := CharacterRig.make("man_shirt", {"skin": Npc.SKINS[1 + i], "top": Color(0.52, 0.40, 0.22), "bottom": Color(0.48, 0.36, 0.20)}); cop.add_child(g); g.position = Vector3(-0.4 + i * 0.8, 0.42, 0.6 - i * 1.4); g.act = ["akimbo", "wave"][i]; _crew.append(g)
	var l := OmniLight3D.new(); l.light_color = Color(0.2, 0.4, 1.0); l.light_energy = 3.0; l.omni_range = 12.0; l.position.y = 2.2; l.name = "blue"; cop.add_child(l); var s := AudioStreamPlayer3D.new(); s.stream = Sfx.stream("siren"); s.unit_size = 12; s.max_distance = 160; s.volume_db = -8; cop.add_child(s); s.play()
func work(dt: float) -> void:
	var T: Tasks = main.tasks; var P: Player = main.player; if not is_instance_valid(boat): T._end(false, "The boat is gone."); return
	var bp := boat.global_position; var on_board: bool = P.vehicle == boat; _say -= dt; if guest and guest.visible: guest.animate(dt)
	match stage:
		1: if on_board: stage = 2; T._point(to); T._say("Down the river, to the marker"); _say = 3.0
		2:
			if not on_board: main.hud.say_prompt("Back into the boat"); return
			if not _asked and bp.distance_to(_start) > 70.0: _asked = true; _show(); _wait = 14.0
			elif _asked: _wait -= dt; if _wait < 0.0: _choose(true)      # no answer is an answer
		3:
			if hid: _chase(dt)
			if stage != 3: return
			if hid and bp.distance_to(to) < 26.0: stage = 4; T._point(bank); T._say("Over the edge! Swim to the bank"); _bub.put(TALK[3], 4.0); _swam = 0.0
			elif not hid and bp.distance_to(_start) < 16.0: T.job.pay = 300; wins += 1; T._end(true, "An aunt takes them by the ear. The box can wait.")
			elif not on_board and P.global_position.distance_to(bp) > 40.0: T._end(false, "Nobody at the wheel. The river took the box.")
		4:
			if hid and cop: _chase(dt)
			if stage != 4: return
			if not on_board and P._swim > 0.5: _swam += dt
			if on_board: main.hud.say_prompt("Get out, they stop every boat here")
			elif Sea.depth(P.global_position) < 0.35 and P.is_on_floor() and P.global_position.distance_to(bank) < 40.0: wins += 1; GameState.count("riverride"); main.tales.river.dirty = maxf(main.tales.river.dirty, 60.0) if _swam > 2.0 else main.tales.river.dirty; T._end(true, "Two wet people on a bank. One has a mango, and shares it. Now find clean water to wash.")
## The police boat comes on. Close beside you for some seconds, and the trip is over.
func _chase(dt: float) -> void:
	if cop == null: return
	var goal := boat.global_position; var d := (goal - cop.global_position) * Vector3(1, 0, 1); var L := d.length(); _cv = move_toward(_cv, clampf(L * 0.30, 2.0, 9.5) if stage == 3 else clampf(L * 0.25, 0.0, 6.0), dt * 2.0); var f := d.normalized(); var q := cop.global_position + f * _cv * dt; if Sea.depth(q) < 0.8: f = (f + Sea.out(q)).normalized(); q = cop.global_position + f * _cv * dt
	cop.global_position = Vector3(q.x, Sea.height(q), q.z); cop.rotation.y = lerp_angle(cop.rotation.y, atan2(f.x, f.z), 1.0 - exp(-2.0 * dt)); (cop.get_node("blue") as OmniLight3D).visible = fmod(Time.get_ticks_msec() * 0.001, 0.5) < 0.25; for g in _crew: g.animate(dt)
	_near = _near + dt if L < 7.0 and main.player.vehicle == boat and stage == 3 else maxf(0.0, _near - dt); if _near > 6.0: main.tasks._end(false, "\"Papers, box, and who is THAT?\" The river police has questions for hours."); return
	if stage == 3: main.hud.say_prompt("Police boat %d m behind" % roundi(L) if L > 7.0 else "They reach for your boat!")
	if _say < 0.0: _say = 6.0; _bub.put(TALK[1 + randi() % 2], 3.0)
func _process(_dt: float) -> void: if stage > 0 and not on(): _over()
func _over() -> void:
	stage = 0; if is_instance_valid(cop): cop.queue_free()
	cop = null; _crew.clear(); guest = null; var b := boat; boat = null; if not is_instance_valid(b) or main.player.vehicle == b: return
	main.vehicles.erase(b); b.queue_free()
