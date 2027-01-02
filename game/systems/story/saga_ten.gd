class_name SagaTen
## Chapter 8: South. Nagercoil, a village festival, and the place where three seas meet.
const SONG := "radio_ta4"
const LOW := "song_night"
const FEAR := "song_tense"
const HOME := "song_flute"
static func steps(S: Saga) -> Array:
	var me := func() -> Vector3: return S.main.player.global_position
	return [
		{"k": "scene", "town": "nagercoil", "there": false, "out": S.main.spawn_point, "hour": 6.4, "wear": 10, "scene": wind.bind(S)},
		{"k": "drive", "town": "nagercoil", "hour": 6.8, "kind": "bike", "who": ["Surya"], "say": "South. Surya sits behind you and sings", "to": away.bind(S, 1, 700.0), "lines": [["Surya", "Have you ever seen so much wind?"], ["You", "You are singing out of tune."], ["Surya", "The wind is out of tune. I sing correctly."], ["Surya", "Brother. When this is over, I open my own workshop."], ["You", "What is it called?"], ["Surya", "\"Arjun and Brother\". He doesn't know it yet."]]},
		{"k": "scene", "town": "nagercoil", "there": false, "out": me, "hour": 1.5, "scene": festival.bind(S)},
		{"k": "go", "town": "nagercoil", "say": "Seven dancers, seven masks. Count them as you walk past", "hour": 1.8, "ready": func(): masks(S), "to": func(): return ring(S, 8.5, 0.0), "r": 2.2, "press": "Count again"},
		{"k": "go", "town": "nagercoil", "say": "EIGHT. Go. Do not run. Do not turn round", "hour": 1.9, "ready": func(): masks(S); after(S), "tick": walking.bind(S), "to": func(): return ring(S, 42.0, 1.1), "r": 3.0},
		{"k": "scene", "town": "nagercoil", "there": false, "out": me, "hour": 1.95, "scene": mask_off.bind(S)},
		{"k": "go", "town": "kanyakumari", "say": "Under the light. Go to the lighthouse", "hour": 3.6, "out": func(): return light_(S, 60.0), "to": func(): return light_(S, 9.0), "r": 4.0, "press": "Feel along the lowest stones"},
		{"k": "scene", "town": "kanyakumari", "there": false, "out": me, "hour": 4.0, "scene": ledger.bind(S)},
		{"k": "scene", "town": "kanyakumari", "there": false, "out": sunrise_.bind(S), "hour": 6.15, "scene": three_seas.bind(S)},
		{"k": "scene", "town": "kanyakumari", "there": false, "out": me, "hour": 7.0, "scene": his_voice.bind(S)},
	]
static func street(S: Saga, people: Dictionary, beats: Array) -> Dictionary: return SagaThree.street(S, people, beats)
static func away(S: Saga, i: int, want: float) -> Vector3:
	var k := "south%d" % i; if S.spots.has(k): return S.spots[k]
	var P := World.P; var a: Vector3 = S.main.player.global_position; var best := a; var bd := INF
	for n in 20:
		var an := n * TAU / 20.0; var q := P.roadside(a + Vector3(cos(an), 0, sin(an)) * want * 0.72, 1.0, 0.9); var r := P.route(a, q); var l := 0.0; for m in range(1, r.size()): l += r[m].distance_to(r[m - 1])
		if r.size() > 1 and absf(l - want) < bd: bd = absf(l - want); best = q
	S.spots[k] = best; return best
## Places round the square of the festival.
static func ring(S: Saga, r: float, a: float) -> Vector3:
	if not S.spots.has("square"): S.spots["square"] = S.main.player.global_position
	var k := "sq%d_%d" % [int(r), int(a * 10)]; if not S.spots.has(k): S.spots[k] = World.P.roadside((S.spots.square as Vector3) + Vector3(cos(a), 0, sin(a)) * r, 1.0, 0.9)
	return S.spots[k]
