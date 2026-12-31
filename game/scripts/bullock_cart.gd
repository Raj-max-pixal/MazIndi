class_name BullockCart extends Horse
## A cart with two bullocks before it. They walk, and trot when you hold run; bells on their necks, painted horns, sacks and straw behind.
const DECK := 0.92
var pair: Array[Animal] = []
var _w: Array[Node3D] = []
var _sound := AudioStreamPlayer3D.new()
var _step := 0.0
static func yoke(xf: Transform3D) -> BullockCart:
	var v := BullockCart.new(); v.kind = "bullock"; v.spec = SPECS.bullock.duplicate(); v.size = v.spec.size; v.transform = xf; v.home = xf; v.stable = xf.origin; v._model = Node3D.new(); v.add_child(v._model)
	for s in [-1.0, 1.0]:
		var a := Animal.make("cow", int(s) + 1 if s < 0 else 1); a.position = Vector3(s * 0.52, 0, 1.75); v._model.add_child(a); v.pair.append(a)
	v.rig = v.pair[0]; var o := Vector3(0, 0, -1.05); var W := Color(0.44, 0.30, 0.18); var b := MeshBuilder.new(); b.box("wood", o + Vector3(0, DECK, 0), Vector3(1.36, 0.08, 2.5), W, "fblrtd")
	for s in [-1.0, 1.0]:
		b.box("wood", o + Vector3(s * 0.66, 1.22, -0.2), Vector3(0.05, 0.06, 2.1), W.darkened(0.2), "fblrtd"); for k in 6: b.box("wood", o + Vector3(s * 0.66, 1.08, -1.2 + k * 0.40), Vector3(0.05, 0.24, 0.05), W, "fblr")
		b.box("wood", o + Vector3(s * 0.20, DECK, 2.3), Vector3(0.08, 0.08, 2.5), W.darkened(0.1), "fblrtd")
	b.box("wood", o + Vector3(0, 1.30, 3.38), Vector3(1.75, 0.10, 0.10), W.darkened(0.15), "fblrtd"); b.box("wood", o + Vector3(0, 1.12, 3.38), Vector3(0.10, 0.36, 0.08), W, "fblr"); b.box("cloth", o + Vector3(0, DECK + 0.10, -0.55), Vector3(1.2, 0.14, 1.3), Color(0.78, 0.66, 0.34), "fblrt")
	for k in 3: Shops.sack(b, o + Vector3(-0.38 + k * 0.38, DECK + 0.04, -0.85), 0.19, 0.50, ["rice", "dal", "dchilli"][k], k)
	for s in [-1.0, 1.0]: b.lathe("gold", o + Vector3(s * 0.52, 0.98, 3.62), [Vector2(0.0, 0.10), Vector2(0.03, 0.09), Vector2(0.05, 0.0), Vector2(0.0, 0.0)], 8, Color(0.85, 0.62, 0.22)); b.box("cloth", o + Vector3(s * 0.52, 1.46, 2.9), Vector3(0.44, 0.02, 0.55), [Color(0.78, 0.12, 0.16), Color(0.92, 0.62, 0.10)][int(s > 0)], "fblrt")
	var m := MeshInstance3D.new(); m.mesh = b.commit(); v._model.add_child(m)
	for s in [-1.0, 1.0]:
		var n := Node3D.new(); n.position = o + Vector3(s * 0.80, 0.72, -0.1); var q := MeshBuilder.new(); q.xf = Transform3D(Basis(Vector3.FORWARD, PI / 2 * s), Vector3.ZERO); q.lathe("wood", Vector3.ZERO, [Vector2(0.60, -0.04), Vector2(0.72, -0.04), Vector2(0.72, 0.04), Vector2(0.60, 0.04), Vector2(0.60, -0.04)], 24, Color(0.50, 0.16, 0.10)); q.lathe("wood", Vector3.ZERO, [Vector2(0, -0.12), Vector2(0.10, -0.12), Vector2(0.10, 0.14), Vector2(0, 0.14)], 10, W.darkened(0.3))
		for k in 10: q.xf = Transform3D(Basis(Vector3.FORWARD, PI / 2 * s) * Basis(Vector3.UP, TAU * k / 10), Vector3.ZERO); q.box("wood", Vector3(0, 0, 0.36), Vector3(0.05, 0.05, 0.54), Color(0.86, 0.66, 0.20), "fblrtd")
		var mi := MeshInstance3D.new(); mi.mesh = q.commit(); n.add_child(mi); v._model.add_child(n); v._w.append(n)
	var r := MeshBuilder.new(); for q in [-1.0, 1.0]: Horse._strap(r, Vector3(q * 0.12, 1.45, -0.25), Vector3(q * 0.50, 1.42, 2.55))
	var mr := MeshInstance3D.new(); mr.mesh = r.commit(); v._model.add_child(mr); v.reins = mr; return v
func _ready() -> void: super(); add_child(_sound); _sound.unit_size = 4.0; _sound.max_distance = 45.0; _sound.volume_db = -14.0
func _crash(_f: Vector3) -> void: speed = 0.0; if _said <= 0: _said = 4.0; Sfx.at("moo", global_position, -4, 0.8); GameState.toast.emit("The bullocks stop", "They are patient. Not stupid.")
func _physics_process(dt: float) -> void:
	super(dt); if driver: spec.top = minf(spec.top, 5.2 if speed > TROT * 0.5 and GameInput.held("sprint") else 2.4); speed = minf(speed, move_toward(speed, spec.top, 4.0 * dt))
	bob *= 0.3; pair[1].speed = speed; pair[1].act = rig.act; pair[1].turn = rig.turn; pair[1].animate(dt); for n in _w: n.rotate_x(speed * dt / 0.72)
	_step += absf(speed) * dt; if _step > 0.9: _step = 0.0; _sound.stream = Sfx.stream("bell"); _sound.pitch_scale = randf_range(2.2, 2.8); _sound.play()
