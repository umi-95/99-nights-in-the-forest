@tool
extends SceneTree

func _init():
	print("--- Removing collision from bushes ---")
	for path in ["res://scenes/nature/bush_large.tscn", "res://scenes/nature/bush_small.tscn"]:
		var sc = load(path)
		if not sc:
			print("Could not load: ", path)
			continue
		var inst = sc.instantiate()
		
		# Create new Node3D root
		var new_root = Node3D.new()
		new_root.name = inst.name
		
		# Move Visuals child to new root
		var visuals = inst.get_node_or_null("Visuals")
		if visuals:
			visuals.get_parent().remove_child(visuals)
			new_root.add_child(visuals)
			
		set_owner_recursive(new_root, new_root)
		var pscene = PackedScene.new()
		var res = pscene.pack(new_root)
		if res == OK:
			ResourceSaver.save(pscene, path)
			print("Successfully saved bush WITHOUT collision: ", path)
		else:
			print("Failed to pack bush: ", path)
		new_root.queue_free()
		inst.queue_free()
	quit()

func set_owner_recursive(node: Node, new_owner: Node):
	if node != new_owner:
		node.owner = new_owner
	for child in node.get_children():
		set_owner_recursive(child, new_owner)
