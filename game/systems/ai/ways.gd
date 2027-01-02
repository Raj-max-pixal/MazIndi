class_name Ways
## A program of their own for every person. Brain says what people in general want; this is what only this one does.
## From the person's number a small program is written once: four to seven rules "WHEN something holds, DO something, this likely", in an order of importance,
## a way to choose the road at a corner, a taste for each pastime, a speed, a distance kept from others and a saying.
## The program learns: what went well is done more often, what was broken off less, and streets where something bad happened are avoided for a day.
## The interpreter looks at one person's rules every two to five seconds, so a whole street costs next to nothing.
const WHEN := {
	"sun": "the sun is high", "rain": "it rains", "morning": "it is early", "evening": "the lamps come on", "crowd": "many people are near", "alone": "nobody is near", "you": "you come close", "runs": "somebody runs past", "police": "I see police",
	"hungry": "I am hungry", "thirsty": "I am thirsty", "tired": "my legs are tired", "bored": "I am bored", "friend": "I see somebody I know", "walked": "I have walked a good while", "stood": "I have stood too long", "horn": "a vehicle passes close", "worried": "something worries me", "happy": "the day is good", "shop": "I pass a shop", "tea": "I smell tea", "temple": "I pass a temple", "hour": "the hour turns"}
## what: [kind, argument, how they put it]
const DO := {
	"fan": ["gest", "fan", "fan myself"], "watch": ["gest", "watch", "look at my watch"], "stretch": ["gest", "stretch", "stretch my back"], "lookup": ["gest", "lookup", "look up at the sky"], "wipe": ["gest", "wipe", "wipe my face"], "laugh": ["gest", "laugh", "laugh at something old"], "look": ["gest", "look", "look all around me"], "clap": ["gest", "clap", "clap my hands twice"], "wave": ["gest", "wave", "wave"], "point": ["gest", "point", "point at what I see"],
	"hurry": ["pace", 1.45, "walk faster"], "slow": ["pace", 0.62, "slow down"], "cross": ["cross", "", "change to the other side"], "back": ["turn", "", "turn round and go back"], "say": ["say", "", "say my saying"],
	"phone": ["do", "phone_scroll", "take out my phone"], "call": ["do", "phone_call", "call home"], "stand": ["do", "stand", "stop and stand with my hands on my hips"], "wait": ["do", "wait", "fold my arms and wait"], "lookabout": ["do", "look_around", "stop and look"], "sit": ["do", "sit_ground", "sit down where I am"], "photo": ["do", "selfie", "take a picture of myself"],
	"gotea": ["do", "tea", "go for tea"], "eat": ["do", "snack", "eat something"], "browse": ["do", "browse", "look at the goods"], "bench": ["do", "sit_bench", "find a bench"], "pray": ["do", "pray", "go in and pray"], "chat": ["chat", "", "stop for a talk"]}
const FIT := {
	"sun": ["fan", "wipe", "slow", "cross", "gotea", "bench"], "rain": ["hurry", "lookup", "laugh", "say"], "morning": ["stretch", "hurry", "pray", "gotea"], "evening": ["slow", "call", "lookup", "browse", "photo"], "crowd": ["cross", "hurry", "look", "say"], "alone": ["say", "phone", "hurry", "laugh"], "you": ["look", "wave", "cross", "point", "slow"],
	"runs": ["look", "point", "lookabout", "hurry"], "police": ["slow", "cross", "wave", "hurry"], "hungry": ["eat", "say", "hurry"], "thirsty": ["gotea", "wipe", "say"], "tired": ["bench", "sit", "slow", "stretch"], "bored": ["phone", "browse", "photo", "clap", "back"], "friend": ["chat", "wave"], "walked": ["stand", "watch", "wipe", "lookabout", "phone"],
	"stood": ["hurry", "stretch", "watch"], "horn": ["look", "point", "say"], "worried": ["call", "pray", "watch", "hurry"], "happy": ["laugh", "wave", "say", "photo", "slow"], "shop": ["browse", "lookabout", "cross"], "tea": ["gotea", "slow"], "temple": ["pray", "slow"], "hour": ["watch", "call", "say"]}
