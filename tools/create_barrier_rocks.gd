@tool
extends SceneTree

func _init():
	print("--- Creating Big Black-Gray Barrier Rock Scenes ---")
	
	var mat_black_gray = load("res://materials/rock_barrier_black_gray.tres")
	if not mat_black_gray:
		print("Error: Could not load black-gray rock material")
		quit(1)
		return

	# 1. Tall Barrier Rock (Cliff monolith, base scaled up)
	var sc_tall = load("res://scenes/nature/rock_tall.tscn")
	if sc_tall:
		var node: StaticBody3D = sc_tall.instantiate()
		node.name = "RockBarrierTall"
		# Set material override on all mesh instances
		set_material_recursive(node, mat_black_gray)
		
		# Scale up mesh and collision to giant proportions
		var visuals = node.get_node("Visuals")
		visuals.scale = Vector3(2.8, 4.2, 2.8)
		
		var col: CollisionShape3D = node.get_node("CollisionShape3D")
		var box = BoxShape3D.new()
		box.size = Vector3(2.4 * 2.8, 2.6 * 4.2, 2.4 * 2.8)
		col.shape = box
		col.position = Vector3(0, box.size.y * 0.5, 0)
		
		set_owner_recursive(node, node)
		var pscene = PackedScene.new()
		pscene.pack(node)
		ResourceSaver.save(pscene, "res://scenes/nature/rock_barrier_tall.tscn")
		print("Saved: rock_barrier_tall.tscn (Height ~11m, Width ~7m)")

	# 2. Medium Barrier Rock (Heavy angular boulder)
	var sc_med = load("res://scenes/nature/rock_medium.tscn")
	if sc_med:
		var node: StaticBody3D = sc_med.instantiate()
		node.name = "RockBarrierMedium"
		set_material_recursive(node, mat_black_gray)
		
		var visuals = node.get_node("Visuals")
		visuals.scale = Vector3(3.6, 4.0, 3.6)
		
		var col: CollisionShape3D = node.get_node("CollisionShape3D")
		var box = BoxShape3D.new()
		box.size = Vector3(1.4 * 3.6, 1.5 * 4.0, 1.4 * 3.6)
		col.shape = box
		col.position = Vector3(0, box.size.y * 0.5, 0)
		
		set_owner_recursive(node, node)
		var pscene = PackedScene.new()
		pscene.pack(node)
		ResourceSaver.save(pscene, "res://scenes/nature/rock_barrier_medium.tscn")
		print("Saved: rock_barrier_medium.tscn (Height ~6m, Width ~5m)")

	# 3. Crag Barrier Rock (Wide jagged foundation slab)
	var sc_crag = load("res://scenes/nature/rock_flat_large.tscn")
	if sc_crag:
		var node: StaticBody3D = sc_crag.instantiate()
		node.name = "RockBarrierCrag"
		set_material_recursive(node, mat_black_gray)
		
		var visuals = node.get_node("Visuals")
		visuals.scale = Vector3(3.5, 5.0, 3.5)
		
		var col: CollisionShape3D = node.get_node("CollisionShape3D")
		var box = BoxShape3D.new()
		box.size = Vector3(2.4 * 3.5, 0.6 * 5.0, 2.4 * 3.5)
		col.shape = box
		col.position = Vector3(0, box.size.y * 0.5, 0)
		
		set_owner_recursive(node, node)
		var pscene = PackedScene.new()
		pscene.pack(node)
		ResourceSaver.save(pscene, "res://scenes/nature/rock_barrier_crag.tscn")
		print("Saved: rock_barrier_crag.tscn (Height ~3m, Width ~8.4m)")
		
	print("Barrier rock scenes generated successfully!")
	quit()

func set_material_recursive(node: Node, mat: Material):
	if node is MeshInstance3D:
		node.material_override = mat
	for child in node.get_children():
		set_material_recursive(child, mat)

func set_owner_recursive(node: Node, new_owner: Node):
	if node != new_owner:
		node.owner = new_owner
	for child in node.get_children():
		set_owner_recursive(child, new_owner)
