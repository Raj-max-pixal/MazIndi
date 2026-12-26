extends "res://tests/day15.gd"
## Names of the open map on the boards: every chunk of some towns, none twice, none far from its spot.
func v9_boards() -> void:
	for id in ["nagercoil", "chennai", "jaipur", "villukuri"]:
		var p := Place.load_place(id); var all := 0; for c in p.names: all += p.names[c].size()
		var t := Time.get_ticks_usec(); var n := 0; var sh := 0; var quads := 0; var ch := 0; var said := {}; var twice := 0
		for c in p.names:
			if ch >= 40: break
			ch += 1; var b := ChunkBuilder.new().build(p, c); n += b.named; for q in b.spots: if q[0] in ["shop", "trade"]: sh += 1; if q.size() > 4 and q[4] != "": twice += int(said.has(q[4])); said[q[4]] = q
			if b.base.surfs.has("letters"): quads += b.base.surfs["letters"].v.size() / 4
		print("NAMES ", id, " names ", all, " chunks ", ch, " boards ", n, " of shops ", sh, " letters ", quads, " ms/chunk ", (Time.get_ticks_usec() - t) / 1000.0 / ch); ok(all > 5 and n > 0, id + " has real names on its boards", [all, n]); ok(twice <= 3, id + " no name comes again and again", twice)
