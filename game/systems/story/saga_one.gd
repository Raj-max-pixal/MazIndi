class_name SagaOne
## Chapter 1, part 1: Bengaluru. After the author's own pages in "story list/original", with the gaps closed (see "2 what was repaired").
const SONG := "radio_ta4"           # the theme of the two
const HOME := "radio_ta7"
static func steps(S: Saga) -> Array:
	var bed := func() -> Array: return [S.room(Vector3(-2.3, 0.05, -1.6)), 0.0]
	var gate := func() -> Vector3: return S.spots.her
	return [
		{"k": "scene", "in": "home", "hour": 2.5, "wear": 13, "scene": balcony.bind(S)},
		{"k": "scene", "in": "home", "hour": 7.2, "wear": 53, "put": bed, "scene": morning.bind(S)},
		{"k": "go", "say": "Find your blue shirt: Nila hid it. Look in the steel cupboard", "room": "home", "in": "home", "to": func(): return S.room(Vector3(-5.5, 0, -0.9)), "r": 1.7, "press": "Open the steel cupboard"},
		{"k": "scene", "in": "home", "scene": shirt.bind(S)},
		{"k": "go", "wear": 4, "say": "Breakfast: go to the kitchen", "room": "home", "in": "home", "to": func(): return S.room(Vector3(4.0, 0, 2.6)), "r": 1.6},
		{"k": "scene", "in": "home", "scene": breakfast.bind(S)},
		{"k": "go", "say": "Practise in front of the mirror by the wardrobe", "room": "home", "in": "home", "to": func(): return S.room(Vector3(-1.1, 0, -3.4)), "r": 1.6, "press": "Stand straight"},
		{"k": "scene", "in": "home", "scene": mirror.bind(S)},
		{"k": "go", "say": "Yalini is at her gate. Go and see her", "hour": 9.5, "to": gate, "r": 3.2},
		{"k": "scene", "out": gate, "scene": police_officer.bind(S)},
		{"k": "go", "say": "Home again: the old cupboard has to be cleaned", "room": "home", "to": func(): return S.room(Vector3(-5.5, 0, -0.9)), "r": 1.7, "press": "Take out the old box"},
		{"k": "scene", "in": "home", "hour": 15.5, "scene": box.bind(S)},
		{"k": "scene", "out": gate, "hour": 16.0, "wear": 51, "ready": func(): S.child(), "scene": action.bind(S)},
		{"k": "go", "say": "You are the hero of her film: run home for water", "ready": func(): S.child(); girl_waits(S), "to": func(): return Life.front(S.places.home), "limit": 50.0, "r": 2.6, "end": func(): S.flag("fast"), "late": func(): GameState.toast.emit("Too slow, hero!", "She waits anyway.")},
		{"k": "go", "say": "Bring her the water", "ready": func(): S.child(); girl_waits(S); S.main.player.rig.hold("bottle"), "to": gate, "limit": 55.0, "r": 3.0},
		{"k": "scene", "out": gate, "ready": func(): S.child(), "scene": knee.bind(S)},
		{"k": "scene", "out": gate, "hour": 1.85, "wear": 4, "ready": func(): S.grown(), "scene": chennai.bind(S)},
		{"k": "scene", "in": "home", "hour": 16.6, "scene": both_call.bind(S)},
		{"k": "go", "say": "Buy Appa's medicine", "any": false, "to": func(): return chemist(S), "limit": 240.0, "r": 3.0, "press": "Buy the tablets · ₹120", "end": func(): S.note("Appa's tablets", -120); S.flag("medicine"), "late": func(): GameState.toast.emit("Closed", "You have to bring half a strip from the neighbour."), "skip_if": "to_her"},
		{"k": "go", "say": "Run! Yalini is waiting at her gate", "to": gate, "limit": 200.0, "r": 3.2, "late": func(): S.main.player.teleport(S.spots.her, 0.0)},
		{"k": "scene", "out": gate, "hour": 1.9, "scene": quarrel.bind(S)},
		{"k": "scene", "in": "home", "hour": 8.0, "wear": 53, "scene": three_days.bind(S)},
		{"k": "go", "say": "Walk past her gate", "hour": 8.2, "out": func(): return Life.front(S.places.home), "to": gate, "r": 5.0},
		{"k": "scene", "out": gate, "scene": nobody_speaks.bind(S)},
		{"k": "scene", "in": "home", "hour": 2.2, "scene": behind_door.bind(S)},
		{"k": "scene", "in": "home", "hour": 7.5, "wear": 32, "scene": decision.bind(S)},
		{"k": "go", "say": "Pack your bag: six things, no more", "room": "home", "in": "home", "to": func(): return S.room(Vector3(-2.6, 0, -2.2)), "r": 1.7, "press": "Pack the bag", "end": func(): pass},
		{"k": "scene", "in": "home", "scene": packing.bind(S)},
		{"k": "scene", "in": "home", "hour": 2.1, "scene": last_evening.bind(S)},
		{"k": "scene", "in": "home", "hour": 6.3, "wear": 83, "scene": goodbye.bind(S)},
		{"k": "go", "say": "One last look at her house", "hour": 6.5, "out": func(): return Life.front(S.places.home), "ready": func(): S.main.player.rig.hold("bag"), "to": gate, "r": 4.0},
		{"k": "scene", "out": gate, "scene": last_look.bind(S)},
		{"k": "scene", "out": gate, "scene": train.bind(S)},
		{"k": "scene", "town": "chennai", "out": func(): return station(S), "hour": 18.1, "scene": arrival.bind(S)},
		{"k": "go", "town": "chennai", "say": "Carry the bags and stay with Yalini", "ready": func(): walk_with(S), "to": func(): return ahead(S), "r": 3.0, "limit": 150.0, "tick": func(dt): keep_up(S, dt)},
		{"k": "scene", "town": "chennai", "out": func(): return ahead(S), "there": false, "hour": 2.3, "scene": city_lights.bind(S)},
	]
