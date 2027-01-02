class_name SagaTwo
## Chapter 1, part 2: Chennai, seven hundred and forty rupees.
const SONG := "radio_ta4"
const LOW := "song_night"
static func steps(S: Saga) -> Array:
	return [
		{"k": "scene", "in": "her", "hour": 8.0, "wear": 53, "scene": mattress.bind(S)},
		{"k": "go", "say": "Look for work. First the shop at the corner", "wear": 83, "hour": 9.0, "to": S.door.bind("shop1"), "r": 5.0},
		{"k": "scene", "out": S.door.bind("shop1"), "scene": no_one.bind(S, 0)},
		{"k": "scene", "out": S.door.bind("shop1"), "scene": purse.bind(S)},
		{"k": "go", "say": "Second door: the office", "to": S.door.bind("shop2"), "r": 5.0},
		{"k": "scene", "out": S.door.bind("shop2"), "scene": no_one.bind(S, 1)},
		{"k": "go", "say": "Third door: the clothes shop", "to": S.door.bind("shop3"), "r": 5.0},
		{"k": "scene", "out": S.door.bind("shop3"), "hour": 16.0, "scene": no_one.bind(S, 2)},
		{"k": "scene", "out": S.door.bind("shop3"), "hour": 2.2, "scene": banana.bind(S)},
		{"k": "scene", "in": "mine", "hour": 10.0, "scene": landlord.bind(S)},
		{"k": "go", "say": "The recruitment office. Be there before the line is closed", "hour": 9.2, "wear": 4, "to": S.door.bind("police"), "r": 4.0},
		{"k": "scene", "in": "police", "scene": line.bind(S)},
		{"k": "go", "say": "Home. It smells of rain", "hour": 1.7, "room": "her", "to": func(): return S.main.player.global_position, "r": 9.0},
		{"k": "scene", "out": func(): return Life.front(S.places.her, 2.2), "hour": 2.3, "ready": func(): S.main.weather.set_rain(0.85), "scene": plastic.bind(S)},
		{"k": "do", "f": func(): S.main.weather.set_rain(0.0)},
	]
static func street(S: Saga, people: Dictionary, beats: Array, at := Vector3.INF) -> Dictionary: return {"o": FilmScene.open_spot(S.main, S.main.player.global_position if at == Vector3.INF else at, 9.0, 3.0, 24.0, 0.12), "who": people, "beats": beats}
static func room(S: Saga, people: Dictionary, beats: Array) -> Dictionary: return {"o": S.floor_(), "who": people, "beats": beats, "hide": S.main.life.room.staff.duplicate()}
static func money(S: Saga) -> String: return "₹%d" % GameState.coins

static func mattress(S: Saga) -> Dictionary:
	return room(S, {"You": S.you(Vector3(-0.1, 0, 1.6), 0.4, {"act": "stretch"}), "Yaalni": S.who("Yaalni", Vector3(1.6, 0, 1.9), -1.4, {"hold": "cup"})}, [
		{"card": "Chapter 1, part 2", "sub": "Seven hundred and forty rupees", "T": 3.0, "music": [SONG, 0.20]}, {"wide": true, "T": 2.2}, {"w": "Yaalni", "t": "Good morning, guest. You snore like a diesel bus."}, {"pose": {"You": ""}, "see": {"You": "Yaalni"}, "w": "You", "t": "That was the fan."}, {"w": "Yaalni", "t": "The fan is broken since March."},
		{"w": "You", "t": "Is that camera running?"}, {"w": "Yaalni", "t": "Always. I make a film about people who work. Real ones. No hero."}, {"w": "You", "t": "Then I fit in. I have no work and I am no hero."}, {"w": "Yaalni", "t": "Three days on my mattress. Then you need your own door, or the aunties write their own film about us.", "act": "laugh"}, {"w": "You", "t": "Yaalni. About that evening..."}, {"near": "Yaalni", "T": 2.2}, {"w": "Yaalni", "t": "Your coffee is getting cold."}, {"w": "You", "t": "(She is not angry. That is worse.)", "mute": true}])
