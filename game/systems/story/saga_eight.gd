class_name SagaEight
## Chapter 6: The night at Besant Nagar. A friend between two beeps, and how much a night costs.
## The scene at the sea is a film scene: nothing is shown or named that could be copied, and a real help line stands after it.
const SONG := "radio_ta4"
const LOW := "song_night"
const FEAR := "song_tense"
const HOME := "song_flute"
const AUTO := SagaThree.AUTO
static func steps(S: Saga) -> Array:
	var me := func() -> Vector3: return S.main.player.global_position
	var hos := func() -> Vector3: return S.door("hospital")
	return [
		{"k": "scene", "in": "boys", "hour": 2.1, "wear": 13, "scene": cold_bed.bind(S)},
		{"k": "drive", "out": S.door.bind("boys"), "hour": 2.3, "kind": "auto", "tint": AUTO, "who": ["Surya"], "limit": 210.0, "say": "His phone stands still. Besant Nagar. HURRY", "to": SagaThree.far.bind(S, "boys", 15, 700.0), "late": func(): S.flag("came_late"), "lines": [["Surya", "It has not moved for twenty minutes."], ["You", "Perhaps he is eating somewhere."], ["Surya", "Arjun does not eat for twenty minutes."], ["You", "What did you two fight about yesterday?"], ["Surya", "About you. He wanted to tell you everything."], ["Surya", "THERE! Where the people stand!"]]},
		{"k": "scene", "there": false, "out": me, "hour": 2.5, "scene": crowd.bind(S)},
		{"k": "drive", "hour": 2.6, "kind": "auto", "tint": AUTO, "who": ["Arjun", "Surya"], "limit": 170.0, "say": "TO THE HOSPITAL", "to": hos, "late": func(): S.flag("red_lights"), "lines": [["Surya", "Keep your eyes open, Arjun! Look at me!"], ["Arjun", "First rule..."], ["You", "Don't talk!"], ["Arjun", "...don't touch my food."], ["Surya", "He is joking. He is joking, that is good. Drive!"], ["You", "(Every light was red. I did not see one of them.)"]]},
		{"k": "scene", "in": "hospital", "hour": 2.9, "scene": eighty.bind(S)},
		{"k": "scene", "in": "hospital", "hour": 4.5, "scene": twenty.bind(S)},
		{"k": "drive", "out": hos, "hour": 7.0, "kind": "auto", "tint": AUTO, "who": ["Divya", "Ramesh"], "say": "Ride, ride, ride. Nobody gets out without paying", "to": SagaThree.far.bind(S, "hospital", 16, 480.0), "lines": [["Ramesh", "You are the one with the flower shop! Look, she came back!"], ["Divya", "Why do you drive as if somebody is dying?"], ["You", "Because somebody is."], ["Ramesh", "...Keep the change, brother. All of it."]], "end": func(): S.note("Divya and Ramesh: keep the change", 2000)},
		{"k": "go", "say": "Loading work at the grocer's. Twelve sacks", "hour": 15.0, "to": S.door.bind("shop1"), "r": 4.0, "press": "Lift the first sack", "end": func(): S.main.player.rig.hold("parcel"); Sfx.play("step1", -4, 0.6)},
		{"k": "go", "say": "Carry it over. Eleven more wait", "ready": func(): S.main.player.rig.hold("parcel"), "to": func(): return sacks(S), "r": 2.2, "press": "Put it down. And the next. And the next", "end": func(): S.main.player.rig.hold(""); S.note("Twelve sacks", 600); GameState.energy = 0.25},
		{"k": "go", "say": "Night. Money is not enough. Walk round the temple", "hour": 2.4, "ready": func(): barefoot(S), "to": ring.bind(S, 0), "r": 2.6},
		{"k": "go", "say": "Once round for every year you have known him", "hour": 3.3, "to": ring.bind(S, 1), "r": 2.6},
		{"k": "go", "say": "The flower seller has come. She asks nothing", "hour": 4.4, "ready": func(): seller(S), "to": ring.bind(S, 2), "r": 2.6},
		{"k": "go", "say": "Your feet know the way now", "hour": 5.4, "to": ring.bind(S, 3), "r": 2.6},
		{"k": "go", "say": "It is getting light. One more", "hour": 6.2, "to": ring.bind(S, 0), "r": 2.6, "press": "Kneel down"},
		{"k": "scene", "there": false, "out": me, "hour": 6.4, "scene": hair.bind(S)},
		{"k": "scene", "out": S.door.bind("mani"), "hour": 2.1, "cut": "shaven", "scene": robbed.bind(S)},
		{"k": "go", "say": "Walk. It does not matter where", "hour": 3.6, "out": sea.bind(S, 46.0), "to": sea.bind(S, 7.0), "r": 4.0},
		{"k": "scene", "there": false, "out": me, "hour": 4.6, "scene": found_you.bind(S)},
		{"k": "drive", "out": S.door.bind("her"), "hour": 8.0, "kind": "auto", "tint": AUTO, "who": ["Paati"], "say": "Once more from zero", "to": hos, "lines": [["Paati", "You have no hair, kanna."], ["You", "I gave it away, Paati."], ["Paati", "Good. It grows again. Most things do."], ["Paati", "Here. Five hundred. I have no change, and I don't want any."]], "end": func(): S.note("Paati has no change", 500)},
		{"k": "scene", "in": "hospital", "hour": 11.0, "scene": visitors.bind(S)},
		{"k": "go", "in": "hospital", "room": "hospital", "say": "The ring! Stop him at the door", "limit": 14.0, "ready": func(): runs(S), "tick": fleeing, "to": func(): return S.room(at_door(S)), "r": 1.7, "press": "Hold Vicky", "end": func(): S.flag("held_vicky", true); Sfx.play("hit", 0, 0.8), "late": func(): S.flag("held_vicky", false)},
		{"k": "scene", "in": "hospital", "scene": corridor.bind(S)},
		{"k": "scene", "out": hos, "hour": 2.2, "scene": window.bind(S)},
		{"k": "scene", "in": "hospital", "hour": 3.0, "scene": the_hand.bind(S)},
	]
