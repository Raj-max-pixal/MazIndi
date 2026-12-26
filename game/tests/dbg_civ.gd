extends Node
func _ready() -> void:
	var main := get_parent(); await get_tree().create_timer(0.5).timeout; main.new_game("chennai"); while main.state != 2: await get_tree().process_frame
	for id in ["chennai", "nagercoil", "madurai", "kanyakumari"]:
		if World.P.id != id: main.travel(id); while main.state != 2: await get_tree().process_frame
		var n := {}; for b in World.P.head.civic: n[b[4]] = n.get(b[4], 0) + 1
		var c := 0; for e in World.P.elen.size(): if hash(e * 7 + 3) % 100 < 45 and World.P.elen[e] >= 34 and World.P.ecls(e) >= 2 and World.P.ecls(e) <= 8 and not World.P.ebridge(e) and not main.carts.spot(World.P, e).is_empty(): c += 1
		print("CIV ", id, " carts ", c, " ", n)
	get_tree().quit()
