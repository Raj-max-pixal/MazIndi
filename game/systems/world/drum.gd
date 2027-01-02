class_name MixerDrum extends Node
## The drum of a concrete mixer turns slowly round its own, tilted axis, also while it waits.
const AXIS := Vector3(0.0, 0.22495, -0.97437)
var drum: Node3D
var axis := AXIS
var pace := 0.9
static func put(m: Node3D, what := "drum", ax := AXIS, p := 0.9) -> void:
	var d: Node3D = m.find_child(what, true, false); if d: var q := MixerDrum.new(); q.drum = d; q.axis = ax; q.pace = p; m.add_child(q)
func _process(dt: float) -> void: if drum.is_visible_in_tree(): drum.rotate(axis, dt * pace)
