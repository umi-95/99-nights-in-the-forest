extends Node3D
class_name DeerSoundController

# ==============================================================================
# DEER SOUND CONTROLLER MODULE (3D Positional Creature Audio)
# Procedural 3D Audio Synthesis for:
#   - Branch snap & twig crunch on spawn in dark forest
#   - Agonized creature screech / hiss when blinded by light
#   - Quadruped gallop footsteps on forest floor
#   - Savage attack slash & bite impact
# ==============================================================================

var _snap_player: AudioStreamPlayer3D = null
var _screech_player: AudioStreamPlayer3D = null
var _footstep_player: AudioStreamPlayer3D = null
var _attack_player: AudioStreamPlayer3D = null

var _snap_stream: AudioStreamWAV = null
var _screech_stream: AudioStreamWAV = null
var _footstep_stream: AudioStreamWAV = null
var _attack_stream: AudioStreamWAV = null

func _ready() -> void:
	_init_audio_streams()
	_init_players()

func _init_audio_streams() -> void:
	_snap_stream = _generate_branch_snap_wav()
	_screech_stream = _generate_screech_wav()
	_footstep_stream = _generate_footstep_wav()
	_attack_stream = _generate_attack_wav()

func _init_players() -> void:
	_snap_player = AudioStreamPlayer3D.new()
	_snap_player.name = "SnapPlayer"
	_snap_player.stream = _snap_stream
	_snap_player.max_distance = 65.0
	_snap_player.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
	_snap_player.unit_size = 4.5
	add_child(_snap_player)
	
	_screech_player = AudioStreamPlayer3D.new()
	_screech_player.name = "ScreechPlayer"
	_screech_player.stream = _screech_stream
	_screech_player.max_distance = 80.0
	_screech_player.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
	_screech_player.unit_size = 6.0
	add_child(_screech_player)
	
	_footstep_player = AudioStreamPlayer3D.new()
	_footstep_player.name = "FootstepPlayer"
	_footstep_player.stream = _footstep_stream
	_footstep_player.max_distance = 35.0
	_footstep_player.unit_size = 2.5
	add_child(_footstep_player)
	
	_attack_player = AudioStreamPlayer3D.new()
	_attack_player.name = "AttackPlayer"
	_attack_player.stream = _attack_stream
	_attack_player.max_distance = 40.0
	_attack_player.unit_size = 3.5
	add_child(_attack_player)

func play_branch_snap() -> void:
	if _snap_player:
		_snap_player.pitch_scale = randf_range(0.88, 1.12)
		_snap_player.play()

func play_screech() -> void:
	if _screech_player:
		_screech_player.pitch_scale = randf_range(0.92, 1.08)
		_screech_player.play()

func play_footstep() -> void:
	if _footstep_player:
		_footstep_player.pitch_scale = randf_range(0.85, 1.15)
		_footstep_player.volume_db = randf_range(-4.0, -1.0)
		_footstep_player.play()

func play_attack_slash() -> void:
	if _attack_player:
		_attack_player.pitch_scale = randf_range(0.9, 1.1)
		_attack_player.play()

# ==============================================================================
# PROCEDURAL AUDIO SYNTHESIZERS
# ==============================================================================
func _generate_branch_snap_wav() -> AudioStreamWAV:
	var rate = 22050
	var duration = 0.42
	var num_samples = int(rate * duration)
	var data = PackedByteArray()
	data.resize(num_samples)
	
	for i in range(num_samples):
		var t = float(i) / float(rate)
		var env = exp(-t * 19.0)
		var noise = randf_range(-1.0, 1.0)
		# Sharp explosive crack + resonant woody thump
		var crack = sin(t * 2200.0) * exp(-t * 75.0) * 2.0
		var wood_res = sin(t * 160.0 * TAU) * exp(-t * 28.0) * 0.9
		var val = clamp((noise * 0.65 + crack * 0.7 + wood_res * 0.5) * env, -1.0, 1.0)
		data[i] = int((val * 0.5 + 0.5) * 255.0)
		
	var wav = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_8_BITS
	wav.mix_rate = rate
	wav.data = data
	return wav

func _generate_screech_wav() -> AudioStreamWAV:
	var rate = 22050
	var duration = 1.35
	var num_samples = int(rate * duration)
	var data = PackedByteArray()
	data.resize(num_samples)
	
	for i in range(num_samples):
		var t = float(i) / float(rate)
		var progress = t / duration
		var env = sin(clamp(progress, 0.0, 1.0) * PI)
		# Harsh agonizing scream: descending pitch with heavy vibrato & distorted hiss
		var base_freq = 780.0 - progress * 320.0 + sin(t * 35.0) * 160.0
		var tone = sin(t * base_freq * TAU) * 0.45
		var sub_harm = sin(t * base_freq * 0.5 * TAU) * 0.25
		var hiss = randf_range(-1.0, 1.0) * 0.55
		var val = clamp((tone + sub_harm + hiss) * env * 1.2, -1.0, 1.0)
		data[i] = int((val * 0.5 + 0.5) * 255.0)
		
	var wav = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_8_BITS
	wav.mix_rate = rate
	wav.data = data
	return wav

func _generate_footstep_wav() -> AudioStreamWAV:
	var rate = 22050
	var duration = 0.24
	var num_samples = int(rate * duration)
	var data = PackedByteArray()
	data.resize(num_samples)
	
	for i in range(num_samples):
		var t = float(i) / float(rate)
		var env = exp(-t * 26.0)
		var thud = sin(t * 78.0 * TAU) * 0.85
		var dirt_rustle = randf_range(-0.5, 0.5) * 0.45
		var val = clamp((thud + dirt_rustle) * env, -1.0, 1.0)
		data[i] = int((val * 0.5 + 0.5) * 255.0)
		
	var wav = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_8_BITS
	wav.mix_rate = rate
	wav.data = data
	return wav

func _generate_attack_wav() -> AudioStreamWAV:
	var rate = 22050
	var duration = 0.38
	var num_samples = int(rate * duration)
	var data = PackedByteArray()
	data.resize(num_samples)
	
	for i in range(num_samples):
		var t = float(i) / float(rate)
		var env = sin(clamp(t / duration, 0.0, 1.0) * PI)
		# Savage whoosh followed by bone-crunch snap
		var whoosh = randf_range(-0.8, 0.8) * sin(t * 12.0)
		var snap = sin(t * 900.0) * exp(-max(0.0, t - 0.15) * 60.0) if t > 0.15 else 0.0
		var val = clamp((whoosh * 0.5 + snap * 0.9) * env, -1.0, 1.0)
		data[i] = int((val * 0.5 + 0.5) * 255.0)
		
	var wav = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_8_BITS
	wav.mix_rate = rate
	wav.data = data
	return wav