const ROADS := {"any": "the way my feet take me", "ahead": "straight on", "left": "always to the left", "right": "always to the right", "quiet": "the small quiet lanes", "big": "the big streets, where something happens", "home": "never far from my door", "far": "away from where I came"}
const SAYS := ["One step, then the next.", "Left foot is the boss today.", "My knee says rain.", "Who moved this street?", "Nobody tells me anything.", "Same road, new dust.", "Where did I put my glasses? Ah. On my nose.", "I had a list. The list is at home.", "Two rupees more for tomatoes!", "If I turn here I save forty steps.", "Was it Tuesday? It was Tuesday.", "My son will explain the phone again.", "Ha! That signboard is upside down in my dreams.", "I should have brought the umbrella.", "Tea first. Then the world.", "That dog knows more than it says.", "I can still run. I don't want to.", "They paint the wall, they stick the posters.", "Everybody in a hurry, nobody on time.", "This tree was smaller than me once.", "I will tell him. Tomorrow I will tell him.", "Count the change, then smile.", "My shoes are older than that building.", "Did I lock the door? I locked the door.", "One more round, then home.", "Good wind today.", "Somebody is frying onions.", "I owe Ravi fifty. Ravi owes me sixty.", "Write it down, they said. With what?", "The cat was here before the house."]
var id := 0
var rules: Array = []                # [when, what, how likely, seconds until it may come again]
var road := "any"
var pace := 1.0
var room := 1.0                      # how wide they pass others
var says: Array[String] = []
var taste := {}                      # pastime -> liking, learned on
var shy := {}                        # street -> the day something bad happened there
var fired := {}                      # rule number -> how often, for the curious and the tests
var _rest := {}
var _beat := 0.0
var _gest := 0.0
var _act := ""
var _haste := 1.0
var _haste_t := 0.0
var _out := 0.0                      # seconds on the legs
var _still := 0.0
var _hour := -1
var r := RandomNumberGenerator.new()
static func make(b: Brain) -> Ways:
	var w := Ways.new(); w.id = b.id; w.r.seed = hash([b.id, "ways"]); var R := w.r; var K := WHEN.keys(); var n := R.randi_range(4, 7)
	# the nature of the person leans on the choice: the nervous get other rules than the merry
	var lean := {"crowd": 1.6 - b.social, "alone": 1.5 - b.brave, "police": 1.5 - b.brave, "friend": 0.5 + b.social, "happy": 0.4 + b.kind, "you": 0.5 + b.curious, "shop": 0.4 + b.curious, "horn": 0.4 + b.temper, "bored": 0.5 + b.curious, "tired": 1.8 if b.job == "retired" else 0.8, "temple": 1.6 if b.job == "devotee" else 0.5}
	for i in 40:
		if w.rules.size() >= n: break
		var k: String = K[R.randi() % K.size()]; if R.randf() * 1.6 > lean.get(k, 1.0) or w.rules.any(func(q): return q[0] == k): continue
		var F: Array = FIT[k]; w.rules.append([k, F[R.randi() % F.size()], snappedf(R.randf_range(0.25, 0.95), 0.01), R.randi_range(14, 90)])
	var Q := ROADS.keys(); w.road = Q[R.randi() % Q.size()]; if b.job in ["police", "student"] and w.road == "home": w.road = "far"
	w.pace = snappedf(clampf(1.0 + (b.temper - 0.5) * 0.22 + (b.brave - 0.5) * 0.16 + R.randf_range(-0.08, 0.08), 0.78, 1.25), 0.01); w.room = snappedf(clampf(1.35 - 0.7 * b.brave + R.randf_range(-0.1, 0.1), 0.7, 1.5), 0.01)
	while w.says.size() < 3: var t: String = SAYS[R.randi() % SAYS.size()]; if not t in w.says: w.says.append(t)
	for a in Brain.DO: if R.randf() < 0.45: w.taste[a] = snappedf(R.randf_range(0.35, 2.0), 0.01)
	return w
## The program as text, as it could stand in a file.
func text() -> String:
	var t := "# person %d\npace %.2f   room %.2f   corner: %s\n" % [id, pace, room, road]
	for q in rules: t += "WHEN %s DO %s  (%d%%, rest %ds)\n" % [q[0], q[1], int(q[2] * 100), q[3]]
	return t
## The same in their own words.
func tell() -> String:
	if r.randf() < 0.3: return "At a corner I take %s. Ask my shoes." % ROADS[road] if road == "any" else "At a corner I go %s." % ROADS[road].replace("the small", "for the small").replace("the big", "for the big")
	var q: Array = rules[r.randi() % rules.size()]; return "When %s, I %s. %s" % [WHEN[q[0]], DO[q[1]][2], ["Always.", "I cannot help it.", "My father did the same.", "That is my way.", "You will see."][(id + rules.find(q)) % 5]]
func weight(a: String) -> float: return taste.get(a, 1.0)
## It went well, or it was broken off.
func learn(a: String, good: bool) -> void: taste[a] = clampf(taste.get(a, 1.0) * (1.04 if good else 0.85), 0.2, 2.6)
func scared(street: int) -> void: if street >= 0: shy[street] = GameState.day; if shy.size() > 12: shy.erase(shy.keys()[0])
func speed() -> float: return pace * _haste
## Which of the streets at this corner. o holds edge*2 + direction, heading is the way they come from.
func corner(o: Array[int], P: Place, h: Vector3, at: Vector3, home: Vector3) -> int:
	var L: Array[int] = o.filter(func(q): return shy.get(q / 2, -9) != GameState.day); if L.is_empty(): L = o
	if road == "any" or L.size() == 1 or r.randf() < 0.12: return L[r.randi() % L.size()]      # nobody is a machine
	var best := L[0]; var bs := -INF
	for q in L:
		var d := 1 if q % 2 == 0 else -1; var t: Vector3 = P.along(q / 2, 1.0, d)[1]; var side := h.cross(Vector3.UP).dot(t); var v := 0.0
		match road:
			"ahead": v = h.dot(t)
			"left": v = -side
			"right": v = side
			"quiet": v = -P.ewidth(q / 2)
			"big": v = P.ewidth(q / 2)
			"home": v = t.dot((home - at).normalized()) if home != Vector3.INF and home.distance_to(at) > 60.0 else r.randf()
			"far": v = h.dot(t) + r.randf() * 0.5
		if v > bs: bs = v; best = q
	return best
