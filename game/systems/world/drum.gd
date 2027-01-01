class_name MixerDrum extends Node
## The drum of a concrete mixer turns slowly round its own, tilted axis, also while it waits.
const AXIS := Vector3(0.0, 0.22495, -0.97437)
var drum: Node3D
static func put(m: Node3D) -> void:
	var d: Node3D = m.find_child("drum", true, false); if d: var q := MixerDrum.new(); q.drum = d; m.add_child(q)
func _process(dt: float) -> void: if drum.is_visible_in_tree(): drum.rotate(AXIS, dt * 0.9)