static func s_(S: Saga, people: Dictionary, beats: Array) -> Dictionary: return {"o": S.floor_(), "who": people, "beats": beats}
## A scene in the street, with room to walk.
static func street(S: Saga, people: Dictionary, beats: Array, near := "her") -> Dictionary: return {"o": FilmScene.open_spot(S.main, S.spots.get(near, S.main.player.global_position), 10.0, 3.0, 30.0, 0.12), "who": people, "beats": beats}
static func chemist(S: Saga) -> Vector3:
	var f: Dictionary = S.main.life.nearest("pharmacy", Life.front(S.places.home)); if f.is_empty(): f = S.main.life.nearest("hospital", Life.front(S.places.home))
	if f.is_empty(): f = S.main.life.nearest("grocery", Life.front(S.places.home))
	return Life.front(f) if not f.is_empty() else World.P.roadside(Life.front(S.places.home) + Vector3(120, 0, 40), 1.0, 0.8)
static func station(S: Saga) -> Vector3: var f: Dictionary = S.main.life.nearest("rail", S.main.spawn_point()); return Life.front(f, 4.0) if not f.is_empty() else S.main.spawn_point()
static func girl_waits(S: Saga) -> void: S.stand("Girl", S.spots.her, 0.0, 0.62).sit = 1.0

# --- the frame -------------------------------------------------------------------------------------------------------
static func balcony(S: Saga) -> Dictionary:
	return s_(S, {"You": S.you(Vector3(-1.2, 0, 2.6), -PI / 2, {"hold": "torch"}), "Ilan": S.who("Boy", Vector3(-2.3, 0, 2.2), PI / 2), "Mithra": S.who("Girl", Vector3(-2.3, 0, 3.1), PI / 2)}, [
		{"card": "MULTIMAX presents", "T": 2.6, "music": [SONG, 0.30]}, {"card": "MAZINDI", "sub": "a story of two houses, one friend and a third door", "T": 3.4},
		{"card": "Thirteen years from now", "sub": "Bengaluru, a power cut", "T": 2.6}, {"wide": true, "dark": 0.42, "see": {"You": "Ilan", "Ilan": "You", "Mithra": "You"}, "T": 2.4},
		{"w": "Ilan", "t": "Appa, the current is gone again.", "dark": 0.38}, {"w": "You", "t": "Then we have time. Sit. What shall I tell you?", "dark": 0.38}, {"w": "Mithra", "t": "Tell us about Arjun uncle.", "dark": 0.38}, {"near": "You", "T": 2.6, "dark": 0.38, "music": [SONG, 0.16]},
		{"w": "You", "t": "For that I have to begin with a different house. With a shirt. And with a girl who shouted Action.", "dark": 0.38}, {"card": "Chapter 1", "sub": "The memories we left behind", "T": 3.4}])

# --- the house -------------------------------------------------------------------------------------------------------
static func morning(S: Saga) -> Dictionary:
	return s_(S, {"You": S.you(Vector3(-3.05, 0, -3.7), PI / 2, {"sit": 1.0, "act": "sit_knee"}), "Nila": S.who("Nila", Vector3(-1.0, 0, -0.5), -2.2)}, [
		{"card": "Bengaluru", "sub": "a Tuesday, seven in the morning", "T": 2.6, "music": [HOME, 0.30]}, {"go": {"Nila": Vector3(-2.0, 0, -2.9)}, "pace": 1.7, "near": "You", "T": 1.8},
		{"w": "Nila", "t": "Anna! Wake up!", "act": "shout"}, {"w": "You", "t": "Please, five minutes."}, {"w": "Nila", "t": "You said five minutes yesterday also!", "act": "argue"}, {"w": "You", "t": "Then today is the sixth minute."},
		{"pose": {"Nila": "throw"}, "snd": ["click", -6, 0.5], "wide": true, "T": 1.0}, {"w": "Nila", "t": "That was your pillow. Next comes the water.", "act": "laugh"}, {"t": "Both of you! Stop fighting and come for breakfast!", "w": "Amma"},
		{"w": "You", "t": "Where is my blue shirt?"}, {"w": "Nila", "t": "Which blue shirt? I am only a poor student.", "act": "shy"}, {"go": {"Nila": Vector3(-0.9, 0, -0.4)}, "pace": 2.2, "sit": {"You": 0.0}, "pose": {"You": "stretch", "Nila": ""}, "T": 2.0}])
static func shirt(S: Saga) -> Dictionary:
	var a := [Vector3(-3.2, 1.5, -2.2), Vector3(-5.45, 1.15, -1.4), 48, Vector3(-3.35, 1.5, -2.1)]; var b := [Vector3(-3.9, 1.55, -1.5), Vector3(-5.35, 1.42, -0.7), 32, Vector3(-4.0, 1.55, -1.45)]
	return s_(S, {"You": S.you(Vector3(-5.35, 0, -0.65), -PI / 2), "Nila": S.who("Nila", Vector3(-5.6, 0, -2.2), 0.15)}, [
		{"pose": {"You": "haul"}, "cam": a, "T": 1.6}, {"pose": {"You": ""}, "cam": b, "w": "You", "t": "Under your dance costume. Folded. With ink on the sleeve."}, {"see": {"You": "Nila", "Nila": "You"}, "cam": a, "w": "Nila", "t": "Police officers do not look at sleeves. They look at clues.", "act": "laugh"},
		{"cam": b, "w": "You", "t": "The clue is standing in front of me."}, {"cam": a, "w": "Nila", "t": "I have told the whole college that my brother will be an inspector. Do not make me a liar."}, {"cam": b, "T": 1.8}])
