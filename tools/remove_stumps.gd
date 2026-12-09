extends SceneTree

func _init() -> void:
	print("--- Removing all stumps from forest_map.tscn ---")
	var map_path = "res://scenes/forest_map.tscn"
	var scene = load(map_path)
	if not scene:
		printerr("Failed to load ", map_path)
		quit()
		return

	var map_inst = scene.instantiate()
	var removed_count = 0

	# Find and remove all stump nodes recursively
	var nodes_to_check: Array[Node] = [map_inst]
	var nodes_to_free: Array[Node] = []

	while not nodes_to_check.is_empty():
		var curr = nodes_to_check.pop_back()
		var n_name = curr.name.to_lower()
		var scene_file = curr.scene_file_path.to_lower()
		
		if "stump" in scene_file or "stump" in n_name:
			nodes_to_free.append(curr)
		else:
			for child in curr.get_children():
				nodes_to_check.append(child)

	for node in nodes_to_free:
		print("Removing stump: ", node.name, " (scene: ", node.scene_file_path, ")")
		node.get_parent().remove_child(node)
		node.free()
		removed_count += 1

	print("Total stumps removed: ", removed_count)

	var packed = PackedScene.new()
	var pack_res = packed.pack(map_inst)
	if pack_res == OK:
		var save_res = ResourceSaver.save(packed, map_path)
		if save_res == OK:
			print("Successfully saved ", map_path, " without stumps!")
		else:
			printerr("Failed to save ", map_path, ": ", save_res)
	else:
		printerr("Failed to pack scene: ", pack_res)

	map_inst.free()
	quit()
