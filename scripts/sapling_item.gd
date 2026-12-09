extends RigidBody3D
class_name SaplingItem

# ==============================================================================
# «САЖЕНЕЦ» (Sapling) — Model & Shape matched to Reference Image 2
# Blocky Roblox tree sprout with angled wooden trunk & green leaf blocks (RigidBody3D).
# Falls with gravity when dropped/ejected, freezable into static when planted.
# ==============================================================================

@export var item_name: String = "Саженец"
@export var growth_time: float = 30.0 # Time in seconds to grow into a choppable PineTree
var is_collected: bool = false
var is_planted: bool = false
var _growth_timer: float = 0.0
var _prompt_label: Label3D = null
var _soil_circle: Node3D = null

func _ready() -> void:
	add_to_group("collectible_items")
	add_to_group("saplings")
	add_to_group("draggable")
	set_meta("item_id", "sapling")
	set_meta("item_name", "Саженец")

	mass = 1.2
	continuous_cd = true
	linear_damp = 1.0
	angular_damp = 1.5

	var p_mat = PhysicsMaterial.new()
	p_mat.friction = 0.9
	p_mat.bounce = 0.08
	physics_material_override = p_mat

	_build_visuals()
	_setup_proximity_prompt()

func _process(delta: float) -> void:
	if is_planted and not is_collected:
		_growth_timer += delta
		var mr = find_child("ModelRoot", true, false)
		if mr:
			var frac = clamp(_growth_timer / growth_time, 0.0, 1.0)
			var cur_s = 1.0 + frac * 0.75
			mr.scale = Vector3(cur_s, cur_s, cur_s)
		if _growth_timer >= growth_time:
			_grow_into_full_tree()

func get_remaining_growth_time() -> float:
	return max(0.0, growth_time - _growth_timer)

func _grow_into_full_tree() -> void:
	if is_collected:
		return
	var parent_node = get_parent()
	if not parent_node:
		return
	var tree_scene = preload("res://scenes/nature/tree_pine.tscn")
	if tree_scene:
		var tree_inst = tree_scene.instantiate() as StaticBody3D
		tree_inst.position = global_position if is_inside_tree() else position
		tree_inst.rotation.y = rotation.y
		tree_inst.add_to_group("trees")
		tree_inst.add_to_group("choppable")
		parent_node.add_child(tree_inst)
		print("Planted sapling finished growing into full ChoppableTree at: ", tree_inst.position)
	queue_free()

