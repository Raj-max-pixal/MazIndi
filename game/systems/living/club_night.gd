class_name ClubNight extends Node
## The club has a life of its own: you can stand at the decks for a wage, pay a dance group that moves in step, or ask for a song from your part of the country.
var main: Node
var group: Array = []
var stats := {"dj": 0, "hired": 0}
var _snd := AudioStreamPlayer.new()
var _t := 0.0
const FEE := 600
func _ready() -> void: _snd.volume_db = -9.0; _snd.bus = "Master"; add_child(_snd); _snd.finished.connect(func(): _snd.play())
func here() -> bool: return main.life.room != null and main.life.room.f.t == "club"
func offers(f: Dictionary) -> Array:
	return [["Stand at the decks tonight · up to ₹%d" % main.life.wage("dj"), main.life.start_job.bind("dj", f)], ["Send the dancers home" if group.size() > 0 else "Hire the dance group · ₹%d" % FEE, hire], ["Play one of ours, DJ!", song]]
func hire() -> void:
	main.life.close(); if group.size() > 0: _home(); return
	if not here() or not main.life.pay(FEE, "Dance group"): return
	var R: Interior = main.life.room; var L := ["woman_kurta", "man_tee", "woman_salwar", "man_shirt", "woman_tee", "man_kurta"]
	for i in 6: var p := Cast.person(R, main, L[i], R.to_global(Vector3(-2.5 + i * 1.0, 0.03, -1.9 + 0.9 * (i % 2))), 0.0, "dance", "", {"top": Color(0.85, 0.10, 0.45) if L[i].begins_with("woman") else Color(0.10, 0.10, 0.12), "bottom": Color(0.95, 0.75, 0.15) if L[i].begins_with("woman") else Color(0.12, 0.12, 0.14), "accent": Color(0.95, 0.75, 0.15)}); group.append(p)
	stats.hired += 1; song(); GameState.toast.emit("The group is here", "Six people, one step. The floor makes room.")
func _home() -> void:
	for p in group: if is_instance_valid(p): p.queue_free()
	group.clear()
func song() -> void: main.life.close(); var S: Array = Tunes.LOCAL.get(World.P.head.state, ["radio_hi"]); var id: String = S.pick_random(); _snd.stream = Tunes.load_(id); _snd.play(); GameState.toast.emit("DJ", "\"%s\", in %s!" % [Tunes.RADIO[id][0], Tunes.RADIO[id][1]])
## A gig: hands at the decks, the needle in the green field, the wage by how the floor liked it.
func gig() -> void:
	var L: Life = main.life; if not here(): L.shift = {}; return
	var S: Vector3 = Interior.SIZE.club; L.close(); song(); main.play.begin("dj", [Vector3(0, 0.72, -S.z / 2 + 1.0), "dj", "", 0, 0.0], func(share: float): _paid(share))
	if not main.play.on: L.shift = {}
func _paid(share: float) -> void:
	var L: Life = main.life; if L.shift.is_empty(): return
	L.shift.good = int(round(share * L.shift.of)); stats.dj += 1; GameState.count("dj"); for p in L.room.staff if L.room else []: if is_instance_valid(p) and share > 0.5: p.act = "dance"
	L._end_shift(true, "")
func _process(dt: float) -> void:
	if not here():
		if _snd.playing: _snd.stop()
		if group.size() > 0: group.clear()      # they went with the room
		return
	_t += dt; for i in group.size(): var p = group[i]; if is_instance_valid(p) and p.act == "dance": p._t = _t      # all in one step
	if main.life.room.lamps_.size() > 3 and _snd.playing: for i in 4: main.life.room.lamps_[i].light_energy = 1.0 + 2.2 * maxf(0.0, sin(_t * 6.6 + i * 1.6))
