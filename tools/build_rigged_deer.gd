@tool
extends SceneTree

func _init():
	print("--- Building Rigged Deer with Permanent Limb Pivots ---")
	
	var scene = load("res://scenes/characters/the_deer.tscn")
	var root = scene.instantiate()
	
	var mt = root.find_child("MidTorso", true, false)
	assert(mt != null, "MidTorso not found")
	
	# Check if pivots already exist or create them
	var pivot_data = {
		"Pivot_FrontR": Vector3(3.2, 1.5, -0.6),
		"Pivot_FrontL": Vector3(-3.2, 1.5, -0.6),
		"Pivot_BackR": Vector3(1.6, -3.5, -0.5),
		"Pivot_BackL": Vector3(-1.6, -3.5, -0.5),
		"Pivot_Head": Vector3(0.0, 3.2, -0.5)
	}
	
	var pivots = {}
	for p_name in pivot_data.keys():
		var existing = mt.find_child(p_name, true, false)
		if not existing:
			var p = Node3D.new()
			p.name = p_name
			p.position = pivot_data[p_name]
			mt.add_child(p)
			p.owner = root
			pivots[p_name] = p
		else:
			pivots[p_name] = existing
			
	var front_r_patterns = ["Upperarmr", "Lowerarmr", "Handr", "Thumbr", "Stagfinger1r", "Stagfinger2r", "Stagfinger3r"]
	var front_l_patterns = ["Upperarml", "Lowerarml", "Handl", "Thumbl", "Stagfinger1l", "Stagfinger2l", "Stagfinger3l"]
	var back_r_patterns = ["Upperlegr", "Lowerlegr", "Footr"]
	var back_l_patterns = ["Upperlegl", "Lowerlegl", "Footl"]
	var head_patterns = ["Deer1", "Neck", "Nose", "Mouth", "Earr", "Earl", "Righteye", "Lefteye"]
	
	var children_copy = mt.get_children().duplicate()
	for child in children_copy:
		if child is MeshInstance3D:
			var target_pivot: Node3D = null
			var p_pos: Vector3 = Vector3.ZERO
			var c_name = child.name
			
			if _matches_any(c_name, front_r_patterns):
				target_pivot = pivots["Pivot_FrontR"]
				p_pos = pivot_data["Pivot_FrontR"]
			elif _matches_any(c_name, front_l_patterns):
				target_pivot = pivots["Pivot_FrontL"]
				p_pos = pivot_data["Pivot_FrontL"]
			elif _matches_any(c_name, back_r_patterns):
				target_pivot = pivots["Pivot_BackR"]
				p_pos = pivot_data["Pivot_BackR"]
			elif _matches_any(c_name, back_l_patterns):
				target_pivot = pivots["Pivot_BackL"]
				p_pos = pivot_data["Pivot_BackL"]
			elif _matches_any(c_name, head_patterns):
				target_pivot = pivots["Pivot_Head"]
				p_pos = pivot_data["Pivot_Head"]
				
			if target_pivot and child.get_parent() != target_pivot:
				mt.remove_child(child)
				target_pivot.add_child(child)
				child.position = -p_pos
				child.rotation = Vector3.ZERO
				child.scale = Vector3.ONE
				child.owner = root
				
	# Save updated deer scene
	set_owner_recursive(root, root)
	var pscene = PackedScene.new()
	var pack_res = pscene.pack(root)
	if pack_res == OK:
		ResourceSaver.save(pscene, "res://scenes/characters/the_deer.tscn")
		print("Rigged Deer scene saved successfully with all 5 limb pivots!")
	else:
		printerr("Failed to pack rigged deer scene")
		
	quit()

func _matches_any(text: String, patterns: Array) -> bool:
	var t_lower = text.to_lower()
	for p in patterns:
		if (p as String).to_lower() in t_lower:
			return true
	return false

func set_owner_recursive(node: Node, new_owner: Node):
	if node != new_owner:
		node.owner = new_owner
	for child in node.get_children():
		set_owner_recursive(child, new_owner)