func _build_visuals() -> void:
	var wood_mat = StandardMaterial3D.new()
	wood_mat.albedo_color = Color(0.42, 0.26, 0.16) # Rich brown matching reference
	var wood_tex = load("res://textures/clean_log_bark.png")
	if wood_tex:
		wood_mat.albedo_texture = wood_tex
		wood_mat.uv1_scale = Vector3(1.5, 2.0, 1.5)
	wood_mat.roughness = 0.85

	var leaf_mat = StandardMaterial3D.new()
	leaf_mat.albedo_color = Color(0.12, 0.62, 0.18) # Vibrant green foliage matching reference
	leaf_mat.roughness = 0.65

	var root_node = Node3D.new()
	root_node.name = "ModelRoot"
	add_child(root_node)

	# 1. Base Trunk Block (Blocky square base)
	var base_trunk = MeshInstance3D.new()
	base_trunk.name = "BaseTrunk"
	var b_box = BoxMesh.new()
	b_box.size = Vector3(0.18, 0.22, 0.18)
	base_trunk.mesh = b_box
	base_trunk.material_override = wood_mat
	base_trunk.position = Vector3(0, 0.11, 0)
	root_node.add_child(base_trunk)

	# 2. Main Angled Shaft (Leaning right/up)
	var main_shaft = MeshInstance3D.new()
	main_shaft.name = "MainShaft"
	var s_box = BoxMesh.new()
	s_box.size = Vector3(0.13, 0.44, 0.13)
	main_shaft.mesh = s_box
	main_shaft.material_override = wood_mat
	main_shaft.position = Vector3(0.08, 0.38, 0)
	main_shaft.rotation_degrees = Vector3(0, 0, -22.0)
	root_node.add_child(main_shaft)

	# 3. Top Cut Trunk Section
	var top_section = MeshInstance3D.new()
	top_section.name = "TopSection"
	var t_box = BoxMesh.new()
	t_box.size = Vector3(0.12, 0.22, 0.12)
	top_section.mesh = t_box
	top_section.material_override = wood_mat
	top_section.position = Vector3(0.20, 0.64, 0)
	top_section.rotation_degrees = Vector3(0, 0, -12.0)
	root_node.add_child(top_section)

	# Top Leaf Sprout (Small green leaf on top cut)
	var top_sprout = MeshInstance3D.new()
	var sp_box = BoxMesh.new()
	sp_box.size = Vector3(0.06, 0.08, 0.06)
	top_sprout.mesh = sp_box
	top_sprout.material_override = leaf_mat
	top_sprout.position = Vector3(0.24, 0.77, 0)
	top_sprout.rotation_degrees = Vector3(15.0, 0, 20.0)
	root_node.add_child(top_sprout)

	# 4. Side Left Branch (Extending leftward)
	var left_branch = MeshInstance3D.new()
	left_branch.name = "LeftBranch"
	var lb_box = BoxMesh.new()
	lb_box.size = Vector3(0.11, 0.24, 0.11)
	left_branch.mesh = lb_box
	left_branch.material_override = wood_mat
	left_branch.position = Vector3(-0.06, 0.50, 0)
	left_branch.rotation_degrees = Vector3(0, 0, 55.0)
	root_node.add_child(left_branch)

	# 5. Left Leaf Block Cluster (Plate of foliage on branch tip)
	var foliage = MeshInstance3D.new()
	foliage.name = "Foliage"
	var f_box = BoxMesh.new()
	f_box.size = Vector3(0.28, 0.08, 0.28)
	foliage.mesh = f_box
	foliage.material_override = leaf_mat
	foliage.position = Vector3(-0.20, 0.60, 0)
	root_node.add_child(foliage)

	# Collision Shape
	var col = CollisionShape3D.new()
	var c_shape = BoxShape3D.new()
	c_shape.size = Vector3(0.5, 0.8, 0.4)
	col.shape = c_shape
	col.position = Vector3(0.05, 0.4, 0)
	add_child(col)

func _setup_proximity_prompt() -> void:
	_prompt_label = Label3D.new()
	_prompt_label.name = "ProximityPrompt"
	_prompt_label.text = "[F] В мешок  •  [E] Посадить  •  [ЛКМ] Тащить"
	_prompt_label.font_size = 20
	_prompt_label.outline_size = 4
	_prompt_label.outline_modulate = Color.BLACK
	_prompt_label.modulate = Color(0.4, 1.0, 0.5)
	_prompt_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_prompt_label.position = Vector3(0, 0.95, 0)
	_prompt_label.visible = false
	add_child(_prompt_label)

func show_prompt(is_visible: bool) -> void:
	if _prompt_label and not is_planted:
		_prompt_label.visible = is_visible