static func street(S: Saga, people: Dictionary, beats: Array) -> Dictionary: return SagaThree.street(S, people, beats)
static func room(S: Saga, people: Dictionary, beats: Array) -> Dictionary: return {"o": S.floor_(), "who": people, "beats": beats}
static func sacks(S: Saga) -> Vector3:
	if not S.spots.has("sacks"): S.spots["sacks"] = World.P.roadside(S.door("shop1") + Vector3(14, 0, 9), 1.0, 0.9)
	return S.spots.sacks
static func barefoot(S: Saga) -> void: S.main.player.rig.hold(""); GameState.toast.emit("The temple", "Somebody had said: whoever walks the whole night is heard")
## Four places round the block of the temple, or of the hospital where there is no temple on the map.
static func ring(S: Saga, k: int) -> Vector3:
	var n := "ring%d" % k; if S.spots.has(n): return S.spots[n]
	var c := S.door("hospital")
	var t: Dictionary = S.main.life.nearest("temple", c); if not t.is_empty(): var v := Life.at(t); if Vector2(v.x - c.x, v.z - c.z).length() < 1500.0: c = v
	var a := k * TAU / 4.0 + 0.5; S.spots[n] = World.P.roadside(c + Vector3(cos(a), 0, sin(a)) * 38.0, 1.0, 0.9); return S.spots[n]
static func seller(S: Saga) -> void: var p := ring(S, 1); S.stand("Paati", p + Vector3(1.2, 0, 1.0), -2.4)
## The dry sand, so many metres from the water.
static func sea(S: Saga, back_: float) -> Vector3:
	if not S.spots.has("shore"):
		var b: BoxRider = S.main.tales.box; b._find(); S.spots["shore"] = b._land if b._land != Vector3.INF else S.door("her") + Vector3(9, 0, 9); S.spots["inland"] = -Sea.out(b._sea).normalized() if b._sea != Vector3.INF else Vector3(0, 0, 1)
	var p: Vector3 = S.spots.shore + S.spots.inland * back_; p.y = World.ground(p); return p
static func bed(S: Saga, k: int) -> Vector3: var b: Vector3 = S.main.life.room.bed if S.main.life.room else Vector3(-3.2, 0.56, -2.0); return b + Vector3(k * 2.05, 0.04, 0.85)
static func at_door(S: Saga) -> Vector3:
	for s in S.main.life.room.spots: if s[1] == "exit": return s[0]
	return Vector3(0, 0, 3)
