class_name RideApp extends CanvasLayer
## The telephone in its holder beside the handlebar while you drive passengers: who calls, where they stand, where they want to go,
## the meter that runs, and what the day has brought. VAANGA is an invented company.
const Y := Color(1.0, 0.80, 0.08)
const INK := Color(0.09, 0.09, 0.10)
const W := 236.0
const H := 262.0
var main: Node
var box := Control.new()
var est := 0                        # what this ride will bring, about
var way := 0.0
var _of := {}                       # the job the numbers belong to
var _done := 0.0
var _got := 0
var _t := 0.0
var _slide := 0.0
var _down := false
static func book() -> Dictionary:
	var b: Dictionary = GameState.more.get_or_add("rideapp", {"day": -1, "sum": 0, "n": 0}); if int(b.day) != GameState.day: b.day = GameState.day; b.sum = 0; b.n = 0
	return b
func _ready() -> void:
	layer = 4; box.size = Vector2(W, H); box.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(box); box.draw.connect(_draw_app); hide()
func job() -> Dictionary: var j: Dictionary = main.tasks.job; return j if j.get("k", "") == "fare" else {}
func wants() -> bool: return main.state == main.PLAY and main.tasks.duty and main.player.vehicle != null and main.life.room == null and main.hud.visible
func _process(dt: float) -> void:
	if main.state != main.PLAY: hide(); return
	_slide = move_toward(_slide, 1.0 if wants() else 0.0, dt * 4.0); visible = _slide > 0.01; if not visible: _of = {}; main.nav.lower(240.0); return
	_t += dt; _done = maxf(0.0, _done - dt); var j := job()
	if not j.is_empty() and not is_same(j, _of): _of = j; _new(j)
	elif j.is_empty() and not _of.is_empty(): _over(_of); _of = {}
	var no := Input.is_physical_key_pressed(KEY_BACKSPACE); if no and not _down and j.get("wait", false): decline()
	_down = no; var v := get_viewport().get_visible_rect().size; box.position = Vector2(lerpf(-W - 20.0, 18.0, smoothstep(0.0, 1.0, _slide)), minf(238.0, v.y - H - 100.0)); if Engine.get_process_frames() % 6 == 0: box.queue_redraw()
	main.nav.lower(box.position.y + H + 36.0 if _slide > 0.3 else 240.0)
func _new(j: Dictionary) -> void:
	var to := Life.front(j.f, 1.0); var r := World.P.route(j.get("home", main.player.global_position), to); way = 0.0; for i in range(1, r.size()): way += r[i].distance_to(r[i - 1])
	if r.size() < 2: way = to.distance_to(j.get("home", main.player.global_position)) * 1.3
	est = maxi(25, int((35 + way * 0.11) * 1.25)); Sfx.play("phone", -8, 1.3)
## This one not: the next call comes soon.
func decline() -> void: main.tasks._end(false, "You let somebody else take this ride."); main.tasks._next = 3.0; _of = {}
func _over(j: Dictionary) -> void:
	if int(j.pay) <= 0 or not j.has("full"): return
	var b := book(); b.sum = int(b.sum) + int(j.pay); b.n = int(b.n) + 1; _got = int(j.pay); _done = 6.0
## The meter: starts with the first kilometre paid and runs with the way that is behind you.
func meter(j: Dictionary) -> int: var left: float = Vector2(main.player.global_position.x - j.to.x, main.player.global_position.z - j.to.z).length(); return 35 + int(maxf(0.0, float(j.get("d", 0.0)) - left * 1.15) * 0.11)
static func far(m: float) -> String: return "%d m" % (int(m / 10.0) * 10) if m < 950.0 else "%.1f km" % (m / 1000.0)
func _text(t: String, x: float, y: float, s: int, c: Color, bold := false, w := -1.0) -> void:
	var f := Style.font(false, 800 if bold else 600); while w > 0.0 and t.length() > 4 and f.get_string_size(t, 0, -1, s).x > w: t = t.substr(0, t.length() - 2).strip_edges() + "."
	box.draw_string(f, Vector2(x, y), t, 0, -1, s, c)