func holds(k: String, n: Npc, d: float) -> bool:
	var b := n.brain; var h := GameState.hour
	match k:
		"sun": return h > 11.0 and h < 15.5 and Weather.rain < 0.1
		"rain": return Weather.rain > 0.3
		"morning": return h > 6.0 and h < 8.5
		"evening": return h > 17.5 and h < 20.5
		"crowd": return _near(n, 6.0) >= 3
		"alone": return d > 400.0 and _near(n, 16.0) == 0
		"you": return d < 30.0
		"runs": return d < 120.0 and n.player.vehicle == null and n.player.pace() > 4.0
		"police": return _sees(n, func(o): return o.brain.job in ["police", "traffic police"])
		"hungry": return b.needs.hunger > 0.6
		"thirsty": return b.needs.thirst > 0.6
		"tired": return b.needs.tired > 0.6
		"bored": return b.needs.fun > 0.65
		"friend": return _sees(n, func(o): return b.know(o.brain) > 0.4)
		"walked": return _out > 45.0
		"stood": return _still > 20.0
		"horn": return n.mgr.car_near(n.global_position)
		"worried": return b.mind.feel.worry > 0.3
		"happy": return b.mind.feel.joy > 0.3
		"shop", "tea", "temple": for q in World.spots: if q[0] == k and q[1].distance_squared_to(n.global_position) < 200.0 and not n.mgr.taken.has(q[1]): return true
		"hour": var t := int(h); if t != _hour: _hour = t; return true
	return false
func _near(n: Npc, m: float) -> int:
	var c := 0; for o in n.mgr.people: if o != n and is_instance_valid(o) and o.global_position.distance_squared_to(n.global_position) < m * m: c += 1
	return c
func _sees(n: Npc, f: Callable) -> bool:
	for o in n.mgr.people: if o != n and is_instance_valid(o) and o.named == "" and o.global_position.distance_squared_to(n.global_position) < 144.0 and f.call(o): return true
	return false
## Called with every thinking step of somebody who is free: walking about or standing. d is the squared distance to the player.
func beat(n: Npc, dt: float, d: float) -> void:
	_out = _out + dt if n.rig.speed > 0.3 else maxf(0.0, _out - dt * 2.0); _still = _still + dt if n.rig.speed < 0.1 else 0.0
	if _haste_t > 0.0: _haste_t -= dt; if _haste_t <= 0.0: _haste = 1.0
	if _gest > 0.0: _gest -= dt; if _gest <= 0.0 and n.rig.act == _act: n.rig.act = ""
	for k in _rest.keys(): _rest[k] -= dt; if _rest[k] <= 0.0: _rest.erase(k)
	_beat -= dt; if _beat > 0.0: return
	_beat = r.randf_range(2.0, 5.0)
	for i in rules.size():
		var q: Array = rules[i]; if _rest.has(i) or not holds(q[0], n, d): continue
		if r.randf() > q[2]: _rest[i] = 6.0; continue
		_rest[i] = 8.0; if run(q[1], n): _rest[i] = float(q[3]); fired[i] = fired.get(i, 0) + 1; return
func run(what: String, n: Npc) -> bool:
	var D: Array = DO[what]; var walks := n.state == "act" and n.action in ["walk", "stroll", "carry_bag"]; var street: bool = n.e >= 0 and World.P.on_road(n.global_position, -0.6)
	match D[0]:
		"gest":
			if n.rig.act != "" or n.rig.haul != "" or not n.rig._held_n in ["", "bag"] or n.rig.sit > 0.05: return false
			_act = D[1]; _gest = r.randf_range(1.6, 3.2); n.rig.act = _act; return true
		"pace": if n.rig.speed < 0.3: return false
		"say": n.bark(says[r.randi() % says.size()]); return true
	match D[0]:
		"pace": _haste = D[1]; _haste_t = r.randf_range(6.0, 16.0); return true
		"cross": if not walks or n.e < 0 or World.P.ewidth(n.e) > 9.0 or n.mgr.car_near(n.global_position): return false
		"turn": if not walks or n.e < 0: return false
		"chat": if not walks or street: return false
		"do": if not walks or street: return false
	match D[0]:
		"cross": n.side = -n.side; n._ahead(); return true
		"turn": n.dirn = -n.dirn; n.s = World.P.elen[n.e] - n.s; n.side = -n.side; n._ahead(); return true
		"chat": 
			var p := n._pal(); if p == null: return false
			n._do("chat", {}, p); return true
		"do":
			var a: Array = Brain.DO[D[1]]; if a[2] == "": n._do(D[1]); return true
			for q in World.spots: if q[0] == a[2] and q[1].distance_squared_to(n.global_position) < 900.0 and not n.mgr.taken.has(q[1]): n._do(D[1], {a[2]: q}); return true
	return false