const NO := [["Shopkeeper", "Experience?", "No, but I learn quickly.", "Everybody learns quickly. Come after the festival.", "Which festival?", "All of them."], ["The lady at the desk", "Degree?", "Yes, madam. Here are the certificates.", "Overqualified for the file room, underqualified for the chair. Next!", "And for the corridor?", "The corridor is taken."], ["The manager", "Where are you from?", "Bengaluru.", "My nephew is from Madurai. He starts on Monday.", "Then why the board in the window?", "The board is older than my nephew."]]
static func no_one(S: Saga, i: int) -> Dictionary:
	var q: Array = NO[i]; return street(S, {"You": S.you(Vector3(-0.6, 0, 0.5), PI / 2), q[0]: S.who(q[0], Vector3(0.9, 0, 0.5), -PI / 2, {"act": "akimbo"})}, [
		{"card": ["The first door", "The second door", "The third door"][i], "sub": "in the purse: " + money(S), "T": 2.0, "music": [LOW, 0.12]}, {"w": q[0], "t": q[1]}, {"w": "You", "t": q[2]}, {"w": q[0], "t": q[3], "act": "argue"}, {"w": "You", "t": q[4]}, {"w": q[0], "t": q[5]}, {"go": {q[0]: Vector3(1.6, 0, 6.0)}, "near": "You", "T": 2.2}])
static func purse(S: Saga) -> Dictionary:
	return street(S, {"You": S.you(Vector3(-0.4, 0, 0.5), 0.5)}, [{"w": "You", "t": "(%s. It is four kilometres to the next address, and I have not eaten.)" % money(S), "mute": true, "opts": [
		["A plate of idli · ₹40", [{"w": "You", "t": "(Two idlis, and sambar without asking. Chennai can be kind.)", "mute": true, "f": func(): S.note("Idli", -40); S.flag("first_money", "eat")}]],
		["The bus · ₹15", [{"w": "You", "t": "(A seat at the window. For fifteen rupees I am a tourist.)", "mute": true, "f": func(): S.note("Bus", -15); S.flag("first_money", "bus")}]],
		["Save. Walk. Drink water", [{"w": "You", "t": "(Water is free. Pride too. Both fill the stomach for an hour.)", "mute": true, "f": func(): S.flag("first_money", "save"); S.honest(0.02)}]]]}, {"near": "You", "T": 1.8}])
static func banana(S: Saga) -> Dictionary:
	return street(S, {"You": S.you(Vector3(-0.4, 0, 0.5), 0.5, {"hold": "banana", "act": "call"})}, [
		{"card": "Five doors, five times no", "T": 2.2, "music": [SONG, 0.10]}, {"w": "Amma", "t": "Did you eat?"}, {"w": "You", "t": "Yes, Amma. Biryani. Too much, even."}, {"cam": [Vector3(0.9, 1.5, 1.4), Vector3(-0.35, 1.25, 0.5), 30, Vector3(0.7, 1.45, 1.2)], "T": 3.0}, {"w": "Amma", "t": "With egg?"}, {"w": "You", "t": "With egg."}, {"w": "Amma", "t": "You are lying. When you lie, you answer like a policeman."}, {"w": "You", "t": "Good night, Amma."}, {"pose": {"You": "eat"}, "near": "You", "T": 3.0, "f": func(): S.note("One banana", -6)}])
static func landlord(S: Saga) -> Dictionary:
	return room(S, {"You": S.you(Vector3(0.3, 0, 0.9), -2.6), "The landlord": S.who("The landlord", Vector3(-0.6, 0, -0.2), 0.6), "Yaalni": S.who("Yaalni", Vector3(1.5, 0, 1.5), -2.3)}, [
		{"card": "The room upstairs", "sub": "one floor above her", "T": 2.2}, {"wide": true, "T": 2.2, "music": [LOW, 0.10]}, {"w": "The landlord", "t": "Fan, window, door. The fan clicks. Two thousand a month."}, {"w": "You", "t": "Do you need papers? Father's name, old address?"}, {"w": "The landlord", "t": "No questions. I never ask questions."}, {"see": {"Yaalni": "You"}, "w": "Yaalni", "t": "A landlord who does not ask? In Chennai?"}, {"w": "You", "t": "Lucky us."}, {"near": "The landlord", "T": 2.0}, {"w": "The landlord", "t": "Here is the key. There is only one.", "act": "offer"}, {"w": "You", "t": "(On the ring there was place for two.)", "mute": true, "f": func(): S.note("Rent, first half", -200); S.note("The key ring had place for two keys")},
		{"go": {"The landlord": Vector3(-0.2, 0, 1.7)}, "T": 1.4}, {"w": "Yaalni", "t": "So now I have you above my head. Walk softly."}, {"w": "You", "t": "Yes, madam."}])
