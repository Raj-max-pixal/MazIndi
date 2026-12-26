class_name Neighbours
## The people next door. Ring their bell, or come when they ask you: a cup of tea, the family photos, help in the kitchen.
## Two blocks of flats in the housing colony with four flats each, and the house beside every house that is for rent or sale.
const FAM := [
	{"n": "Karthik", "look": "man_shirt", "top": Color(0.20, 0.46, 0.27), "faith": "Hindu", "with": ["woman_sari", "drink"], "dish": "f_sundal", "say": ["Come, come. The lift? There is no lift. That is why we are all so fit.", "The water came at five today. In this house that is news."]},
	{"n": "Basheer", "look": "man_shirt", "top": Color(0.85, 0.86, 0.88), "faith": "Muslim", "with": ["woman_salwar", "read"], "cook": "woman_salwar", "dish": "biryani", "say": ["You came! Sit. In our house nobody leaves hungry.", "Next door they keep Pongal for us, and we keep Eid biryani for them. The pots know the way alone."]},
	{"n": "Rosy", "look": "woman_kurta", "faith": "Christian", "with": ["man_formal", "read"], "dish": "cake", "say": ["Come in, the cake is just out. Second one. The first one we do not speak about.", "I correct forty notebooks every evening. Somebody wrote that the sun is a kind of dosa."]},
	{"n": "Harpreet", "look": "man_kurta", "faith": "Sikh", "with": ["woman_salwar", "drink"], "cook": "woman_elder", "dish": "f_paratha", "say": ["Oh ji, come in! One paratha. No, two. Nobody eats one.", "My mother asks if you are married. Do not answer, it only gets longer."]},
	{"n": "Lakshmi", "look": "woman_sari", "faith": "Hindu", "with": ["man_veshti", "read"], "dish": "f_idli", "say": ["You climbed all these stairs? Sit under the fan.", "My son is in Bangalore. He calls every Sunday to ask how to boil rice."]},
	{"n": "Mr Das", "look": "man_formal", "faith": "Hindu", "with": ["woman_elder", "drink"], "dish": "f_rasgulla", "say": ["Ah, a visitor! I have been waiting since 1994 to show somebody my stamps.", "At the bank they gave me a clock when I retired. It is always five minutes slow. So am I."]},
	{"n": "Meher", "look": "woman_salwar", "faith": "Muslim", "with": ["man_kurta", "drink"], "dish": "f_samosa", "say": ["Come in, take off your shoes, take a samosa. In this order.", "I repair radios. The whole street brings them. The whole street also stays for tea."]},
	{"n": "Thomas", "look": "man_lungi", "faith": "Christian", "with": ["woman_sari", "drink"], "cook": "woman_sari", "dish": "f_pazham", "say": ["Sit, sit. The rain is coming, my knee says so. The knee is better than the radio.", "I drove a bus for thirty years. At home I still say: move to the back, please."]}]
static func book() -> Dictionary: return GameState.more.get_or_add("nb", {"tea": {}, "help": {}, "inv": {}, "met": []})
## What the people wear. Karthik always comes in his green checked shirt.
static func dress(q: Dictionary) -> Dictionary:
	if not q.has("top"): return {}
	var w := People.who(q.look, hash(q.n), 38); if q.n == "Karthik": w["a"] = "check"; w["ai"] = 0
	return {"who": w, "top": q.top}
static func of(f: Dictionary, i := 0) -> int: return (absi(hash("%s%d%d" % [World.P.id, int(f.p[0]), int(f.p[2])])) + i) % FAM.size()
static func awake(k: int) -> String:      # "" when somebody opens
	var h := GameState.hour; if invited(k): return ""
	if h < 6.5 or h >= 22.0: return "\"Who is it at this hour? Come tomorrow, please!\""
	if absi(hash([k, GameState.day, int(h / 3.0)])) % 6 == 0: return "Nobody opens. A radio plays, but nobody is there."
	return ""
