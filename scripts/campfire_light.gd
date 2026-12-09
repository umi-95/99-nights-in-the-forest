extends OmniLight3D

@export var base_energy: float = 2.2
@export var flicker_intensity: float = 0.5
@export var flicker_speed: float = 12.0

var _time: float = 0.0
var _noise_seed: float = 0.0
var _initial_pos: Vector3

func _ready() -> void:
	_initial_pos = position
	_noise_seed = randf() * 100.0

func _process(delta: float) -> void:
	if not visible or base_energy <= 0.0:
		light_energy = 0.0
		return

	_time += delta * flicker_speed
	var n1 = sin(_time * 1.0 + _noise_seed)
	var n2 = sin(_time * 2.3 + _noise_seed * 1.7)
	var n3 = sin(_time * 5.1 + _noise_seed * 0.3)
	var combined = (n1 + n2 * 0.5 + n3 * 0.25) / 1.75
	
	light_energy = base_energy + combined * flicker_intensity
	# Subtle jitter of light position for realistic flame movement
	position = _initial_pos + Vector3(
		sin(_time * 3.0) * 0.03,
		cos(_time * 4.0) * 0.02,
		cos(_time * 3.0) * 0.03
	)