static var _vicky: CharacterRig = null
static func runs(S: Saga) -> void: _vicky = S.stand("Vicky", S.room(Vector3(-0.6, 0, 0.6)), 0.0); _vicky.set_meta("to", S.room(at_door(S))); Sfx.play("step0", 0, 1.3)
static func fleeing(dt: float) -> void:
	if not is_instance_valid(_vicky): return
	var to: Vector3 = _vicky.get_meta("to"); var d := to - _vicky.global_position; d.y = 0; if d.length() < 0.5: return
	_vicky.global_position += d.normalized() * minf(d.length(), 0.42 * dt); _vicky.rotation.y = atan2(d.x, d.z)

static func cold_bed(S: Saga) -> Dictionary:
	return room(S, {"You": S.you(Vector3(-0.4, 0, 3.0), -1.4), "Surya": S.who("Surya", Vector3(-1.8, 0, 2.4), 1.2, {"hold": "phone", "act": "scroll"})}, [
		{"card": "Chapter 6", "sub": "The night at Besant Nagar", "T": 3.0, "music": [FEAR, 0.10]}, {"w": "Surya", "t": "He went out at eleven. Without the jacket. He never goes without the jacket."}, {"w": "You", "t": "Did he say anything?"}, {"w": "Surya", "t": "\"If I don't come back, he may have my egg.\" I laughed."}, {"near": "You", "T": 2.6}, {"snd": ["beep", -4], "card": "", "sub": "UNKNOWN:  Rushan. Run.", "dark": 0.94, "T": 3.0}, {"w": "Surya", "t": "I have his phone on the map. Besant Nagar. It does not move."}, {"w": "You", "t": "Come.", "act": "point"}])
static func crowd(S: Saga) -> Dictionary:
	return street(S, {"You": S.you(Vector3(-2.4, 0, -1.6), 0.5), "Surya": S.who("Surya", Vector3(-3.2, 0, -2.0), 0.6), "Arjun": S.who("Arjun", Vector3(0.5, 0, 2.2), PI / 2, {"lie": 1.0}), "A man": S.who("Ramesh", Vector3(1.9, 0, 3.0), -2.0, {"act": "film", "hold": "phone"}), "A woman": S.who("The lady at the desk", Vector3(-1.4, 0, 3.8), 2.4, {"act": "film", "hold": "phone"}), "A boy": S.who("Vicky", Vector3(1.4, 0, 0.9), -0.9, {"act": "film", "hold": "phone"})}, [
		{"wide": true, "T": 2.8, "music": [LOW, 0.14]}, {"w": "You", "t": "(Eleven people. Eleven phones. Nobody was calling anybody.)", "mute": true}, {"go": {"You": Vector3(-0.9, 0, 1.45)}, "pace": 2.6, "T": 1.8, "wide": true}, {"pose": {"You": "kneel"}, "near": "You", "T": 2.0}, {"w": "You", "t": "Arjun. ARJUN! Look at me!"}, {"w": "Arjun", "t": "...You are late, bro.", "act": ""}, {"near": "Arjun", "T": 2.4}, {"w": "You", "t": "Who did this?"}, {"w": "Arjun", "t": "I said no. For the first time in eight years. ...It felt good."},
		{"w": "You", "t": "(They were still filming.)", "mute": true, "opts": [["\"PUT THE PHONES DOWN AND HELP!\"", [{"see": {"You": "A man"}, "pose": {"You": "shout"}, "w": "You", "t": "Put the phones down! HELP ME LIFT HIM!", "f": func(): S.flag("crowd", "helped"); S.honest(0.05)}, {"pose": {"A man": "", "A boy": ""}, "go": {"A man": Vector3(0.9, 0, 2.4)}, "T": 2.0, "wide": true}, {"w": "A man", "t": "...I'll take his legs. Sorry. Sorry, brother."}]], ["Lift him alone", [{"w": "You", "t": "Surya! His shoulder! Not the left one!", "f": func(): S.flag("crowd", "alone"); S.trust("Surya", 0.08)}, {"w": "You", "t": "(How did I know which one? I had heard it in our kitchen.)", "mute": true}]]]}, {"w": "Surya", "t": "The auto! GO!"}])
