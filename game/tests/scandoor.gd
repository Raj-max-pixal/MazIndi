extends Node
## Two working places behind one door, over all towns. --script=scandoor --part=0..2
var main: Node
func _ready() -> void:
	while main == null or main.state != 0: await get_tree().process_frame
	var part := 0; for a in OS.get_cmdline_user_args(): if a.begins_with("--part="): part = a.substr(7).to_int()
	var i := 0; var all := 0
	for id in Place.index():
		i += 1; if i % 3 != part: continue
		var P := Place.load_place(id); if P == null: continue
		var F: Array = P.head.get("facilities", []); var bad := []
		for a in F.size(): for b in a: if Vector2(F[a].p[0] - F[b].p[0], F[a].p[2] - F[b].p[2]).length() < 1.2: bad.append("%s+%s" % [F[b].t, F[a].t])
		all += bad.size(); if bad.size() > 0: print("N ", id, " ", F.size(), " ", bad)
	print("ALL ", all); get_tree().quit()
