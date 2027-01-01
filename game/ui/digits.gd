class_name Digits extends Control
## Money, bank, day and time as lit segments on dark glass, top right. New money counts up, lost money counts down, and the change stands beside it for a moment.
const GREEN := Color("3dffa2")
const AMBER := Color("ffb52e")
const RED := Color("ff4d4d")
static var _f: Font
var shown := -1.0
var _was := 0
var _gain := 0
var _t := 0.0
static func font() -> Font:
	if _f == null: _f = load("res://assets/fonts/Digits.ttf")
	return _f
func _init() -> void: mouse_filter = Control.MOUSE_FILTER_IGNORE; custom_minimum_size = Vector2(286, 62)
func _process(dt: float) -> void:
	if shown < 0.0: shown = GameState.coins; _was = GameState.coins
	if GameState.coins != _was: _gain = GameState.coins - _was if _t <= 0.0 else _gain + GameState.coins - _was; _was = GameState.coins; _t = 2.6
	_t = maxf(0.0, _t - dt); shown = move_toward(shown, _was, maxf(40.0, absf(_was - shown) * 5.0) * dt); if Engine.get_process_frames() % 3 == 0 or _t > 0.0: queue_redraw()
func lit(p: Vector2, t: String, n: int, size: int, c: Color) -> void:      # right edge at p; the unlit segments stay faintly visible
	var f := font(); var w := f.get_string_size("8".repeat(n), HORIZONTAL_ALIGNMENT_LEFT, -1, size).x; draw_string(f, p - Vector2(w, 0), "8".repeat(n), HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(c, 0.09)); var tw := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	draw_string_outline(f, p - Vector2(tw, 0), t, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 7, Color(c, 0.13)); draw_string(f, p - Vector2(tw, 0), t, HORIZONTAL_ALIGNMENT_LEFT, -1, size, c)
func _draw() -> void:
	var b := Style.box(Color(0.02, 0.035, 0.045, 0.80), 9, 0, Color(GREEN, 0.45), 1); draw_style_box(b, Rect2(Vector2.ZERO, size)); var g := Style.font(true, 800); var s := Style.font(false, 700); var c := GREEN if _t <= 0.0 or _gain >= 0 else RED; var n := maxi(6, str(roundi(shown)).length())
	lit(Vector2(size.x - 12, 33), str(maxi(0, roundi(shown))), n, 23, c); var w := font().get_string_size("8".repeat(n), HORIZONTAL_ALIGNMENT_LEFT, -1, 23).x; draw_string(g, Vector2(size.x - 32 - w, 34), "₹", HORIZONTAL_ALIGNMENT_LEFT, -1, 27, c)
	if _t > 0.0: draw_string(g, Vector2(12, 32), "%s%d" % ["+" if _gain >= 0 else "-", absi(_gain)], HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color(GREEN if _gain >= 0 else RED, minf(1.0, _t)))
	elif GameState.bank.open: draw_string(s, Vector2(12, 21), "BANK", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(AMBER, 0.8)); draw_string(font(), Vector2(12, 36), str(int(GameState.bank.balance)), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, AMBER)
	var h := int(GameState.hour); var m := int(fmod(GameState.hour, 1.0) * 60); lit(Vector2(size.x - 12, 54), "%02d:%02d" % [h, m], 0, 13, AMBER); draw_string(s, Vector2(12, 54), "DAY", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(AMBER, 0.8)); draw_string(font(), Vector2(42, 54), str(GameState.day + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, AMBER)
