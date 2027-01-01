extends OmniLight3D
## The light of a fire is never still.
var _t := randf() * 9.0
func _process(dt: float) -> void: _t += dt; light_energy = 1.05 + 0.22 * sin(_t * 9.1) + 0.14 * sin(_t * 15.7 + 1.0) + 0.08 * sin(_t * 27.0)
