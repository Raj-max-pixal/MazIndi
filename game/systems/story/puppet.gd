class_name Puppet extends Node3D
## Somebody in a filmed scene. It walks where the scene sends it, stands, sits, lies, or holds another one in its arms. The player can be one too: then it moves the player.
var rig: CharacterRig
var P: Player = null               # set: this puppet is the player
var act := ""
var yaw := 0.0
var go := Vector3.INF
var pace := 1.3
var sit := 0.0
var lie := 0.0
var _flat_ := -1.0                # how far he lies already
var drop := 0.36                   # how far the figure sinks when it sits
var see: Node3D = null             # turns to this one
var arms: Puppet = null            # holds this one
var close := 0.0                   # 0 apart .. 1 in each other's arms
var woman := false
var seed_ := 0
var flat := INF                    # a fixed floor; INF: whatever is built there
static func make(look: String, tint: Dictionary) -> Puppet:
	var q := Puppet.new(); q.rig = CharacterRig.make(look, tint); q.add_child(q.rig); q.woman = look.begins_with("woman"); return q
static func player(p: Player) -> Puppet:
	var q := Puppet.new(); q.P = p; q.rig = p.rig; q.woman = HeroChoice.hers(GameState.outfit); return q
func stand(at: Vector3, y: float) -> void: go = Vector3.INF; yaw = y; global_position = at; _floor(); _lay(1.0)
func _floor() -> void:
	if flat != INF: global_position.y = flat; return
	if global_position.y > 2000.0: return
	var y := World.surface(global_position, 1.0, 2.0); global_position.y = y if y != INF else World.ground(global_position)
func _lay(k: float) -> void:
	if P:
		P.global_position = global_position; P.heading = yaw; rig.rotation.y = lerp_angle(rig.rotation.y, yaw, k); rig.position.y = -drop * sit
	else:
		rotation.y = lerp_angle(rotation.y, yaw, k); rig.position.y = -drop * sit; _flat_ = lie if _flat_ < 0.0 else move_toward(_flat_, lie, k * 0.22)
		if _flat_ > 0.0 or rig.rotation.x != 0.0: rig.rotation.x = -PI / 2 * smoothstep(0.0, 1.0, _flat_); rig.position.y = 0.14 * _flat_      # on the back, the feet where he stood
func _physics_process(dt: float) -> void:
	if not is_instance_valid(rig): return
	if P and rig != P.rig: rig = P.rig
	if go != Vector3.INF:
		var w := (go - global_position) * Vector3(1, 0, 1); if w.length() < 0.04: go = Vector3.INF
		else: global_position += w.limit_length(pace * dt); yaw = atan2(w.x, w.z); _floor()
	elif is_instance_valid(see) and lie < 0.1: var d := see.global_position - global_position; if Vector2(d.x, d.z).length() > 0.15: yaw = atan2(d.x, d.z)
	rig.speed = move_toward(rig.speed, pace if go != Vector3.INF else 0.0, dt * 9.0); rig.sit = sit; rig.down = lie; close = move_toward(close, 1.0 if arms else 0.0, dt * 1.1)
	if act in ["scroll", "call"] and rig._held_n in ["bag", "load", ""]: rig.hold("phone")
	_lay(1.0 - exp(-9.0 * dt)); if close > 0.02 and is_instance_valid(arms): _hold()
	else: rig.act = act
	rig.animate(dt)
## The hands go round the back of the other one, the heads to opposite sides.
func _hold() -> void:
	var o := arms; var d := ((o.global_position - global_position) * Vector3(1, 0, 1)).normalized(); var s := Vector3(d.z, 0, -d.x); var k := smoothstep(0.0, 1.0, close); var inv := rig.global_transform.affine_inverse()
	var hi := o.rig.skel.global_transform * o.rig.skel.get_bone_global_pose(o.rig.skel.find_bone("upperarm_L")).origin; var b := Vector3(o.global_position.x, hi.y, o.global_position.z) + d * (0.08 if not woman else 0.135); var pat := 0.025 * sin(Time.get_ticks_msec() * 0.0042)
	var up := 0.02 if not woman else -0.16; var R := rig.reach("R", inv * (b + s * 0.05 + Vector3.UP * (up - 0.06 + pat))); var L := rig.reach("L", inv * (b + s * -0.05 + Vector3.UP * (up - 0.22)))
	var rest := [Vector3(-0.15, -0.98, 0.05), Vector3(0.0, -0.95, 0.25)]; rig.own = {"r": [rest[0].lerp(R[0], k), rest[1].lerp(R[1], k), 0.25], "l": [(rest[0] * Vector3(-1, 1, 1)).lerp(L[0], k), rest[1].lerp(L[1], k), 0.25], "head": Vector2(0.42, 0.16) * k, "bend": 0.07 * k, "side": 0.06 * k}; rig.act = "own"
