extends RigidBody3D
class_name BerryItem

# ==============================================================================
# BERRY ITEM (Лесные ягоды)
# Collectible and edible food item.
# Can be collected into sack, dragged, dropped, or eaten with [E] to restore full hunger!
# ==============================================================================

@export var item_id: String = "berries"
@export var item_name: String = "Ягоды"
var is_collected: bool = false
var _prompt_label: Label3D = null

func _ready() -> void:
	add_to_group("collectible_items")
	add_to_group("food")
	add_to_group("berries")
	add_to_group("draggable")
	set_meta("item_id", "berries")
	set_meta("item_name", "Ягоды")

	mass = 0.8
	continuous_cd = true
	linear_damp = 1.0
	angular_damp = 1.5

	var p_mat = PhysicsMaterial.new()
	p_mat.friction = 0.8
	p_mat.bounce = 0.1
	physics_material_override = p_mat

	_build_visuals()
	_setup_proximity_prompt()

func _build_visuals() -> void:
	var root = Node3D.new()
	root.name = "ModelRoot"
	add_child(root)

	var leaf_mat = StandardMaterial3D.new()
	leaf_mat.albedo_color = Color(0.15, 0.55, 0.20)
	leaf_mat.roughness = 0.7

	var berry_mat = StandardMaterial3D.new()
	berry_mat.albedo_color = Color(0.92, 0.12, 0.22) # Bright ripe red berries
	berry_mat.roughness = 0.35
	berry_mat.emission_enabled = true
	berry_mat.emission = Color(0.4, 0.05, 0.1)
	berry_mat.emission_energy_multiplier = 0.5

	# Small leaf base
	var leaf_mesh = CylinderMesh.new()
	leaf_mesh.top_radius = 0.18
	leaf_mesh.bottom_radius = 0.05
	leaf_mesh.height = 0.04
	var l_inst = MeshInstance3D.new()
	l_inst.mesh = leaf_mesh
	l_inst.material_override = leaf_mat
	l_inst.position = Vector3(0, 0.02, 0)
	root.add_child(l_inst)

	# Cluster of 5 ripe berry spheres
	var offsets = [
		Vector3(0.06, 0.08, 0.05),
		Vector3(-0.06, 0.08, 0.05),
		Vector3(0.0, 0.09, -0.06),
		Vector3(0.05, 0.13, -0.02),
		Vector3(-0.04, 0.14, 0.02)
	]
	for i in range(offsets.size()):
		var b_mesh = SphereMesh.new()
		b_mesh.radius = 0.055
		b_mesh.height = 0.11
		b_mesh.radial_segments = 10
		b_mesh.rings = 6
		var b_inst = MeshInstance3D.new()
		b_inst.mesh = b_mesh
		b_inst.material_override = berry_mat
		b_inst.position = offsets[i]
		root.add_child(b_inst)

	# Collision Shape
	var col = CollisionShape3D.new()
	var sphere = SphereShape3D.new()
	sphere.radius = 0.18
	col.shape = sphere
	col.position = Vector3(0, 0.10, 0)
	add_child(col)

func _setup_proximity_prompt() -> void:
	_prompt_label = Label3D.new()
	_prompt_label.name = "ProximityPrompt"
	_prompt_label.text = "[E] Съесть  •  [F] В мешок"
	_prompt_label.font_size = 20
	_prompt_label.outline_size = 4
	_prompt_label.outline_modulate = Color.BLACK
	_prompt_label.modulate = Color(1.0, 0.45, 0.55)
	_prompt_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_prompt_label.position = Vector3(0, 0.45, 0)
	_prompt_label.visible = false
	add_child(_prompt_label)

func show_prompt(is_visible: bool) -> void:
	if _prompt_label:
		_prompt_label.visible = is_visible

func collect_by(player_node: Node) -> bool:
	if is_collected:
		return false
	if not player_node:
		return false

	var ok = false
	if player_node.has_method("add_to_bag"):
		ok = player_node.add_to_bag("berries", "Ягоды", scene_file_path)
	elif player_node.has_method("add_berries_to_bag"):
		ok = player_node.add_berries_to_bag()

	if not ok:
		return false

	is_collected = true
	freeze = true
	var col = find_child("CollisionShape3D", true, false) as CollisionShape3D
	if col:
		col.set_deferred("disabled", true)
	var mr = find_child("ModelRoot", true, false)
	var tw = create_tween()
	if mr:
		tw.tween_property(mr, "scale", Vector3.ZERO, 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	else:
		tw.tween_property(self, "scale", Vector3(0.01, 0.01, 0.01), 0.15)
	tw.tween_callback(Callable(self, "queue_free"))
	return true

func eat_by(player_node: Node) -> bool:
	if is_collected:
		return false
	if not player_node:
		return false
	is_collected = true
	if player_node.has_method("eat_food"):
		player_node.eat_food(100.0)
	queue_free()
	return true