static func breakfast(S: Saga) -> Dictionary:
	return s_(S, {"You": S.you(Vector3(3.2, 0, 3.75), PI / 2, {"sit": 1.0, "act": "eat"}), "Nila": S.who("Nila", Vector3(4.0, 0, 4.55), PI, {"sit": 1.0, "act": "eat"}), "Appa": S.who("Appa", Vector3(4.75, 0, 2.75), -0.7, {"hold": "cup"}), "Amma": S.who("Amma", Vector3(5.5, 0, 3.9), -PI / 2)}, [
		{"wide": true, "T": 2.6, "music": [HOME, 0.24]}, {"w": "Amma", "t": "Eat slowly. Nobody is arresting you.", "act": "offer"}, {"w": "Nila", "t": "Not yet!", "act": "laugh"}, {"w": "Appa", "t": "How is your preparation going?"},
		{"w": "You", "t": "Going well, Appa. I need a little more time."}, {"w": "Appa", "t": "Take your time. But whatever you choose, become a good human being first."}, {"near": "You", "T": 2.2}, {"w": "Amma", "t": "And before that, become a human being who washes his plate."}, {"wide": true, "pose": {"Nila": "laugh", "Appa": "laugh"}, "T": 2.2}])
static func mirror(S: Saga) -> Dictionary:
	var wrong := func(a: String) -> Array: return [{"w": "Amma", "t": a, "act": "laugh"}]
	return s_(S, {"You": S.you(Vector3(-1.1, 0, -3.4), PI / 2), "Amma": S.who("Amma", Vector3(-2.6, 0, -1.9), 2.4)}, [
		{"pose": {"You": "collar"}, "near": "You", "T": 2.2}, {"w": "You", "t": "Good morning. Sub-Inspector Rushan. Your papers, please.", "act": "salute"}, {"w": "Amma", "t": "First show me the papers of this room, Inspector sir. Look at that bed!", "act": "laugh"}, {"see": {"You": "Amma"}, "pose": {"You": ""}, "w": "You", "t": "Amma! Knock first!"},
		{"w": "Amma", "t": "I will ask you three questions. Your father did it too, before his interview."},
		{"w": "Amma", "t": "A child is lost in the market. What do you do first?", "opts": [["Kneel down, ask the name, stay beside the child", [{"w": "Amma", "t": "Good. First the child, then the paper.", "f": func(): S.honest(0.03); S.flag("q1")}]], ["Write the report", wrong.call("And who holds the child's hand? The pen?")], ["Search the market alone", wrong.call("Then two are lost. You and the child.")]]},
		{"w": "Amma", "t": "A rich man's son drives through the red light and laughs. Now?", "opts": [["A fine, the same as for everybody", [{"w": "Amma", "t": "The same as for everybody. Remember that sentence.", "f": func(): S.honest(0.04); S.flag("q2")}]], ["I let him go, his father is powerful", [{"w": "Amma", "t": "Then take off the uniform. It is too big for you.", "f": func(): S.honest(-0.04)}]], ["I shout at him", wrong.call("Shouting costs nothing. That is why it is worth nothing.")]]},
		{"w": "Amma", "t": "And if the thief is somebody you love?", "opts": [["I would arrest him", [{"w": "You", "t": "I would arrest him. And then sit outside his cell."}, {"w": "Amma", "t": "You answer fast. Life asks that one slowly.", "f": func(): S.flag("q3", "arrest")}]], ["I would ask him why first", [{"w": "You", "t": "I would ask him why. First."}, {"w": "Amma", "t": "Hm. That answer will cost you something one day.", "f": func(): S.flag("q3", "why")}]], ["I don't know", [{"w": "You", "t": "I don't know, Amma."}, {"w": "Amma", "t": "That was the best answer of today.", "f": func(): S.flag("q3", "open"); S.honest(0.02)}]]]},
		{"near": "You", "T": 2.0, "music": [HOME, 0.14]}])

# --- two houses ------------------------------------------------------------------------------------------------------
static func police_officer(S: Saga) -> Dictionary:
	return street(S, {"You": S.you(Vector3(-1.9, 0, 0), PI / 2), "Yalini": S.who("Yalini", Vector3(1.2, 0, 1.5), -1.8, {"act": "akimbo"})}, [
		{"w": "Yalini", "t": "Hey, police officer!", "act": "wave"}, {"go": {"You": Vector3(0.1, 0, 0.9)}, "see": {"Yalini": "You"}, "T": 1.6, "music": [SONG, 0.20]}, {"w": "You", "t": "Not yet, madam director."}, {"w": "Yalini", "t": "Your shirt has ink on the sleeve."}, {"w": "You", "t": "It is evidence."},
		{"w": "Yalini", "t": "I wrote a new scene. A boy lives next door, and he never says what he thinks.", "act": "talk"}, {"w": "You", "t": "Sounds boring. What happens?"}, {"w": "Yalini", "t": "Nothing. That is the sad part."}, {"near": "You", "T": 2.2}, {"w": "You", "t": "I have class."}, {"w": "Yalini", "t": "See? Exactly like him.", "act": "laugh"}])
