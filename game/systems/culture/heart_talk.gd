class_name HeartTalk
## What people of the app write: each in their own way, from what you wrote, what they do, where they come from and what they know of you already.
## Friendly words between grown-ups. A no is said clearly, and it counts.
const FROM := {
	"south": [["Meenakshi", "Tamilselvi", "Malar", "Kayalvizhi", "Yazhini", "Nila", "Poongodi", "Thenmozhi", "Ilakkiya", "Oviya", "Dharani", "Vennila", "Kanmani", "Abirami", "Mathangi"], ["Vetri", "Karthik", "Naveen", "Kathir", "Elango", "Senthil", "Anbu", "Pugazh", "Maran", "Bharani"], ["Madurai", "Coimbatore", "Tirunelveli", "Thanjavur", "Nagercoil", "Salem", "Trichy"]],
	"west": [["Rutuja", "Sayali", "Mrunal", "Tejal", "Hetal", "Kinjal", "Gauri", "Avani", "Janhavi", "Sharvari"], ["Omkar", "Tushar", "Hardik", "Chirag", "Nikhil", "Parth", "Sagar"], ["Pune", "Nashik", "Surat", "Vadodara", "Panaji", "Kolhapur"]],
	"north": [["Ishani", "Ritika", "Harleen", "Gurpreet", "Aarohi", "Zoya", "Zeenat", "Mehak", "Simran", "Naina", "Kavya", "Shreya"], ["Arjit", "Rohan", "Harjot", "Imran", "Kabir", "Manish", "Vikas", "Yusuf"], ["Lucknow", "Jaipur", "Amritsar", "Shimla", "Varanasi", "Dehradun", "Bhopal"]],
	"east": [["Moumita", "Sohini", "Rimjhim", "Barnali", "Ankita", "Linthoi", "Mercy", "Tenzin", "Lalrin", "Papari"], ["Sourav", "Bikash", "Lobsang", "Dhruba", "Tomba", "Anirban"], ["Kolkata", "Shillong", "Guwahati", "Imphal", "Gangtok", "Bhubaneswar", "Aizawl"]],
	"kerala": [["Anjali", "Sharon", "Neethu", "Farida", "Aswathy", "Merin", "Lakshmi", "Fathima", "Parvathy"], ["Joseph", "Rahim", "Vishnu", "Akhil", "Jibin", "Shameer"], ["Kochi", "Kozhikode", "Thrissur", "Kannur", "Kollam"]],
	"deccan": [["Nandini", "Kaveri", "Revathi", "Sahana", "Chaitra", "Spandana", "Harika", "Lavanya", "Deeksha", "Bhoomika"], ["Prakash", "Dinesh", "Manoj", "Chetan", "Ravi Teja", "Sudeep", "Girish"], ["Mysuru", "Hubballi", "Vijayawada", "Warangal", "Udupi", "Hyderabad"]]}
