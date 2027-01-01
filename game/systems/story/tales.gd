class_name Tales extends Node3D
## Scenes and small stories that have rules of their own. Each lives in a file of this folder; missions reach them with a step of the type "scene".
## A scene answers three calls: begin(s), step(s, dt) -> 1 done, -1 once more, 0 still going, and stop().
var main: Node
var train := TrainRide.new()
var local := LocalTrain.new()         # Mumbai: beside the train on a bike
var tower := BoxTower.new()           # Varanasi: a cycle under too many boxes
var river := RiverSteps.new()         # the bathing steps at dawn
var fire := FishShed.new()            # the red-hot pan
var gate := PinkGate.new()            # Jaipur: the police elephant
var dunes := Dunes.new()              # camels and sand
var hero := HeroChoice.new()          # who you are, and how people look at you
var kings := KingsDream.new()         # sword and shield
var full := FullBike.new()            # five on one motorbike
var battle := DanceBattle.new()       # in the ring
var bus := BusChase.new()             # beside the leaving bus
var box := BoxRider.new()             # the yellow box: bike, train, sea
var red := RedChase.new()             # the red car and the jeeps
var days := DelhiDays.new()           # Delhi: bad food, a white car in the rain, a rented room, the night of lights
var clouds := CloudHall.new()         # the keeper of the book, above the clouds
var run := RiverRun.new()             # Varanasi: the scooter, two police bikes, the river
var surf := SeaFight.new()           # Chennai: a cart pushed into the waves
var blue := BlueMarket.new()         # Delhi: the auto, two police bikes, the market lane
var come := TrainCome.new()           # a journey ends in the open door of the train
var parts: Array = []
var _on: Object = null
func _ready() -> void:
	parts = [train, local, tower, river, fire, gate, dunes, hero, kings, full, battle, bus, box, red, days, clouds, run, surf, blue, come]
	for q in parts: q.main = main; add_child(q)
	train.process_priority = 5
func arrive() -> void: end_scene(); for q in parts: q.arrive()
func leave() -> void: if parts.size() > 0: end_scene(); if train.on(): train.let_go()
func tick() -> bool:
	for q in parts: if q.tick(): return true
	return false
## Named spots for the missions: "@train", "@river" ...
func place(n: String) -> Vector3:
	var o: Object = {"train": local, "tower": tower, "river": river, "fish": fire, "gate": gate, "camel": dunes, "kings": kings, "full": full, "battle": battle, "bus": bus, "box": box, "red": red, "delhi": days, "riverrun": run, "seafight": surf, "bluemarket": blue}.get(n.get_slice("#", 0)); var p: Vector3 = o.spot(n.get_slice("#", 1)) if o else Vector3.INF
	return p if p != Vector3.INF else World.P.roadside(main.spawn_point() + Vector3(30, 0, 20), 1.0)
func begin_scene(s: Dictionary) -> void: end_scene(); _on = {"train": local, "tower": tower, "river": river, "gate": gate, "camel": dunes, "kings": kings, "full": full, "battle": battle, "bus": bus, "box": box, "red": red, "delhi": days, "riverrun": run, "seafight": surf, "bluemarket": blue}.get(String(s.scene).get_slice("_", 0)); if _on: _on.begin(s)
func scene(s: Dictionary, dt: float) -> int: return _on.step(s, dt) if _on else 1
func end_scene() -> void: if _on: _on.stop(); _on = null

# --- tools for all of them -----------------------------------------------------------------------------------------
static func col(look: String, seed_: int, tint := {}) -> Dictionary:
	var t := {"skin": Npc.SKINS[posmod(seed_, 4)]}; for k in Npc.LOOKS[look]: t[k] = Npc.LOOKS[look][k][posmod(seed_ / 3, Npc.LOOKS[look][k].size())]
	t.merge(tint, true); return t
## A person who stands, works or dances at a place of n.
static func who(n: Node3D, player: Player, p: Vector3, yaw: float, look: String, act := "", tint := {}, sit := 0.0) -> Interior.Person:
	var w := Interior.Person.new(); w.rig = CharacterRig.make(look, col(look, absi(hash(p)), tint)); w.add_child(w.rig); w.player = player; w.act = act; w.yaw = yaw; w.rotation.y = yaw; w.sit = sit; w.position = p; n.add_child(w); return w
static func use(n: Node3D, p: Vector3, label: String, f: Callable) -> Fair.Spot: var s := Fair.Spot.new(); s.label = label; s.f = f; s.position = p; n.add_child(s); return s
static func mesh(n: Node3D, b: MeshBuilder, far := 260.0) -> MeshInstance3D: var m := MeshInstance3D.new(); m.mesh = b.commit(); m.visibility_range_end = far; n.add_child(m); return m
static func body(n: Node3D, layer := 17) -> StaticBody3D: var b := StaticBody3D.new(); b.collision_layer = layer; b.collision_mask = 0; n.add_child(b); return b
static func solid(b: StaticBody3D, c: Vector3, s: Vector3, r := Basis()) -> void: var q := CollisionShape3D.new(); var x := BoxShape3D.new(); x.size = s; q.shape = x; q.transform = Transform3D(r, c); b.add_child(q)
static func toast(a: String, b: String, bad := false) -> void: GameState.toast.emit(a, b); Sfx.play("fail" if bad else "objective", -6)
## One frame of smoke or steam.
static func smoke(n: Node3D, p: Vector3, c: Color, size: float, amount := 10, up := 1.1) -> CPUParticles3D:
	var s := CPUParticles3D.new(); s.amount = amount; s.lifetime = 2.6; s.position = p; s.direction = Vector3.UP; s.spread = 12.0; s.gravity = Vector3(0.12, 0.25, 0); s.initial_velocity_min = up * 0.7; s.initial_velocity_max = up; s.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE; s.emission_sphere_radius = size * 0.4; s.scale_amount_min = 0.6; s.scale_amount_max = 1.3
	var cv := Curve.new(); cv.add_point(Vector2(0, 0.35)); cv.add_point(Vector2(1, 1.0)); s.scale_amount_curve = cv; var gr := Gradient.new(); gr.set_color(0, Color(c, 0.0)); gr.add_point(0.15, c); gr.set_color(gr.get_point_count() - 1, Color(c, 0.0)); s.color_ramp = gr
	var q := QuadMesh.new(); q.size = Vector2.ONE * size; var m := StandardMaterial3D.new(); m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.vertex_color_use_as_albedo = true; m.albedo_texture = puff(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.cull_mode = BaseMaterial3D.CULL_DISABLED; q.material = m; s.mesh = q; s.visibility_range_end = 90; s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.add_child(s); return s
static var _puff: Texture2D
static func puff() -> Texture2D:
	if _puff == null:
		var g := GradientTexture2D.new(); var r := Gradient.new(); r.set_color(0, Color(1, 1, 1, 1)); r.set_color(1, Color(1, 1, 1, 0)); r.add_point(0.45, Color(1, 1, 1, 0.55)); g.gradient = r; g.fill = GradientTexture2D.FILL_RADIAL; g.fill_from = Vector2(0.5, 0.5); g.fill_to = Vector2(0.5, 0.0); g.width = 64; g.height = 64; _puff = g
	return _puff