static func box(S: Saga) -> Dictionary:
	return s_(S, {"You": S.you(Vector3(-4.6, 0, -1.3), 1.0, {"act": "sit_knee", "sit": 1.0, "drop": 0.80})}, [
		{"near": "You", "T": 2.2, "music": [SONG, 0.20]}, {"w": "You", "t": "My first report card. Why does she keep this?"}, {"pose": {"You": "read"}, "T": 2.0, "near": "You"}, {"w": "You", "t": "School day. We did not win. We did not care."}, {"w": "You", "t": "She wrote the story, and I had to be the hero. Again."}, {"dark": 1.0, "T": 1.0}, {"card": "Thirteen years earlier", "sub": "the same street", "T": 2.6},
		{"pic": "kid_00", "w": "You", "t": "(An old tyre was our car. Whoever lost had to carry it home.)", "mute": true, "T": 3.8}, {"pic": "kid_01", "w": "You", "t": "(When it rained we had a harbour.)", "mute": true, "T": 3.8}, {"pic": "kid_02", "w": "You", "t": "(She cheated at marbles. I let her.)", "mute": true, "T": 3.8}, {"pic": "kid_04", "w": "You", "t": "(One ice for two. She always said she only wanted to try it.)", "mute": true, "T": 3.8}, {"pic": "kid_05", "w": "You", "t": "(On the roof she held the kite and I held the thread. I thought that was how it would stay.)", "mute": true, "T": 3.8}, {"dark": 1.0, "T": 0.8}])
static func action(S: Saga) -> Dictionary:
	return street(S, {"You": S.you(Vector3(-0.6, 0, 0.4), PI / 2), "Little Yalini": S.who("Girl", Vector3(1.1, 0, 0.8), -PI / 2, {"voice": 21})}, [
		{"w": "Little Yalini", "t": "Action!", "act": "point", "music": [HOME, 0.30]}, {"w": "You", "t": "Why am I always the hero?"}, {"w": "Little Yalini", "t": "Because nobody else can act!"}, {"w": "You", "t": "Then you act!"}, {"w": "Little Yalini", "t": "Shut up and do the scene! Run, the villain is behind you!", "act": "shout"},
		{"go": {"You": Vector3(-0.6, 0, 6.0), "Little Yalini": Vector3(0.8, 0, 5.2)}, "pace": 2.6, "cam": [Vector3(0.1, 1.0, 10.5), Vector3(0.1, 0.65, 3.0), 40, Vector3(0.1, 0.9, 10.0)], "T": 2.4}, {"pose": {"Little Yalini": "stagger"}, "snd": ["fail", -12], "T": 0.9}, {"sit": {"Little Yalini": 1.0}, "pose": {"Little Yalini": "sit_knee"}, "cam": [Vector3(0.2, 0.95, 7.6), Vector3(0.6, 0.5, 5.2), 36, Vector3(0.25, 0.9, 7.2)], "T": 1.4}, {"cam": [Vector3(0.2, 0.95, 7.6), Vector3(0.6, 0.5, 5.2), 36, Vector3(0.25, 0.9, 7.2)], "w": "Little Yalini", "t": "Cut! Cut! My knee!"}, {"see": {"You": "Little Yalini"}, "w": "You", "t": "Do not cry. Heroes bring water. Wait here!"}])
static func knee(S: Saga) -> Dictionary:
	return street(S, {"You": S.you(Vector3(-0.5, 0, 0.5), PI / 2, {"hold": "bottle"}), "Little Yalini": S.who("Girl", Vector3(0.7, 0, 0.6), -PI / 2, {"voice": 21, "sit": 1.0, "act": "sit_knee", "drop": 0.5})}, [
		{"pose": {"You": "offer"}, "cam": [Vector3(0.1, 1.0, 3.0), Vector3(0.1, 0.6, 0.5), 38, Vector3(0.1, 0.95, 2.7)], "T": 1.8, "music": [SONG, 0.22]}, {"w": "You", "t": "I ran so fast that the dog was afraid of me." if S.has("fast") else "The bottle was heavy. I am here. I am here."}, {"w": "Little Yalini", "t": "You came back."}, {"w": "You", "t": "Heroes come back. You wrote that."}, {"w": "Little Yalini", "t": "Promise?"}, {"w": "You", "t": "Promise."}, {"near": "Little Yalini", "T": 2.0}, {"dark": 1.0, "T": 1.2, "hold": {"You": ""}}])
static func chennai(S: Saga) -> Dictionary:
	return street(S, {"You": S.you(Vector3(-0.7, 0, 0.6), PI / 2), "Yalini": S.who("Yalini", Vector3(0.7, 0, 0.6), -PI / 2)}, [
		{"card": "Today", "sub": "evening, between two houses", "T": 2.2, "music": [SONG, 0.20]}, {"w": "Yalini", "t": "I got an opportunity."}, {"w": "You", "t": "What opportunity?"}, {"w": "Yalini", "t": "Assistant director position. Chennai."}, {"near": "You", "T": 1.8}, {"w": "You", "t": "Seriously?"}, {"w": "Yalini", "t": "Yes!", "act": "cheer"}, {"w": "You", "t": "Congratulations, madam director!", "act": "clap"}, {"w": "Yalini", "t": "Don't make fun of me."}, {"w": "You", "t": "I'm not. I'm genuinely happy."}, {"near": "You", "T": 2.2},
		{"w": "You", "t": "Don't become famous and forget your old neighbourhood."}, {"w": "Yalini", "t": "First become a police officer. Then we'll see."}, {"w": "Yalini", "t": "Friday, half past five. Come with me to the bus. I want to tell you something important. You will come?"}, {"w": "You", "t": "I will come. Heroes come back."}, {"bond": ["Yalini", 0.42, 0.55], "T": 3.0, "f": func(): S.trust("Yalini", 0.15)}])