const HOME := {"Tamil Nadu": "south", "Puducherry": "south", "Kerala": "kerala", "Karnataka": "deccan", "Andhra Pradesh": "deccan", "Telangana": "deccan", "Maharashtra": "west", "Gujarat": "west", "Goa": "west", "West Bengal": "east", "Odisha": "east", "Assam": "east"}
## [job, what a day of it is like]
const JOBS := [["nurse", "Two emergencies, one lost slipper, and a grandfather who sang for the whole ward"], ["bus driver", "Eleven rounds, no scratch, and one passenger who paid with mangoes"], ["software tester", "I broke the same program nine times. They pay me for that"], ["tailor", "Four blouses, all of them needed yesterday"], ["school teacher", "Thirty-eight children and one frog. The frog behaved best"], ["chef", "Three hundred plates. I ate standing, as always"], ["lawyer", "Waited six hours, spoke for four minutes, won"], ["vet", "A goat ate my list, then looked proud"], ["bank clerk", "Counted money all day, none of it mine"], ["sound engineer", "Recorded rain on a tin roof. Best job in the world"], ["pharmacist", "Read forty prescriptions. Doctors should learn to write"], ["architect", "Drew a staircase. Somebody wants it without steps"], ["dancer", "Practised one turn a hundred times. The last one was right"], ["marine biologist", "Followed a turtle for three hours. She was not impressed"], ["train ticket checker", "Two hundred tickets and a wedding party without any"], ["photographer", "A bride, a groom, and forty aunties who all blinked"], ["potter", "Six pots, two survivors"], ["electrician", "On a pole at noon. I could see your whole town"], ["journalist", "Ran after a story. The story ran faster"], ["farmer", "Water came at four in the morning, so did I"], ["weaver", "Half a metre of silk. That is a good day"], ["fitness trainer", "Told twenty people to breathe. That is the secret, nothing more"], ["radio presenter", "Talked to a whole city and nobody answered. So thank you for writing"], ["bakery owner", "Up at three, sold out at nine"], ["traffic police officer", "Stood in the sun and was hated by everybody. Then a child saluted"], ["librarian", "Found a love letter in a book from 1974. I put it back"], ["pilot", "Two landings. One of them I am proud of"], ["game artist", "Painted leaves for eight hours. They move in the wind now"], ["fisherwoman", "Small fish, big waves"], ["physiotherapist", "Somebody walked again today. I cried in the store room"]]
const LIKES := ["long walks by the sea", "old film songs", "very hot biryani", "stray dogs", "cricket on Sunday", "books with sad endings", "night trains", "gardening on the roof", "silent mornings", "loud weddings", "chess", "riding in the rain", "temple towers at sunrise", "badly sung karaoke", "mountain roads", "filter coffee", "kites", "cooking for ten", "badminton at six", "old maps", "star gazing", "second-hand books", "folk dances", "swimming far out", "mango season", "silly jokes"]
const LINES := ["My mother wrote this text. I changed only everything.", "Looking for somebody who shares the last piece of cake.", "I am punctual. Yes, I know. Here.", "I laugh at my own jokes, so you do not have to.", "Tell me the best tea stall and we talk further.", "No games, please. Except carrom.", "I talk to plants. They have not complained.", "Good morning messages without pictures of roses, please.", "Half my heart is in %s, the other half is hungry.", "If you can fold a fitted bedsheet, write at once.", "I moved here from %s for the work and stayed for the food.", "My cousin made me join. She is reading this too. Hello, cousin.", "Slow walker, fast talker.", "I own one good sari and four hundred opinions.", "Ask me about %s. Not about marriage. Not yet.", "Please have a hobby.", "I will win at antakshari. Be warned.", "Quiet at first. After tea, not any more."]
const MEN_LINES := {13: "I own one good shirt and four hundred opinions."}
const WAY := ["warm", "shy", "dry", "direct", "dreamy"]
## How a sentence begins and ends in the mouth of each kind of person.
const TOUCH := {"warm": [["", "", "Ah, nice. ", "So good to read you. "], ["", " And you?", " Tell me more of you.", " I am smiling at my phone."]], "shy": [["Hm. ", "I do not know if this is interesting, but... ", "", ""], ["", " Sorry, I write too much.", " ...That is all. Or not.", ""]], "dry": [["", "Breaking news: ", "Well. ", ""], ["", " Write that down.", " No applause, please.", ""]], "direct": [["", "", "Short answer: ", ""], ["", " Your turn.", " Now you.", ""]], "dreamy": [["", "Do you know that feeling? ", "", "I was just looking at the sky. "], ["", " Strange, no?", " Sometimes I think of that at night.", ""]]}
## Subjects: what you may write, then what comes back. %j a day of the job, %w the job, %c the home town, %a and %b what they like, %t this town.
const TOPIC := {
	"day": [["What did you do today?", "How was your day?"], ["%j.", "Work first: %j. Then your message. That was the good part.", "Nothing for the newspapers. %j."]],
	"like": [["You like %a? Tell me!", "How did you come to %a?"], ["Yes! Finally somebody reads the text. I could write three pages about %a.", "My grandmother began it. %A, every Sunday, no excuses.", "It is the one thing that makes my head quiet."]],
	"like2": [["And %b? Really?", "You wrote %b. I have questions."], ["Really. Do not laugh before you have tried it.", "%B, yes. My friends have stopped asking why.", "I started because of a bet. I lost the bet and kept the habit."]],
	"city": [["Do you miss %c?", "What is %c like?"], ["Every evening at six. In %c the whole street sits outside at six.", "%c is slower and louder. The people there have time.", "My mother sends pickles by bus. So a part of %c arrives every month."]],
	"food": [["What do you like to eat?", "Tea or coffee?"], ["Everything that needs both hands.", "Coffee, strong, in a steel tumbler. This is not a discussion.", "What my mother cooks in %c. Here I am still searching."]],
	"music": [["Which music do you listen to?", "Do you sing?"], ["Old songs when it rains, drums when I clean the house.", "Only in the bathroom. The neighbours have written me a letter.", "Whatever the bus driver plays. He has good taste."]],
	"laugh": [["What makes you laugh?", "Tell me something funny"], ["People who fall over their own words. Like me, now.", "My father taking selfies. He has four hundred pictures of his forehead.", "A cow once followed me home. We still greet each other."]],
	"dream": [["What is your dream?", "Where are you in ten years?"], ["A small house with a big tree. The rest can wait.", "To see snow once, and then come back quickly.", "To be good at being a %w, and still have evenings."]],
	"family": [["Tell me about your family", "Do you have brothers and sisters?"], ["Two brothers, one phone charger. You can imagine.", "Small family, loud kitchen. My mother runs it like an airport.", "My sister is my best friend and my worst critic."]],
	"weekend": [["What do you do on Sunday?", "Any plan for the holiday?"], ["%A, then sleep, then regret that it is Monday.", "I wash clothes and make big plans. Only the clothes get done.", "Out of the house early, before anybody can ask me for something."]],
	"rain": [["Do you like the rain?", "Sun or rain?"], ["Rain, with something fried in the hand.", "Sun in the morning, rain at five, a book at six.", "I like it until I remember the washing on the roof."]],
	"travel": [["Where would you travel?", "Sea or mountains?"], ["By train, the slow one, with the window open.", "The sea. The mountains never answer.", "To %c first, always. After that, anywhere with good roads."]],
	"brave": [["What are you afraid of?", "What was your bravest day?"], ["Lizards. Do not tell anybody.", "The day I left %c with one bag. I cried until the second station, then I ate.", "Asking for a raise. I did it. My knees did not know that I had won."]],
	"fest": [["Which festival do you like most?", "Are you a festival person?"], ["The one with the lamps. For one night every street looks like a sentence with a good end.", "Holi, but only until eleven. After that I want a bath.", "Whichever one has a holiday on both sides."]],
	"nice": [["You write beautifully", "I like how you think"], ["Thank you. That is a better thing to say than what most people write.", "Careful, I will save this message.", "Now I have to write something clever. Wait. No. Thank you."]]}