static func masks(S: Saga) -> void:
	var c := ring(S, 8.5, 0.0) + Vector3(0, 0, 0)
	for i in 8:
		var a := i * TAU / 8.0; var r := S.stand(["Ramesh", "Karthik", "Faizal", "Vicky", "Sathya", "Imran", "Bala", "Naveen"][i], c + Vector3(cos(a), 0, sin(a)) * 3.2, atan2(-cos(a), -sin(a))); r.act = "dance" if i < 7 else "fold"; mask(r, i)
## A painted festival mask: a round face of wood, two eyes, a red mouth.
static func mask(r: CharacterRig, i: int) -> void:
	var b := MeshBuilder.new(); var c: Color = [Color(0.85, 0.12, 0.08), Color(0.95, 0.72, 0.10), Color(0.10, 0.45, 0.30), Color(0.12, 0.25, 0.60)][i % 4] if i < 7 else Color(0.94, 0.93, 0.90)
	b.box("paint", Vector3(0, 0.02, 0), Vector3(0.20, 0.27, 0.03), c); b.box("paint", Vector3(0, 0.17, 0), Vector3(0.28, 0.06, 0.05), Color(0.95, 0.78, 0.20)); for x in [-0.05, 0.05]: b.box("paint", Vector3(x, 0.05, 0.018), Vector3(0.045, 0.028, 0.01), Color(0.02, 0.02, 0.02))
	b.box("paint", Vector3(0, -0.06, 0.018), Vector3(0.09, 0.022, 0.01), Color(0.02, 0.02, 0.02) if i == 7 else Color(0.95, 0.95, 0.90))
	var m := MeshInstance3D.new(); m.mesh = b.commit() if b.has_method("commit") else b.build(); var at := BoneAttachment3D.new(); at.bone_name = "head"; r.skel.add_child(at); at.add_child(m); m.position = Vector3(0, 0.10, 0.145)
static var _he: CharacterRig = null
static func after(S: Saga) -> void: _he = S.extra.back() if S.extra.size() > 0 else null; Sfx.play("step2", -6, 0.6)
## He comes as fast as you go, and stands as soon as you stand.
static func walking(dt: float, S: Saga) -> void:
	if not is_instance_valid(_he): return
	var d: Vector3 = (S.main.player.global_position - _he.global_position) * Vector3(1, 0, 1); var v: float = minf(Vector2(S.main.player.velocity.x, S.main.player.velocity.z).length(), 3.4) if d.length() > 4.0 else 0.0
	_he.act = ""; _he.global_position += d.normalized() * v * dt; _he.global_position.y = World.ground(_he.global_position); _he.rotation.y = atan2(d.x, d.z); _he.speed = v; _he.animate(dt)
static func light_(S: Saga, back_: float) -> Vector3:
	var p := Vector3.INF; for l in World.P.head.get("landmarks", []): if l.get("type", "") == "lighthouse": p = Vector3(l.p[0], l.p[1], l.p[2])
	if p == Vector3.INF: p = S.main.spawn_point()
	var k := "lh%d" % int(back_)
	if not S.spots.has(k):
		var to: Vector3 = ((S.main.spawn_point() as Vector3) - p) * Vector3(1, 0, 1); var q: Vector3 = p + to.normalized() * back_
		if back_ > 20.0: q = World.P.roadside(q, 1.0, 0.9)
		else: q.y = World.ground(q)
		S.spots[k] = q
	return S.spots[k]
static func sunrise_(S: Saga) -> Vector3: return SagaEight.sea(S, 5.0)

static func wind(S: Saga) -> Dictionary:
	return street(S, {"You": S.you(Vector3(-0.7, 0, 0.6), 0.4), "Surya": S.who("Surya", Vector3(0.7, 0, 0.9), -0.6)}, [
		{"card": "Chapter 8", "sub": "South", "T": 3.0, "music": [HOME, 0.24]}, {"wide": true, "T": 3.0}, {"w": "You", "t": "How did you get here before the train?"}, {"w": "Surya", "t": "I have a bike and no patience."}, {"w": "You", "t": "And Arjun?"}, {"w": "Surya", "t": "He has eaten. Two eggs. He asked for you, and then he pretended that he hadn't."}, {"near": "You", "T": 2.4}, {"w": "You", "t": "I know about the third door, Surya. All of it."}, {"near": "Surya", "T": 3.0}, {"w": "Surya", "t": "Then you know more than he does. He thinks his brother left him behind."}, {"w": "You", "t": "Nobody told him?"}, {"w": "Surya", "t": "I have tried for eight years. It never fits between two sentences."}])