static func eighty(S: Saga) -> Dictionary:
	return room(S, {"You": S.you(Vector3(2.6, 0, 2.7), PI), "Surya": S.who("Surya", Vector3(1.7, 0, 3.0), 2.6), "The nurse": S.who("The lady at the desk", Vector3(3.4, 0, 0.75), 0.0)}, [
		{"wide": true, "T": 2.2, "music": [LOW, 0.10]}, {"w": "The nurse", "t": "He needs the operation tonight. Eighty thousand, half of it now."}, {"w": "You", "t": "Start. I bring it."}, {"w": "The nurse", "t": "Are you family?"}, {"near": "You", "T": 2.6}, {"w": "You", "t": "Yes."}, {"w": "The nurse", "t": "Name of the relation?"}, {"w": "You", "t": "Brother." if S.trust("Arjun") > 0.4 else "...He has nobody else."}, {"near": "Surya", "T": 2.2}, {"card": "", "sub": "In my pocket: ₹1,840 and a watch that goes wrong.", "dark": 0.9, "T": 4.0, "f": func(): S.note("Arjun's operation: 80,000 rupees")}, {"w": "You", "t": "Came too late? Or just in time?" if S.has("came_late") else "Is he in time?"}, {"w": "The nurse", "t": "Ask me in the morning."}])
static func twenty(S: Saga) -> Dictionary:
	return room(S, {"You": S.you(Vector3(1.6, 0, 2.8), 0.6), "Yalini": S.who("Yalini", Vector3(2.7, 0, 3.0), -1.8, {"hold": "bag"})}, [
		{"near": "You", "T": 2.2, "music": [SONG, 0.14]}, {"w": "Yalini", "t": "Twenty thousand. Don't say no. I don't have the strength to argue with you too."}, {"w": "You", "t": "That is your film."}, {"w": "Yalini", "t": "It was a film. He is a person. That was easy arithmetic."}, 
		{"w": "You", "t": "(The bag was her whole year.)", "mute": true, "opts": [["Take it, and say thank you", [{"w": "You", "t": "Thank you. I write it down. With the date.", "f": func(): S.flag("her_money", "thanks"); S.trust("Yalini", 0.06)}]], ["\"I can't take that.\"", [{"w": "You", "t": "I can't take that.", "f": func(): S.flag("her_money", "refused")}, {"w": "Yalini", "t": "Then don't take it. Hold it for a moment, while I go to the cash desk."}]]]},
		{"w": "You", "t": "You don't even like him."}, {"near": "Yalini", "T": 2.6}, {"w": "Yalini", "t": "He asked your mother for a photograph. Nobody who is only bad does that."}, {"hold": {"Yalini": ""}, "bond": ["Yalini", 0.62, 0.76], "T": 3.2, "f": func(): S.note("Yalini's camera money. She never mentioned it again", 20000); S.trust("Yalini", 0.06)}])
static func hair(S: Saga) -> Dictionary:
	return street(S, {"You": S.you(Vector3(0, 0, 0.6), 0.0, {"act": "kneel"}), "The barber of the temple": S.who("Vaappa", Vector3(0.9, 0, 0.1), -1.0)}, [
		{"card": "", "sub": "Around the temple the city woke up. Milk, newspapers, the first bus.\nNobody asked me why I had no shoes.", "dark": 0.86, "T": 5.0, "music": [HOME, 0.20]}, {"wide": true, "T": 2.6}, {"w": "The barber of the temple", "t": "Everything, thambi? You have nice hair."}, {"w": "You", "t": "Everything."}, {"w": "The barber of the temple", "t": "For whom?"}, {"near": "You", "T": 2.8}, {"w": "You", "t": "For somebody who owes me an egg."}, {"card": "", "sub": "It fell on the stone without a sound. I felt the wind on my head, for the first time since I was three.", "dark": 0.9, "T": 5.0, "f": func(): S.flag("bald"); S.note("I gave my hair")}])
static func robbed(S: Saga) -> Dictionary:
	return street(S, {"You": S.you(Vector3(0, 0, 0.6), 0.3, {"hold": "bag"}), "A man": S.who("Bala", Vector3(-1.6, 0, -2.6), 0.5), "Another man": S.who("Naveen", Vector3(1.4, 0, -2.9), -0.4)}, [
		{"card": "Two days later", "sub": "₹43,600 in a plastic bag", "T": 2.8, "music": [FEAR, 0.12]}, {"wide": true, "T": 2.0}, {"go": {"A man": Vector3(-0.5, 0, -0.1), "Another man": Vector3(0.6, 0, -0.1)}, "pace": 2.4, "T": 1.4, "near": "You"}, {"snd": ["hit", 0, 0.8], "card": "", "sub": "It took four seconds.", "dark": 1.0, "T": 3.0, "music": ["", 0.0], "hold": {"You": ""}, "hide": ["A man", "Another man"]}, {"pose": {"You": "kneel"}, "near": "You", "T": 3.4}, {"w": "You", "t": "(Not the money. I thought of the sacks. I thought of every single sack.)", "mute": true, "f": func(): GameState.coins = 40; S.note("Robbed. 43,600"); Sfx.play("step2", -10, 0.7)}])