## What they ask you: the question, and what you can answer. The key is remembered.
const ASK := {
	"food": ["Now I ask. What do you eat when nobody is looking?", ["Biryani, always", "Cold dosa from yesterday", "Something sweet"], "%s. I will not forget that."],
	"music": ["Which song do you play loudest?", ["Kuthu with big drums", "Slow old songs", "Whatever is new"], "%s! Good. That tells me more than a photo."],
	"time": ["Are you a person of the morning or of the night?", ["The morning", "The night", "Neither, I need tea first"], "%s. I guessed it from the hours you write."],
	"rest": ["What do you do when everything is too much?", ["I walk by the sea", "I ride my bike", "I call my mother"], "%s. That is a good answer. An honest one."],
	"where": ["If we ever drink a coffee, where would it be?", ["A small tea stall", "Near the water", "Somewhere with a fan"], "%s. Noted. I am not promising anything. But noted."],
	"pet": ["Dogs, cats or fish?", ["Dogs", "Cats", "Fish. They do not bark"], "%s. My neighbour's animals will be informed."]}
const BACK := {"food": ["You said %s, remember? I passed a place today and had to think of you.", "I ate badly today. It should have been %s, as you said."], "music": ["They played your kind of music in the bus: %s. I nearly wrote to you at once."], "time": ["%s, you said. So I waited with this message."], "rest": ["You told me what you do when it is too much: %s. I tried it. It works."], "where": ["I thought about your place for a coffee. %s. Yes."], "pet": ["%s, you said. I saw one with a face like a minister."]}
const FIRST := ["Good morning. No roses, I promised.", "I had to tell somebody: %j.", "Are you there? I have news. They are small.", "I saw something like %a today and thought of our talk.", "The power is gone here. I am spending my last battery on you."]
const COLD := ["Hm. Not this question, please.", "Many things. Too long to type.", "I do not know you well enough for that yet.", "Let us talk about something else."]
const AGAIN := ["You asked me that already! I remember, I was there.", "We had this one. Second time costs a tea.", "Same question, same answer. Next!"]
const LIMIT := ["No. Not like that with me. Talk to me properly, or not at all.", "I do not like that. Please do not write such things."]
const PRIVATE := ["No. We do not know each other yet.", "No. My address is for people who have met my mother."]
const HURT := ["That was not nice. I will read a book now.", "I did nothing to you. Why this tone?"]
const SORRY := ["All right. Everybody has a bad day. Thank you for saying it.", "Accepted. Once."]
const LATER := ["Today I cannot, there is work until late. Ask me tomorrow?", "My cousin is visiting today. Another day, yes?", "Not today, I am tired as a bus. But do ask again."]
const NOTYET := ["Not yet. Let us write a little more first.", "Slowly. I like slow things."]
const NEVER := "No. I am sorry, it does not fit. I wish you all the best, truly."
const INVITE := ["Listen. Before I lose my courage: shall we drink a tea? Today, somewhere with people.", "I think we have written enough to survive one coffee. What do you say?", "My shift is over. I am hungry and you are funny. Shall we meet?"]
const RUDE := ["sexy", "sex", "nude", "naked", "kiss", "hot body", "bikini", "sleep with", "bed with", "strip", "boobs"]
const PRIVY := ["address", "where do you live", "your house", "send photo", "send me a photo", "more photos", "password", "bank account", "otp"]
const HINT := {"day": ["day", "today", "doing", "work"], "food": ["eat", "food", "tea", "coffee", "biryani", "dosa", "hungry", "cook"], "music": ["music", "song", "sing", "dance"], "city": ["home", "native", "from", "town", "city"], "laugh": ["funny", "joke", "laugh"], "dream": ["dream", "future", "years"], "family": ["family", "brother", "sister", "mother", "father"], "weekend": ["weekend", "sunday", "holiday", "free time", "hobby"], "rain": ["rain", "weather", "sun", "hot"], "travel": ["travel", "trip", "sea", "mountain", "train"], "brave": ["afraid", "fear", "brave"], "fest": ["festival", "diwali", "pongal", "holi", "onam", "christmas", "eid"], "nice": ["beautiful", "nice", "sweet", "smile", "lovely", "you are", "like you"]}