static func festival(S: Saga) -> Dictionary:
	return street(S, {"You": S.you(Vector3(-0.6, 0, 0.6), 0.2), "Surya": S.who("Surya", Vector3(0.6, 0, 0.6), -0.2, {"act": "clap"}), "Paati": S.who("Paati", Vector3(1.9, 0, 1.6), -1.8)}, [
		{"card": "The night of the masks", "sub": "a village near Nagercoil", "T": 2.8, "music": ["song_chase", 0.24]}, {"wide": true, "T": 2.6}, {"w": "Surya", "t": "One plate of parotta. Then we go on. I promise."}, {"w": "Paati", "t": "Seven dancers, kanna. One for every day. Whoever sees an eighth should go home."}, {"w": "You", "t": "And what does the eighth want?"}, {"w": "Paati", "t": "He doesn't dance. He only looks whether you can count.", "f": func(): S.flag("masks")}])
static func mask_off(S: Saga) -> Dictionary:
	var brave := S.honest_() >= 0.5
	return street(S, {"You": S.you(Vector3(0, 0, 0.6), PI), "Naveen": S.who("Naveen", Vector3(0.2, 0, -1.9), 0.0)}, [
		{"near": "You", "T": 2.0, "music": [FEAR, 0.16]}, {"w": "You", "t": "(The drums stopped. Behind me somebody was breathing through wood.)", "mute": true}, {"w": "Naveen", "t": "You count well. Your father counted well too."}, {"near": "Naveen", "T": 2.2}, {"w": "Naveen", "t": "I am to ask you nicely once. Where is the book?"},
		{"w": "You", "t": "(He had a bandage on his forehead. Amma's pan.)", "mute": true, "opts": [["\"How is your head?\"", [{"w": "You", "t": "How is your head? My mother asks.", "f": func(): S.flag("mask", "laughed")}, {"near": "Naveen", "T": 2.4}, {"w": "Naveen", "t": "...Very funny."}]], ["\"Who are you without the mask?\"", [{"w": "You", "t": "How old were you when he gave you the first envelope?", "f": func(): S.flag("mask", "asked"); S.honest(0.05); S.flag("naveen_doubts")}, {"near": "Naveen", "T": 3.2}, {"w": "Naveen", "t": "Fourteen. Why do you ask that?"}, {"w": "You", "t": "Because Arjun was fifteen."}]]]}, {"snd": ["hit", 2, 1.2], "card": "", "sub": "Surya had not had time to finish his parotta.\nSo he had brought the tray." if brave else "Surya came with the tray. It was still full.", "dark": 0.94, "T": 4.4}, {"w": "Surya", "t": "THE BIKE! GO!", "f": func(): S.trust("Surya", 0.10); S.note("Naveen was fourteen")}])
static func ledger(S: Saga) -> Dictionary:
	return street(S, {"You": S.you(Vector3(0, 0, 0.6), 0.4, {"act": "kneel", "hold": "torch"})}, [
		{"card": "Kanyakumari", "sub": "where three seas meet", "T": 2.8, "music": [LOW, 0.14]}, {"near": "You", "T": 2.6}, {"card": "", "sub": "Third stone from the ground. It moved.\nWax cloth, string, and in it a book with a green back.", "dark": 0.92, "T": 5.4, "snd": ["hit", -12, 0.6]}, {"near": "You", "T": 2.2}, {"card": "", "sub": "Page after page in Appa's tidy hand. Names of children. Ages. Amounts.\nIt was my handwriting. I had it from him.", "dark": 0.94, "T": 6.4}, {"w": "You", "t": "(On the first page the company. I read the name three times.)", "mute": true}, {"card": "MANI TRANSPORT", "sub": "Vadapalani. Owner: M. Manivannan", "dark": 1.0, "T": 4.6, "snd": ["hit", -2, 0.4], "music": ["", 0.0], "f": func(): S.flag("knows_mani"); S.note("MANI. The tea. The bail. \"Here nobody gives you money for learning.\"")}, {"near": "You", "T": 3.6}, {"w": "You", "t": "(Fifty autos. I had driven one of them. I had brought him my notebook every evening, and he had said: tidy.)", "mute": true}])
