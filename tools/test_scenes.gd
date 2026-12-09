@tool
extends SceneTree

func _init():
	var scenes = [
		"res://scenes/nature/tree_pine.tscn",
		"res://scenes/nature/tree_oak.tscn",
		"res://scenes/nature/bush_large.tscn",
		"res://scenes/nature/bush_small.tscn",
		"res://scenes/nature/rock_flat_large.tscn",
		"res://scenes/nature/rock_flat_small.tscn",
		"res://scenes/nature/rock_tall.tscn",
		"res://scenes/nature/rock_medium.tscn",
		"res://scenes/nature/rock_small.tscn",
		"res://scenes/nature/stump_seat.tscn",
		"res://scenes/nature/stump_tall.tscn",
		"res://scenes/nature/log_small.tscn"
	]
	
	for s_path in scenes:
		var sc = load(s_path)
		if sc:
			var node = sc.instantiate()
			print("Successfully instantiated: ", s_path, " -> root: ", node.name, " children: ", node.get_child_count())
			node.queue_free()
		else:
			print("FAILED loading: ", s_path)
	quit()
