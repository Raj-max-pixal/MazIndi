class_name Credit extends Node
## Costly things on monthly instalments, through the bank of the game: a part now, the rest in 3, 6 or 12 months. Play money only.
## A month is 28 days, as on the calendar. The bank takes the instalment by itself from the account, then from your pocket. After two missed months the thing goes back.
const MONTH := 28
const FROM := 9000                    # nothing cheaper is sold on loan
const DOWN := 0.2                     # paid at once
const PLANS := [[3, 0.02], [6, 0.05], [12, 0.10]]      # [months, what the bank adds]
var main: Node
static func book() -> Array: return GameState.more.get_or_add("credit", [])
static func owed() -> int:
	var s := 0; for q in book(): s += int(q.left) * int(q.each)
	return s
static func of(g: Dictionary) -> Dictionary:      # the open contract of a vehicle
	for q in book(): if q.kind == "vehicle" and str(q.ref) == str(g.get("reg", "-")): return q
	return {}
static func closed() -> int: return int(GameState.more.get("credit_done", 0))
func limit() -> int: return 150000 + 25000 * mini(8, int(GameState.skill)) + 150000 * mini(6, closed()) + (500000 if GameState.home.get("owned", false) else 0) + 3 * main.life.have()
static func down(p: int) -> int: return int(ceilf(p * DOWN / 10.0)) * 10
static func each(p: int, plan: int) -> int: return int(ceilf((p - down(p)) * (1.0 + PLANS[plan][1]) / PLANS[plan][0]))
static func can(id: String) -> bool: var q := Goods.info(id); return int(q.get("p", 0)) >= FROM and Goods.one_time(id) and q.get("slot", "") != "weapon"
## Why not, or "" when the bank agrees.
func why(p: int) -> String:
	if book().any(func(q): return int(q.get("late", 0)) > 0): return "The bank waits for an instalment of yours. Pay that first."
	if owed() + p - down(p) > limit(): return "The bank lends you up to ₹%s. You already owe ₹%s." % [Store.money(limit()), Store.money(owed())]
	if main.life.have() < down(p): return "The first part is ₹%s. You have ₹%s." % [Store.money(down(p)), Store.money(main.life.have())]
	return ""
## Pays the first part and writes the contract. ref: the id of the thing, or for a vehicle its number plate.
func sign_(name_: String, p: int, plan: int, kind: String, ref: String) -> bool:
	var w := why(p); if w != "": GameState.toast.emit("No loan", w); Sfx.play("fail", -10); return false
	if not main.life.pay(down(p), name_ + ", first part"): return false
	GameState.bank.open = true; book().append({"n": name_, "p": p, "left": int(PLANS[plan][0]), "of": int(PLANS[plan][0]), "each": each(p, plan), "due": GameState.day + MONTH, "late": 0, "kind": kind, "ref": ref}); GameState.count("credit")
	Phone.msg("Bank", "%s: ₹%s paid. Then %d instalments of ₹%s, the first on day %d. Phone, Bank shows them all." % [name_, Store.money(down(p)), int(PLANS[plan][0]), Store.money(each(p, plan)), GameState.day + MONTH + 1]); return true
## The account first, then the pocket.
func _take(n: int, what: String) -> bool:
	if main.life.have() < n: return false
	var c := mini(n, GameState.bank.balance); GameState.bank.balance -= c; GameState.coins -= n - c; main.life.note(what, -n); return true
func pay(q: Dictionary) -> bool:
	if not _take(int(q.each), q.n): GameState.toast.emit("Not enough money", "The instalment is ₹%s." % Store.money(int(q.each))); Sfx.play("fail", -10); return false
	q.left = int(q.left) - 1; q.late = maxi(0, int(q.late) - 1); q.due = int(q.due) + MONTH; Sfx.play("coin", -6); _over(q); return true
func pay_all(q: Dictionary) -> bool:
	var n := rest(q); if not _take(n, q.n + ", the rest"): GameState.toast.emit("Not enough money", "It is ₹%s." % Store.money(n)); Sfx.play("fail", -10); return false
	q.left = 0; Sfx.play("coin", -6); _over(q); return true
static func rest(q: Dictionary) -> int: return int(int(q.left) * int(q.each) * 0.98)      # a little less for paying early
func _over(q: Dictionary) -> void:
	if int(q.left) > 0: return
	book().erase(q); GameState.more["credit_done"] = closed() + 1; Phone.msg("Bank", "%s is paid. It belongs to you alone now. We lend you more next time." % q.n); GameState.toast.emit("Paid to the end", "%s is all yours." % q.n); Sfx.play("complete", -8)
