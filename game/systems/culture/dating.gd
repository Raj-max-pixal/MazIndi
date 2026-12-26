class_name Dating extends Node
## Inai, the dating app: only grown-ups, only people who are free. You like or pass, write, call, meet at a real place. A no is a no.
## Whoever becomes your partner goes on in the family book (Kin): love, outings, wedding.
const WOMEN := ["Meenakshi", "Farida", "Anjali", "Kaveri", "Sharon", "Tamilselvi", "Revathi", "Nandini", "Ishani", "Zeenat", "Malar", "Deepa"]
const MEN := ["Arun", "Rahim", "Vetri", "Joseph", "Karthik", "Sanjay", "Naveen", "Iqbal", "Prakash", "Surya", "Dinesh", "Manoj"]
const JOBS := ["nurse", "bus driver", "software tester", "tailor", "school teacher", "chef", "lawyer", "vet", "bank clerk", "sound engineer", "pharmacist", "architect"]
const LIKES := ["long walks by the sea", "old film songs", "very hot biryani", "stray dogs", "cricket on Sunday", "books with sad endings", "night trains", "gardening on the roof", "silent mornings", "loud weddings", "chess", "riding in the rain"]
const LINES := ["My mother wrote this text. I changed only everything.", "Looking for somebody who shares the last piece of cake.", "I am punctual. Yes, I know. Here.", "I laugh at my own jokes, so you do not have to.", "Tell me the best tea stall and we talk further.", "No games, please. Except carrom.", "I talk to plants. They have not complained.", "Good morning messages without pictures of roses, please."]
var main: Node
var _soon: Array = []              # [playtime, what]
var _vp: SubViewport
var _rig: CharacterRig
static func book() -> Dictionary:
	var b: Dictionary = GameState.more.get_or_add("inai", {}); for q in [["seek", ""], ["seen", []], ["pals", {}], ["n", 0], ["day", -1], ["left", 0]]: if not b.has(q[0]): b[q[0]] = q[1]
	return b
## One person of the app, the same each time for the same number: about two thirds come from this part of India. All of them are 22 to 44 years old.
## Whoever you know from an old saved game stays who they were.
static func who(id: int) -> Dictionary:
	var w: bool = {"women": true, "men": false}.get(book().seek, id % 2 == 0) if id < 100000 else id >= 200000; var k := (200000 if w else 100000) + (id % 100000)
	var m: Dictionary = pals().get(str(k), {}); if m.size() > 0 and not m.has("v"): return _old(k, w)
	var r := RandomNumberGenerator.new(); r.seed = k * 7919 + 13; var near: String = HeartTalk.HOME.get(World.P.head.get("state", ""), "north") if World.P else "south"; var L := HeartTalk.FROM.keys()
	var reg: String = L[r.randi() % L.size()]; if r.randf() < 0.55: reg = near
	if m.has("reg"): reg = String(m.reg)      # whoever you know stays from there, also when you travel
	var R: Array = HeartTalk.FROM[reg]; var N: Array = R[0 if w else 1]; var J: Array = HeartTalk.JOBS[r.randi() % HeartTalk.JOBS.size()]; if not w and J[0] == "fisherwoman": J = ["fisherman", J[1]]
	var a := r.randi() % HeartTalk.LIKES.size(); var b := (a + 1 + r.randi() % (HeartTalk.LIKES.size() - 1)) % HeartTalk.LIKES.size(); var i := r.randi() % HeartTalk.LINES.size(); var city: String = R[2][r.randi() % R[2].size()]; var line: String = HeartTalk.LINES[i] if w or not HeartTalk.MEN_LINES.has(i) else HeartTalk.MEN_LINES[i]
	var q := {"id": k, "reg": reg, "n": N[r.randi() % N.size()], "age": 22 + int(pow(r.randf(), 1.5) * 23.0), "job": J[0], "day": J[1], "city": city, "way": HeartTalk.WAY[r.randi() % 5], "likes": [HeartTalk.LIKES[a], HeartTalk.LIKES[b]], "yes": r.randf(), "col": Color.from_hsv(r.randf(), 0.45, 0.62)}
	q["line"] = line % (city if i in [8, 10] else q.likes[0]) if line.contains("%s") else line; var K: Array = ["woman_kurta", "woman_sari", "woman_salwar", "woman_tee", "woman_kurta"] if w else ["man_shirt", "man_tee", "man_kurta", "man_formal"]; q["look"] = K[r.randi() % K.size()]; return q
