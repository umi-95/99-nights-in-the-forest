@tool
extends SceneTree

func _init():
	print("--- Testing Procedural AudioStreamWAV Generation ---")
	
	# Generate branch snap sound
	var snap_wav = _generate_snap_wav()
	assert(snap_wav != null and snap_wav.data.size() > 0, "Snap WAV failed")
	
	# Generate creature screech sound
	var screech_wav = _generate_screech_wav()
	assert(screech_wav != null and screech_wav.data.size() > 0, "Screech WAV failed")
	
	# Generate gallop footstep sound
	var footstep_wav = _generate_footstep_wav()
	assert(footstep_wav != null and footstep_wav.data.size() > 0, "Footstep WAV failed")
	
	print("Procedural Audio Generation: SUCCESSFUL!")
	quit()

func _generate_snap_wav() -> AudioStreamWAV:
	var rate = 22050
	var duration = 0.35
	var num_samples = int(rate * duration)
	var data = PackedByteArray()
	data.resize(num_samples)
	
	for i in range(num_samples):
		var t = float(i) / float(rate)
		var env = exp(-t * 22.0)
		var noise = randf_range(-1.0, 1.0)
		var click = sin(t * 1800.0) * exp(-t * 60.0) * 1.5
		var val = clamp((noise * 0.7 + click * 0.6) * env, -1.0, 1.0)
		data[i] = int((val * 0.5 + 0.5) * 255.0)
		
	var wav = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_8_BITS
	wav.mix_rate = rate
	wav.data = data
	return wav

func _generate_screech_wav() -> AudioStreamWAV:
	var rate = 22050
	var duration = 1.2
	var num_samples = int(rate * duration)
	var data = PackedByteArray()
	data.resize(num_samples)
	
	for i in range(num_samples):
		var t = float(i) / float(rate)
		var env = sin(clamp(t / duration, 0.0, 1.0) * PI)
		# Sibilant distorted hiss & screech
		var freq = 650.0 + sin(t * 25.0) * 250.0 + (1.0 - t / duration) * 300.0
		var tone = sin(t * freq * TAU) * 0.4
		var hiss = randf_range(-1.0, 1.0) * 0.6
		var val = clamp((tone + hiss) * env, -1.0, 1.0)
		data[i] = int((val * 0.5 + 0.5) * 255.0)
		
	var wav = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_8_BITS
	wav.mix_rate = rate
	wav.data = data
	return wav

func _generate_footstep_wav() -> AudioStreamWAV:
	var rate = 22050
	var duration = 0.22
	var num_samples = int(rate * duration)
	var data = PackedByteArray()
	data.resize(num_samples)
	
	for i in range(num_samples):
		var t = float(i) / float(rate)
		var env = exp(-t * 28.0)
		var thud = sin(t * 85.0 * TAU) * 0.8
		var rustle = randf_range(-0.5, 0.5) * 0.4
		var val = clamp((thud + rustle) * env, -1.0, 1.0)
		data[i] = int((val * 0.5 + 0.5) * 255.0)
		
	var wav = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_8_BITS
	wav.mix_rate = rate
	wav.data = data
	return wav
