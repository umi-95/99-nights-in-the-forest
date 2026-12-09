extends RigidBody3D
class_name OilBarrelItem

# ==============================================================================
# OIL BARREL ITEM («Нефтяная бочка»)
# Reference: Heavy orange drum barrel with dark oil drop emblem and steel ridges.
# Burns for 240s in campfire, fills 100% of fuel gauge at Level 1 (solo).
# ==============================================================================

var is_collected: bool = false
var item_id: String = "oil_barrel"
var item_name: String = "Нефтяная бочка"

func _ready() -> void:
	add_to_group("collectible_items")
	add_to_group("fuel_items")
	add_to_group("oil_barrel_items")
	set_meta("item_id", item_id)
	set_meta("item_name", item_name)
	set_meta("fuel_type", "oil_barrel")
	_build_visuals()

func _build_visuals() -> void:
	if find_child("BarrelModel", false, false):
		return

	var root = Node3D.new()
	root.name = "BarrelModel"
	add_child(root)

	var barrel_mat = StandardMaterial3D.new()
	barrel_mat.albedo_color = Color(0.92, 0.44, 0.08) # Vivid industrial safety orange
	barrel_mat.roughness = 0.5
	barrel_mat.metallic = 0.35

	var rim_mat = StandardMaterial3D.new()
	rim_mat.albedo_color = Color(0.18, 0.18, 0.20) # Dark steel reinforcing ribs
	rim_mat.roughness = 0.6
	rim_mat.metallic = 0.8

	# Main cylinder drum
	var drum = MeshInstance3D.new()
	var cyl = CylinderMesh.new()
	cyl.top_radius = 0.22
	cyl.bottom_radius = 0.22
	cyl.height = 0.60
	cyl.radial_segments = 16
	drum.mesh = cyl
	drum.material_override = barrel_mat
	drum.position = Vector3(0, 0.30, 0)
	root.add_child(drum)

	# Ribs / rings
	for y_offset in [-0.15, 0.0, 0.15]:
		var rib = MeshInstance3D.new()
		var r_cyl = CylinderMesh.new()
		r_cyl.top_radius = 0.235
		r_cyl.bottom_radius = 0.235
		r_cyl.height = 0.035
		r_cyl.radial_segments = 16
		rib.mesh = r_cyl
		rib.material_override = rim_mat
		rib.position = Vector3(0, 0.30 + y_offset, 0)
		root.add_child(rib)

	# Collision shape
	var col = CollisionShape3D.new()
	var cyl_col = CylinderShape3D.new()
	cyl_col.radius = 0.25
	cyl_col.height = 0.64
	col.shape = cyl_col
	col.position = Vector3(0, 0.30, 0)
	add_child(col)

func collect_by(player_node: Node) -> bool:
	if is_collected:
		return false
	if not player_node:
		return false
	if player_node.has_method("add_to_bag"):
		if not player_node.add_to_bag("oil_barrel", "Нефтяная бочка", "res://scripts/oil_barrel_item.gd"):
			return false
	is_collected = true
	queue_free()
	return true