static func _old(k: int, w: bool) -> Dictionary:
	var r := RandomNumberGenerator.new(); r.seed = k; var n: String = (WOMEN if w else MEN)[r.randi() % 12]; var a := r.randi() % LIKES.size(); var b := (a + 1 + r.randi() % (LIKES.size() - 1)) % LIKES.size()
	return {"id": k, "n": n, "age": 23 + r.randi() % 19, "job": JOBS[r.randi() % JOBS.size()], "look": ["woman_kurta", "woman_sari", "woman_salwar", "woman_tee"][r.randi() % 4] if w else ["man_shirt", "man_tee", "man_kurta", "man_formal"][r.randi() % 4], "likes": [LIKES[a], LIKES[b]], "line": HeartTalk.LINES[r.randi() % 8], "yes": r.randf(), "col": Color.from_hsv(r.randf(), 0.55, 0.62), "city": "Chennai", "day": "Work, traffic, work", "way": "warm", "reg": "south"}
func _caller(q: Dictionary) -> Dictionary: return {"n": q.n, "r": "From Inai", "look": q.look, "c": q.col, "id": int(q.id) % 97, "tint": tints(q)}
## The same face in the picture, in the street and at the table.
static func tints(q: Dictionary) -> Dictionary: return People.wear(q.look, int(q.id), int(q.age))
static func pals() -> Dictionary: return book().pals
static func pal(id: int) -> Dictionary: return pals().get(str(id), {})
func arrive() -> void: _soon.clear()
func morning() -> void:
	var b := book(); if int(b.day) == GameState.day: return
	b.day = GameState.day; for id in pals(): pals()[id].erase("tired")

# --- the app ---------------------------------------------------------------------------------------------
func app(ph: Phone) -> void:
	_with = -1; morning(); var b := book(); var v := ph._title("Inai", "Two leaves, one heart. For grown-ups who are free. Everybody here is made up.")
	if Kin.mate().size() > 0: ph._text(v, "You are with %s. The app is closed for you, and that is a good thing." % Kin.mate().n, 18); ph._btn(v, "Family", ph.show_app.bind("kin")); return
	if b.seek == "": ph._text(v, "Whom would you like to meet?", 18); for q in [["Women", "women"], ["Men", "men"], ["Both", "all"]]: ph._btn(v, q[0], func(): b.seek = q[1]; ph.show_app("inai"))
	if b.seek == "": return
	for id in pals(): var p := who(int(id)); var m: Dictionary = pals()[id]; if m.st == "match": ph._btn(v, ("(%d new)  " % int(m.new) if int(m.get("new", 0)) > 0 else "") + "%s, %d" % [p.n, p.age], chat.bind(ph, int(id)), ("♥ ".repeat(1 + int(float(m.w) * 4)) + ("writes..." if m.has("due") else ("  %s" % m.last if m.has("last") else "Write the first word"))).left(70))
	var q := next(); if q.is_empty(): ph._text(v, "You have seen everybody. The first ones come round again tomorrow.", 16); _off(); ph._btn(v, "Show me: " + {"women": "women", "men": "men", "all": "everybody"}[b.seek], _seek.bind(ph)); return
	_face(v, q); ph._text(v, "%s, %d" % [q.n, q.age], 25, Color.WHITE); ph._text(v, "%s, from %s" % [String(q.job).capitalize(), q.city], 15, Style.MARI); ph._text(v, "\"%s\"" % q.line, 16); ph._text(v, "Likes %s and %s." % q.likes, 15, Style.DIM)
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 8); v.add_child(h); for k in [["Pass", false, Color("5a5f6a")], ["Like", true, Color("d0406a")]]: var c := Style.button(k[0], 20, choose.bind(ph, int(q.id), k[1])); c.alignment = HORIZONTAL_ALIGNMENT_CENTER; c.custom_minimum_size = Vector2(130, 46); c.add_theme_stylebox_override("normal", Style.box(k[2], 12, 10)); h.add_child(c)
	ph._btn(v, "Show me: " + {"women": "women", "men": "men", "all": "everybody"}[b.seek], _seek.bind(ph))
func _seek(ph: Phone) -> void: var b := book(); b.seek = {"women": "men", "men": "all", "all": "women"}[b.seek]; ph.show_app("inai")
func next() -> Dictionary:
	var b := book(); for i in 400: var q := who(int(b.n) + i + 1); if pal(int(q.id)).is_empty() and not float(q.id) in b.seen and not int(q.id) in b.seen: return q
	return {}
