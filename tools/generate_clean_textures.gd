@tool
extends SceneTree

func _init() -> void:
	print("=== Generating High Quality Procedural Wood & Fabric Textures ===")
	
	var dir = DirAccess.open("res://")
	if not dir.dir_exists("textures"):
		dir.make_dir_recursive("textures")
		
	# --------------------------------------------------------------------------
	# 1. CLEAN WOOD LOG BARK (Vertical dark brown fibrous bark)
	# --------------------------------------------------------------------------
	var bark_w = 256
	var bark_h = 512
	var bark_img = Image.create(bark_w, bark_h, false, Image.FORMAT_RGBA8)
	
	# Base dark brown: R=0.22, G=0.14, B=0.09
	for y in range(bark_h):
		for x in range(bark_w):
			# Vertical grain noise
			var grain = sin(float(x) * 0.45 + sin(float(y) * 0.05) * 4.0) * 0.15
			var fine_grain = sin(float(x) * 1.8 + float(y) * 0.08) * 0.08
			var noise_val = randf_range(-0.04, 0.04)
			var total = grain + fine_grain + noise_val
			
			var r = clamp(0.24 + total * 0.8, 0.12, 0.38)
			var g = clamp(0.15 + total * 0.5, 0.07, 0.25)
			var b = clamp(0.09 + total * 0.3, 0.04, 0.18)
			bark_img.set_pixel(x, y, Color(r, g, b, 1.0))
			
	bark_img.save_png("res://textures/clean_log_bark.png")
	print("Saved res://textures/clean_log_bark.png")
	
	# --------------------------------------------------------------------------
	# 2. CLEAN WOOD LOG END GRAIN (Concentric Growth Rings on Cut End)
	# --------------------------------------------------------------------------
	var end_size = 256
	var end_img = Image.create(end_size, end_size, false, Image.FORMAT_RGBA8)
	var center = Vector2(float(end_size) * 0.5, float(end_size) * 0.5)
	var max_r = float(end_size) * 0.5
	
	for y in range(end_size):
		for x in range(end_size):
			var dist = center.distance_to(Vector2(x, y))
			var norm_d = dist / max_r
			
			if norm_d > 0.98:
				# Outer dark bark rim
				end_img.set_pixel(x, y, Color(0.16, 0.10, 0.06, 1.0))
			elif norm_d > 0.92:
				# Cambium layer
				end_img.set_pixel(x, y, Color(0.25, 0.17, 0.11, 1.0))
			else:
				# Heartwood / sapwood with growth rings
				var ring = sin(dist * 0.55 + sin(atan2(y - center.y, x - center.x) * 4.0) * 0.5) * 0.5 + 0.5
				var radial_grain = sin(atan2(y - center.y, x - center.x) * 36.0) * 0.04
				var ring_contrast = pow(ring, 2.5) * 0.22
				
				# Base light wood: R=0.62, G=0.46, B=0.32
				var r = clamp(0.60 - ring_contrast + radial_grain, 0.32, 0.72)
				var g = clamp(0.44 - ring_contrast * 0.85 + radial_grain, 0.22, 0.55)
				var b = clamp(0.30 - ring_contrast * 0.7 + radial_grain, 0.14, 0.40)
				
				# Dark core (pith)
				if norm_d < 0.08:
					var core_blend = 1.0 - (norm_d / 0.08)
					r = lerp(r, 0.28, core_blend * 0.8)
					g = lerp(g, 0.18, core_blend * 0.8)
					b = lerp(b, 0.11, core_blend * 0.8)
					
				end_img.set_pixel(x, y, Color(r, g, b, 1.0))
				
	end_img.save_png("res://textures/clean_log_end.png")
	print("Saved res://textures/clean_log_end.png")
	
	# --------------------------------------------------------------------------
	# 3. CLEAN BURLAP SACK FABRIC (Woven warm earthy jute cloth)
	# --------------------------------------------------------------------------
	var sack_w = 256
	var sack_h = 256
	var sack_img = Image.create(sack_w, sack_h, false, Image.FORMAT_RGBA8)
	
	for y in range(sack_h):
		for x in range(sack_w):
			# Crosshatch jute weave
			var weave_x = sin(float(x) * 1.2) * 0.07
			var weave_y = sin(float(y) * 1.2) * 0.07
			var speck = (randf() - 0.5) * 0.04
			var weave = weave_x + weave_y + speck
			
			var r = clamp(0.56 + weave, 0.42, 0.68)
			var g = clamp(0.42 + weave * 0.9, 0.30, 0.54)
			var b = clamp(0.27 + weave * 0.7, 0.18, 0.38)
			sack_img.set_pixel(x, y, Color(r, g, b, 1.0))
			
	sack_img.save_png("res://textures/clean_burlap.png")
	print("Saved res://textures/clean_burlap.png")
	
	print("SUCCESS: All procedural textures created cleanly!")
	quit()