# --- the quarrel -----------------------------------------------------------------------------------------------------
static func both_call(S: Saga) -> Dictionary:
	return s_(S, {"You": S.you(Vector3(-0.6, 0, 2.6), 0.4), "Amma": S.who("Amma", Vector3(0.8, 0, 3.4), -2.2), "Appa": S.who("Appa", Vector3(-3.2, 0, 2.75), -PI / 2, {"sit": 1.0, "act": "sit_lean"})}, [
		{"card": "Friday, ten past five", "T": 2.2}, {"w": "You", "t": "I am going, Amma. Yalini is waiting.", "music": [HOME, 0.12]}, {"w": "Amma", "t": "Rushan, your father's tablets are finished. He says it is nothing. His hand is shaking."}, {"w": "Appa", "t": "It is nothing. Go, go."}, {"see": {"You": "Appa"}, "near": "Appa", "T": 2.0},
		{"w": "You", "t": "Twenty minutes. The chemist, or her.", "opts": [["First the tablets for Appa", [{"w": "You", "t": "Sit down, Appa. I will run.", "f": func(): S.flag("to_her", false); S.flag("first", "appa"); S.honest(0.03)}]], ["First to Yalini, then the chemist", [{"w": "You", "t": "Amma, ask next door. I will be back in an hour.", "f": func(): S.flag("to_her"); S.flag("first", "her")}, {"w": "Appa", "t": "Of course. Go."}]]]}])
static func quarrel(S: Saga) -> Dictionary:
	var why: Array = [["Yalini", "Couldn't you have told me you weren't coming?"], ["You", "I was busy. I had some important work."], ["Yalini", "One message would have been enough."], ["You", "I forgot, okay?"]] if not S.has("to_her") else [["Yalini", "Half an hour late. The bus is gone. I went alone, and I came back alone."], ["You", "I ran. I am here."], ["Yalini", "One message would have been enough."], ["You", "I forgot, okay?"]]
	return street(S, {"You": S.you(Vector3(-0.8, 0, 0.6), PI / 2), "Yalini": S.who("Yalini", Vector3(0.8, 0, 0.6), -PI / 2, {"act": "fold"})}, [{"card": "Too late", "T": 1.8, "music": [SONG, 0.10]}] + why + [
		{"w": "Yalini", "t": "You always say that. Whenever I need you, you have something more important.", "act": "argue"}, {"w": "You", "t": "Not everyone has the luxury of doing what they want. I have responsibilities too.", "act": "argue"}, {"w": "Yalini", "t": "What does that mean?"}, {"w": "You", "t": "You have your film career. You're going to Chennai. I'm still here trying to get a job."},
		{"w": "Yalini", "t": "I thought you would at least be happy that I'm going somewhere with my dream."}, {"w": "You", "t": "I am happy!", "act": "shout"}, {"w": "Yalini", "t": "Then why are you behaving like this?"}, {"near": "You", "T": 2.6},
		{"w": "You", "t": "(Say it. Say that you are afraid.)", "mute": true, "opts": [["\"Go to Chennai. Do whatever you want.\"", [{"w": "You", "t": "Go to Chennai. Do whatever you want. You don't need to explain anything to me.", "f": func(): S.flag("quarrel", "hard"); S.trust("Yalini", -0.20)}]], ["\"Appa is ill, and I...\" (and stop)", [{"w": "You", "t": "Appa is ill, and I... Forget it. You would not understand.", "f": func(): S.flag("quarrel", "half"); S.trust("Yalini", -0.10)}, {"w": "Yalini", "t": "Then say it, so that I can!"}, {"w": "You", "t": "Go to Chennai. You don't need to explain anything to me."}]], ["Say nothing", [{"near": "You", "T": 3.0, "f": func(): S.flag("quarrel", "silent"); S.trust("Yalini", -0.15)}]]]},
		{"w": "Yalini", "t": "Fine. I won't explain anything anymore."}, {"go": {"Yalini": Vector3(1.6, 0, 7.5)}, "pace": 1.5, "cam": [Vector3(-2.4, 1.6, -1.6), Vector3(0.6, 1.3, 3.0), 44, Vector3(-2.2, 1.7, -2.4)], "T": 4.0}, {"near": "You", "T": 2.6}, {"bond": ["Yalini", 0.55, 0.28], "T": 3.2}])
static func three_days(S: Saga) -> Dictionary:
	return s_(S, {"You": S.you(Vector3(-5.6, 0, -1.3), -PI / 2, {"act": "watch"})}, [
		{"card": "The silence between two houses", "sub": "the first day", "T": 2.6, "music": [SONG, 0.10]}, {"near": "You", "T": 2.4}, {"card": "", "sub": "the second day", "dark": 1.0, "T": 1.6}, {"put": {"You": [Vector3(4.6, 0, -3.4), PI]}, "pose": {"You": "read"}, "near": "You", "T": 2.2}, {"w": "You", "t": "Section 41. Arrest without a warrant. Section 41. Section 41..."}, {"card": "", "sub": "the third day", "dark": 1.0, "T": 1.6}])
static func nobody_speaks(S: Saga) -> Dictionary:
	return street(S, {"You": S.you(Vector3(-1.9, 0, -2.0), 0.0), "Yalini": S.who("Yalini", Vector3(1.9, 0, 6.5), PI)}, [
		{"go": {"You": Vector3(-1.9, 0, 6.0), "Yalini": Vector3(1.9, 0, -2.0)}, "pace": 1.15, "cam": [Vector3(0, 1.5, -4.4), Vector3(0, 1.3, 2.4), 46, Vector3(0.3, 1.6, -3.4)], "T": 6.5, "music": [SONG, 0.14]}, {"w": "You", "t": "(Good morning. Two words. They were too heavy.)", "mute": true}, {"near": "Yalini", "T": 2.0}, {"card": "That night the light in her window went out.", "sub": "On Sunday she left for Chennai. I heard it from the milkman.", "T": 4.4}])