func morning() -> void:
	for q in book().duplicate():
		var d := int(q.due) - GameState.day
		if d == 3: Phone.msg("Bank", "In three days: ₹%s for %s." % [Store.money(int(q.each)), q.n])
		while int(q.left) > 0 and int(q.due) <= GameState.day:
			if _take(int(q.each), q.n): q.left = int(q.left) - 1; q.late = 0; q.due = int(q.due) + MONTH; Phone.msg("Bank", "₹%s for %s received. %s" % [Store.money(int(q.each)), q.n, "%d more." % int(q.left) if int(q.left) > 0 else "That was the last one."]); _over(q); continue
			q.late = int(q.late) + 1; q.due = int(q.due) + MONTH; q.each = int(int(q.each) * 1.03)
			if int(q.late) >= 2: back(q); break
			Phone.msg("Bank", "The instalment for %s could not be paid. A small fee was added. If the next one fails too, the thing goes back." % q.n); GameState.toast.emit("Instalment not paid", "%s: ₹%s are missing. Phone, Bank." % [q.n, Store.money(int(q.each))])
## Two months without money: they come and fetch it, and nothing more is owed.
func back(q: Dictionary) -> void:
	book().erase(q); if q.kind == "vehicle":
		for i in GameState.garage.size(): if str(GameState.garage[i].get("reg", GameState.garage[i].get("st", {}).get("plate", ""))) == str(q.ref): main.motors._gone(i); break
	else:
		if String(q.ref).begins_with("o"): GameState.wardrobe.erase(int(String(q.ref).substr(1))); if GameState.outfit == int(String(q.ref).substr(1)): GameState.outfit = 0
		else: Goods.take(q.ref); for s in GameState.worn.keys(): if GameState.worn[s] == q.ref: GameState.worn.erase(s)
		Goods.dress(main.player)
	Phone.msg("Bank", "Two men with a long list fetched it: %s. You owe nothing for it any more." % q.n); GameState.toast.emit("Taken back: " + q.n, "Two instalments were missing."); Sfx.play("fail", -6)
# --- pages -------------------------------------------------------------------------------------------------
## Cards for a list: what each plan costs.
func plans(p: int, f: Callable) -> Array:
	var o := []; var w := why(p); for i in PLANS.size():
		var r := {"n": "On loan: %d months" % PLANS[i][0], "p": "₹%s now" % Store.money(down(p)), "d": "then ₹%s a month, ₹%s together" % [Store.money(each(p, i)), Store.money(down(p) + each(p, i) * int(PLANS[i][0]))], "c": Color("0a6b8a"), "f": f.bind(i)} as Dictionary; if w != "": r["off"] = w
		o.append(r)
	return o
func offer(id: String, cash: Callable, back_: Callable, got := Callable()) -> void:      # a thing of the shops
	var q := Goods.info(id); var p: int = Trade.price(id); var rows := [{"n": "Pay all now", "p": "₹" + Store.money(p), "d": "Cash, then the account", "c": Style.MARI, "f": func(): main.board.close(); cash.call()}]
	rows += plans(p, _buy.bind(id, p, got)); rows.append({"n": "Back", "f": func(): main.board.close(); back_.call()})
	main.board.open(q.n, "All at once, or a part every month. The bank adds a little for waiting.", rows)
func _buy(i: int, id: String, p: int, got: Callable) -> void:
	var q := Goods.info(id); if not sign_(q.n, p, i, "goods", id): return
	main.board.close(); Goods.give(id); GameState.count("buy"); GameState.toast.emit("Bought: " + q.n, "₹%s every month, %d times." % [Store.money(each(p, i)), PLANS[i][0]]); if got.is_valid(): got.call()
func app(ph: Phone, v: Control) -> void:      # in the bank app
	if book().is_empty(): return
	ph._text(v, "Instalments, ₹%s to go" % Store.money(owed()), 17, Style.MARI)
	for q in book():
		ph._btn(v, "%s: pay ₹%s" % [q.n, Store.money(int(q.each))], func(): pay(q); ph.show_app("bank"), "%d of %d left, the bank takes the next on day %d%s" % [int(q.left), int(q.of), int(q.due) + 1, ".  One is missing!" if int(q.late) > 0 else ""]); if int(q.left) > 1: ph._btn(v, "   Pay all of it: ₹%s" % Store.money(rest(q)), func(): pay_all(q); ph.show_app("bank"))
func desk() -> void:      # at the counter of the bank
	var rows := []; for q in book(): rows.append({"n": "%s: pay one" % q.n, "p": "₹" + Store.money(int(q.each)), "d": "%d of %d left, due on day %d" % [int(q.left), int(q.of), int(q.due) + 1], "f": func(): pay(q); desk()}); rows.append({"n": "%s: pay everything" % q.n, "p": "₹" + Store.money(rest(q)), "f": func(): pay_all(q); desk()})
	if rows.is_empty(): rows.append({"head": true, "n": "You owe nothing. Things from ₹%s can be bought on instalments in every shop." % Store.money(FROM)})
	main.life.close(); main.board.open("Your instalments", "The bank takes them by itself, every %d days." % MONTH, rows)
