class_name Mind
## Feelings and a wish for the day. Needs say what a body wants; this says what a person has on the heart.
## What happens (good words, a fight, news, a burden at home) moves the feelings, each with its reason, and the feelings change what the person does,
## how fast they walk and what they answer. Two who talk share a little of it: a worry told is half a worry.
const FEEL := ["joy", "worry", "anger", "sad"]
const FADE := {"joy": 0.0022, "worry": 0.0012, "anger": 0.0060, "sad": 0.0010}          # per second
## What each feeling does to the liking for an action.
const PULL := {
	"joy": {"dance": 3.0, "wave": 2.4, "selfie": 1.8, "chat": 1.5, "snack": 1.4, "stroll": 1.3, "argue": 0.2},
	"worry": {"phone_call": 2.6, "pray": 2.6, "check_time": 2.2, "phone_walk": 1.8, "chat": 1.4, "dance": 0.0, "selfie": 0.1, "phone_game": 0.3, "look_around": 1.6},
	"anger": {"argue": 6.0, "walk": 1.5, "phone_call": 1.5, "chat": 0.5, "dance": 0.0, "wave": 0.1, "selfie": 0.2},
	"sad": {"sit_bench": 2.4, "sit_ground": 2.4, "tea": 1.6, "pray": 1.8, "chat": 0.7, "dance": 0.0, "selfie": 0.1, "wave": 0.4, "jog": 0.1}}
## id: [feeling, how strong, what they say, what answers it, what they say when it is done, rupees that would help, who may have it]
const WISH := {
	"medicine": ["worry", 0.75, "My mother's medicine is finished, and the shop wants ₹300 first.", ["shop", "phone_call"], "I got my mother's medicine. Now I can breathe.", 300, ""],
	"fees": ["worry", 0.7, "School fees are due on Friday. I keep counting, and the number does not change.", ["phone_call", "pray"], "My brother will lend me the fees. Good brother.", 500, "grown"],
	"rent": ["worry", 0.6, "The house owner wants the rent today. I want it too.", ["phone_call"], "The owner gives me one more week.", 400, "grown"],
	"interview": ["worry", 0.55, "I have an interview this week. My shirt is ready, I am not.", ["read", "phone_call", "pray"], "They called. I got the job!", 0, "young"],
	"exam": ["worry", 0.5, "The exam is near, and chapter six is looking at me.", ["read"], "Chapter six is finished. Ask me anything. Not anything.", 0, "student"],
	"lost": ["sad", 0.6, "Our cat did not come home last night. I look under every car.", ["look_around", "stroll", "walk"], "She came back! She slept in the rice sack, that queen.", 0, ""],
	"far": ["sad", 0.55, "My son works in the Gulf. Today is his birthday, and the cake is for nobody.", ["phone_call"], "My son called. He sang, I cried, the cake is finished.", 0, "old"],
	"quarrel": ["anger", 0.6, "My brother and I do not talk since Sunday. Over a fan! One table fan!", ["phone_call", "tea"], "I called my brother. He may keep the fan.", 0, "grown"],
	"boss": ["anger", 0.5, "I did the work, the manager got the prize. Hm!", ["tea", "chat"], "I told my friend about the manager. We laughed a lot.", 0, "worker"],
	"salary": ["joy", 0.6, "Salary came! For one day I am a king.", ["snack", "shop"], "I spent a little. Only a little. Do not ask.", 0, "worker"],
	"baby": ["joy", 0.85, "My sister had a baby this morning! I am an uncle, or aunty, or both!", ["phone_call", "chat"], "Everybody knows about the baby now. Everybody.", 0, ""],
	"match": ["joy", 0.5, "Tonight the whole street watches the match on my terrace.", ["shop", "chat", "snack"], "Chips are bought, chairs are ready. Come by!", 0, ""]}
var feel := {"joy": 0.0, "worry": 0.0, "anger": 0.0, "sad": 0.0}
var why := {}                        # feeling -> what the person says about it
var wish := ""                       # one of WISH, "" on an ordinary day
var done := false
var helped := 0                      # rupees you gave for it
var _day := -1
## Most people have something on the mind on some days, the same thing for the whole day.
func morning(b: Brain) -> void:
	_day = GameState.day; done = false; helped = 0; wish = ""; var h := absi(hash([b.id, _day, "wish"])); if h % 100 >= 55 or b.visitor: return
	var K := WISH.keys(); for i in K.size():
		var k: String = K[(h / 100 + i) % K.size()]
		if fits(b, WISH[k][6]): wish = k; break
	if wish != "": var w: Array = WISH[wish]; stir(w[0], w[1], w[2])
static func fits(b: Brain, who: String) -> bool:
	match who:
		"": return true
		"student": return b.job == "student"
		"young": return b.job == "student" or b.look == "man_tee"
		"old": return b.job == "retired" or b.look == "woman_elder"
		"grown": return b.job != "student" and b.job != "retired"
		"worker": return not b.job in ["student", "retired", "home maker", "tourist", "devotee"]
	return false