# --- leaving ---------------------------------------------------------------------------------------------------------
static func behind_door(S: Saga) -> Dictionary:
	return s_(S, {"You": S.you(Vector3(-0.9, 0, -0.7), 0.6, {"act": "listen"}), "Appa": S.who("Appa", Vector3(-3.15, 0, 2.3), -PI / 2, {"sit": 1.0, "act": "sit_knee"}), "Amma": S.who("Amma", Vector3(-3.15, 0, 3.2), -PI / 2, {"sit": 1.0})}, [
		{"card": "Two months later", "sub": "half past eleven at night", "T": 2.4}, {"dark": 0.25, "wide": true, "T": 1.8, "music": [HOME, 0.08]}, {"w": "Amma", "t": "The fees, the rent, the loan. What did they say at the factory?", "dark": 0.2}, {"w": "Appa", "t": "Two days a week from now. We'll manage somehow.", "dark": 0.2}, {"w": "Amma", "t": "You said that in Chennai also. Eight years ago.", "dark": 0.2}, {"near": "Appa", "T": 2.2, "dark": 0.2, "music": ["", 0.0]}, {"w": "Appa", "t": "Do not say that name in this house.", "dark": 0.2},
		{"pose": {"Appa": "haul"}, "snd": ["lock", -6, 0.8], "near": "Appa", "T": 1.8, "dark": 0.2}, {"w": "You", "t": "(He closed a biscuit tin. In it lay a key. We own nothing that it fits.)", "mute": true, "dark": 0.2, "f": func(): S.note("Appa has an old key in a biscuit tin")}])
static func decision(S: Saga) -> Dictionary:
	return s_(S, {"You": S.you(Vector3(-0.8, 0, 2.3), 0.6), "Appa": S.who("Appa", Vector3(0.5, 0, 3.4), -2.5), "Amma": S.who("Amma", Vector3(-1.6, 0, 3.9), 2.2)}, [
		{"w": "You", "t": "Appa, I think I should start working.", "music": [HOME, 0.16]}, {"w": "Appa", "t": "Your preparation?"}, {"w": "You", "t": "I'll continue studying. But I can't just sit here while you handle everything."}, {"w": "Appa", "t": "You don't need to take every responsibility immediately."}, {"w": "You", "t": "There is more work in Chennai. I could send money from the first month."}, {"near": "Appa", "T": 2.6}, {"w": "Appa", "t": "Anywhere. But why Chennai?"}, {"w": "Amma", "t": "Let him go. He is not you."}, {"w": "You", "t": "(What did she mean by that?)", "mute": true, "f": func(): S.note("Amma: \"He is not you.\"")}])
const THINGS := [["photo", "The photograph of the school day"], ["cert", "Certificates and mark sheets"], ["books", "The thick book for the police exam"], ["food", "Amma's pickle and murukku"], ["shirt", "The blue shirt with the ink"], ["torch", "A torch"], ["radio", "The small radio"], ["blanket", "A blanket"], ["shoes", "Running shoes"]]
## What goes into the bag: one after another, six in all.
static func packing(S: Saga) -> Dictionary:
	S.flag("bag", []); return s_(S, {"You": S.you(Vector3(-3.0, 0, -2.4), -2.2)}, [{"wide": true, "T": 1.4, "music": [SONG, 0.16]}] + _pack(S))
static func _pack(S: Saga) -> Array:
	var B: Array = S.book().flags.get("bag", []); if B.size() >= 6:
		var ph: bool = "photo" in B; return [{"w": "You", "t": "For two people there is no section in the law book. Come with me." if ph else "The photograph stays here. Somebody has to guard the room.", "act": "read" if ph else ""}, {"near": "You", "T": 2.0}]
	var rest := THINGS.filter(func(q): return not q[0] in B); var n: int = B.size() / 2 % maxi(1, rest.size()); var o := []
	for k in mini(4, rest.size()): var q: Array = rest[(k + n) % rest.size()]; o.append([q[1], func(): (S.book().flags.bag as Array).append(q[0]); return _pack(S)])
	return [{"w": "You", "t": "%d of 6. What comes with me?" % B.size(), "mute": true, "pose": {"You": "pick"}, "opts": o}]
static func last_evening(S: Saga) -> Dictionary:
	return s_(S, {"You": S.you(Vector3(3.2, 0, 3.75), PI / 2, {"sit": 1.0, "act": "eat"}), "Nila": S.who("Nila", Vector3(4.0, 0, 4.55), PI, {"sit": 1.0}), "Appa": S.who("Appa", Vector3(4.75, 0, 2.75), -0.7, {"hold": "cup"}), "Amma": S.who("Amma", Vector3(5.5, 0, 3.9), -PI / 2)}, [
		{"card": "The last evening", "T": 2.0, "music": [HOME, 0.20]}, {"wide": true, "T": 2.0}, {"w": "Nila", "t": "Anna, how many days?"}, {"w": "You", "t": "I don't know."}, {"w": "Nila", "t": "One month?"}, {"w": "You", "t": "Maybe."}, {"w": "Nila", "t": "Two months?"}, {"w": "You", "t": "Maybe."}, {"w": "Nila", "t": "Then bring me something!", "act": "laugh"}, {"w": "You", "t": "First let me find a job!"},
		{"w": "Appa", "t": "Listen, Rushan. Chennai is a big city. Some will help you, some will take advantage of you."}, {"w": "Appa", "t": "Don't change yourself just because your circumstances change."}, {"w": "Amma", "t": "And call us every day. Don't disappear."}, {"w": "You", "t": "I'll call, Amma."}, {"w": "Amma", "t": "Yalini knows the city. She has been like family since childhood. Go to her first."}, {"near": "You", "T": 2.4}, {"w": "You", "t": "(I did not tell them that we have not spoken for two months.)", "mute": true},
		{"w": "Appa", "t": "One more thing. If anybody there asks you for my name, you do not know it.", "music": ["", 0.0]}, {"see": {"Amma": "Appa", "Nila": "Appa"}, "near": "You", "T": 2.2}, {"w": "You", "t": "Appa?"}, {"w": "Appa", "t": "Eat. It is getting cold.", "f": func(): S.note("In Chennai nobody may hear Appa's name")}])