## A picture of the person: one small figure in a room of its own, drawn once.
func _face(v: Control, q: Dictionary) -> void:
	_off(); var c := SubViewportContainer.new(); c.custom_minimum_size = Vector2(270, 190); c.stretch = true; v.add_child(c); _vp = SubViewport.new(); _vp.own_world_3d = true; _vp.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE; c.add_child(_vp)
	var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = Environment.BG_COLOR; e.environment.background_color = q.col.lightened(0.25); e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.environment.ambient_light_color = Color(1, 0.95, 0.9); e.environment.ambient_light_energy = 0.7; _vp.add_child(e)
	var l := DirectionalLight3D.new(); l.rotation = Vector3(-0.6, 0.6, 0); l.light_energy = 0.9; _vp.add_child(l); _rig = _figure(q); _vp.add_child(_rig); _rig.act = "greet" if int(q.id) % 3 == 0 else ""; var cam := Camera3D.new(); _vp.add_child(cam); cam.fov = 26; cam.position = Vector3(0.12, 1.50, 1.75); cam.rotation = Vector3(-0.035, 0.07, 0)
static func _figure(q: Dictionary) -> CharacterRig: return CharacterRig.make(q.look, tints(q))
func _off() -> void: _rig = null; _vp = null
func choose(ph: Phone, id: int, yes: bool) -> void:
	var b := book(); b.seen.append(id); b.n = int(b.n) + 1; if b.seen.size() > 200: b.seen = b.seen.slice(-200)
	if yes: Sfx.play("coin", -12, 1.4); GameState.count("like"); if float(who(id).yes) < 0.62: _soon.append([GameState.playtime + randf_range(5.0, 16.0), func(): _match(id)])
	ph.show_app("inai")
func _match(id: int) -> void:
	if Kin.mate().size() > 0 or pal(id).size() > 0: return
	var q := who(id); pals()[str(id)] = {"st": "match", "w": 0.2, "said": [], "no": 0, "ask": -1, "v": 2, "reg": q.reg, "since": GameState.day, "on": GameState.day}; Phone.msg("Inai", "%s likes you too! Write something nice." % q.n); Sfx.play("complete", -14); GameState.toast.emit("It is a match", "%s, %d. Phone, Inai." % [q.n, q.age]); if main.phone.on and main.phone.app == "inai": main.phone.show_app("inai")
## The talk: what was said, and what you may write now. Your own words work too.
func chat(ph: Phone, id: int, line := "") -> void:
	var q := who(id); var m := pal(id); if m.is_empty(): ph.show_app("inai"); return
	ph.app = "inai"; _with = id; m["new"] = 0; for c in ph._page.get_children(): ph._page.remove_child(c); c.queue_free()
	var v := ph._title(q.n, "%d, %s from %s. %s" % [q.age, q.job, q.city, "♥".repeat(1 + int(float(m.w) * 4))]); if m.said.size() < 6: _face(v, q)
	else: _off()
	for s in m.said.slice(-8): _says(ph, v, q, s)
	if line != "": ph._text(v, line, 14, Style.MARI)
	if m.has("due"): ph._text(v, "%s %s" % [q.n, "is asleep. The answer comes in the morning." if asleep() else ["writes...", "has seen it.", "is at work and answers in a break."][int(q.id) % 3]], 14, Style.DIM)
	elif m.get("ask_me", "") != "": for a in HeartTalk.ASK[m.ask_me][1]: ph._btn(v, a, _tell.bind(ph, id, a))
	else: for t in hints(q, m): ph._btn(v, t[1], write.bind(ph, id, t[1], t[0]))
	if not m.has("due"): ph._btn(v, "Write my own words", func(): ph.close(); main.typing.open(func(t): ph.open("inai"); write(ph, id, t, "") if pal(id).size() > 0 else null, "Write to %s" % q.n))
	if m.get("prop", false): ph._btn(v, "Yes, let us meet today", ask.bind(ph, id)); ph._btn(v, "Not today", _not_now.bind(ph, id))
	elif not m.has("due"): ph._btn(v, "Ask to meet", ask.bind(ph, id))
	ph._btn(v, "Call", func(): main.culture.calls.dial(_caller(q), _call.bind(id))); ph._btn(v, "End it politely", func(): pals().erase(str(id)); Phone.msg("Inai", "You and %s went separate ways. No hard feelings." % q.n); ph.show_app("inai"))
	var sc := v.get_parent() as ScrollContainer; if m.said.size() >= 6 and sc: get_tree().process_frame.connect(func(): if is_instance_valid(sc): sc.scroll_vertical = maxi(0, int(v.get_combined_minimum_size().y) - 470), CONNECT_ONE_SHOT)
