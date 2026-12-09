@tool
extends SceneTree

func _init():
	print("--- Creating Storage Shelf Rack ---")
	
	var root = StaticBody3D.new()
	root.name = "StorageShelf"
	
	var wood_mat = StandardMaterial3D.new()
	wood_mat.resource_name = "ShelfWood"
	wood_mat.albedo_color = Color(0.82, 0.58, 0.40) # Light pine wood matching screenshot
	wood_mat.roughness = 0.75
	
	var metal_mat = StandardMaterial3D.new()
	metal_mat.albedo_color = Color(0.8, 0.8, 0.82)
	metal_mat.metallic = 0.8
	metal_mat.roughness = 0.3
	
	var visuals = Node3D.new()
	visuals.name = "Visuals"
	root.add_child(visuals)
	
	# 4 upright posts
	var post_h = 1.8
	for px in [-1.1, 1.1]:
		for pz in [-0.35, 0.35]:
			var post = MeshInstance3D.new()
			var p_mesh = BoxMesh.new()
			p_mesh.size = Vector3(0.08, post_h, 0.08)
			post.mesh = p_mesh
			post.material_override = wood_mat
			post.position = Vector3(px, post_h * 0.5, pz)
			visuals.add_child(post)
			
	# 3 shelf planks
	for sy in [0.35, 0.95, 1.55]:
		var shelf = MeshInstance3D.new()
		var s_mesh = BoxMesh.new()
		s_mesh.size = Vector3(2.35, 0.06, 0.82)
		shelf.mesh = s_mesh
		shelf.material_override = wood_mat
		shelf.position = Vector3(0, sy, 0)
		visuals.add_child(shelf)
		
	# A few cans/pots on shelves
	for cx in [-0.6, 0.2, 0.5]:
		var can = MeshInstance3D.new()
		var c_mesh = CylinderMesh.new()
		c_mesh.top_radius = 0.08
		c_mesh.bottom_radius = 0.08
		c_mesh.height = 0.2
		can.mesh = c_mesh
		can.material_override = metal_mat
		can.position = Vector3(cx, 1.08, 0)
		visuals.add_child(can)
		
	var col = CollisionShape3D.new()
	var box_s = BoxShape3D.new()
	box_s.size = Vector3(2.4, 1.85, 0.9)
	col.shape = box_s
	col.position = Vector3(0, 0.92, 0)
	root.add_child(col)
	
	set_owner_recursive(root, root)
	var pscene = PackedScene.new()
	var res = pscene.pack(root)
	if res == OK:
		ResourceSaver.save(pscene, "res://scenes/props/storage_shelf.tscn")
		print("Storage Shelf scene saved successfully!")
	quit()

func set_owner_recursive(node: Node, new_owner: Node):
	if node != new_owner:
		node.owner = new_owner
	for child in node.get_children():
		set_owner_recursive(child, new_owner)
