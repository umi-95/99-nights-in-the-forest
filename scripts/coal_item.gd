extends RigidBody3D
class_name CoalItem

# ==============================================================================
# COAL ITEM («Уголь»)
# Reference: Black uneven rock-like chunk of coal.
# Burns for 180s in campfire, fills 100% of fuel gauge at Level 1 (solo).
# Can be collected with [F], dragged with LMB, or fed into campfire [E].
# ==============================================================================

var is_collected: bool = false
var item_id: String = "coal"
var item_name: String = "Уголь"

func _ready() -> void:
	add_to_group("collectible_items")
	add_to_group("fuel_items")
	add_to_group("coal_items")
	set_meta("item_id", item_id)
	set_meta("item_name", item_name)
	set_meta("fuel_type", "coal")
	_build_visuals()

func _build_visuals() -> void:
	if find_child("CoalModel", false, false):
		return
		
	var root = Node3D.new()
	root.name = "CoalModel"
	add_child(root)

	var coal_mat = StandardMaterial3D.new()
	coal_mat.albedo_color = Color(0.12, 0.12, 0.14) # Pitch black rough rock
	coal_mat.roughness = 0.95
	coal_mat.metallic = 0.1

	# Main uneven rock chunk (distorted sphere)
	var main_chunk = MeshInstance3D.new()
	var sphere = SphereMesh.new()
	sphere.radius = 0.16
	sphere.height = 0.28
	sphere.radial_segments = 8
	sphere.rings = 6
	main_chunk.mesh = sphere
	main_chunk.material_override = coal_mat
	main_chunk.position = Vector3(0, 0.14, 0)
	main_chunk.scale = Vector3(1.2, 0.9, 1.1)
	root.add_child(main_chunk)

	# Smaller jagged secondary facets
	var facet1 = MeshInstance3D.new()
	var box = BoxMesh.new()
	box.size = Vector3(0.14, 0.14, 0.14)
	facet1.mesh = box
	facet1.material_override = coal_mat
	facet1.position = Vector3(0.08, 0.16, 0.05)
	facet1.rotation_degrees = Vector3(25, 45, 15)
	root.add_child(facet1)

	# Collision shape
	var col = CollisionShape3D.new()
	var s_col = SphereShape3D.new()
	s_col.radius = 0.22
	col.shape = s_col
	col.position = Vector3(0, 0.15, 0)
	add_child(col)

func collect_by(player_node: Node) -> bool:
	if is_collected:
		return false
	if not player_node:
		return false
	if player_node.has_method("add_to_bag"):
		if not player_node.add_to_bag("coal", "Уголь", "res://scripts/coal_item.gd"):
			return false
	is_collected = true
	queue_free()
	return true
