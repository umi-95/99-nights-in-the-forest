@tool
extends SceneTree

func _init() -> void:
	for i in range(5):
		var path_png = "res://99_nights_in_the_forest_pack_%d.png" % i
		var path_jpg = "res://99_nights_in_the_forest_pack_%d.jpg" % i
		var tex = null
		if ResourceLoader.exists(path_png):
			tex = load(path_png)
			print("Tex ", i, " (PNG): size=", tex.get_size() if tex else "null")
		elif ResourceLoader.exists(path_jpg):
			tex = load(path_jpg)
			print("Tex ", i, " (JPG): size=", tex.get_size() if tex else "null")
	quit()