static func found_you(S: Saga) -> Dictionary:
	return street(S, {"You": S.you(Vector3(0, 0, 0.6), 0.0, {"sit": 1.0, "drop": 0.42, "act": "sit_knee"}), "Yalini": S.who("Yalini", Vector3(0.8, 0, -7.0), 0.0)}, [
		{"card": "Marina", "sub": "", "T": 2.0, "music": [LOW, 0.10]}, {"wide": true, "T": 4.0}, {"w": "You", "t": "(The sea does not ask for eighty thousand. It does not ask anything.)", "mute": true}, {"near": "You", "T": 3.0}, {"w": "You", "t": "(I thought: without me it would be quieter for all of them.)", "mute": true}, {"go": {"Yalini": Vector3(0.75, 0, 0.1)}, "pace": 3.0, "wide": true, "T": 2.6}, {"w": "Yalini", "t": "RUSHAN!"}, {"see": {"You": "Yalini", "Yalini": "You"}, "near": "Yalini", "T": 2.0}, {"w": "Yalini", "t": "Three hours! I ran along this whole beach! Do you know how long this beach is?!", "act": "argue"}, {"w": "You", "t": "I lost it. Everything. Again."}, {"w": "Yalini", "t": "MONEY! You lost money! And I? What would I have lost, you idiot?!"}, {"near": "You", "T": 3.0}, {"w": "You", "t": "I am so tired, Yalini."}, {"near": "Yalini", "T": 2.6}, {"w": "Yalini", "t": "Then be tired here. Beside me. Nobody has to be strong at half past four."}, {"sit": {"Yalini": 1.0}, "put": {"Yalini": [Vector3(0.55, 0, 0.6), -0.2]}, "bond": ["Yalini", 0.56, 0.84], "T": 4.6, "music": [SONG, 0.20]}, {"w": "Yalini", "t": "You call me. The next time it is quiet in your head like that, you call me. At any hour. Promise."}, {"w": "You", "t": "I promise."}, {"cam": [Vector3(-2.6, 1.3, -3.6), Vector3(0.3, 0.8, 1.4), 44, Vector3(-2.1, 1.4, -3.9)], "T": 4.6}, {"card": "You are not alone with it", "sub": "If you ever feel as Rushan does in this scene: talk to somebody, today.\nIndia: Tele-MANAS 14416, free, day and night, also in Tamil.\nElsewhere: findahelpline.com", "dark": 0.96, "T": 9.0, "f": func(): S.trust("Yalini", 0.12); S.note("I promised: I will call")}])
static func visitors(S: Saga) -> Dictionary:
	return room(S, {"You": S.you(bed(S, 0) * Vector3(1, 0, 1) + Vector3(1.0, 0, 0.9), 0.4), "Arjun": S.who("Arjun", bed(S, 0), PI, {"lie": 1.0}), "Vicky": S.who("Vicky", Vector3(-0.6, 0, 0.6), -2.4)}, [
		{"wide": true, "T": 2.6, "music": [LOW, 0.12]}, {"w": "The nurse", "t": "Somebody has paid the rest. An old man, in cash. He wrote his name with a full stop."}, {"near": "You", "T": 2.6}, {"w": "You", "t": "(Appa was free. Or somebody wanted me to believe it.)", "mute": true}, {"w": "Vicky", "t": "Terrible thing, bro. Who does something like that?"}, {"near": "Vicky", "T": 2.2}, {"card": "", "sub": "On his right hand a ring with a broken edge.\nOn Arjun's cheek the same edge.", "dark": 0.90, "T": 4.6, "snd": ["hit", -10, 0.5]}, {"w": "You", "t": "Where did you get that scratch on your ring?"}, {"w": "Vicky", "t": "...From a door."}, {"w": "You", "t": "Show me the door."}, {"w": "Vicky", "t": "I have to go.", "f": func(): S.note("Vicky's ring")}])