static func goodbye(S: Saga) -> Dictionary:
	return s_(S, {"You": S.you(Vector3(-0.5, 0, 3.2), 0.0, {"hold": "bag"}), "Nila": S.who("Nila", Vector3(0.7, 0, 3.4), -1.6), "Amma": S.who("Amma", Vector3(-1.8, 0, 3.0), 1.4), "Appa": S.who("Appa", Vector3(-0.6, 0, 1.6), 0.0)}, [
		{"w": "Amma", "t": "Ticket? Water? Handkerchief? The pickle is in the side pocket.", "music": [HOME, 0.22]}, {"w": "Appa", "t": "Two thousand. Do not say no.", "act": "offer", "f": func(): S.note("From Appa", 2000)}, {"see": {"You": "Nila", "Nila": "You"}, "w": "Nila", "t": "Don't forget me, Anna."}, {"w": "You", "t": "Impossible. Who else will irritate me every day?"}, {"hug": ["You", "Nila"], "hold": {"You": ""}, "T": 4.0}, {"part": true, "hold": {"You": "bag"}, "see": {"You": "Amma", "Amma": "You"}, "near": "Amma", "T": 2.0}, {"w": "Amma", "t": "Go. Go before I lock the door from inside."}])
static func last_look(S: Saga) -> Dictionary:
	return street(S, {"You": S.you(Vector3(-1.4, 0, 0.5), PI / 2, {"hold": "bag"})}, [
		{"w": "You", "t": "(Her door. The same paint. Her room is empty now.)", "mute": true, "music": [SONG, 0.16]}, {"near": "You", "T": 2.2},
		{"w": "You", "t": "(Her mother is at home. I could ask for the number.)", "mute": true, "opts": [["Knock", [{"snd": ["lock", -4, 0.6], "T": 1.6, "f": func(): S.flag("knocked"); S.trust("Yalini", 0.06)}, {"snd": ["lock", -4, 0.6], "T": 1.8}, {"w": "You", "t": "(Nobody opened. A curtain moved.)", "mute": true}]], ["Go", [{"w": "You", "t": "(Pride is a good lock. It works from both sides.)", "mute": true}]]]},
		{"go": {"You": Vector3(-1.4, 0, 8.0)}, "pace": 1.2, "cam": [Vector3(0.8, 1.6, -3.0), Vector3(-1.2, 1.2, 3.0), 42, Vector3(0.8, 2.2, -4.4)], "T": 5.0}])
static func train(S: Saga) -> Dictionary:
	var say := func(t: String, k: String) -> Array: return [{"card": "", "sub": "\"%s\"" % t, "dark": 0.8, "T": 3.4, "f": func(): S.flag("wrote", k)}, {"card": "", "sub": "\"%s\"" % t.left(int(t.length() / 2.0)), "dark": 0.85, "T": 1.0}, {"card": "", "sub": "deleted", "dark": 0.9, "T": 1.8}]
	return {"o": FilmScene.open_spot(S.main, S.main.player.global_position, 10.0, 3.0, 30.0), "who": {"You": S.you(Vector3.ZERO, 0.0, {"hold": "phone", "act": "scroll"})}, "beats": [
		{"card": "The night train to Chennai", "sub": "seat 42, window", "T": 3.0, "snd": ["train", -10], "music": [SONG, 0.22]}, {"card": "", "sub": "Amma cried. Appa tried to smile. Nila waved until the platform was gone.", "dark": 1.0, "T": 4.0},
		{"card": "", "sub": "He opened the old messages. The last one was two months old.", "dark": 1.0, "T": 3.4}, {"t": "What do you write to her?", "dark": 0.9, "mute": true, "opts": [["Leaving Bengaluru today. Take care.", say.call("Leaving Bengaluru today. Take care.", "care")], ["I am sorry.", say.call("I am sorry.", "sorry")], ["I was afraid that you go and I stay.", say.call("I was afraid that you go and I stay.", "afraid")]]},
		{"card": "", "sub": "Whatever he wrote that night, he sent nothing.", "dark": 1.0, "T": 3.4}]}

