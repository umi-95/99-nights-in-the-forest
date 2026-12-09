@tool
extends SceneTree

func _init():
	print("--- Extracting Forest Asset Scenes ---")
	var packed = load("res://99_nights_in_the_forest_pack.glb")
	if not packed:
		print("Error: Could not load pack GLB")
		quit(1)
		return
	
	var inst: Node3D = packed.instantiate()
	var sm: Node3D = inst.get_node("Sketchfab_model")
	var fbx: Node3D = sm.get_node("f5e8a0d7f9ed4a4e986e6df3babcb3cb_fbx")
	var root_node_3d: Node3D = fbx.get_node("RootNode")
	
	var base_xform = sm.transform * fbx.transform
	
	# Dictionary of assets to extract
	var asset_defs = {
		"pine_tree": {
			"members": ["Cube_040", "Cube_041", "Cube_042", "Cube_043", "Cube_044"],
			"center": Vector3(-1.94, 0.03, -0.00),
			"col_type": "cylinder",
			"col_height": 6.6,
			"col_radius": 0.45,
			"path": "res://scenes/nature/tree_pine.tscn"
		},
		"oak_tree": {
			"members": ["Cube", "Cube_001", "Cube_002", "Cube_018", "Cube_019", "Cube_020", "Cube_021", "Cube_022"],
			"center": Vector3(-6.26, 0.80, -0.40),
			"col_type": "cylinder",
			"col_height": 13.0,
			"col_radius": 0.8,
			"path": "res://scenes/nature/tree_oak.tscn"
		},
		"bush_large": {
			"members": ["Cube_027", "Cube_028", "Cube_029", "Cube_030", "Cube_031", "Cube_032"],
			"center": Vector3(3.52, 0.00, 0.22),
			"col_type": "sphere",
			"col_radius": 1.5,
			"path": "res://scenes/nature/bush_large.tscn"
		},
		"bush_small": {
			"members": ["Cube_033", "Cube_034", "Cube_035", "Cube_036", "Cube_037", "Cube_038"],
			"center": Vector3(1.95, 0.01, -0.79),
			"col_type": "sphere",
			"col_radius": 1.2,
			"path": "res://scenes/nature/bush_small.tscn"
		},
		"stump_seat": {
			"members": ["Cube_006", "Cube_007", "Cube_008"],
			"center": Vector3(-5.83, -0.01, 0.05),
			"col_type": "cylinder",
			"col_height": 0.7,
			"col_radius": 0.9,
			"path": "res://scenes/nature/stump_seat.tscn"
		},
		"stump_tall": {
			"members": ["Cube_003", "Cube_004", "Cube_005"],
			"center": Vector3(-5.82, 0.00, 0.05),
			"col_type": "cylinder",
			"col_height": 1.8,
			"col_radius": 0.9,
			"path": "res://scenes/nature/stump_tall.tscn"
		},
		"log_small": {
			"members": ["Cube_015", "Cube_016", "Cube_017"],
			"center": Vector3(-7.66, -0.01, 0.05),
			"col_type": "box",
			"col_size": Vector3(1.0, 0.3, 1.0),
			"path": "res://scenes/nature/log_small.tscn"
		},
		"rock_flat_large": {
			"members": ["Cube_023"],
			"center": Vector3(8.17, -0.02, 0.00),
			"col_type": "box",
			"col_size": Vector3(2.4, 0.6, 2.4),
			"path": "res://scenes/nature/rock_flat_large.tscn"
		},
		"rock_flat_small": {
			"members": ["Cube_024"],
			"center": Vector3(6.74, -0.02, -0.00),
			"col_type": "box",
			"col_size": Vector3(1.7, 0.4, 1.7),
			"path": "res://scenes/nature/rock_flat_small.tscn"
		},
		"rock_tall": {
			"members": ["Cube_025"],
			"center": Vector3(11.32, -0.04, 0.00),
			"col_type": "box",
			"col_size": Vector3(2.4, 2.6, 2.4),
			"path": "res://scenes/nature/rock_tall.tscn"
		},
		"rock_medium": {
			"members": ["Cube_026"],
			"center": Vector3(12.50, -0.04, -1.13),
			"col_type": "box",
			"col_size": Vector3(1.4, 1.5, 1.4),
			"path": "res://scenes/nature/rock_medium.tscn"
		},
		"rock_small": {
			"members": ["Cube_039"],
			"center": Vector3(7.07, -0.03, 1.02),
			"col_type": "box",
			"col_size": Vector3(1.3, 0.35, 1.3),
			"path": "res://scenes/nature/rock_small.tscn"
		}
	}
	
	for a_name in asset_defs.keys():
		var adef = asset_defs[a_name]
		var root_body = StaticBody3D.new()
		root_body.name = a_name.capitalize().replace(" ", "")
		
		var model_node = Node3D.new()
		model_node.name = "Visuals"
		root_body.add_child(model_node)
		
		var center_offset = adef["center"]
		
		for m_name in adef["members"]:
			var src_node = root_node_3d.get_node_or_null(m_name)
			if not src_node:
				print("Warning: could not find member ", m_name)
				continue
			
			var dup_node: Node3D = src_node.duplicate()
			var world_xform = base_xform * src_node.transform
			# translate relative to center_offset
			world_xform.origin -= center_offset
			dup_node.transform = world_xform
			model_node.add_child(dup_node)
		
		# Add collision
		var col_shape = CollisionShape3D.new()
		col_shape.name = "CollisionShape3D"
		
		if adef["col_type"] == "cylinder":
			var cyl = CylinderShape3D.new()
			cyl.height = adef["col_height"]
			cyl.radius = adef["col_radius"]
			col_shape.shape = cyl
			col_shape.position = Vector3(0, adef["col_height"] * 0.5, 0)
		elif adef["col_type"] == "box":
			var box = BoxShape3D.new()
			box.size = adef["col_size"]
			col_shape.shape = box
			col_shape.position = Vector3(0, adef["col_size"].y * 0.5, 0)
		elif adef["col_type"] == "sphere":
			var sph = SphereShape3D.new()
			sph.radius = adef["col_radius"]
			col_shape.shape = sph
			col_shape.position = Vector3(0, adef["col_radius"], 0)
		
		root_body.add_child(col_shape)
		
		set_owner_recursive(root_body, root_body)
		
		var pscene = PackedScene.new()
		var res = pscene.pack(root_body)
		if res == OK:
			var save_err = ResourceSaver.save(pscene, adef["path"])
			print("Saved: ", adef["path"], " (res=", save_err, ")")
		else:
			print("Failed to pack: ", a_name, " (res=", res, ")")
			
	print("Extraction complete!")
	quit()

func set_owner_recursive(node: Node, new_owner: Node):
	if node != new_owner:
		node.owner = new_owner
	for child in node.get_children():
		set_owner_recursive(child, new_owner)
