class_name Asking extends CanvasLayer
## A message on the phone that wants a yes or a no. A small card at the side of the screen: Enter says yes, Backspace says no, and Messages on the phone has both as buttons.
var main: Node
var from := ""
var text := ""
var left := 0.0
var _f := Callable()
var _card := PanelContainer.new()
var _who := Style.label("", 15, Style.MARI, false, 700)
var _what := Style.label("", 17, Style.CREAM)
var _slide := 0.0
func _ready() -> void:
	layer = 4; process_mode = Node.PROCESS_MODE_PAUSABLE; add_child(_card); _card.anchor_left = 1; _card.anchor_right = 1; _card.anchor_top = 1; _card.anchor_bottom = 1; _card.grow_vertical = Control.GROW_DIRECTION_BEGIN; _card.add_theme_stylebox_override("panel", Style.box(Color(Style.INK, 0.90), 14, 16))
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 6); _card.add_child(v); v.add_child(_who); v.add_child(_what); _what.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; _what.custom_minimum_size.x = 300
	var r := HBoxContainer.new(); v.add_child(r); r.add_theme_constant_override("separation", 10)
	for q in [["Yes   (Enter)", true], ["No   (Backspace)", false]]: var b := Style.button(q[0], 15, say.bind(q[1])); b.focus_mode = Control.FOCUS_NONE; b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; r.add_child(b)
	_card.hide()
func up() -> bool: return _f.is_valid()
## f gets true for yes, false for no and for no answer at all.
func ask(who: String, words: String, f: Callable, secs := 40.0) -> void:
	from = who; text = words; left = secs; _f = f; _who.text = "Message from " + who; _what.text = words; Phone.msg(who, words); Sfx.play("coin", -10, 1.6)
func say(yes: bool) -> void:
	if not up(): return
	var f := _f; _f = Callable(); Sfx.play("click", -8, 1.2 if yes else 0.8); f.call(yes)
func drop() -> void: _f = Callable(); _slide = 0.0; _card.hide()
func _process(dt: float) -> void:
	_slide = move_toward(_slide, 1.0 if up() and not main.phone.on else 0.0, dt * 4.0); _card.visible = _slide > 0.0; var k := 1.0 - pow(1.0 - _slide, 3.0); _card.offset_left = -362; _card.offset_right = -22; _card.offset_bottom = -30 + 260 * (1.0 - k); _card.offset_top = _card.offset_bottom - 10
	if not up(): return
	left -= dt; if left <= 0.0: say(false); return
	if main.state != main.PLAY or main.phone.on or main.life.asking() or main.missions.talking() or main.typing.on: return
	if Input.is_action_just_pressed("answer"): say(true)
	elif Input.is_action_just_pressed("hangup"): say(false)