# --- Chennai ---------------------------------------------------------------------------------------------------------
static func arrival(S: Saga) -> Dictionary:
	return {"o": FilmScene.open_spot(S.main, station(S), 12.0, 3.2, 60.0), "who": {"You": S.you(Vector3(-0.6, 0, 0.4), 0.0, {"hold": "bag"}), "Yalini": S.who("Yalini", Vector3(1.0, 0, 9.5), PI)}, "beats": [
		{"card": "Chennai", "sub": "nobody knows your name here", "T": 2.8, "music": [SONG, 0.18]}, {"wide": true, "pose": {"You": "look"}, "T": 3.0}, {"snd": ["beep", -6], "pose": {"You": "scroll"}, "near": "You", "T": 1.4}, {"card": "", "sub": "Yalini:  Reached Chennai?", "dark": 0.55, "T": 2.8}, {"w": "You", "t": "(After two months. Two words.)", "mute": true}, {"card": "", "sub": "Yes. Just reached.          Yalini:  Wait there. I'll come.", "dark": 0.55, "T": 3.0},
		{"pose": {"You": ""}, "go": {"Yalini": Vector3(0.9, 0, 1.5)}, "pace": 1.4, "cam": [Vector3(-2.2, 1.5, -1.2), Vector3(0.6, 1.3, 4.0), 44, Vector3(-2.2, 1.5, -1.0)], "T": 6.0, "wait": true}, {"see": {"You": "Yalini", "Yalini": "You"}, "near": "Yalini", "T": 2.4}, {"w": "Yalini", "t": "That's all?"}, {"w": "You", "t": "For now."}, {"w": "You", "t": "Yalini..."}, {"w": "Yalini", "t": "What?"}, {"w": "You", "t": "Nothing."}, {"w": "Yalini", "t": "Come on, Rushan. Chennai is not going to wait for you.", "act": "hail"}]}
static func ahead(S: Saga) -> Vector3:
	if not S.spots.has("ahead"):
		var a := station(S); var P := World.P; var best := a; var bd := INF
		for i in 24:
			var q := P.roadside(a + Vector3(cos(i * TAU / 24), 0, sin(i * TAU / 24)) * 150.0, 1.0, 0.9); var r := P.route(a, q); var l := 0.0
			for k in range(1, r.size()): l += r[k].distance_to(r[k - 1])
			if r.size() > 1 and absf(l - 170.0) < bd: bd = absf(l - 170.0); best = q
		S.spots["ahead"] = best
	return S.spots.ahead
static func walk_with(S: Saga) -> void:
	S.main.player.rig.hold("bag"); var r := S.stand("Yalini", S.main.player.global_position + Vector3(1.0, 0, 0.6), 0.0); r.set_meta("walk", World.P.route(r.global_position, ahead(S))); r.set_meta("s", 2.0); r.set_meta("say", 0)
const SHOWS := ["That tea shop opens at four. The owner knows everybody's secrets.", "Meter auto: argue first, smile later.", "I live behind the temple. Three days, then you need your own room.", "You have become thin.", "Do not walk so fast. I am not angry. Maybe a little."]
## She walks ahead on the pavement and waits when you fall behind.
static func keep_up(S: Saga, dt: float) -> void:
	if S.extra.is_empty() or not is_instance_valid(S.extra[0]): return
	var r: CharacterRig = S.extra[0]; var w: PackedVector3Array = r.get_meta("walk"); if w.size() < 2: return
	var P: Player = S.main.player; var gap := r.global_position.distance_to(P.global_position); var s: float = r.get_meta("s"); var v := 0.0 if gap > 7.0 else (1.55 if gap > 2.0 else 2.1); s += v * dt; r.set_meta("s", s)
	var a := Fair.at_way(w, s); var d: Vector3 = a[1]; var p: Vector3 = a[0] + Vector3(-d.z, 0, d.x) * -2.2; var y := World.surface(p + Vector3.UP, 1.5, 3.0); p.y = y if y != INF else World.ground(p); r.global_position = r.global_position.lerp(p, 1.0 - exp(-6.0 * dt)); r.rotation.y = lerp_angle(r.rotation.y, atan2(d.x, d.z) if v > 0.0 else atan2(P.global_position.x - p.x, P.global_position.z - p.z), 1.0 - exp(-5.0 * dt)); r.speed = move_toward(r.speed, v, dt * 5.0); r.animate(dt)
	var n: int = r.get_meta("say"); if n < SHOWS.size() and s > 14.0 + n * 30.0: r.set_meta("say", n + 1); S.main.hud.set_dialogue("Yalini", SHOWS[n]); Voice.say(SHOWS[n], 21, true, 1.0, true); S.main.get_tree().create_timer(4.5).timeout.connect(func(): S.main.hud.set_dialogue("", ""))
static func city_lights(S: Saga) -> Dictionary:
	return {"o": FilmScene.open_spot(S.main, S.main.player.global_position, 12.0, 3.2, 40.0), "who": {"You": S.you(Vector3(-0.5, 0, 1.0), 0.0, {"hold": "phone", "act": "call"}), "Yalini": S.who("Yalini", Vector3(1.6, 0, 3.2), -1.9)}, "beats": [
		{"wide": true, "T": 2.4, "music": [SONG, 0.26]}, {"w": "Amma", "t": "Did you eat?"}, {"w": "You", "t": "Yes, Amma."}, {"w": "Amma", "t": "Is Yalini helping you?"}, {"see": {"You": "Yalini"}, "near": "Yalini", "T": 2.2}, {"w": "You", "t": "Yes, Amma. She's helping."}, {"pose": {"You": ""}, "hold": {"You": ""}, "near": "You", "T": 2.4},
		{"cam": [Vector3(-1.8, 1.5, -2.0), Vector3(0.2, 1.4, 4.0), 46, Vector3(-3.0, 5.5, -6.0)], "T": 5.5}, {"card": "From the street below somebody took a photograph.", "sub": "He did not notice it. Not that evening.", "T": 4.2, "music": ["", 0.0], "snd": ["click", 0, 0.7]}, {"card": "End of part 1", "sub": "Chapter 1 · The memories we left behind", "T": 3.6, "music": [SONG, 0.28], "f": func(): S.note("Arrived in Chennai")}]}
