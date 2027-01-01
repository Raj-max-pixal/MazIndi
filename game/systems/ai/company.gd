class_name Company extends Node
## People who spend time with you because they want to. You may ask anybody to come along: each one decides from what they think of you, what they need, their work,
## the hour and who they are, and says why. They walk beside you, talk about where you are, and drink a tea or rest on a bench when you stop at one.
## And some come up to you by themselves: to share food, to warn, to tell good news, or to ask you along. One at a time, nobody twice a day.
const STAY := 260.0                   # seconds until they have to go
var main: Node
var who: Npc
var left := 0.0
var bid := ""                         # why somebody is walking up to you: "" = nobody is
var treats := 0
var seen_ := {}                       # brain id -> day somebody last came by themselves
var _slow := 20.0
var _talk := 8.0
var _spot: Array = []
var _busy := 0.0
var _said := ""
func on() -> bool: return is_instance_valid(who) and not who.dead
func with(n: Npc) -> bool: return on() and who == n and bid == ""
## [yes or no, what they say]
func decide(b: Brain) -> Array:
	var h := GameState.hour; var R := Reply; var need: float = maxf(maxf(b.needs.thirst, b.needs.hunger), maxf(b.needs.social, b.needs.fun))
	if b.opinion < 0.05: return [false, R.pick(b, ["With you? I do not know you.", "Maybe when we know each other a little.", "No, thank you."])]
	if World.night and b.opinion < 0.7: return [false, R.pick(b, ["At this hour? Ask me in the daylight.", "My family waits. Good night."])]
	if Social.sick(b, GameState.day): return [false, "I am not well today. Another time, gladly."]
	var J: Array = Brain.JOBS.get(b.job, [0, 0]); var work: bool = h >= J[0] and h < J[1] and not b.job in ["tourist", "retired", "home maker", "devotee"]; var score: float = b.opinion * 0.9 + b.social * 0.35 + need * 0.45 - (0.45 if work else 0.0) - 0.55 * b.mind.feel.anger - 0.25 * b.mind.feel.worry
	if score < 0.45: return [false, ("I am at work. If my boss sees me walking, I walk for ever." if work else ("Not today. I have too much in my head." if b.mind.top() in ["anger", "worry"] else R.pick(b, ["Not now. But ask me again!", "I must go somewhere first. Tomorrow?"])))]
	return [true, {"thirst": "Yes! But only if there is tea on the way.", "hunger": "Good idea. And then we eat something, yes?", "fun": "Anything is better than this corner. Come, show me something.", "social": "Gladly! I talk, you walk."}[_want(b)]]
static func _want(b: Brain) -> String:
	var k := "social"; for q in ["thirst", "hunger", "fun"]: if b.needs[q] > b.needs[k] + 0.05: k = q
	return k
func may(n: Npc) -> bool: return not on() and n.named == "" and not main.life.room and not main.player.vehicle and not main.buddy.along and not n.brain.job in ["police", "traffic police", "goon", "clerk"]
func ask(n: Npc) -> Array:
	var a := decide(n.brain); if a[0]: begin(n)
	return [a[1], 0.03 if a[0] else 0.0, "greet" if a[0] else "talk"]
func begin(n: Npc) -> void: who = n; bid = ""; left = STAY; treats = 0; _talk = 9.0; _busy = 0.0; GameState.count("company")
func stop(t := "", kind := 0.0) -> void:
	if on():
		who.brain.opinion = clampf(who.brain.opinion + kind, -1, 1); if t != "": who.bark(t, 4.0)
		who.rig.act = ""; who.rig.hold(""); if who.state == "with": who._resume()
	who = null; bid = ""; _busy = 0.0
## Called by the person each step: [where to walk, how fast, or 0].
func step(n: Npc, dt: float) -> Array:
	var P: Player = main.player; var pp := P.global_position; var f := Vector3(sin(P.heading), 0, cos(P.heading)); var d := (pp - n.global_position) * Vector3(1, 0, 1)
	if bid != "": return [pp, 1.7 if d.length() > 1.7 else 0.0]
	if _busy > 0.0:
		_busy -= dt; if _busy <= 0.0: n.rig.act = ""; n.rig.hold("")
		return [pp, 0.0]
	var goal := pp + f.cross(Vector3.UP) * (-0.95 if f.cross(Vector3.UP).dot(d) > 0.0 else 0.95) + f * 0.15; var g := (goal - n.global_position) * Vector3(1, 0, 1); var L := g.length()
	if P.pace() < 0.4: return [pp, 1.2] if d.length() > 1.9 else [pp, 0.0]
	return [goal, 0.0 if L < 0.25 else clampf(P.pace() + (L - 0.5) * 0.9, 0.5, 4.6)]
