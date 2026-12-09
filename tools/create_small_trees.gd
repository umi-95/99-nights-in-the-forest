@tool
extends SceneTree

func _init():
	print("--- Creating Small Tree Scenes ---")
	
	# 1. Small Pine Tree
	var sc_pine = load("res://scenes/nature/tree_pine.tscn")
	if sc_pine:
		var node: StaticBody3D = sc_pine.instantiate()
		node.name = "TreePineSmall"
		
		# Scale visuals down to ~45% (Height ~3.0m)
		var visuals: Node3D = node.get_node("Visuals")
		visuals.scale = Vector3(0.48, 0.48, 0.48)
		
		# Update collision
		var col: CollisionShape3D = node.get_node("CollisionShape3D")
		var cyl = CylinderShape3D.new()
		cyl.height = 3.2
		cyl.radius = 0.22
		col.shape = cyl
		col.position = Vector3(0, 1.6, 0)
		
		set_owner_recursive(node, node)
		var pscene = PackedScene.new()
		pscene.pack(node)
		ResourceSaver.save(pscene, "res://scenes/nature/tree_pine_small.tscn")
		print("Saved: tree_pine_small.tscn (Height ~3.0m)")
		node.queue_free()

	# 2. Small Oak Tree
	var sc_oak = load("res://scenes/nature/tree_oak.tscn")
	if sc_oak:
		var node: StaticBody3D = sc_oak.instantiate()
		node.name = "TreeOakSmall"
		
		# Scale visuals down to ~35% (Height ~4.5m, Canopy ~4.5m)
		var visuals: Node3D = node.get_node("Visuals")
		visuals.scale = Vector3(0.35, 0.35, 0.35)
		
		# Update collision
		var col: CollisionShape3D = node.get_node("CollisionShape3D")
		var cyl = CylinderShape3D.new()
		cyl.height = 4.5
		cyl.radius = 0.32
		col.shape = cyl
		col.position = Vector3(0, 2.25, 0)
		
		set_owner_recursive(node, node)
		var pscene = PackedScene.new()
		pscene.pack(node)
		ResourceSaver.save(pscene, "res://scenes/nature/tree_oak_small.tscn")
		print("Saved: tree_oak_small.tscn (Height ~4.5m)")
		node.queue_free()
		
	quit()

func set_owner_recursive(node: Node, new_owner: Node):
	if node != new_owner:
		node.owner = new_owner
	for child in node.get_children():
		set_owner_recursive(child, new_owner)