static func has(t: String, L: Array) -> bool:
	var s := " " + t.to_lower() + " "; for w in L: if s.contains(w if w.length() > 4 else " " + w): return true
	return false
static func pick(L: Array, k: int) -> Variant: return L[absi(k) % L.size()]
static func fill(t: String, q: Dictionary) -> String:
	var cap := func(s: String) -> String: return s.left(1).to_upper() + s.substr(1)
	return t.replace("%A", cap.call(q.likes[0])).replace("%B", cap.call(q.likes[1])).replace("%a", q.likes[0]).replace("%b", q.likes[1]).replace("%j", q.day).replace("%w", q.job).replace("%c", q.city)
## In their own way, but not every time.
static func touch(t: String, q: Dictionary, k: int) -> String:
	var W: Array = TOUCH[q.way]; var a: String = pick(W[0], k / 3); var z: String = pick(W[1], k / 7); if t.length() > 110: z = ""
	return a + (t if a == "" or a.ends_with(". ") or a.ends_with("? ") else t) + z
static func topic_of(t: String) -> String:
	var best := ""; var bl := 0; for k in HINT: for w: String in HINT[k]: if has(t, [w]) and w.length() > bl: best = k; bl = w.length()
	return best
## [answer, how much warmer or colder, what they ask you next ("" for nothing)]
static func answer(q: Dictionary, m: Dictionary, text: String, topic: String) -> Array:
	var k := hash([q.id, m.said.size(), text]); var warm := float(m.w); var T: Array = m.get_or_add("topics", [])
	if has(text, RUDE): m["rude"] = int(m.get("rude", 0)) + 1; return [LIMIT[0] if int(m.rude) < 2 else NEVER, -0.35 if int(m.rude) < 2 else -1.0, ""]
	if has(text, PRIVY): return [pick(PRIVATE, k), -0.15, ""]
	var it := Reply.intent(text) if topic == "" else ""
	if it in ["insult", "threat"]: m["hurt"] = true; return [pick(HURT, k), -0.25, ""]
	if it == "sorry": var was: bool = m.get("hurt", false); m.erase("hurt"); return [pick(SORRY, k) if was else "For what? Nothing happened.", 0.08 if was else 0.0, ""]
	var name_ := said_name(text); if name_ != "": m["name"] = name_; return ["%s. A good name. I will use it when I am cross with you." % name_, 0.08, ""]
	if it == "you_know" and m.has("name"): return ["Of course. %s. I remember more than you think." % m.name, 0.05, ""]
	if topic == "": topic = topic_of(text)
	if topic in T: return [pick(AGAIN, k), 0.0, _next(m, k)]
	if topic != "" and warm < 0.12 and absi(k) % 3 == 0: return [pick(COLD, k), 0.0, ""]
	if topic != "": T.append(topic); return [touch(fill(pick(TOPIC[topic][1], int(q.id) + int(q.id) / 7), q), q, k), 0.09 if topic != "nice" else 0.05, _next(m, k)]
	if text.strip_edges().ends_with("?"): return [touch(pick(["I would have to think about that. Ask me again when we sit somewhere.", "Good question. My answer changes every week.", "Yes and no. More yes."], k), q, k), 0.03, ""]
	if text.length() < 6: return [pick(["That is a short message. Is your thumb tired?", ":) And?", "Go on, I am reading."], k), 0.0, _next(m, k)]
	return [touch(pick(["I like that you tell me this.", "Really? I would not have guessed.", "That sounds like you. I think I begin to know how you sound.", "I read it twice."], k), q, k), 0.04, _next(m, k)]