func _physics_process(dt: float) -> void:
	if who != null and not on(): who = null; bid = ""
	if main.state != main.PLAY: return
	if not on(): _look(dt); return
	var P: Player = main.player; var d := who.global_position.distance_to(P.global_position); left -= dt
	if who.state != "with":
		if who.state == "talk": return
		if who.state in ["act", "go", "commute", "stand", "task"]: who._leave(); who.rig.act = ""; who.rig.hold(""); who.state = "with"
		else: bid = ""; who = null; return      # something happened in front of them
	if main.life.room: return
	if bid != "":
		if left <= 0.0 or d > 26.0 or P.vehicle: stop("Hm. Always in a hurry." if left <= 0.0 and who.brain.temper > 0.6 else ""); return
		if d < 2.2 and _said == "": _said = bid; left = 14.0; who.rig.act = "greet"; who.bark(words(bid), 6.0); _bring(bid)
		return
	if P.vehicle: stop("No, no. I came to walk, not to hold on for my life! Go, we meet again."); return
	if d > 42.0: stop("Hey! Not everybody can run like you!", -0.03); return
	if left <= 0.0 or World.night and who.brain.opinion < 0.7: stop("I have to go now. %s" % ("That was good. Again soon!" if treats > 0 else "Next time with tea, yes?"), 0.08); return
	_talk -= dt; if _busy <= 0.0 and P.pace() < 0.4 and d < 3.2: _place()
	if _talk <= 0.0 and _busy <= 0.0: _talk = randf_range(13.0, 21.0); who.bark(remark(who.brain), 4.5)
## A tea stall, a snack stall or a bench right here: they use it with you.
func _place() -> void:
	for q in World.spots:
		if not q[0] in ["tea", "stall", "bench"] or q == _spot or q[1].distance_to(main.player.global_position) > 3.4: continue
		_spot = q; var b := who.brain; var own := b.kind > 0.55 or treats > 0; var price: int = {"tea": 20, "stall": 40, "bench": 0}[q[0]]
		if q[0] == "bench": _busy = 9.0; who.rig.act = "stretch"; b.needs.tired = 0.0; who.bark("Ah. Two minutes. My knees say thank you.", 4.0); return
		if not own: if not main.life.pay(price, "Tea for two" if q[0] == "tea" else "Snacks for two"): _busy = 3.0; who.bark("Empty pocket? Ha! It happens to the best.", 4.0); return
		_busy = 11.0; treats += 1; who.rig.hold("glass" if q[0] == "tea" else "plate"); who.rig.act = "drink" if q[0] == "tea" else "eat"; b.needs.thirst = 0.0; b.needs.hunger = maxf(0.0, b.needs.hunger - 0.6); b.opinion = minf(1.0, b.opinion + (0.10 if own else 0.18)); b.mind.stir("joy", 0.3, "I had tea with a friend. A good day."); left = maxf(left, 90.0); main.life.eat(0.10 if q[0] == "tea" else 0.25, 30); main.living.drink(0.4)
		who.bark("This one is on me. No discussion!" if own else "You pay? Then I take the big glass.", 4.5); GameState.toast.emit("Tea with %s" % b.name if q[0] == "tea" else "A bite with %s" % b.name, "They paid." if own else "₹%d, and a friend." % price); return
## What they say on the way: true to the place, the weather, their day and what they have heard.
func remark(b: Brain) -> String:
	var o := []; var s: String = b.mind.says(b); if s != "": o.append(s)
	o.append(b.today()); for n in b.news.slice(-1): o.append("Did you hear? " + String(n.text))
	for p in Talk.places_near(main.player.global_position, 2): if p[2] < 120.0: o.append(["%s is just there. I know everybody inside.", "You see %s? It was a rice field when I was small.", "My cousin had his wedding photos taken in front of %s."][absi(hash([b.id, p[0]])) % 3] % p[0])
	if Weather.rain > 0.3: o.append("Rain! Under the roof there, quick. My hair took an hour.")
	elif GameState.hour > 11.5 and GameState.hour < 15.5: o.append("This sun! Let us take the side with the shadow.")
	if _want(b) == "thirst": o.append("I see no tea yet. I only mention it.")
	o.append({"student": "If my mother asks, we were at the library.", "retired": "Slowly, slowly. The street does not run away.", "tourist": "Everything here is a photo!"}.get(b.job, "My whole day is %s. This is a holiday." % ("work" if b.work.size() > 0 else "the same road, twice")))
	o = o.filter(func(t): return t != _said); _said = o[b.r.randi() % o.size()]; return _said

