class_name SkyLife extends Node3D
## Now and then a small dark helicopter crosses the sky on its own business. It is only a sight: nobody can shoot it, it lands nowhere.
const HIGH := 95.0
var main: Node
var wait := 70.0
var heli: Node3D
var _way := Vector3.ZERO
var _left := 0.0
var _r: Node3D
var _tail: Node3D
func _process(dt: float) -> void:
	if main.state != main.PLAY: return
	if heli == null:
		wait -= dt; if wait <= 0 and not main.life.room and main.player.global_position.y < 1500: fly()
		return
	_left -= dt; heli.global_position += _way * dt; heli.visible = not main.life.room
	if _r: _r.rotate_y(dt * 34)
	if _tail: _tail.rotate_x(dt * 40)
	if _left <= 0: stop()
func fly() -> void:
	heli = Vehicle.model("heli", Color(0.05, 0.055, 0.065), false); add_child(heli); heli.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; _r = heli.find_child("rotor", true, false); _tail = heli.find_child("tailrotor", true, false)
	var a := randf() * TAU; var d := Vector3(sin(a), 0, cos(a)); var s := d.cross(Vector3.UP) * randf_range(-120, 120); var p: Vector3 = main.player.global_position; heli.global_position = Vector3(p.x, World.ground(p) + HIGH, p.z) - d * 620.0 + s; heli.basis = Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, 0.10); _way = d * 34.0; _left = 1240.0 / 34.0
	var snd := AudioStreamPlayer3D.new(); snd.name = "sound"; snd.unit_size = 26; snd.max_distance = 420; snd.volume_db = -8; heli.add_child(snd); snd.stream = Sfx.stream("heli"); snd.play()
func stop() -> void:
	if heli: heli.queue_free()
	heli = null; wait = randf_range(150, 320)