func _draw_app() -> void:
	var j := job(); var P: Vector3 = main.player.global_position; var g := Color(0.42, 0.42, 0.45)
	var kn := "[%s]  close, no more passengers" % GameInput.key_name(GameInput.key_of("duty")); box.draw_style_box(Style.box(Color(Style.INK, 0.85), 8), Rect2(0, H + 4, W, 24)); _text(kn, 12, H + 21, 13, Style.CREAM)
	box.draw_style_box(Style.box(Color(0.03, 0.03, 0.04, 0.96), 20), Rect2(0, 0, W, H)); box.draw_style_box(Style.box(Color(0.98, 0.98, 0.97), 13), Rect2(7, 7, W - 14, H - 14)); box.draw_style_box(Style.box(Y, 13), Rect2(7, 7, W - 14, 44)); box.draw_rect(Rect2(7, 36, W - 14, 18), Y)
	_text("VAANGA", 18, 38, 21, INK, true); var b := book(); var s := "₹%d" % int(b.sum); var f := Style.font(false, 800); _text(s, W - 18 - f.get_string_size(s, 0, -1, 19).x, 32, 19, INK, true); var n := "%d rides today" % int(b.n); _text(n, W - 18 - Style.font(false, 600).get_string_size(n, 0, -1, 11).x, 47, 11, INK)
	if _done > 0.0 and (j.is_empty() or j.get("wait", false)):
		box.draw_circle(Vector2(W / 2, 112), 32, Color(0.13, 0.62, 0.30)); box.draw_polyline(PackedVector2Array([Vector2(W / 2 - 14, 112), Vector2(W / 2 - 4, 123), Vector2(W / 2 + 15, 101)]), Color.WHITE, 6.0, true); var q := "₹%d" % _got; _text(q, W / 2 - f.get_string_size(q, 0, -1, 38).x / 2, 190, 38, INK, true); _text("paid by the passenger", 50, 214, 13, g); return
	if j.is_empty():
		var c := Vector2(W / 2, 130); for i in 3: var k := fposmod(_t * 0.45 + i / 3.0, 1.0); box.draw_arc(c, 12 + 46 * k, 0, TAU, 40, Color(Y, 1.0 - k), 4.0, true)
		box.draw_circle(c, 11, INK); _text("Looking for a passenger", 32, 212, 15, INK, true); _text("Drive on. Somebody will call.", 32, 232, 12, g); return
	var who: String = j.who.name; var wait: bool = j.get("wait", false); box.draw_circle(Vector2(34, 82), 16, Color(0.90, 0.90, 0.88)); box.draw_circle(Vector2(34, 77), 6, g); box.draw_arc(Vector2(34, 94), 9, PI, TAU, 16, g, 5.0, true); _text(who, 60, 80, 16, INK, true, W - 76); _text("is waiting for you" if wait else "sits behind you", 60, 97, 12, g)
	var at := Vector2(26, 124); box.draw_line(at + Vector2(0, 6), at + Vector2(0, 38), Color(0.75, 0.75, 0.75), 2.0); box.draw_circle(at, 6, Color(0.13, 0.62, 0.30)); box.draw_rect(Rect2(at.x - 6, at.y + 38, 12, 12), Color(0.82, 0.16, 0.12))
	_text("Pick up · " + far(P.distance_to(j.to)) if wait else "Picked up", 42, 129, 13, INK, wait); _text(Life.title(j.f), 42, 167, 14, INK, not wait, W - 60); _text(far(way) + " to drive" if wait else far(P.distance_to(j.to)) + " to go", 42, 183, 11, g)
	if wait:
		box.draw_style_box(Style.box(Y, 9), Rect2(16, 196, W - 32, 34)); var q := "about ₹%d" % est; _text(q, W / 2 - f.get_string_size(q, 0, -1, 19).x / 2, 220, 19, INK, true); _text("[Backspace]  not this one", 50, 246, 12, g); return
	box.draw_style_box(Style.box(INK, 9), Rect2(16, 196, W - 32, 34)); _text("METER", 26, 217, 11, Y); var m := "₹%d" % meter(j); _text(m, W - 28 - f.get_string_size(m, 0, -1, 21).x, 221, 21, Color(1.0, 0.30, 0.16), true)
	var u: float = clampf(float(j.left) / maxf(1.0, float(j.get("full", 1.0))), 0.0, 1.0); box.draw_rect(Rect2(18, 238, W - 36, 5), Color(0.86, 0.86, 0.85)); box.draw_rect(Rect2(18, 238, (W - 36) * u, 5), Color(0.13, 0.62, 0.30) if u > 0.35 else Color(0.85, 0.30, 0.10)); var k := int(j.get("bumps", 0)); _text("" if k == 0 else "%d bump%s" % [k, "" if k == 1 else "s"], 74, 217, 12, Color.WHITE)
