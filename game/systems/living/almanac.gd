class_name Almanac extends RefCounted
## The calendar in the phone: four weeks on one page, with festivals, birthdays, payments and days without town water, and what happens on each.
## Festivals come every third day in the game; "The real year" says when they are in India.
const WEEK := ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]
const MONTH := 28
const WHAT := {
	"Pongal": "New rice boils over in a clay pot, sugar cane at the doors, kolam on the street, the bulls are painted. Fireworks after dark.", "Holi": "Colour powder in the street: go in, and nobody comes out white.",
	"Temple car festival": "The tall car rolls through the streets in the evening. There is room for your hands on the rope.", "Onam": "Flower carpets, snake boats, and rice with twenty-six dishes on a leaf.",
	"Independence Day": "The march with the flag between eight and six. Sweets for everybody.", "Republic Day": "The big parade, and the flag at every school.", "Diwali": "Lamps at every door, new clothes, rockets till late.",
	"Eid": "Prayer in the morning, biriyani and sweet vermicelli with the neighbours.", "Christmas": "Paper stars over the street, a crib, cake, and Santa with a present for you.", "New Year": "At midnight the whole sky. In the morning new kolams."}
const COL := {"Pongal": Color(0.93, 0.62, 0.10), "Holi": Color(0.90, 0.22, 0.58), "Temple car festival": Color(0.80, 0.22, 0.10), "Onam": Color(0.93, 0.78, 0.16), "Independence Day": Color(0.12, 0.55, 0.24), "Republic Day": Color(0.95, 0.48, 0.10), "Diwali": Color(0.72, 0.30, 0.82), "Eid": Color(0.06, 0.50, 0.40), "Christmas": Color(0.80, 0.10, 0.12), "New Year": Color(0.22, 0.42, 0.85)}
const YEAR := [["January", "1 New Year. About 14 to 17 Pongal in Tamil Nadu, Makar Sankranti elsewhere. 26 Republic Day"], ["February, March", "The night of Shiva (Maha Shivaratri). Holi at the full moon of March"], ["April", "About 14 the Tamil New Year, Vishu in Kerala, Baisakhi in Punjab"], ["April, May", "Chithirai festival and the great temple car in Madurai"], ["August", "15 Independence Day"], ["August, September", "Onam in Kerala. Ganesh Chaturthi"], ["September, October", "Navaratri and Durga Puja, ten days with dolls on steps"], ["October, November", "Diwali, on the new moon"], ["November, December", "Karthigai Deepam, lamps in every house"], ["December", "25 Christmas"], ["Moves each year", "Eid al-Fitr and Eid al-Adha follow the moon and come about eleven days earlier every year"]]
static var pick := -1
static var real := false
## Everything known about a day: [colour, title, text]
static func of(day: int) -> Array:
	var o := []; var f := Fair.festival(day); if f != "": o.append([COL[f], f, WHAT[f]])
	for n in ["you"] + Kin.PALS.map(func(q): return q[0]) + ([Kin.mate().n] if Kin.mate().size() > 0 else []): if Kin.birthday(n) == day % MONTH: o.append([Color(0.95, 0.45, 0.62), "Your birthday" if n == "you" else "Birthday: " + n, "A cake, balloons and a few friends at home." if n == "you" else "Bring something. A cake is never wrong."])
	for q in Credit.book(): if int(q.left) > 0 and (day - int(q.due)) >= 0 and (day - int(q.due)) % Credit.MONTH == 0 and (day - int(q.due)) / Credit.MONTH < int(q.left): o.append([Style.VERM, "Pay ₹%d" % int(q.each), "Monthly payment for: %s." % q.n])
	if Kin.book().has("wedding") and int(Kin.book().wedding.day) == day: o.append([Color(0.95, 0.75, 0.25), "Your wedding", "At ten in the morning. Do not be late."])
	var mw := DayNight.moon_word(day); if mw != "": o.append([Color(0.86, 0.85, 0.74), mw, "The whole street is silver tonight. Walk without a torch." if mw == "Full moon" else ("The darkest night of the month, and the most stars." if mw == "New moon" else "Look up after two at night.")])
	if House.dry_day(day): o.append([Color(0.35, 0.60, 0.85), "No town water", "Fill the drum the evening before."])
	return o
