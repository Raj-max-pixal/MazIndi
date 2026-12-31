class_name Palm extends Node
## An officer who comes for you because of something small: a note folded into the hand may end it. Some take it, some are honest, and then it is worse.
const HONEST := 45             # out of a hundred
var main: Node
var _t := 0.0
var _cop: Npc = null
var _talks: Npc = null            # the officer you are whispering with
static func honest(n: Npc) -> bool: return n.has_meta("clean") or absi(hash(n.brain.id * 31 + 7)) % 100 < HONEST
func price() -> int: return 400 * main.traffic.law.stars() + 100
## One officer alone, one or two stars, nobody dead, no officer hurt, you on foot with empty hands.
func who() -> Npc:
	var L: Law = main.traffic.law; var P: Player = main.player; if L.stars() < 1 or L.stars() > 2 or L.kills > 0 or L.cops_hurt or L.lethal() or P.vehicle or P.rig.rag or main.life.room or P.arms.drawn(): return null
	var near: Array = main.traffic.people.filter(func(n): return n.brain.job == "police" and not n.dead and n.state in ["arrest", "talk"] and n.global_position.distance_to(P.global_position) < 14.0); if near.size() != 1 or near[0].has_meta("clean") or near[0].global_position.distance_to(P.global_position) > 5.0: return null
	return near[0]
func _process(_dt: float) -> void:
	if _talks != null and not main.life.asking(): var n = _talks; _talks = null; if is_instance_valid(n) and n.state == "talk": _back(n)      # walked off without an answer
## Called by Main before the E key is looked at. True: the key belongs to this.
func tick() -> bool:
	_t -= get_process_delta_time(); if _t <= 0.0: _t = 0.15; _cop = who()
	if not is_instance_valid(_cop) or _cop.state != "arrest": return false
	main.hud.set_prompt(""); main.hud.say_prompt("[E]  \"Can we settle this here, sir?\"   ₹%d" % price()); if GameInput.just("interact"): offer(_cop)
	return true
func offer(n: Npc) -> void:
	_talks = n; n.state = "talk"; n._t = 60.0; n._arrest = 0.0; main.life.ask("Officer", "\"Settle? Hm. What do you have in mind?\" The street is suddenly very quiet.", [["Fold ₹%d into the handshake" % price(), give.bind(n)], ["Nothing. Sorry, sir", _back.bind(n)]])
func _back(n: Npc) -> void: _talks = null; main.life.close(); if is_instance_valid(n) and main.traffic.law.stars() > 0: n.state = "act"; n._start("arrest", main.player, main.player.global_position)
func give(n: Npc) -> void:
	_talks = null; var L: Law = main.traffic.law; var c := price(); main.life.close(); if not is_instance_valid(n): return
	if honest(n):
		n.set_meta("clean", true); n.bark("Keep your money. Now it is two cases!"); L.heat = maxf(L.heat, Law.STEPS[mini(L.stars(), 2)] + 0.2); L._note(); GameState.toast.emit("An honest officer", "It exists. And now there is one more star."); Deeds.add(-1); _back(n); return
	if not main.life.pay(c, "A handshake"): _back(n); return
	main.player.rig.play("shove", 0.5); L.clear(); n.state = "act"; n._t = 0.0; n.bark(["I saw nothing.", "Go, go. And drive slowly.", "Must have been somebody else."][randi() % 3]); Deeds.add(-2); GameState.count("handshake"); GameState.toast.emit("Nothing happened here", "The stars are gone. ₹%d too." % c)