static func three_seas(S: Saga) -> Dictionary:
	var came := S.has("she_came")
	return street(S, {"You": S.you(Vector3(-0.45, 0, 0.6), 0.2), "Yalini": S.who("Yalini", Vector3(0.5, 0, 0.6), -0.2)}, [
		{"wide": true, "T": 4.0, "music": [SONG, 0.24]}, {"w": "Yalini", "t": "I told your mother that I am buying milk. That was yesterday." if came else "He slept, your Arjun. So I took the night train. You didn't call for three hours."}, {"w": "You", "t": "I've found it. Everything stands in it."}, {"w": "Yalini", "t": "Later. Look. That happens only once a day."}, {"cam": [Vector3(-1.6, 1.5, -2.8), Vector3(0.1, 1.3, 4.0), 46, Vector3(-1.3, 1.5, -3.0)], "T": 4.6}, {"w": "You", "t": "Yalini..."}, {"w": "Yalini", "t": "If you now say..."}, {"see": {"You": "Yalini", "Yalini": "You"}, "near": "You", "T": 2.2}, {"w": "You", "t": "Since the third class. Since you said that the hero has to fetch water. I love you. I have only been very slow."}, {"near": "Yalini", "T": 4.0}, {"w": "Yalini", "t": "Eleven years."}, {"w": "You", "t": "I know."}, {"w": "Yalini", "t": "Eleven years, Rushan. I have made NINE FILMS about it!"}, {"pic": "album_05", "w": "Yalini", "t": "I love you too, you idiot.", "T": 5.0}, {"hug": ["You", "Yalini"], "cam": [Vector3(-1.8, 1.5, -2.4), Vector3(0, 1.3, 0.6), 36, Vector3(-1.4, 1.5, -2.6)], "T": 5.0, "f": func(): S.trust("Yalini", 0.2); S.flag("said_it"); S.note("I said it. 6:15 in the morning")}, {"part": ["You", "Yalini"], "T": 1.0}])
static func his_voice(S: Saga) -> Dictionary:
	return street(S, {"You": S.you(Vector3(-0.45, 0, 0.6), 0.2, {"hold": "phone", "act": "call"}), "Yalini": S.who("Yalini", Vector3(0.6, 0, 0.9), -1.2)}, [
		{"snd": ["ring", -4], "near": "You", "T": 2.0, "music": ["", 0.0]}, {"w": "Mani", "t": "Good morning, thambi. Is the sea beautiful?"}, {"near": "You", "T": 3.0, "music": [FEAR, 0.12]}, {"w": "You", "t": "Mani anna."}, {"w": "Mani", "t": "There is a little thing under every meter. Three dots. You know always where your autos are, and your boys."}, {"w": "You", "t": "You paid for me. You gave me work."}, {"w": "Mani", "t": "I gave all of them work. Who else did? Did the state? Did your inspector?"}, {"near": "You", "T": 2.6}, {"w": "Mani", "t": "You have my book. I have your friend. They took him out of the hospital an hour ago. He can't walk very well yet."}, {"w": "You", "t": "If you touch him..."}, {"w": "Mani", "t": "Where it began. Third door. Tonight. Bring the book, and bring your own notebook also. It is the better of the two."}, {"snd": ["beep", -2, 0.7], "near": "Yalini", "T": 2.4}, {"w": "Yalini", "t": "What does he want?"}, {"w": "You", "t": "Me. He has wanted me from the first day.", "f": func(): S.note("Tonight. The third door. He has Arjun")}, {"dark": 1.0, "cut": true, "card": "End of chapter 8", "sub": "South", "T": 3.4, "music": [SONG, 0.20]}, {"card": "", "sub": "\"The tea man? But he was nice, Appa!\"\n\"Yes,\" says Appa. \"That is how one does it.\"", "dark": 1.0, "T": 6.0}])