static func when(day: int) -> String: var d := day - GameState.day; return "today" if d == 0 else ("tomorrow" if d == 1 else ("%d days ago" % -d if d < 0 else "in %d days" % d))
static func app(F: Phone) -> void:
	var v := F._title("Calendar", "Today: day %d, %s, %s." % [GameState.day + 1, WEEK[GameState.day % 7], Brain.clock_word(floorf(GameState.hour))])
	var h := HBoxContainer.new(); v.add_child(h)
	for i in 2:
		var b := Style.button(["These weeks", "The real year"][i], 14, _tab.bind(F, i == 1)); b.custom_minimum_size.x = 132; if (i == 1) == real: b.modulate = Style.MARI
		h.add_child(b)
	if real:
		for q in YEAR: var p := F._card_(v); p.add_child(Style.label(q[0], 17, Style.MARI, false, 700)); F._text(p, q[1], 14)
		return
	var from := GameState.day - GameState.day % 7; if pick < from or pick >= from + MONTH: pick = GameState.day
	var g := GridContainer.new(); g.columns = 7; g.add_theme_constant_override("h_separation", 3); g.add_theme_constant_override("v_separation", 3); v.add_child(g)
	for w in WEEK: var l := Style.label(w, 13, Style.DIM); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.custom_minimum_size = Vector2(36, 18); g.add_child(l)
	for i in MONTH: g.add_child(_cell(F, from + i))
	var L := of(pick); var p := F._card_(v); p.add_child(Style.label("Day %d, %s" % [pick + 1, when(pick)], 17, Style.MARI, false, 700)); if L.is_empty(): F._text(p, "Nothing special. A good day for a walk.", 14)
	for q in L: p.add_child(Style.label(q[1], 16, (q[0] as Color).lightened(0.25), false, 700)); F._text(p, q[2], 14)
	F._text(v, "Next festivals", 16, Style.MARI); var n := 0; for d in range(GameState.day, GameState.day + 31): var f := Fair.festival(d); if f != "" and n < 10: n += 1; F._btn(v, f, _choose.bind(F, d), "Day %d, %s, %s" % [d + 1, WEEK[d % 7], when(d)])
static func _tab(F: Phone, r: bool) -> void: real = r; F.show_app("cal")
static func _choose(F: Phone, d: int) -> void: pick = d; F.show_app("cal")
static func _cell(F: Phone, d: int) -> Control:
	var c := Button.new(); c.custom_minimum_size = Vector2(36, 42); c.flat = true; c.focus_mode = Control.FOCUS_NONE; c.tooltip_text = ", ".join(PackedStringArray(of(d).map(func(q): return q[1]))); c.pressed.connect(_choose.bind(F, d)); var L := of(d)
	c.draw.connect(func():
		var S := c.size; var past := d < GameState.day; c.draw_style_box(Style.box((L[0][0] as Color).darkened(0.25 if not past else 0.6) if L.size() > 0 and Fair.festival(d) != "" else Color(Style.CREAM, 0.10 if not past else 0.04), 6, 0), Rect2(Vector2.ZERO, S))
		if d == GameState.day: c.draw_rect(Rect2(Vector2.ONE, S - Vector2.ONE * 2), Style.MARI, false, 2.5)
		elif d == pick: c.draw_rect(Rect2(Vector2.ONE, S - Vector2.ONE * 2), Color(Style.CREAM, 0.7), false, 1.5)
		c.draw_string(Style.font(true, 700), Vector2(0, 20), str(d + 1), HORIZONTAL_ALIGNMENT_CENTER, S.x, 16, Color(Style.CREAM, 0.45 if past else 1.0))
		for i in mini(4, L.size()): c.draw_circle(Vector2(S.x / 2 + (i - (mini(4, L.size()) - 1) / 2.0) * 8, S.y - 9), 3, (L[i][0] as Color).lightened(0.35)))
	return c