static func _next(m: Dictionary, k: int) -> String:      # their own question, now and then
	var me: Dictionary = m.get_or_add("me", {}); if absi(k) % 5 > 2 or m.get("ask_me", "") != "": return ""
	var L := ASK.keys().filter(func(a): return not me.has(a)); return "" if L.is_empty() else L[absi(k / 5) % L.size()]
static func said_name(t: String) -> String:
	var s := t.to_lower(); for p in ["my name is ", "i am called ", "call me ", "en peru ", "en per "]:
		var i := s.find(p); if i >= 0: var n := t.substr(i + p.length()).strip_edges().get_slice(" ", 0).trim_suffix(".").trim_suffix(",").left(16); if n.length() > 1: return n.left(1).to_upper() + n.substr(1)
	return ""
## Something from an earlier talk comes back.
static func recall(q: Dictionary, m: Dictionary, k: int) -> String:
	var me: Dictionary = m.get("me", {}); var hi: String = (m.name + "! ") if m.has("name") and absi(k) % 2 == 0 else ""; if me.is_empty(): return hi + fill(pick(FIRST, k), q)
	var a: String = me.keys()[absi(k) % me.size()]; var L: Array = BACK[a]; var s: String = me[a]; var t: String = pick(L, k / 3); return hi + t % (s if t.begins_with("%s") else s.left(1).to_lower() + s.substr(1))