var _with := -1
func _says(ph: Phone, v: Control, q: Dictionary, s: Array) -> void:      # a bubble: yours on the right, theirs on the left
	var mine: bool = int(s[0]) == 0; var h := MarginContainer.new(); h.add_theme_constant_override("margin_left", 44 if mine else 0); h.add_theme_constant_override("margin_right", 0 if mine else 44); v.add_child(h); var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", Style.box(Color("1f6f66") if mine else Color(0.02, 0.02, 0.03, 0.62), 10, 9)); h.add_child(p)
	var c := VBoxContainer.new(); c.add_theme_constant_override("separation", 0); p.add_child(c); var l := Style.label(s[1], 15, Style.CREAM); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size.x = Phone.W - 124; c.add_child(l); if s.size() > 3: c.add_child(Style.label("%s%02d:%02d" % ["" if int(s[2]) == GameState.day else "Day %d, " % (int(s[2]) + 1), int(s[3]), int(fmod(float(s[3]), 1) * 60)], 11, Style.DIM))
## Four things to write, always others: subjects you have not talked about.
static func hints(q: Dictionary, m: Dictionary) -> Array:
	var T: Array = m.get("topics", []); var L: Array = HeartTalk.TOPIC.keys().filter(func(k): return not k in T); if L.size() < 4: m["topics"] = T.slice(maxi(0, T.size() - 5)); L = HeartTalk.TOPIC.keys().filter(func(k): return not k in m.topics)
	var r := RandomNumberGenerator.new(); r.seed = hash([q.id, m.said.size() / 2]); var o := []; if m.said.is_empty(): o = ["day", "like", "city", "laugh"]
	while o.size() < 4 and L.size() > 0: o.append(L.pop_at(r.randi() % L.size()))
	return o.map(func(k): return [k, HeartTalk.fill(HeartTalk.TOPIC[k][0][r.randi() % 2], q)])
static func asleep() -> bool: return GameState.hour >= 2.0 and GameState.hour < 6.0
func _talked(m: Dictionary, a: String, b: String) -> void:
	if a != "": m.said.append([0, a, GameState.day, GameState.hour])
	if b != "": m.said.append([1, b, GameState.day, GameState.hour]); m["last"] = b
	while m.said.size() > 40: m.said.pop_front()
## You write. The answer comes later: some answer at once, some in a break. It comes even when the phone is in the pocket.
func write(ph: Phone, id: int, text: String, topic := "") -> void:
	var q := who(id); var m := pal(id); if m.is_empty() or m.has("due"): return
	_talked(m, text, ""); m["on"] = GameState.day; m["due"] = {"t": GameState.playtime + (randf_range(3.0, 9.0) if m.said.size() < 4 else randf_range(4.0, 14.0) + float(int(q.id) % 3) * 9.0), "text": text, "topic": topic}; Sfx.play("coin", -16, 1.6); if ph and ph.on: chat(ph, id)
func _tell(ph: Phone, id: int, a: String) -> void:
	var m := pal(id); var k: String = m.get("ask_me", ""); if k == "": return
	(m.get_or_add("me", {}) as Dictionary)[k] = a; m.erase("ask_me"); _talked(m, a, ""); m["due"] = {"t": GameState.playtime + randf_range(3.0, 9.0), "said": HeartTalk.ASK[k][2] % a, "w": 0.07}; Sfx.play("coin", -16, 1.6); chat(ph, id)
