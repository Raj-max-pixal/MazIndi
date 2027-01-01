class_name Soft extends Node3D
## What does not wound: darts that make sleepy for a while, and a red flare that burns where it lands.
const DREAM := ["Zzz... two idlis...", "Zzz... no, amma, five minutes...", "Zzz...", "Zzz... boundary...", "Zzz... window seat..."]
var main: Node
var _asleep := {}                     # figure -> [seconds left, seconds to the next word]
var _beasts := {}                     # beast -> seconds left
var _lights: Array = []               # [light, seconds left]
## A grown-up sits down and sleeps. Nobody is hurt, and nobody saw a thing.
func doze(n: Npc, secs: float) -> bool:
	if n.dead or n.state in ["down", "carried", "puppet"] or not Fight.adult(n): return false
	if n.named != "": n.bark("Ow! A mosquito?", 2.0); return false
	n._fall(Vector3.ZERO, secs); _asleep[n] = [secs, 1.5]; GameState.count("asleep"); return true
func doze_beast(b: Pets.Beast, secs: float) -> void: b.stay = true; b.act = "lie"; _beasts[b] = secs; GameState.count("asleep")
func asleep(n: Node) -> bool: return _asleep.has(n) or _beasts.has(n)
## The flare flies there and burns for a quarter of a minute: you see by it, and everybody sees you.
func burn(from: Vector3, at: Vector3) -> void:
	var p := at + (from - at).normalized() * 0.25; var l := OmniLight3D.new(); l.light_color = Color(1.0, 0.25, 0.12); l.omni_range = 34.0; l.light_energy = 6.0; l.shadow_enabled = false; add_child(l); l.global_position = p
	var m := MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = 0.09; s.height = 0.18; s.radial_segments = 10; s.rings = 5; var q := StandardMaterial3D.new(); q.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; q.albedo_color = Color(1.0, 0.72, 0.55); s.material = q; m.mesh = s; l.add_child(m); _lights.append([l, 15.0])
func arrive() -> void:
	_asleep.clear(); _beasts.clear(); for q in _lights: if is_instance_valid(q[0]): q[0].queue_free()
	_lights.clear()
func _process(dt: float) -> void:
	for n in _asleep.keys():
		if not is_instance_valid(n) or n.dead or n.state != "down": _asleep.erase(n); continue
		var q: Array = _asleep[n]; q[0] -= dt; q[1] -= dt; if q[0] <= 0.0: _asleep.erase(n); continue
		if q[1] <= 0.0: q[1] = randf_range(6.0, 11.0); n.bark(DREAM[randi() % DREAM.size()], 2.6)
	for b in _beasts.keys():
		if not is_instance_valid(b): _beasts.erase(b); continue
		_beasts[b] -= dt; if _beasts[b] <= 0.0: b.stay = false; b.act = ""; _beasts.erase(b)
	for q in _lights.duplicate():
		q[1] -= dt; if q[1] <= 0.0: q[0].queue_free(); _lights.erase(q)
		else: q[0].light_energy = (5.0 + randf() * 2.0) * clampf(q[1] / 2.0, 0.0, 1.0); q[0].global_position.y = maxf(q[0].global_position.y - dt * 1.5, World.ground(q[0].global_position) + 0.15) if q[0].global_position.y < 2000.0 else q[0].global_position.y
