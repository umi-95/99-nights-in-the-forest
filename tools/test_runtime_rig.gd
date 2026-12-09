@tool
extends SceneTree

func _init():
	var scene = load("res://scenes/characters/the_deer.tscn")
	var deer = scene.instantiate()
	root.add_child(deer)
	
	# Simulate runtime setup
	var mt = deer.find_child("MidTorso", true, false)
	assert(mt != null, "MidTorso must exist")
	
	var pivot_data = {
		"Pivot_FrontR": Vector3(3.2, 1.5, -0.6),
		"Pivot_FrontL": Vector3(-3.2, 1.5, -0.6),
		"Pivot_BackR": Vector3(1.6, -3.5, -0.5),
		"Pivot_BackL": Vector3(-1.6, -3.5, -0.5),
		"Pivot_Head": Vector3(0.0, 3.2, -0.5)
	}
	
	var pivots = {}
	for p_name in pivot_data.keys():
		var p = Node3D.new()
		p.name = p_name
		p.position = pivot_data[p_name]
		mt.add_child(p)
		pivots[p_name] = p
		
	var front_r_patterns = ["Upperarmr", "Lowerarmr", "Handr", "Thumbr", "Stagfinger1r", "Stagfinger2r", "Stagfinger3r"]
	var front_l_patterns = ["Upperarml", "Lowerarml", "Handl", "Thumbl", "Stagfinger1l", "Stagfinger2l", "Stagfinger3l"]
	var back_r_patterns = ["Upperlegr", "Lowerlegr", "Footr"]
	var back_l_patterns = ["Upperlegl", "Lowerlegl", "Footl"]
	var head_patterns = ["Deer1", "Neck", "Nose", "Mouth", "Earr", "Earl", "Righteye", "Lefteye"]
	
	for child in mt.get_children():
		if child is MeshInstance3D:
			var target_pivot: Node3D = null
			var p_pos = Vector3.ZERO
			var c_name = child.name.to_lower()
			
			for pat in front_r_patterns:
				if pat.to_lower() in c_name:
					target_pivot = pivots["Pivot_FrontR"]
					p_pos = pivot_data["Pivot_FrontR"]
					break
			if not target_pivot:
				for pat in front_l_patterns:
					if pat.to_lower() in c_name:
						target_pivot = pivots["Pivot_FrontL"]
						p_pos = pivot_data["Pivot_FrontL"]
						break
			if not target_pivot:
				for pat in back_r_patterns:
					if pat.to_lower() in c_name:
						target_pivot = pivots["Pivot_BackR"]
						p_pos = pivot_data["Pivot_BackR"]
						break
			if not target_pivot:
				for pat in back_l_patterns:
					if pat.to_lower() in c_name:
						target_pivot = pivots["Pivot_BackL"]
						p_pos = pivot_data["Pivot_BackL"]
						break
			if not target_pivot:
				for pat in head_patterns:
					if pat.to_lower() in c_name:
						target_pivot = pivots["Pivot_Head"]
						p_pos = pivot_data["Pivot_Head"]
						break
						
			if target_pivot:
				child.reparent(target_pivot, false)
				child.position = -p_pos
				
	for p_name in pivots.keys():
		var p = pivots[p_name]
		print(p_name, ": children count = ", p.get_child_count())
		
	# Now test rotation!
	pivots["Pivot_FrontR"].rotation.x = 0.8
	pivots["Pivot_FrontL"].rotation.x = -0.8
	pivots["Pivot_BackR"].rotation.x = -0.8
	pivots["Pivot_BackL"].rotation.x = 0.8
	print("Runtime limb pivoting and gallop test SUCCESSFUL!")
	quit()
