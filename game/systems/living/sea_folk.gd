class_name SeaFolk extends Node3D
## People who sit on the long wall at the sea: alone with a phone, two and two, three friends. Only near you, never more than MOST, and they go home late.
const MOST := 14
const NEAR := 62.0
const LOOK := ["man_shirt", "woman_salwar", "man_tee", "woman_saree", "man_kurta", "woman_salwar"]
const ACTS := ["", "talk", "scroll", "look", "", "selfie", "eat"]
var main: Node
var sitting := {}                # place -> Interior.Person
var _t := 3.0
func arrive() -> void:
	for k in sitting: if is_instance_valid(sitting[k]): sitting[k].queue_free()
	sitting.clear()
## How full the wall is at this hour, 0 to 1.
static func full(h: float) -> float: return 1.0 if h > 16.0 and h < 22.5 else (0.6 if h > 5.5 and h < 9.5 or h >= 22.5 else (0.3 if h >= 9.5 else 0.15))
func _process(dt: float) -> void:
	_t -= dt; if _t > 0.0 or World.P == null or World.P.shore.is_empty() and sitting.is_empty(): return
	_t = 0.5; var me: Vector3 = main.player.global_position
	for k: Vector3 in sitting.keys():
		if is_instance_valid(sitting[k]) and k.distance_to(me) < NEAR + 14.0: continue
		if is_instance_valid(sitting[k]): sitting[k].queue_free()
		sitting.erase(k); break
	if main.state != main.PLAY or main.life.room or sitting.size() >= mini(MOST, maxi(4, int(Settings.v.npcs))) or main.weather.rain > 0.3: return
	var best: Array = []; var bd := NEAR
	for q in World.spots: if q[0] == "sea" and not sitting.has(q[1]): var d: float = q[1].distance_to(me); if d < bd and (d > 24.0 or sitting.size() < 3) and absi(hash([q[3], GameState.day])) % 100 < full(GameState.hour) * 100.0: bd = d; best = q
	if best.size() > 0: _sit(best)
func _sit(q: Array) -> void:
	var h := absi(hash([q[1], GameState.day])); var l: String = LOOK[h % LOOK.size()]; var p := Cast.person(self, main, l, q[1], q[2], ACTS[(h / 7) % ACTS.size()], "sea %d" % (h % 9973), People.wear(l, h % 99991, 19 + h % 40, {}, [])); p.sit = 1.0; p.player = null; p.slow = 2
	if p.act == "scroll" or p.act == "selfie": p.rig.hold("phone")
	sitting[q[1]] = p
