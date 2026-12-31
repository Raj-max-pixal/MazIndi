class_name FareTalk extends Node
## The passenger speaks the language of the state. Guess what was said, or ask to be taught: words you have learned stay learned.
## Whoever is not understood gets angry, or patient, each as their nature is.
const LANG := {"Tamil Nadu": "ta", "Puducherry": "ta", "Kerala": "ml", "Karnataka": "kn", "Telangana": "te", "Andhra Pradesh": "te", "Maharashtra": "mr", "West Bengal": "bn", "Gujarat": "gu", "Punjab": "pa", "Delhi": "hi", "Uttar Pradesh": "hi", "Rajasthan": "hi", "Bihar": "hi", "Madhya Pradesh": "hi", "Uttarakhand": "hi", "Haryana": "hi", "Jharkhand": "hi", "Chhattisgarh": "hi", "Himachal Pradesh": "hi"}
const NAME := {"ta": "Tamil", "ml": "Malayalam", "kn": "Kannada", "te": "Telugu", "hi": "Hindi", "mr": "Marathi", "bn": "Bengali", "gu": "Gujarati", "pa": "Punjabi"}
const MEAN := ["Go straight", "Go slowly", "How much is it?"]
# Bengali, Gujarati and Punjabi letters are not in the fonts of the game: there only the sound is written.
const SAY := {
	"ta": ["நேரா போங்க|Neraa ponga", "மெதுவா போங்க|Medhuvaa ponga", "எவ்வளவு?|Evvalavu?"], "ml": ["നേരെ പോകൂ|Nere pokoo", "പതുക്കെ പോകൂ|Pathukke pokoo", "എത്ര രൂപ?|Ethra roopa?"],
	"kn": ["ನೇರ ಹೋಗಿ|Nera hogi", "ನಿಧಾನವಾಗಿ ಹೋಗಿ|Nidhaanavaagi hogi", "ಎಷ್ಟು?|Eshtu?"], "te": ["నేరుగా వెళ్ళండి|Nerugaa vellandi", "మెల్లగా వెళ్ళండి|Mellagaa vellandi", "ఎంత?|Entha?"],
	"hi": ["सीधा चलिए|Seedha chaliye", "धीरे चलिए|Dheere chaliye", "कितना हुआ?|Kitna hua?"], "mr": ["सरळ चला|Saral chala", "हळू चला|Halu chala", "किती झाले?|Kiti zhaale?"],
	"bn": ["|Shoja cholun", "|Aaste cholun", "|Koto holo?"], "gu": ["|Seedha chaalo", "|Dheeme chaalo", "|Ketla thaya?"], "pa": ["|Siddha challo", "|Hauli challo", "|Kinne hoye?"]}
const ANGRY := ["Three times I say it! Living here, and not one word of %s?", "You drive in our town and do not know %s? Learn it!", "What is this! Nobody speaks %s any more!"]
const KIND := ["No problem, you will learn. Slowly.", "Ah, you are new here. I will show you with my hand."]
var main: Node
var q := -1                        # which sentence is waiting for an answer
var _t := 0.0
var _u := 0.0
static func code() -> String: return LANG.get(World.P.head.state, "") if World.P and Settings.v.local_talk else ""
static func known(c: String) -> Array: return GameState.more.get("words", {}).get(c, []).map(func(x): return int(x))
static func learn(c: String, i: int) -> void:
	var L := known(c); if i in L: return
	var W: Dictionary = GameState.more.get("words", {}); W[c] = L + [i]; GameState.more["words"] = W; if L.size() == 2: GameState.toast.emit("You get along in %s" % NAME[c], "Straight, slowly, how much: a driver needs no more. Passengers give more.")
func _process(dt: float) -> void:
	var T: Tasks = main.tasks; var j: Dictionary = T.job
	if main.state != main.PLAY or j.get("k", "") != "fare" or j.get("wait", false) or not is_instance_valid(T._rider):
		_t = 0.0
		if q >= 0: q = -1; main.life.close()
		return
	_t += dt
	if q < 0:
		if not j.has("spoke") and _t > 7.0 and not main.life.asking() and main.partner == null: speak(j)
		return
	_u -= dt
	if _u <= 0.0: main.life.close(); answer(-1)
	elif not main.life.asking(): answer(-1)
func speak(j: Dictionary) -> void:
	var c := code(); j["spoke"] = true; if c == "": return
	q = randi() % 3; _u = 14.0; var s: PackedStringArray = SAY[c][q].split("|"); var o := []; for i in 3: o.append([MEAN[i], func(): answer(i)])
	o.append(["I do not understand", func(): answer(-1)]); main.life.ask(j.who.name, "%s%s%s" % [s[0] + "\n" if s[0] != "" else "", s[1], "   (%s)" % MEAN[q] if q in known(c) else ""], o); Sfx.play("click", -8, 0.8)
func answer(i: int) -> void:
	if q < 0: return
	var j: Dictionary = main.tasks.job; var c := code(); var was := q; q = -1; if c == "" or not j.has("who"): return
	var s: String = SAY[c][was].split("|")[1]
	if i == was: j["tongue"] = 30 if known(c).size() == 3 else 15; GameState.toast.emit(j.who.name, "Ah, you speak %s! Good, good." % NAME[c])
	elif j.who.kind > 0.6: GameState.toast.emit(j.who.name, "%s “%s” means: %s." % [KIND[randi() % 2], s, MEAN[was]])
	else: j["tongue"] = -15; j.who.opinion = maxf(-1.0, j.who.opinion - 0.2); main.tasks._rider.flinch(); Sfx.play("fail", -14); GameState.toast.emit(j.who.name, "%s “%s” is: %s!" % [ANGRY[randi() % 3] % NAME[c], s, MEAN[was]])
	learn(c, was)
