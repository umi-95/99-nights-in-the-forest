@tool
extends SceneTree

func _init():
	print("--- Generating High Quality Forged Iron / Steel Texture ---")
	var dir = DirAccess.open("res://")
	if not dir.dir_exists("textures"):
		dir.make_dir_recursive("textures")
		
	var w = 256
	var h = 256
	var img = Image.create(w, h, false, Image.FORMAT_RGBA8)
	
	# Forged dark steel with hammered carbon grain
	for y in range(h):
		for x in range(w):
			var n1 = sin(float(x) * 0.25 + float(y) * 0.1) * 0.04
			var n2 = cos(float(x) * 0.08 - float(y) * 0.3) * 0.03
			var noise_val = randf_range(-0.035, 0.035)
			var total = n1 + n2 + noise_val
			
			var r = clamp(0.26 + total, 0.16, 0.42)
			var g = clamp(0.28 + total * 1.05, 0.18, 0.44)
			var b = clamp(0.31 + total * 1.1, 0.20, 0.48)
			img.set_pixel(x, y, Color(r, g, b, 1.0))
			
	img.save_png("res://textures/forged_iron.png")
	print("Saved: res://textures/forged_iron.png")
	quit()