# ==============================================================================
# ПОСАДКА САЖЕНЦА: Создает круглое темно-зеленое посадочное пятно на земле
# ==============================================================================
func plant_in_ground() -> bool:
	if is_planted or is_collected:
		return false

	is_planted = true
	freeze = true
	freeze_mode = FREEZE_MODE_STATIC
	sleeping = true
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	
	# Сброс любого наклона: при любом повороте саженца встает строго вертикально и ровно горизонтально на землю
	rotation.x = 0.0
	rotation.z = 0.0
	
	remove_from_group("collectible_items")
	remove_from_group("draggable")
	add_to_group("planted_trees")
	add_to_group("planted_saplings")

	# Привязка к земле (снаппинг к поверхности)
	if is_inside_tree() and get_world_3d():
		var space_state = get_world_3d().direct_space_state
		var current_pos = global_position
		var down_query = PhysicsRayQueryParameters3D.create(current_pos + Vector3(0, 2.0, 0), current_pos - Vector3(0, 6.0, 0))
		down_query.exclude = [self.get_rid()]
		var hit = space_state.intersect_ray(down_query)
		if hit and hit.has("position"):
			global_position.y = hit.position.y
		else:
			global_position.y = max(0.0, global_position.y)
	else:
		position.y = max(0.0, position.y)

	_build_planted_soil_circle()
	if _soil_circle:
		_soil_circle.rotation = Vector3.ZERO

	if _prompt_label:
		_prompt_label.text = "🌱 Посажено!"
		_prompt_label.modulate = Color(0.35, 1.0, 0.45)
		_prompt_label.visible = true
		var tw = create_tween()
		tw.tween_interval(1.8)
		tw.tween_property(_prompt_label, "modulate:a", 0.0, 0.6)
		tw.tween_callback(Callable(_prompt_label, "hide"))

	var mr = find_child("ModelRoot", true, false)
	if mr:
		var pop_tw = create_tween()
		pop_tw.tween_property(mr, "scale", Vector3(1.25, 0.8, 1.25), 0.12)
		pop_tw.tween_property(mr, "scale", Vector3(1.0, 1.0, 1.0), 0.18).set_trans(Tween.TRANS_BOUNCE)

	print("Sapling successfully planted with dark-green circular soil turf at ", (global_position if is_inside_tree() else position))
	return true

func _build_planted_soil_circle() -> void:
	if _soil_circle:
		return

	_soil_circle = Node3D.new()
	_soil_circle.name = "PlantedSoilPatch"
	add_child(_soil_circle)

	# 1. Основной темный круг земли / дерна (круглое более темно-зеленый круг)
	var circle_mesh = CylinderMesh.new()
	circle_mesh.top_radius = 0.88
	circle_mesh.bottom_radius = 0.94
	circle_mesh.height = 0.035
	circle_mesh.radial_segments = 32

	var soil_mat = StandardMaterial3D.new()
	soil_mat.albedo_color = Color(0.06, 0.28, 0.10) # Насыщенный темно-зеленый влажный грунт
	soil_mat.roughness = 0.95

	var disc_inst = MeshInstance3D.new()
	disc_inst.name = "DarkGreenCircle"
	disc_inst.mesh = circle_mesh
	disc_inst.material_override = soil_mat
	disc_inst.position = Vector3(0, 0.018, 0)
	_soil_circle.add_child(disc_inst)

	# 2. Внутренний акцентный диск посадочной лунки
	var inner_mesh = CylinderMesh.new()
	inner_mesh.top_radius = 0.58
	inner_mesh.bottom_radius = 0.62
	inner_mesh.height = 0.04
	inner_mesh.radial_segments = 24

	var inner_mat = StandardMaterial3D.new()
	inner_mat.albedo_color = Color(0.04, 0.21, 0.07) # Еще более темный центр
	inner_mat.roughness = 0.98

	var inner_inst = MeshInstance3D.new()
	inner_inst.name = "InnerSoilCenter"
	inner_inst.mesh = inner_mesh
	inner_inst.material_override = inner_mat
	inner_inst.position = Vector3(0, 0.02, 0)
	_soil_circle.add_child(inner_inst)

# ==============================================================================
# СБОР В МЕШОК: Саженцы теперь тоже уходят в мешок (лимит 5 предметов)
# ==============================================================================
func collect_by(player_node: Node) -> bool:
	if is_collected or is_planted:
		return false
	if not player_node:
		return false

	var ok = false
	if player_node.has_method("add_sapling_to_bag"):
		ok = player_node.add_sapling_to_bag()
	elif player_node.has_method("add_to_bag"):
		ok = player_node.add_to_bag("sapling", "Саженец")

	if not ok:
		return false

	is_collected = true
	freeze = true
	var col = get_node_or_null("CollisionShape3D")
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
