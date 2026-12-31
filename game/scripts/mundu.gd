class_name Mundu extends Node
## The cloth round the waist, folded up to the knee and let down again: with a key for the player, and by men in the streets of the south.
const KEY := "mundu"
static var _done := {}
var main: Node
var folds := 0
static func worn() -> bool:
	if HeroChoice.woman(): return false
	var o: Array = Goods.OUTFITS[clampi(GameState.outfit, 0, Goods.OUTFITS.size() - 1)]; return o[4] == "hero_veshti" or String((o[5] if o.size() > 5 else {}).get("bottom", "")) == "man_lungi"
static func up() -> bool: return bool(GameState.more.get("fold", false)) and worn()
func _process(_dt: float) -> void:
	if main.state != main.PLAY or not GameInput.just(KEY): return
	var P: Player = main.player; if P.vehicle or P.air or main.life.busy.size() > 0 or main.life.asking(): return
	if not worn(): GameState.toast.emit("No mundu", "You wear trousers. Put on a veshti, a lungi or a mundu first."); return
	turn()
func turn() -> void:
	var P: Player = main.player; P.rig.act = "tie"; Sfx.play("step1", -10, 1.5); await get_tree().create_timer(0.45).timeout
	GameState.more["fold"] = not up(); folds += 1; Goods.dress(P); await get_tree().create_timer(0.35).timeout; if P.rig.act == "tie": P.rig.act = ""
## The lower half is brought up outside the upper half: every point below the knee line moves up, keeps to the leg, and goes along with the thigh alone.
static func fold(a: Array, J: PackedVector3Array) -> void:
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var b: PackedInt32Array = a[Mesh.ARRAY_BONES]; var top := J[0].y - 0.02; var low := J[14].y + 0.03; var knee := J[13].y - 0.035
	var half := func(y: float) -> float: return lerpf(0.155, 0.285, clampf((top - y) / (top - low), 0, 1))
	for i in v.size():
		var p := v[i]
		if p.y < top: var t := clampf((top - p.y) / (top - low), 0, 1); var y := lerpf(top, knee, t); var k: float = half.call(y) / half.call(p.y); p.x *= k; var fat := 1.0 + 0.10 * smoothstep(0.0, 0.25, t); p = Vector3(p.x * fat, y, J[0].z + (p.z - J[0].z) * fat); p.z += 0.010 * sin(p.x * 60.0) * t; v[i] = p
		elif p.y < top + 0.09: v[i] = Vector3(p.x * 1.07, p.y, J[0].z + (p.z - J[0].z) * 1.08)      # the end is tucked in at the waist: thicker there
		for j in 4: var q := b[i * 4 + j]; if q in [13, 14, 15]: b[i * 4 + j] = 12
		for j in 4: var q := b[i * 4 + j]; if q in [24, 25, 26]: b[i * 4 + j] = 23
	a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_BONES] = b
## The same for somebody in the street. The bodies are shared, so each kind is cut only once.
static func street(rig: CharacterRig, kind: String) -> bool:
	if not kind in ["man_lungi", "man_veshti"] or rig.mesh == null or rig.mesh.mesh == null: return false
	var src: Mesh = rig.mesh.mesh; var key := src.get_instance_id(); var n := src.get_surface_count(); var J: PackedVector3Array = Wardrobe.body(kind).joints
	if not _done.has(key):
		var o := ArrayMesh.new()
		for i in n:
			var a := src.surface_get_arrays(i); var nm := src.surface_get_material(i).resource_name
			if nm in ["bottom", "accent"]: fold(a, J)
			Wardrobe._add(o, a, nm, src.surface_get_material(i), {})
		var s := Wardrobe.piece("man_kurta", "bottom", J); Wardrobe._thin(s, J); Wardrobe._add(o, s, "shin", null, {}); _done[key] = o
	Sway.off(rig); var keep := []; for i in n: keep.append(rig.mesh.get_surface_override_material(i))
	rig.mesh.mesh = _done[key]; for i in n: rig.mesh.set_surface_override_material(i, keep[i])
	var c: Color = rig.tints.get("skin", Color.WHITE); var k := "shin" + c.to_html()
	if not _done.has(k): var m := StandardMaterial3D.new(); m.roughness = 0.62; m.albedo_color = c * Lite.FLESH; _done[k] = m
	rig.mesh.set_surface_override_material(n, _done[k]); rig.skirt = false; return true