# --- they come to you ------------------------------------------------------------------------------
func _soon() -> bool: var a: Array = main.weather.ahead(); return a[0] >= 0.0 and a[0] < 90.0 and a[1] > 0.3
func _calm() -> bool:
	var P: Player = main.player; return not main.life.room and not P.vehicle and not P.air and main.partner == null and main.traffic.law.stars() == 0 and main.life.busy.is_empty() and not main.race.active() and not main.fly.on and not main.missions.talking() and not main.buddy.along and P.pace() < 2.5 and not World.night
func _look(dt: float) -> void:
	_slow -= dt; if _slow > 0.0 or World.P == null: return
	_slow = 6.0; if not _calm(): return
	var best: Npc = null; var bs := 0.62; var why_ := ""
	for n: Npc in get_tree().get_nodes_in_group("npc"):
		if n.named != "" or n.brain == null or not n.state in ["act", "go", "commute"] or n.action in ["sell", "serve"] or n.brain.visitor or seen_.get(n.brain.id, -1) == GameState.day: continue
		var d := n.global_position.distance_to(main.player.global_position); if d < 3.0 or d > 15.0: continue
		var w := reason(n.brain); if w.is_empty() or w[1] < bs: continue
		bs = w[1]; best = n; why_ = w[0]
	if best: come(best, why_)
## Why this person would walk up to you now, and how much they want to: [reason, 0..1].
func reason(b: Brain) -> Array:
	var o := []; var c := b.opinion + 0.35 * b.social; var day := absi(hash([b.id, GameState.day, "up"])) % 100 / 100.0
	if b.job in ["police", "goon", "clerk", "traffic police"] or b.opinion < 0.0: return []
	if GameState.hunger > 0.45 and b.kind > 0.5: o.append(["food", 0.35 + b.kind * 0.4 + c * 0.3])
	if b.mind.top() == "joy" and b.mind.feel.joy > 0.35: o.append(["joy", 0.30 + c * 0.6 + day * 0.15])
	if Weather.rain < 0.1 and _soon() and b.kind > 0.45: o.append(["rain", 0.35 + b.kind * 0.35 + c * 0.2])
	if not b.news.is_empty() and b.news[-1].get("bad", false) and not b.news[-1].get("you", false): o.append(["warn", 0.25 + b.kind * 0.3 + b.curious * 0.25 + c * 0.2])
	if b.opinion > 0.3: o.append(["walk", 0.10 + c * 0.7 + maxf(b.needs.social, b.needs.thirst) * 0.25])
	o.sort_custom(func(x, y): return x[1] > y[1]); return o[0] if o.size() > 0 else []
func come(n: Npc, why_: String) -> void: seen_[n.brain.id] = GameState.day; n._leave(); n.rig.act = ""; n.rig.hold("bag" if why_ == "food" else ""); who = n; bid = why_; _said = ""; left = 16.0; n.state = "with"; _slow = randf_range(140.0, 260.0); n.bark(["Hello! One minute!", "Ey, wait!", "You there! Stop a little!"][randi() % 3], 2.5)
func words(k: String) -> String:
	var b := who.brain; match k:
		"food": return "You look hungry. My %s made too many vadai. Take, take!" % ("wife" if not Reply.woman(b) and Reply.married(b) else "mother")
		"joy": return String(b.mind.why.get("joy", "Today is a good day!")) + " I had to tell somebody!"
		"rain": return "Look at that sky. Soon it pours. Do you have an umbrella?"
		"warn": return "Be careful. " + String(b.news[-1].text)
	return "I was going for a tea. Alone it has no taste. Will you come?"
func _bring(k: String) -> void:
	match k:
		"food": who.rig.hold(""); main.life.eat(0.30, 30); GameState.toast.emit("Two warm vadai", "From %s, who saw that you are hungry." % who.brain.name)
		"walk": left = 20.0; _wait_yes(); return
	var n := who; get_tree().create_timer(6.0, false).timeout.connect(func(): if who == n and bid == k: stop("", 0.03))
var asked := 0.0
func _wait_yes() -> void: asked = 20.0
## The line under the picture while somebody waits for your answer. True when it took the key.
func tick() -> bool:
	if not on() or bid != "walk" or _said == "" or who.global_position.distance_to(main.player.global_position) > 3.5: return false
	main.hud.set_prompt("Go for a tea with %s" % who.brain.name); if GameInput.just("interact"): var n := who; begin(n); n.bark("Good! I know a place. Or you know one. Go on, you lead.", 4.0); n.brain.needs.thirst = 0.9
	return true
