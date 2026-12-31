class_name Impact extends Node
## A blow that lands is felt: the picture stands still for a few hundredths of a second and the camera gives way in the direction of the blow.
## Quiet camera in the settings switches both off.
var main: Node
var off := Vector3.ZERO             # where the camera is pushed to, in metres
var stops := 0
var _v := Vector3.ZERO
var _left := 0.0
var live := DisplayServer.get_name() != "headless"
var _last := 0
func _ready() -> void: process_priority = 30; process_mode = PROCESS_MODE_ALWAYS
## k: 0.3 a light blow, 1 a hard one, 2 a crash.
func hit(way: Vector3, k: float) -> void:
	if Settings.v.calm or main.state != main.PLAY: return
	_v += way.limit_length(1.0) * 1.6 * minf(k, 2.0) + Vector3.DOWN * 0.5 * minf(k, 2.0); var now := Time.get_ticks_msec(); if k < 0.7 or not live or Engine.time_scale != 1.0 or now - _last < 350: return
	_last = now; stops += 1; _left = 0.035 + 0.025 * minf(k, 2.0); Engine.time_scale = 0.06
func _process(dt: float) -> void:
	var real := dt / maxf(Engine.time_scale, 0.05); if _left > 0.0:
		_left -= real; if _left <= 0.0 and is_equal_approx(Engine.time_scale, 0.06): Engine.time_scale = 1.0
	if off == Vector3.ZERO and _v == Vector3.ZERO: return
	real = minf(real, 0.05); _v += (-off * 260.0 - _v * 22.0) * real; off = (off + _v * real).limit_length(0.30); if off.length() < 0.001 and _v.length() < 0.01: off = Vector3.ZERO; _v = Vector3.ZERO
func _exit_tree() -> void: if _left > 0.0: Engine.time_scale = 1.0
