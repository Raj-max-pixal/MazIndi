class_name SurfTrip extends Node3D
## Out with the fishermen: push the long boat into the surf, meet every breaker with the bow, cast the net behind the last wave and bring the catch home.
## A wave taken from the side throws water into the boat; three such waves and it is full.
const OUT := 185.0
var main: Node
var boat: Boat
var stage := 0                      # 0 out through the surf, 1 stop and cast, 2 the net is out, 3 home
var full := 0.0                     # water in the boat, 1 = it sinks under you
var clean := 0
var kilos := 0.0
var trips := 0
var _goal := Vector3.INF
var _home := Vector3.INF
var _t := 0.0
var _was := 0.0
var _look := 1.0
var man: Interior.Person
var _net: MeshInstance3D
func arrive() -> void:
	for c in get_children(): c.queue_free()
	man = null; _net = null; _drop_boat(); stage = 0; _look = 1.0
func on() -> bool: return main.tasks.job.get("k", "") == "surfboat"
func _process(dt: float) -> void:
	if World.P == null or Sea.kind != 1: return
	if boat and not on(): _leave()
	_look -= dt; if _look > 0.0: return
	_look = 1.0; var B: Seaside = main.culture.beach; if not B.found(): return
	if man == null and B.s.global_position.distance_to(main.player.global_position) < 200.0: _stand(B)
func _stand(B: Seaside) -> void:
	for u in [-20.0, 24.0, -30.0, 34.0, -12.0]:
		var q := B.spot(u, 0.0); for i in 20: if World.P.height(q.x, q.z) + 0.15 < 0.55: q -= Sea.out(q)
		if Sea.out(q) == Vector3.ZERO or Sea.depth(q) > 0.0: continue
		q.y = World.ground(q + Vector3.UP); var o := Sea.out(q); man = Cast.person(self, main, "man_lungi", q, atan2(-o.x, -o.z), "akimbo", "Skipper", {"top": Color(0.85, 0.82, 0.70)}); var s := Fair.Spot.new(); s.label = "Go out fishing with them"; s.f = ask; add_child(s); s.global_position = q - o * 0.9; return
func ask() -> void:
	main.life.ask("Skipper", "\"The last wave is the biggest. Bow to the water, always. If you turn the side to it, we all swim. A third of the catch is yours.\"", [["I take the rudder", func(): main.life.close(); begin()], ["Not today", func(): main.life.close()]])
func begin() -> bool:
	var T: Tasks = main.tasks; if T.busy() or not man: return false
	if World.night > 0.6: GameState.toast.emit("Skipper", "Not in the dark. Come when the light is there."); return false
	var q := man.global_position; for i in 60: if Sea.depth(q) < 0.75: q += Sea.out(q)
	if Sea.depth(q) < 0.6: GameState.toast.emit("Skipper", "The water is too low now."); return false
	_home = q; _goal = q; for i in int(OUT / 5.0): _goal += Sea.out(_goal) * 5.0
	var f := Sea.out(q); q.y = Sea.height(q); boat = Boat.launch("boat", Transform3D(Basis(Vector3.UP, atan2(f.x, f.z)), q), Color(0.20, 0.55, 0.62)); boat.process_mode = Node.PROCESS_MODE_PAUSABLE; main.add_child(boat); main.vehicles.append(boat); boat.crew([[Vector3(-0.3, -0.25, 0.62), 0.0, 1.0], [Vector3(0.0, 0.22, 2.0), 0.0, 0.0]], hash(World.P.id) % 999)
	main.player.enter_vehicle(boat); T.job = {"k": "surfboat", "who": null, "title": "Through the surf", "pay": 0, "left": -1.0}; T._sign.hide(); main.missions._beam.hide(); main.missions._clear(); T._point(_goal); main.way = PackedVector3Array(); T._say("Out to sea. Meet every wave with the bow"); man.hide()
	stage = 0; full = 0.0; clean = 0; kilos = 0.0; _was = 0.0; _t = 0.0; Sfx.play("splash", -4); return true