static func invited(k: int) -> bool: var q: Dictionary = book().inv; return q.size() > 0 and int(q.day) == GameState.day and int(q.fam) == k and String(q.place) == World.P.id
## A new day: now and then somebody asks you to come.
static func morning(main: Node) -> void:
	var B := book(); B.inv = {}; if B.met.is_empty() or GameState.day % 3 != 1: return
	var k := int(B.met[GameState.day % B.met.size()]); B.inv = {"day": GameState.day, "fam": k, "place": World.P.id}; var q: Dictionary = FAM[k]
	Phone.msg(q.n, "Come to our house today, any time. We made %s, and we made too much. Ring the bell." % Goods.info(q.dish).n.to_lower() if main else "")

# --- the staircase of the colony ----------------------------------------------------------------------------------
static func stairs(main: Node, p: Vector3, yaw: float, block: int) -> void:
	main.life.go_in({"t": "visit", "rk": "stairs", "n": "Staircase, block %s" % ["A", "B"][block], "p": [p.x, p.y, p.z], "yaw": yaw, "block": block})
	var R := main.life.room as RoomsHomes; if R == null: return
	if GameState.hour >= 6.5 and GameState.hour < 22.0: greet(main, R, 0, int(block) * 4)
## The door of flat i stands open and its owner stands there.
static func greet(main: Node, R: RoomsHomes, i: int, k: int) -> void:
	var D: DoorWood = R.doors[i]; D.turn(1.0, 0.5); if R.host and is_instance_valid(R.host): R.staff.erase(R.host); R.host.queue_free()
	var q: Dictionary = FAM[k % FAM.size()]; var o: Array = RoomsHomes.DOORS[i]; R.host = R._who(o[0] + Basis(Vector3.UP, o[1]) * Vector3(0.10, 0, -0.10), o[1], q.look, "", 0.0, dress(q)); R.host.player = main.player; R.set_meta("open", i)
static func fam_at(R: Interior, i: int) -> int: return (int(R.f.get("block", 0)) * 4 + i) % FAM.size()
static func ring(main: Node, i: int) -> void:
	var L: Life = main.life; var R := L.room as RoomsHomes; var k := fam_at(R, i); var o: Array = RoomsHomes.DOORS[i]
	if R.get_meta("open", -1) == i: _talk(main, k, _in.bind(main, k, R.f, i)); return
	main.house._ding(); L._do("point", 0.9, func(): _answer(main, R, i, k), o[0] + Basis(Vector3.UP, o[1]) * Vector3(0.45, 0, 0.75), float(o[1]) + PI)
static func _answer(main: Node, R: RoomsHomes, i: int, k: int) -> void:
	if not is_instance_valid(R) or main.life.room != R: return
	var no := awake(k); if no != "": GameState.toast.emit("At the door of %s" % FAM[k].n, no); return
	var was: int = R.get_meta("open", -1); if was >= 0: R.doors[was].turn(0.0, 0.4)
	greet(main, R, i, k); main.get_tree().create_timer(0.6, false).timeout.connect(func(): if main.life.room == R and not main.life.asking(): _talk(main, k, _in.bind(main, k, R.f, i)))
static func _talk(main: Node, k: int, come: Callable) -> void:
	var L: Life = main.life; var q: Dictionary = FAM[k]; var B := book(); if not k in B.met: B.met.append(k); Kin.warm(q.n, 0.02)
	var t: String = "There you are! Everything is on the table." if invited(k) else ("Yes? Oh, it is you, from the neighbourhood. Come in for a minute!" if Kin.love(q.n) < 0.75 else "It is you! Do not stand there, come in.")
	var o := [["Thank you, I will come in", func(): L.close(); come.call()], ["Is everything all right in the house?", func(): GameState.toast.emit(q.n, "\"%s\"" % q.say[GameState.day % 2])]]
	if Goods.count("sweets") > 0: o.append(["Give a box of sweets", func(): L.close(); Goods.take("sweets"); Kin.warm(q.n, 0.12); GameState.toast.emit(q.n, "\"For us? You should not have. Wait, I give you the box back with something in it.\"")])
	o.append(["I only wanted to say hello", L.close]); L.ask(q.n, t, o)
static func _in(main: Node, k: int, back: Dictionary, i: int) -> void:
	var f := back.duplicate(); f.merge({"rk": "nflat", "fam": k, "n": "%s's home" % FAM[k].n, "back": back, "door": i}, true); main.life.go_in(f); GameState.count("visited"); GameState.toast.emit("%s's home" % FAM[k].n, "Shoes stay at the door.")