func _not_now(ph: Phone, id: int) -> void: var m := pal(id); m.erase("prop"); _talked(m, "Not today, another time.", ""); m["due"] = {"t": GameState.playtime + 5.0, "said": "All right. No harm done. I asked, that is the important part.", "w": -0.02}; chat(ph, id)
func _answer(id: int) -> void:
	var q := who(id); var m := pal(id); var d: Dictionary = m.due; m.erase("due"); var a: Array = [d.said, float(d.w), ""] if d.has("said") else HeartTalk.answer(q, m, String(d.text), String(d.topic))
	var n: int = int(m.get("n", 0)) + 1 if int(m.get("nd", -1)) == GameState.day else 1; m["n"] = n; m["nd"] = GameState.day; var up := float(a[1]) * (1.0 if float(a[1]) < 0 else (1.0 if n <= 6 else 0.25)) * (0.7 + float(q.yes) * 0.6 if float(a[1]) > 0 else 1.0)      # a whole romance does not fit into one evening
	m.w = clampf(float(m.w) + up, 0, 1); _talked(m, "", a[0]); if a[2] != "" and HeartTalk.ASK.has(a[2]): m["ask_me"] = a[2]; _talked(m, "", HeartTalk.ASK[a[2]][0])
	if float(a[1]) <= -0.99 or float(m.w) <= 0.0: pals().erase(str(id)); Phone.msg(q.n, a[0]); Phone.msg("Inai", "%s does not want to write any more. That is to be respected." % q.n); GameState.toast.emit(q.n + " ended it", "A no is a no."); _again(id); return
	if not m.get("prop", false) and float(m.w) >= 0.5 and m.said.size() >= 10 and int(m.get("met", 0)) < 3 and int(m.ask) != GameState.day and not main.culture.meet.on() and hash([id, m.said.size()]) % 3 == 0: m["prop"] = true; _talked(m, "", HeartTalk.pick(HeartTalk.INVITE, id + GameState.day))
	_news(id, q, m)
func _again(id: int) -> void: if main.phone.on and main.phone.app == "inai" and (_with == id or _with < 0): main.phone.show_app("inai")
func _news(id: int, q: Dictionary, m: Dictionary) -> void:
	Sfx.play("coin", -13, 1.4); if main.phone.on and main.phone.app == "inai" and _with == id: chat(main.phone, id); return
	m["new"] = int(m.get("new", 0)) + 1; GameState.toast.emit("Inai: " + q.n, String(m.last).left(90)); if main.phone.on and main.phone.app == "inai" and _with < 0: main.phone.show_app("inai")
## Sometimes they write first, and they know what you told them.
func _first() -> void:
	if asleep() or GameState.hour < 7.0 or GameState.hour > 23.5 or Kin.mate().size() > 0: return
	for id in pals():
		var m: Dictionary = pals()[id]; if m.get("st", "") != "match" or m.has("due") or m.get("prop", false) or m.get("ask_me", "") != "" or int(m.get("wrote", -1)) == GameState.day or float(m.w) < 0.28 or m.said.size() < 2: continue
		if int(m.get("nd", -1)) == GameState.day or randf() > 0.4: continue
		var q := who(int(id)); m["wrote"] = GameState.day; m["on"] = GameState.day; _talked(m, "", HeartTalk.recall(q, m, hash([id, GameState.day]))); _news(int(id), q, m); return
## Would you like to meet? They decide. Twice no means no.
func ask(ph: Phone, id: int) -> void:
	var q := who(id); var m := pal(id); if m.is_empty(): return
	var was: bool = m.get("prop", false); if int(m.ask) == GameState.day and not was: chat(ph, id, "You asked today already. Give it time."); return
	m.ask = GameState.day
	m.erase("prop")
	if float(m.w) < 0.42:
		m.no = int(m.no) + 1; _talked(m, "Shall we meet?", HeartTalk.pick(HeartTalk.NOTYET, id) if int(m.no) < 2 else HeartTalk.NEVER); if int(m.no) >= 2: pals().erase(str(id)); GameState.toast.emit(q.n + " said no", "A no is a no. The app will not show them again."); ph.show_app("inai"); return
		chat(ph, id); return
	if hash([id, GameState.day, "free"]) % 5 == 0 and not was: _talked(m, "Shall we meet?", HeartTalk.pick(HeartTalk.LATER, id + GameState.day)); chat(ph, id); return      # they have a life of their own
	_talked(m, "Yes, let us meet." if was else "Shall we meet?", _go(id)); m.no = 0; chat(ph, id)
func _go(id: int) -> String:
	var q := who(id); var M: Meet = main.culture.meet; var s := M.find("food" if id % 2 else "park"); if s.is_empty() or not M.ask(_caller(q), s, _date.bind(id), func(): _after(id)): return "I would love to, but where? Everything is far from here."
	return "Yes! I am at %s. I wear what is in the picture, so that you find me." % s[1]
