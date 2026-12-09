extends RigidBody3D
class_name LogItem

# ==============================================================================
# «БРЕВНО» (Log) — Model & Texture matched to Reference Image 1
# Cylindrical wood trunk with bark and annular rings (RigidBody3D physics object).
# Falls with gravity, can be pushed by player, or collected into «Старый мешок» (max 5 items).
# ==============================================================================

@export var item_name: String = "Бревно"
var is_collected: bool = false
var _prompt_label: Label3D = null
var _fall_duration: float = 0.0

func _init() -> void:
	axis_lock_linear_x = true
	axis_lock_linear_z = true
	axis_lock_angular_x = true
	axis_lock_angular_y = true
	axis_lock_angular_z = true

func _ready() -> void:
	add_to_group("collectible_items")
	add_to_group("logs")
	add_to_group("draggable")
	set_meta("item_id", "wood_log")
	set_meta("item_name", "Бревно")

	mass = 50.0
	continuous_cd = true
	linear_damp = 2.0
	angular_damp = 2.0

	# Lock horizontal movement so player cannot push logs around
	axis_lock_linear_x = true
	axis_lock_linear_z = true
	axis_lock_angular_x = true
	axis_lock_angular_y = true
	axis_lock_angular_z = true

	var p_mat = PhysicsMaterial.new()
	p_mat.friction = 1.0
	p_mat.bounce = 0.0
	physics_material_override = p_mat

	_build_visuals()
	_setup_proximity_prompt()

func _physics_process(delta: float) -> void:
	# Freeze once settled on ground so it acts as an immovable physical log
	if not freeze and not is_collected:
		_fall_duration += delta
		if _fall_duration > 0.25 and abs(linear_velocity.y) < 0.12:
			freeze = true
			linear_velocity = Vector3.ZERO
			angular_velocity = Vector3.ZERO

func _build_visuals() -> void:
	var bark_mat = StandardMaterial3D.new()
	bark_mat.albedo_color = Color(0.42, 0.26, 0.16) # Warm rich brown matching reference
	var bark_tex = load("res://textures/clean_log_bark.png")
	if bark_tex:
		bark_mat.albedo_texture = bark_tex
		bark_mat.uv1_scale = Vector3(2.0, 3.5, 2.0)
	bark_mat.roughness = 0.9

	var end_mat = StandardMaterial3D.new()
	end_mat.albedo_color = Color(0.68, 0.50, 0.35) # Clean cut wood end color
	var end_tex = load("res://textures/clean_log_end.png")
	if end_tex:
		end_mat.albedo_texture = end_tex
	end_mat.roughness = 0.85

	# Main horizontal cylinder
	var mesh_inst = MeshInstance3D.new()
	mesh_inst.name = "LogMesh"
	var cyl = CylinderMesh.new()
	cyl.top_radius = 0.16
	cyl.bottom_radius = 0.16
	cyl.height = 1.15
	cyl.radial_segments = 14
	mesh_inst.mesh = cyl
	mesh_inst.material_override = bark_mat
	
	# Lie flat horizontally along Z
	mesh_inst.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	mesh_inst.position = Vector3(0, 0, 0)
	add_child(mesh_inst)

	# End caps (Top and bottom rings)
	var end1 = MeshInstance3D.new()
	var disk = CylinderMesh.new()
	disk.top_radius = 0.158
	disk.bottom_radius = 0.158
	disk.height = 0.01
	disk.radial_segments = 14
	end1.mesh = disk
	end1.material_override = end_mat
	end1.position = Vector3(0, 0.58, 0)
	mesh_inst.add_child(end1)

	var end2 = MeshInstance3D.new()
	end2.mesh = disk
	end2.material_override = end_mat
	end2.position = Vector3(0, -0.58, 0)
	mesh_inst.add_child(end2)

	# Collision Shape (Aligned with cylinder mesh at center of mass)
	var col = CollisionShape3D.new()
	col.name = "CollisionShape3D"
	var c_shape = CapsuleShape3D.new()
	c_shape.radius = 0.18
	c_shape.height = 1.2
	col.shape = c_shape
	col.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	col.position = Vector3(0, 0, 0)
	add_child(col)

func _setup_proximity_prompt() -> void:
	_prompt_label = Label3D.new()
	_prompt_label.name = "ProximityPrompt"
	_prompt_label.text = "[F] В мешок  •  [ЛКМ] Тащить"
	_prompt_label.font_size = 20
	_prompt_label.outline_size = 4
	_prompt_label.outline_modulate = Color.BLACK
	_prompt_label.modulate = Color(1.0, 0.92, 0.4)
	_prompt_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_prompt_label.position = Vector3(0, 0.75, 0)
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

	if not player_node.has_method("add_to_bag") or not player_node.add_to_bag("log", item_name):
		return false

	is_collected = true
	freeze = true
	var col = get_node_or_null("CollisionShape3D")
	if col:
		col.set_deferred("disabled", true)
	var mesh = get_node_or_null("LogMesh")
	var tw = create_tween()
	if mesh:
		tw.tween_property(mesh, "scale", Vector3.ZERO, 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	else:
		tw.tween_property(self, "scale", Vector3(0.01, 0.01, 0.01), 0.15)
	tw.tween_callback(Callable(self, "queue_free"))
	return true