## From the flat back to the stairs. true: the way out is done.
static func leaving(main: Node) -> bool:
	var L: Life = main.life; if L.room == null or L.room.kind != "nflat" or not L.room.f.has("back"): return false
	var i := int(L.room.f.door); var b: Dictionary = L.room.f.back; var k := int(L.room.f.fam); L.go_in(b); var o: Array = RoomsHomes.DOORS[i]; L.player.teleport(L.room.position + o[0] + Basis(Vector3.UP, o[1]) * Vector3(0, 0.05, 1.1), o[1]); greet(main, L.room, i, k); return true

# --- the house next to a house ------------------------------------------------------------------------------------
static func next_door(main: Node, f: Dictionary) -> void:
	var L: Life = main.life; var k := of(f); var p := Life.front(f, 0.5); main.house._ding(); var no := awake(k)
	L._do("point", 0.9, func():
		if no != "": GameState.toast.emit("Next door, at %s's" % FAM[k].n, no); return
		var q: Dictionary = FAM[k]; var w: Interior.Person = main.house._figure(q.look, main, p, float(f.yaw)); w.player = main.player; w.get_tree().create_timer(14.0, false).timeout.connect(w.queue_free)
		_talk(main, k, func(): L.go_in({"t": "visit", "rk": "nflat", "fam": k, "n": "%s's home" % q.n, "p": f.p, "yaw": f.yaw}); GameState.count("visited")))

# --- in the flat --------------------------------------------------------------------------------------------------
static func at_spot(main: Node, q: Array) -> bool:
	if not String(q[1]).begins_with("nb_"): return false
	if q[1] == "nb_bell": ring(main, int(q[3])); return true
	var L: Life = main.life; var R := L.room as RoomsHomes; var k := int(R.f.get("fam", 0)); var F: Dictionary = FAM[k]; var B := book(); var d := GameState.day
	match q[1]:
		"nb_talk": R.host.act = "talk"; L.ask(F.n, F.say[(d + int(GameState.hour)) % 2], [["Laugh with %s" % F.n, func(): L.close(); Kin.warm(F.n, 0.02); L._do("laugh", 1.6, Callable())], ["Is there anything I can do?", func(): L.close(); GameState.toast.emit(F.n, "\"In the kitchen, yes. There is always something in the kitchen.\"")], ["I have to go, thank you", L.close]])
		"nb_photos": Kin.warm(F.n, 0.01); L._do("look", 2.4, func(): GameState.toast.emit("Family photos", ["A wedding with four hundred guests. Nobody looks at the camera.", "A small boy on a big scooter, and his father's hand on it.", "Grandmother with all her grandchildren. She counts them every year.", "The first day in this house. Behind them the door, still without a bell."][(k + d) % 4]), q[0], PI)
		"nb_tea":
			var first: bool = int(B.tea.get(str(k), -1)) != d; B.tea[str(k)] = d; var big := invited(k)
			var after := func():
				main.living.drink(0.3); if not first: GameState.toast.emit("Another cup", "\"Drink, drink. Tea is not counted.\""); return
				GameState.hunger = maxf(0, GameState.hunger - (0.5 if big else 0.2)); Kin.warm(F.n, 0.10 if big else 0.05); Deeds.add(1); GameState.toast.emit("%s with %s" % [Goods.info(F.dish).n, F.n], "They asked, you came. The best plate in town." if big else "A cup of tea, a small plate and a long story.")
			L._do("drink", 4.0, after, R.sofa + Vector3(-0.04, 0, -0.45), -PI / 2, "Tea with %s" % F.n); L.busy["sit"] = 1.0
		"nb_help":
			if int(B.help.get(str(k), -1)) == d: GameState.toast.emit("The kitchen shines", "\"Enough for today. Sit down with us.\""); return true
			B.help[str(k)] = d; L._do("fill", 3.5, func(): Kin.warm(F.n, 0.08); Deeds.add(2); Goods.give(F.dish); GameState.toast.emit("You helped %s" % F.n, "%s, packed for the way home, is in your bag." % Goods.info(F.dish).n), q[0], PI / 2, "Cutting, stirring, washing up")
	return true
