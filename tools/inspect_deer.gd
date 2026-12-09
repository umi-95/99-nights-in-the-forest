@tool
extends SceneTree

func _init():
	var scene = load("res://scenes/characters/the_deer.tscn")
	var deer = scene.instantiate()
	root.add_child(deer)
	deer._ready()
	print("After deer._ready():")
	print("Deer _mid_torso: ", deer.get("_mid_torso"))
	print("Deer _pivot_front_r: ", deer.get("_pivot_front_r"))
	quit()