static func line(S: Saga) -> Dictionary:
	return room(S, {"You": S.you(Vector3(-1.2, 0, 2.2), PI), "The man in the line": S.who("The man in the line", Vector3(-0.2, 0, 2.6), -2.4), "Meenakshi": S.who("Meenakshi", Vector3(-0.6, 0, -1.6), 0.0)}, [
		{"card": "The recruitment office", "sub": "two hours in the line", "T": 2.4}, {"wide": true, "T": 2.0, "music": [LOW, 0.14]}, {"w": "The man in the line", "t": "Brother. The form is one thing. Fifty thousand is the other thing."}, {"see": {"You": "The man in the line"}, "w": "You", "t": "I read nothing about that on the board."}, {"w": "The man in the line", "t": "Nobody writes it on the board. Your father will find it. Fathers always find it."}, {"near": "You", "T": 2.0}, {"w": "You", "t": "If I am good enough, take me. If not, then not."},
		{"w": "You", "t": "(The officer at the desk is looking over.)", "mute": true, "opts": [["Tell the officer", [{"see": {"You": "Meenakshi"}, "w": "You", "t": "Madam. This man sells places in your line."}, {"see": {"Meenakshi": "You"}, "w": "Meenakshi", "t": "Say that again. Louder."}, {"w": "You", "t": "This man sells places in your line!", "act": "point"}, {"go": {"The man in the line": Vector3(0.3, 0, 4.1)}, "pace": 2.4, "T": 1.6}, {"w": "Meenakshi", "t": "Name?"}, {"w": "You", "t": "Rushan, madam."}, {"w": "Meenakshi", "t": "I write that down, Rushan. I do not forget names.", "f": func(): S.flag("reported"); S.honest(0.10); S.note("Inspector Meenakshi wrote down my name")}]],
			["Say nothing, hand in the form", [{"w": "You", "t": "(Not my business. One enemy less in a new city.)", "mute": true, "f": func(): S.flag("reported", false); S.honest(-0.05)}, {"see": {"You": "Meenakshi", "Meenakshi": "You"}, "w": "Meenakshi", "t": "Form, photograph, signature. You saw something?"}, {"w": "You", "t": "No, madam."}, {"w": "Meenakshi", "t": "Hm. A policeman who sees nothing. We have enough of those."}]]]}, {"near": "You", "T": 2.0}])
static func plastic(S: Saga) -> Dictionary:
	return street(S, {"You": S.you(Vector3(-0.9, 0, 0.4), PI / 2), "Yaalni": S.who("Yaalni", Vector3(1.4, 0, 2.6), -2.2)}, [
		{"card": "Rain", "T": 1.8, "snd": ["thunder_far", -4], "music": [SONG, 0.24]}, {"w": "Yaalni", "t": "My washing! Rushan! The film costumes are on the roof line!", "act": "shout"}, {"go": {"You": Vector3(-0.2, 0, 1.4), "Yaalni": Vector3(0.35, 0, 1.45)}, "pace": 2.6, "wide": true, "T": 2.2}, {"w": "You", "t": "I have a plastic sheet! One!"}, {"pose": {"You": "arms_head", "Yaalni": "arms_head"}, "see": {"You": "Yaalni", "Yaalni": "You"}, "T": 2.0, "wide": true}, {"w": "Yaalni", "t": "You are holding it over the costumes and not over me.", "wide": true}, {"w": "You", "t": "The costumes are paid by the metre."}, {"w": "Yaalni", "t": "Idiot!", "act": "laugh"},
		{"pose": {"You": "laugh", "Yaalni": "laugh"}, "near": "Yaalni", "T": 2.6}, {"near": "You", "T": 2.4}, {"pose": {"You": "", "Yaalni": ""}, "w": "Yaalni", "t": "We have not laughed since that evening."}, {"w": "You", "t": "I counted. Seventy-one days."}, {"near": "Yaalni", "T": 2.6}, {"w": "Yaalni", "t": "Nila told me which train you take. I wrote first. Remember that."}, {"bond": ["Yaalni", 0.34, 0.50], "T": 3.2, "f": func(): S.trust("Yaalni", 0.14)},
		{"cam": [Vector3(-2.2, 1.6, -2.4), Vector3(0, 1.3, 1.6), 30, Vector3(-3.0, 2.0, -4.0)], "T": 4.4}, {"card": "click", "sub": "a hand in the rain, a camera, two people laughing", "T": 3.0, "snd": ["click", 2, 0.7], "music": ["", 0.0]}, {"card": "End of chapter 1", "sub": "seven hundred and forty rupees, and what was left of them: " + money(S), "T": 3.6, "music": [SONG, 0.24]}])