## The heart of it: a crest goes under the boat, and the angle decides.
func crest(dot: float) -> void:
	boat._spray.restart(); Sfx.play("splash", -3, 0.8); main.cam._bs = minf(1.0, main.cam._bs + 0.3) if not Settings.v.calm else main.cam._bs
	if absf(dot) > 0.80:
		clean += 1; if clean in [1, 3]: GameState.toast.emit("Skipper", "\"Good! Straight into it!\"" if stage == 0 else "\"Let it carry us!\"")
	else:
		full += 0.36 if absf(dot) < 0.5 else 0.2; Sfx.play("splash", 0, 0.6); GameState.toast.emit("Water in the boat", "\"The bow! Turn the bow to the wave!\" %d%% full." % int(minf(full, 1.0) * 100))
func work(dt: float) -> void:
	var T: Tasks = main.tasks; if not is_instance_valid(boat): T._end(false, "The boat is gone."); return
	if main.player.vehicle != boat: T._end(false, "You left the boat. The others bring it home."); return
	var p := boat.global_position; var f := Sea.field(p); var o := Sea.out(p); var face := Vector3(sin(boat.rotation.y), 0, cos(boat.rotation.y)); var w := Sea.breaker(p, f); if w > 0.30 and _was <= 0.30: crest(face.dot(o))
	_was = w; full = maxf(0.0, full - dt * 0.008); boat._crew[1].act = "" if stage != 2 else "haul"      # one of them always bails
	if full >= 1.0: GameState.count("swamped"); var b := boat; T._end(false, "Full to the edge. You swim, the boat follows with the next waves."); b.speed = 0.0; return
	match stage:
		0:
			if T._gap(_goal) < 26.0: stage = 1; T._say("Stop the boat, they cast the net"); GameState.toast.emit("Behind the last wave", "Quiet water. Take the speed out.")
		1:
			_t = _t + dt if absf(boat.speed) < 1.6 else 0.0; if _t > 1.0: stage = 2; _t = 0.0; _cast(); T._say("The net is out. Keep the boat still")
		2:
			_t += dt * (1.0 if absf(boat.speed) < 2.5 else 0.2); if _net: _net.scale = Vector3.ONE * minf(1.0, _t / 1.5); _net.global_position.y = Sea.height(_net.global_position) + 0.06
			if _t > 14.0: stage = 3; kilos = snappedf(randf_range(9.0, 26.0), 0.5); if _net: _net.queue_free(); _net = null
			if stage == 3: Sfx.play("complete", -8); T._point(_home); T._say("Home through the surf, %.1f kg on board" % kilos); GameState.toast.emit("Silver and blue", "%.1f kg of sardines and mackerel. Now the waves come from behind: keep straight." % kilos)
		3:
			if T._gap(_home) < 11.0 or Sea.depth(p) < 0.7 and f.x < 30.0: var pay := int(kilos * 45.0 * (1.0 - full * 0.5) / 5.0) * 5; trips += 1; GameState.count("surfboat"); GameState.count("fish", 1); T.job.pay = pay; Goods.give("fishes"); T._end(true, "Many hands pull the boat up. A third of %.1f kg is yours, and one fish for the pan." % kilos)
func _cast() -> void:
	var q := boat.global_position + boat.global_basis.x.normalized() * 5.0; var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); for i in 24: for k in [0.0, float(i), float(i + 1)]: var c: bool = k == 0.0; st.set_normal(Vector3.UP); var a: float = k * TAU / 24.0; var v := Vector3.ZERO if c and i == 0 else Vector3(cos(a), 0, sin(a)) * 3.2; st.set_uv(Vector2(v.x, v.z) * 4.5); st.add_vertex(v)
	_net = MeshInstance3D.new(); _net.mesh = st.commit(); _net.material_override = ShoreNets._mesh_mat(); add_child(_net); _net.global_position = Vector3(q.x, Sea.height(q) + 0.06, q.z); _net.scale = Vector3.ONE * 0.05; Sfx.play("splash", -6)
func _leave() -> void:
	if main.player.vehicle == boat:
		if boat.global_position.distance_to(_home) < 22.0: main.player.leave_vehicle()
		elif full >= 1.0: main.player.leave_vehicle()
		else: return
	if boat.global_position.distance_to(main.player.global_position) > 60.0: _drop_boat()
	if is_instance_valid(man): man.show()
	if _net: _net.queue_free(); _net = null
func _drop_boat() -> void:
	if is_instance_valid(boat): main.vehicles.erase(boat); boat.queue_free()
	boat = null
