@tool
extends SceneTree

func _init():
	print("--- Generating Vibrant Campfire Textures ---")
	_generate_log_bark_texture()
	_generate_log_end_texture()
	_generate_stone_texture()
	_generate_carved_seat_texture()
	_generate_roasted_meat_texture()
	print("Vibrant campfire textures generated successfully!")
	quit()

func _generate_log_bark_texture():
	var width = 512
	var height = 512
	var img = Image.create(width, height, false, Image.FORMAT_RGBA8)
	
	# Rich, colorful, vibrant cedar-orange & golden amber Roblox wood
	# Base: vibrant saturated warm wood Color(0.86, 0.46, 0.20)
	for y in range(height):
		var ring_phase = fmod(float(y), 44.0) / 44.0
		var ridge_shade = 0.0
		if ring_phase < 0.20:
			ridge_shade = -0.28 * sin(ring_phase / 0.20 * PI) # Rich toasted groove
		elif ring_phase < 0.45:
			ridge_shade = 0.22 * sin((ring_phase - 0.20) / 0.25 * PI) # Golden warm highlight
			
		for x in range(width):
			var grain = sin(float(x) * 0.5) * 0.05 + sin(float(x) * 2.2) * 0.025
			var micro_noise = randf_range(-0.02, 0.02)
			
			var factor = 1.0 + ridge_shade + grain + micro_noise
			var r = clamp(0.88 * factor, 0.0, 1.0)
			var g = clamp(0.48 * factor, 0.0, 1.0)
			var b = clamp(0.20 * factor, 0.0, 1.0)
			img.set_pixel(x, y, Color(r, g, b, 1.0))
			
	img.save_png("res://textures/campfire_log_bark.png")
	print("Saved vibrant campfire_log_bark.png")

func _generate_log_end_texture():
	var size = 256
	var img = Image.create(size, size, false, Image.FORMAT_RGBA8)
	var center = Vector2(size * 0.5, size * 0.5)
	var max_r = size * 0.48
	
	for y in range(size):
		for x in range(size):
			var pos = Vector2(x, y)
			var d = pos.distance_to(center)
			if d > max_r:
				# Outer bark ring
				var bark_f = 0.85 + randf_range(-0.05, 0.05)
				img.set_pixel(x, y, Color(0.58 * bark_f, 0.26 * bark_f, 0.10 * bark_f, 1.0))
			else:
				var r_norm = d / max_r
				var ring_pattern = sin(r_norm * 26.0) * 0.09
				# Golden warm honey sapwood
				var base_r = lerp(0.96, 0.88, r_norm) + ring_pattern + randf_range(-0.015, 0.015)
				var base_g = lerp(0.78, 0.65, r_norm) + ring_pattern + randf_range(-0.015, 0.015)
				var base_b = lerp(0.46, 0.32, r_norm) + ring_pattern + randf_range(-0.015, 0.015)
				img.set_pixel(x, y, Color(clamp(base_r, 0, 1), clamp(base_g, 0, 1), clamp(base_b, 0, 1), 1.0))
				
	img.save_png("res://textures/campfire_log_end.png")
	print("Saved vibrant campfire_log_end.png")

func _generate_stone_texture():
	var size = 512
	var img = Image.create(size, size, false, Image.FORMAT_RGBA8)
	for y in range(size):
		for x in range(size):
			var n1 = sin(float(x) * 0.06) * cos(float(y) * 0.06) * 0.06
			var n2 = sin(float(x + y) * 0.15) * 0.04
			var n3 = randf_range(-0.04, 0.04)
			var f = 1.0 + n1 + n2 + n3
			var r = clamp(0.78 * f, 0.0, 1.0)
			var g = clamp(0.62 * f, 0.0, 1.0)
			var b = clamp(0.58 * f, 0.0, 1.0)
			img.set_pixel(x, y, Color(r, g, b, 1.0))
	img.save_png("res://textures/campfire_stone_pink.png")

func _generate_carved_seat_texture():
	var size = 256
	var img = Image.create(size, size, false, Image.FORMAT_RGBA8)
	for y in range(size):
		for x in range(size):
			var grain = sin(float(x) * 0.8) * 0.03 + randf_range(-0.015, 0.015)
			var f = 1.0 + grain
			img.set_pixel(x, y, Color(clamp(0.90 * f, 0, 1), clamp(0.76 * f, 0, 1), clamp(0.58 * f, 0, 1), 1.0))
	img.save_png("res://textures/sitting_log_carved_seat.png")

func _generate_roasted_meat_texture():
	var size = 256
	var img = Image.create(size, size, false, Image.FORMAT_RGBA8)
	var center = Vector2(size * 0.5, size * 0.5)
	for y in range(size):
		for x in range(size):
			var dx = (x - center.x) / (size * 0.45)
			var dy = (y - center.y) / (size * 0.35)
			var d = sqrt(dx*dx + dy*dy)
			var bone_center = center + Vector2(20, -10)
			var d_bone = Vector2(x, y).distance_to(bone_center)
			if d > 1.0:
				img.set_pixel(x, y, Color(0, 0, 0, 0))
			elif d_bone < 16.0:
				img.set_pixel(x, y, Color(0.2, 0.1, 0.08, 1.0))
			elif d_bone < 26.0:
				img.set_pixel(x, y, Color(0.92, 0.88, 0.80, 1.0))
			else:
				var sear = sin(float(x + y) * 0.15) * 0.08 + randf_range(-0.03, 0.03)
				img.set_pixel(x, y, Color(clamp(0.82 + sear, 0, 1), clamp(0.35 + sear * 0.5, 0, 1), clamp(0.18 + sear * 0.3, 0, 1), 1.0))
	img.save_png("res://textures/roasted_steak.png")