func _date(_m: Meet, id: int) -> Array:
	var q := who(id); var n: String = q.n; var m := pal(id); if m.is_empty(): return [[n, "Hello and goodbye."]]
	var plus := func(d: float) -> void: m.w = clampf(float(m.w) + d, 0, 1)
	return [[n, "Hello! You look like your picture. That is already more than usual."], ["You", "And you look better than yours."], {"w": n, "t": "Now say something clever.", "opts": [["I was clever all morning, now it is empty", func(): plus.call(0.12); return [[n, "Ha! Good. Then we can talk normally."]]], ["I own three cars", func(): plus.call(-0.06); return [[n, "And I own two feet. They brought me here on time."]]], ["Tell me about %s" % q.likes[1], func(): plus.call(0.16); return [[n, "You remembered that! How much time do you have?"]]]]},
		[n, "I told my sister where I am, by the way. Rule number one."], ["You", "A very good rule."], {"w": n, "t": "Shall we walk a little?", "opts": [["With pleasure", func(): plus.call(0.10); return [[n, "Slowly, please. I want it to take long."]]], ["I have to go soon", func(): plus.call(-0.05); return [[n, "Then we walk fast."]]]]}, [n, "This was nice. Really. Write to me when you are home, so that I know that you are."]]
func _after(id: int) -> void:
	var q := who(id); var m := pal(id); if m.is_empty(): return
	m["met"] = int(m.get("met", 0)) + 1; main.life.skip(1.0); GameState.count("date"); if float(m.w) < 0.55 or int(m.met) < 2 and float(m.w) < 0.8: GameState.toast.emit(q.n, "A good first hour. Meet again to know more." if float(m.w) >= 0.4 else "It was polite. More was not in it."); return
	main.life.ask(q.n, "I deleted the app this morning. What do you say?", [["Me too. Let us be together", together.bind(id)], ["I need more time", func(): main.life.close(); GameState.toast.emit(q.n, "Time is all right. I like slow things.")]])
func together(id: int) -> void:
	main.life.close(); var q := who(id); if Kin.mate().size() > 0: return
	Kin.book()["mate"] = {"n": q.n, "look": q.look, "job": q.job, "trait": "met through two leaves", "wed": false, "since": GameState.day, "last": -1}; Kin.book().love[q.n] = clampf(float(pal(id).w) * 0.6, 0.25, 0.6); book().pals = {}; Sfx.play("complete", -8); GameState.toast.emit("You and %s" % q.n, "Phone, Family: go out together, one day perhaps a wedding."); Phone.msg("Amma", "Who is this %s? Nila told me. Bring them home. I cook." % q.n)
# --- they call ---------------------------------------------------------------------------------------------
func callers() -> Array:
	var o := []; if Kin.mate().size() > 0: return o
	for id in pals(): var m: Dictionary = pals()[id]; if m.st == "match" and float(m.w) > 0.3: o.append([_caller(who(int(id))), _call.bind(int(id))])
	return o
func _call(id: int) -> Dictionary:
	var q := who(id); var m := pal(id); if m.is_empty(): return {"say": "I think we said goodbye already. Take care."}
	var warm := func(d: float) -> void: m.w = clampf(float(m.w) + d, 0, 1)
	var o: Array = [["Nice to hear your voice", func(): warm.call(0.06); return {"say": "It sounds different from the messages. Warmer. Good night, or good day, whatever it is."}]]
	if not main.culture.meet.on() and float(m.w) >= 0.42: o.append(["Shall we meet now?", func(): return {"say": _go(id)}])
	o.append(["I am busy, I am sorry", func(): warm.call(-0.02); return {"say": "No problem. Work first, then me. But then me!"}]); return {"say": ["Hello, it is %s. From the two leaves." % q.n, ["I wanted to know if you are real.", "I saw a dog with a hat and had to tell somebody."][randi() % 2]], "opts": o}
var _beat := 1.0
var _h := 0
func _process(dt: float) -> void:
	if is_instance_valid(_rig) and _rig.is_inside_tree(): _rig.animate(dt)
	if main.state != main.PLAY: return
	_beat -= dt; if _beat <= 0.0:
		_beat = 1.0; morning(); _h += 1; if _h >= 45: _h = 0; _first()
		if not asleep(): for id in pals(): var m: Dictionary = pals()[id]; if m.has("due") and GameState.playtime > float(m.due.t): _answer(int(id)); break
	for q in _soon: if GameState.playtime > float(q[0]): _soon.erase(q); q[1].call(); return
