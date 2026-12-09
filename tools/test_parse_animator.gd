@tool
extends SceneTree

func _init() -> void:
	var res = load("res://scripts/deer_animator.gd")
	print("deer_animator load res: ", res)
	quit()