static func corridor(S: Saga) -> Dictionary:
	var held := S.has("held_vicky"); var d := at_door(S); var c := Vector3(clampf(d.x, -2.0, 2.0), 0, d.z - 1.4)
	return room(S, {"You": S.you(c + Vector3(-0.5, 0, 0), PI / 2), "Vicky": S.who("Vicky", c + Vector3(0.5, 0, 0), -PI / 2), "The nurse": S.who("The lady at the desk", c + Vector3(1.9, 0, -1.2), -1.0)}, [
		{"w": "You", "t": "YOU HIT HIM! He shared his rice with you!", "act": "argue", "music": [FEAR, 0.14]} if held else {"w": "Vicky", "t": "Let go of the door! They would have taken MY sister, you understand?", "act": "argue", "music": [FEAR, 0.14]}, {"snd": ["hit", 0, 1.0], "card": "", "sub": "I had a fist. I had always written in the exam: proportionate force.", "dark": 0.9, "T": 4.0},
		{"w": "You", "t": "(He did not even lift his hands.)", "mute": true, "opts": [["Hit him", [{"snd": ["hit", 2, 0.9], "pose": {"Vicky": "stagger"}, "near": "You", "T": 1.8, "f": func(): S.flag("vicky", "hit"); S.honest(-0.08)}, {"w": "You", "t": "(It did not help. Not for one second.)", "mute": true}]], ["Let the fist fall", [{"near": "You", "T": 2.6, "f": func(): S.flag("vicky", "spared"); S.honest(0.10)}, {"w": "You", "t": "Who gave the order?"}, {"w": "Vicky", "t": "I don't know his face, bro. Nobody does. There is only ever tea on the table."}, {"near": "You", "T": 2.0, "f": func(): S.note("Vicky: nobody knows his face. There is only ever tea on the table")}]]]}, {"w": "The nurse", "t": "OUT! Both of you! This is a hospital!", "act": "point"}])
static func window(S: Saga) -> Dictionary:
	return street(S, {"You": S.you(Vector3(0, 0, 0.6), PI, {"act": "lookup"}), "Yalini": S.who("Yalini", Vector3(1.0, 0, 0.9), -2.6)}, [
		{"wide": true, "T": 2.8, "music": [HOME, 0.16]}, {"w": "You", "t": "Second window from the left. They turned his lamp down."}, {"w": "Yalini", "t": "What do you say to him?"}, {"near": "You", "T": 2.6}, {"w": "You", "t": "That I have kept his egg."}, {"pose": {"You": "greet"}, "near": "You", "T": 3.4}, {"w": "You", "t": "(I am not good at praying. I only said his name, as one knocks on a door.)", "mute": true}])
static func the_hand(S: Saga) -> Dictionary:
	return room(S, {"Arjun": S.who("Arjun", bed(S, 0), PI, {"lie": 1.0}), "Surya": S.who("Surya", bed(S, 0) * Vector3(1, 0, 1) + Vector3(1.0, 0, 0.6), -2.2, {"sit": 1.0})}, [
		{"snd": ["beep", -14, 1.2], "wide": true, "T": 2.2}, {"snd": ["beep", -14, 1.2], "near": "Arjun", "T": 2.4}, {"card": "", "sub": "His hand moved. Two fingers. As if they were looking for a card.", "dark": 0.88, "T": 4.6, "music": [HOME, 0.14]}, {"w": "Surya", "t": "...Brother? BROTHER! NURSE!"}, {"cam": [bed(S, 1) * Vector3(1, 0, 1) + Vector3(0.2, 1.7, 2.2), bed(S, 2), 38, bed(S, 1) * Vector3(1, 0, 1) + Vector3(0.3, 1.6, 1.9)], "T": 3.0}, {"card": "", "sub": "And in the third bed, for weeks without a name, the man from the warehouse opened his eyes.\n\"Is the driver here?\" he said. \"The polite one?\"", "dark": 0.90, "T": 6.4, "f": func(): S.flag("arjun_lives"); S.note("The man from the warehouse is awake. He asks for me")}, {"dark": 1.0, "cut": true, "card": "End of chapter 6", "sub": "INTERMISSION", "T": 4.0, "music": [SONG, 0.20]}, {"card": "", "sub": "\"Appa, is Arjun uncle dead?\"\nThe candle goes out.", "dark": 1.0, "T": 5.4, "music": ["", 0.0]}, {"card": "", "sub": "\"...Appa?\"", "dark": 1.0, "T": 3.0}])
