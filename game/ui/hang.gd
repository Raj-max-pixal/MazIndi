class_name Hang extends Control
## The boards of the menu: every entry is a wooden board tied under the one above with two ropes, leaves on the topmost one.
## They fill the height they get, so every entry is always seen in full. The mouse, the arrow keys and the gamepad choose the same board.
## Pictures: tools/build_menu_art.py (own work).
const TOP := 46.0          # room for the ropes and leaves above the first board
const ART := "res://assets/menu/%s.png"
var wide := 400.0
var tall := 60.0           # never higher than this, from board to board
var _rows: Array = []      # [[button, left 0..1, right 0..1], ...]
var _t := 0.0
var _kick := {}            # button -> seconds since it was chosen
var _pics := {}
var _leaf := TextureRect.new()
static func make(w := 400.0) -> Hang: var h := Hang.new(); h.wide = w; return h
func _init() -> void:
	size_flags_vertical = Control.SIZE_EXPAND_FILL; size_flags_horizontal = Control.SIZE_SHRINK_BEGIN; mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(_leaf); _leaf.mouse_filter = Control.MOUSE_FILTER_IGNORE; _leaf.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; _leaf.z_index = 1
func _ready() -> void:
	custom_minimum_size.x = wide; for n in ["board", "board_on", "board_exit", "rope"]: _pics[n] = load(ART % n)
	_leaf.texture = load(ART % "leaves"); resized.connect(_lay); _lay.call_deferred()
func board(t: String, f: Callable, red := false) -> Button: return row([[t, f]], red)[0]
## Several small boards beside one another under the same board.
func row(L: Array, red := false) -> Array:
	var r := []; var out := []; var all := 0.0; for q in L: all += 3.0 + str(q[0]).length()
	var x := 0.0; for q in L:
		var b := Style.button(q[0], 22, q[1]); var w := (3.0 + str(q[0]).length()) / all; b.alignment = HORIZONTAL_ALIGNMENT_CENTER; b.clip_text = true; b.set_meta("red", red); for s in ["normal", "hover", "focus", "pressed", "disabled", "hover_pressed"]: b.add_theme_stylebox_override(s, StyleBoxEmpty.new())
		b.add_theme_font_override("font", Style.font(true, 700)); b.add_theme_color_override("font_color", Color("fff0d2")); for s in ["font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]: b.add_theme_color_override(s, Style.CREAM if red else Color("43190a"))
		b.add_theme_constant_override("shadow_offset_x", 1); b.add_theme_constant_override("shadow_offset_y", 2); _letters(b, false); if not (q[1] as Callable).is_valid(): b.set_meta("word", 1); b.focus_mode = Control.FOCUS_NONE; b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.focus_entered.connect(_on.bind(b)); b.focus_exited.connect(_letters.bind(b, false)); b.mouse_entered.connect(func(): if not b.disabled and b.focus_mode != Control.FOCUS_NONE: b.grab_focus()); add_child(b); r.append([b, x, x + w]); out.append(b); x += w
	_rows.append(r); return out
func _letters(b: Button, on: bool) -> void: b.add_theme_color_override("font_shadow_color", Color(0.12, 0.04, 0.01, 0.85) if not on or b.get_meta("red") else Color(1, 0.95, 0.7, 0.55))
func _on(b: Button) -> void: _letters(b, true); _kick[b] = 0.0
func first() -> Button: return _rows[0][0][0] if _rows.size() > 0 else null
func pitch() -> float: return clampf((size.y - TOP - 8.0) / maxf(1, _rows.size()), 34.0, tall)
func _lay() -> void:
	var p := pitch(); var h := p - 9.0; var k := h / 96.0
	for i in _rows.size(): for q in _rows[i]:
		var b: Button = q[0]; var gap := 0.0 if _rows[i].size() == 1 else 3.0; b.add_theme_font_size_override("font_size", int(clampf(h * 0.60, 15, 28)) if _rows[i].size() == 1 else int(clampf(h * 0.52, 14, 23)))
		b.position = Vector2(q[1] * wide + (gap if q[1] > 0.0 else 0.0), TOP + i * p); b.size = Vector2((q[2] - q[1]) * wide - (gap if q[1] > 0.0 else 0.0) - (gap if q[2] < 0.99 else 0.0), h); b.pivot_offset = Vector2(b.size.x * 0.5, -p * 0.4)
	_leaf.size = Vector2(wide * 1.14, wide * 1.14 / 6.0); _leaf.position = Vector2(-wide * 0.07, TOP - _leaf.size.y * 0.52 - 26.0 * k)
func _process(dt: float) -> void:
	if not is_visible_in_tree(): return
	_t += dt; for i in _rows.size(): for q in _rows[i]:
		var b: Button = q[0]; var a := 0.0028 * sin(_t * 1.15 - i * 0.55); if _kick.has(b): _kick[b] += dt; a += 0.012 * exp(-_kick[b] * 3.0) * sin(_kick[b] * 11.0); if _kick[b] > 2.0: _kick.erase(b)
		b.rotation = a
	_leaf.rotation = 0.0016 * sin(_t * 0.9); queue_redraw()
func _rope(a: Vector2, b: Vector2) -> void:
	var d := b - a; var L := d.length(); if L < 1.0: return
	draw_set_transform(a, d.angle() - PI / 2); draw_texture_rect(_pics.rope, Rect2(-3.5, 0, 7, L), true); draw_set_transform(Vector2.ZERO)
func _draw() -> void:
	if _pics.is_empty(): return
	var p := pitch(); var k := (p - 9.0) / 96.0; var hole := 38.0 * k
	for i in _rows.size():      # ropes first: they come out behind the boards
		for q in _rows[i]:
			var b: Button = q[0]; var T := b.get_transform(); for x in [hole, b.size.x - hole]:
				var e: Vector2 = T * Vector2(x, 14.0 * k); if i == 0: _rope(Vector2(e.x, -6), e)
				else: _rope(Vector2(b.position.x + x, b.position.y - 9.0 - 14.0 * k), e)
	for i in _rows.size(): for q in _rows[i]:
		var b: Button = q[0]; var on := b.has_focus(); var t: Texture2D = _pics.board if not on else (_pics.board_exit if b.get_meta("red") else _pics.board_on); var m := Color(0.55, 0.52, 0.5) if b.disabled else (Color(0.62, 1.0, 0.72) if b.has_meta("now") and not on else Color.WHITE); var T := b.get_transform(); draw_set_transform_matrix(T * Transform2D(Vector2(-1, 0), Vector2(0, 1), Vector2(b.size.x, 0)) if i % 2 == 1 else T); var g := 8.0 * k; var W := b.size.x + g * 2; var H := b.size.y + g * 2; var c := minf(70.0 * k, W * 0.5)
		var y := 0.0 if b.is_pressed() else -1.0; draw_texture_rect_region(t, Rect2(-g, -g + y, c, H), Rect2(0, 0, 70, 112), m); draw_texture_rect_region(t, Rect2(c - g, -g + y, W - c * 2, H), Rect2(70, 0, 620, 112), m); draw_texture_rect_region(t, Rect2(W - c - g, -g + y, c, H), Rect2(690, 0, 70, 112), m)
	draw_set_transform_matrix(Transform2D())