func stir(k: String, v: float, t: String) -> void:
	if v >= feel[k] * 0.8: why[k] = t
	feel[k] = clampf(feel[k] + v, 0.0, 1.0); if k == "joy": feel.sad *= 1.0 - v * 0.7; feel.anger *= 1.0 - v * 0.6
func tick(b: Brain, dt: float) -> void:
	if _day != GameState.day: morning(b)
	for k in FEEL:
		var low: float = WISH[wish][1] * 0.6 if wish != "" and not done and WISH[wish][0] == k else 0.0; if feel[k] > low: feel[k] = maxf(low, feel[k] - FADE[k] * dt)
## The strongest feeling, "" when the heart is quiet.
func top() -> String:
	var t := ""; var v := 0.22; for k in FEEL: if feel[k] > v: v = feel[k]; t = k
	return t
func weight(a: String) -> float:
	var w := 1.0; for k in FEEL: if feel[k] > 0.1 and PULL[k].has(a): w *= lerpf(1.0, PULL[k][a], feel[k])
	if wish != "" and not done and a in WISH[wish][3]: w *= 2.2
	return w
func pace() -> float: return clampf(1.0 + 0.16 * feel.anger + 0.12 * feel.worry - 0.22 * feel.sad + 0.04 * feel.joy, 0.78, 1.25)
## An action is over: perhaps it was the one that answers the wish.
func did(b: Brain, a: String) -> void:
	if wish != "" and not done and a in WISH[wish][3] and b.r.randf() < 0.4: settle()
func settle() -> void:
	done = true; var w: Array = WISH[wish]; feel[w[0]] = minf(feel[w[0]], 0.1) if w[0] != "joy" else feel.joy; stir("joy", 0.5, w[4])
## Two people have talked.
static func share(a: Brain, b: Brain) -> void:
	for k in FEEL:
		var x: float = a.mind.feel[k]; var y: float = b.mind.feel[k]; if absf(x - y) < 0.15: continue
		var m := 0.25 if k != "worry" else 0.15; var hi: Brain = a if x > y else b; var lo: Brain = b if x > y else a; var got: float = absf(x - y) * m * (0.5 + lo.kind)
		lo.mind.feel[k] = clampf(lo.mind.feel[k] + got, 0.0, 1.0); if got > 0.10: lo.mind.why[k] = {"joy": "%s told me something nice. Now I am smiling too.", "worry": "%s has a worry at home. I keep thinking about it.", "anger": "%s told me what happened. Now I am angry too!", "sad": "%s is so sad today. It stays with me."}[k] % hi.name
		if k in ["worry", "sad", "anger"]: hi.mind.feel[k] *= 0.8
## News they saw or heard.
func heard(n: Dictionary) -> void:
	if n.get("bad", false): stir("worry" if not n.get("you", false) else "anger", 0.30 if n.get("seen", false) else 0.15, "%s I cannot forget it." % n.text if n.get("seen", false) else "I heard it: %s" % n.text)
	else: stir("joy", 0.2, n.text)
## What they answer when you ask how the day is. True to what they feel, or "" on an ordinary day.
func says(b: Brain) -> String:
	if b.opinion < -0.1: return ""
	var t := top(); if t != "" and why.has(t): return {"joy": "", "worry": "Honestly? ", "anger": "Don't ask! ", "sad": "Not so good. "}[t] + str(why[t])
	return ""
## What you can answer to that: [key, words] or nothing.
func answer(b: Brain) -> Array:
	if wish == "" or done or b.opinion < -0.1: return []
	var w: Array = WISH[wish]; if w[0] == "joy": return []
	return ["helpout", "Here, take ₹%d for it" % w[5]] if w[5] > 0 and GameState.coins >= w[5] else ["comfort", "It will be all right, I am sure"]
## You gave money, or a good word. Returns [answer, opinion, gesture].
func kindness(b: Brain, k: String) -> Array:
	var w: Array = WISH[wish]
	if k == "comfort":
		feel[w[0]] *= 0.65; stir("joy", 0.2, "A stranger had a good word for me today."); return [b.pick(["You think so? ... Yes. Maybe yes. Thank you.", "It is good to say it aloud once.", "Nobody asked me the whole day. Only you."]), 0.12, "greet"]
	if not GameState.coins >= w[5]: return ["Keep it, keep it. You need it yourself.", 0.05, "talk"]
	GameState.coins -= w[5]; helped = w[5]; done = true; feel[w[0]] = 0.05; feel.sad = 0.0; stir("joy", 0.8, "Somebody gave me ₹%d today, without one question. Such people exist!" % w[5]); GameState.count("kindness"); Deeds.add(1)
	b.learn({"what": "helped somebody in need", "text": "Somebody paid ₹%d for %s, just like that." % [w[5], b.name], "you": true, "bad": false, "seen": true, "t": Talk.clock})
	return [b.pick(["For me? No, I cannot... God bless you. I will tell my whole family.", "You do not even know me! I will give it back. I promise.", "I have no words. Come to our house for food. Any day!"]), 0.55, "greet"]
