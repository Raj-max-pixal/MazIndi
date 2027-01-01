class_name Wear
## Shoes and clothes do not last for ever. Long ways wear the sole, days and falls wear the cloth. The cobbler and the tailor on the footpath mend them, and it is felt.
const SOLE := 9000.0                 # metres until a sole is through
const CLOTH := 9.0                   # days until a seam opens
static var _p := Vector3.INF
static var _t := 0.0
static func book() -> Dictionary: return GameState.more.get_or_add("wear", {"sole": 0.0, "cloth": 0.0, "said": 0})
static func sole() -> float: return float(book().sole)
static func cloth() -> float: return float(book().cloth)
## Four times a second at most. A torn sole tires the legs, no more than that.
static func tick(P: Player, dt: float) -> void:
	_t -= dt; if _t > 0.0: return
	_t = 0.25; var p := P.global_position; var d := p.distance_to(_p) if _p != Vector3.INF else 0.0; _p = p; if P.vehicle != null or P.air != null or d > 4.0 or d < 0.05: return
	if TempleSite.bare() or (PrayerHouse.off or HolySteps.off): return
	var B := book(); var was: float = B.sole; B.sole = minf(1.0, was + d / SOLE); if was < 1.0 and B.sole >= 1.0: GameState.toast.emit("The sole has come off", "You hear yourself walk: flap, flap. A cobbler on the footpath can stitch it.")
	if B.sole >= 1.0: P.stamina = minf(P.stamina, 0.75)
static func morning() -> void:
	var B := book(); var was: float = B.cloth; B.cloth = minf(1.0, was + 1.0 / CLOTH); if was < 1.0 and B.cloth >= 1.0: GameState.toast.emit("A seam has opened", "Under the arm, where everybody sees it. The street tailor needs two minutes.")
static func fall() -> void: var B := book(); B.cloth = minf(1.0, float(B.cloth) + 0.25)
static func say(v: float, names: Array) -> String: return names[0] if v < 0.25 else (names[1] if v < 0.65 else (names[2] if v < 1.0 else names[3]))
static func shoes() -> String: return say(sole(), ["This sole is still good. I will only clean it.", "The heel is thin on one side. You walk like a crab.", "Look here, I can see my finger through it.", "This is not a shoe any more, this is two shoes. Give it here."])
static func shirt() -> String: return say(cloth(), ["Nothing to mend. Good cloth.", "One button hangs by a thread.", "The seam is tired. Two more days and it opens.", "Open from here to here! Did a goat do this?"])
static func mend(what: String) -> bool: var B := book(); var bad: bool = float(B[what]) > 0.05; B[what] = 0.0; return bad
