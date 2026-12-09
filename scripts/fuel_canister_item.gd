extends RigidBody3D
class_name FuelCanisterItem

# ==============================================================================
# FUEL CANISTER ITEM («Канистра бензина»)
# Reference: Red jerrycan with top arch handle and filler neck spout.
# Burns for 120s in campfire, fills 50% of fuel gauge at Level 1 (solo).
# ==============================================================================

var is_collected: bool = false
var item_id: String = "fuel_canister"
var item_name: String = "Канистра бензина"

func _ready() -> void:
	add_to_group("collectible_items")
	add_to_group("fuel_items")
	add_to_group("fuel_canister_items")
	set_meta("item_id", item_id)
	set_meta("item_name", item_name)
	set_meta("fuel_type", "fuel_canister")
	_build_visuals()

func _build_visuals() -> void:
	if find_child("CanisterModel", false, false):
		return

	var root = Node3D.new()
	root.name = "CanisterModel"
	add_child(root)

	var red_mat = StandardMaterial3D.new()
	red_mat.albedo_color = Color(0.86, 0.16, 0.14) # Jerrycan red
	red_mat.roughness = 0.55
	red_mat.metallic = 0.2

	var cap_mat = StandardMaterial3D.new()
	cap_mat.albedo_color = Color(0.18, 0.18, 0.20) # Dark screw cap
	cap_mat.roughness = 0.4

	# Main rectangular body
	var body = MeshInstance3D.new()
	var b_box = BoxMesh.new()
	b_box.size = Vector3(0.24, 0.38, 0.34)
	body.mesh = b_box
	body.material_override = red_mat
	body.position = Vector3(0, 0.19, 0)
	root.add_child(body)

	# Top handle arch
	var handle = MeshInstance3D.new()
	var h_box = BoxMesh.new()
	h_box.size = Vector3(0.06, 0.08, 0.22)
	handle.mesh = h_box
	handle.material_override = red_mat
	handle.position = Vector3(0, 0.41, 0)
	root.add_child(handle)

	# Filler spout / neck
	var spout = MeshInstance3D.new()
	var cyl = CylinderMesh.new()
	cyl.top_radius = 0.035
	cyl.bottom_radius = 0.04
	cyl.height = 0.08
	spout.mesh = cyl
	spout.material_override = cap_mat
	spout.position = Vector3(0, 0.40, -0.11)
	root.add_child(spout)

	# Collision Shape
	var col = CollisionShape3D.new()
	var box_col = BoxShape3D.new()
	box_col.size = Vector3(0.28, 0.48, 0.38)
	col.shape = box_col
	col.position = Vector3(0, 0.24, 0)
	add_child(col)

func collect_by(player_node: Node) -> bool:
	if is_collected:
		return false
	if not player_node:
		return false
	if player_node.has_method("add_to_bag"):
		if not player_node.add_to_bag("fuel_canister", "Канистра бензина", "res://scripts/fuel_canister_item.gd"):
			return false
	is_collected = true
	queue_free()
	return true
