extends Node3D
class_name ItemVisualAxe

# ==============================================================================
# «ТОПОР» (Old, Good, Strong Axe) — Wiki accurate visuals:
# • Старый: тёмная деревянная рукоять и тусклая широкая головка
# • Хороший: чёрно-жёлтая рукоять, стальная головка
# • Сильный: красная рукоять и контрастная острая режущая грань
# ==============================================================================

@export var axe_tier: String = "old_axe"

func _init() -> void:
	name = "AxeModel"

func _ready() -> void:
	if get_child_count() == 0:
		_build_axe_mesh()

func set_axe_tier(new_tier: String) -> void:
	axe_tier = new_tier
	for child in get_children():
		child.queue_free()
	_build_axe_mesh()

func _build_axe_mesh() -> void:
	# Materials tuned by tier
	var handle_mat = StandardMaterial3D.new()
	var grip_mat = StandardMaterial3D.new()
	var steel_mat = StandardMaterial3D.new()
	var edge_mat = StandardMaterial3D.new()
	
	if axe_tier == "good_axe":
		# Хороший топор: чёрно-жёлтая рукоять
		handle_mat.albedo_color = Color(0.95, 0.82, 0.15) # Ярко-жёлтый
		handle_mat.roughness = 0.65
		grip_mat.albedo_color = Color(0.12, 0.12, 0.14) # Чёрная обмотка
		grip_mat.roughness = 0.85
		steel_mat.albedo_color = Color(0.85, 0.88, 0.92)
		steel_mat.metallic = 0.90
		steel_mat.roughness = 0.30
		edge_mat.albedo_color = Color(0.98, 0.99, 1.0)
		edge_mat.metallic = 0.98
		edge_mat.roughness = 0.10
	elif axe_tier == "strong_axe":
		# Сильный топор: красная рукоять и контрастная режущая грань
		handle_mat.albedo_color = Color(0.88, 0.14, 0.16) # Насыщенный красный
		handle_mat.roughness = 0.60
		grip_mat.albedo_color = Color(0.48, 0.08, 0.10)
		grip_mat.roughness = 0.80
		steel_mat.albedo_color = Color(0.22, 0.25, 0.28) # Тёмная закалённая сталь
		steel_mat.metallic = 0.92
		steel_mat.roughness = 0.25
		edge_mat.albedo_color = Color(1.0, 1.0, 1.0)
		edge_mat.metallic = 1.0
		edge_mat.roughness = 0.05
		edge_mat.emission_enabled = true
		edge_mat.emission = Color(0.9, 0.95, 1.0)
		edge_mat.emission_energy_multiplier = 0.6
	else:
		# Старый топор: тёмная деревянная рукоять и тусклая широкая головка
		handle_mat.albedo_color = Color(0.35, 0.22, 0.14) # Тёмное резное дерево
		var wood_tex = load("res://textures/clean_log_bark.png")
		if wood_tex:
			handle_mat.albedo_texture = wood_tex
			handle_mat.uv1_scale = Vector3(2.0, 5.0, 2.0)
		handle_mat.roughness = 0.88
		grip_mat.albedo_color = Color(0.20, 0.14, 0.10)
		grip_mat.roughness = 0.92
		steel_mat.albedo_color = Color(0.68, 0.70, 0.74) # Тусклое кованое железо
		steel_mat.metallic = 0.75
		steel_mat.roughness = 0.55
		edge_mat.albedo_color = Color(0.88, 0.90, 0.94)
		edge_mat.metallic = 0.85
		edge_mat.roughness = 0.25

	# 1. Axe Handle (Rustic wood handle)
	var handle = MeshInstance3D.new()
	handle.name = "Handle"
	var h_cyl = CylinderMesh.new()
	h_cyl.top_radius = 0.024
	h_cyl.bottom_radius = 0.028
	h_cyl.height = 0.72
	handle.mesh = h_cyl
	handle.material_override = handle_mat
	handle.position = Vector3(0, 0.16, 0)
	add_child(handle)
	
	# Leather/cord grip wrap around hand position
	var grip = MeshInstance3D.new()
	grip.name = "GripWrap"
	var g_cyl = CylinderMesh.new()
	g_cyl.top_radius = 0.028
	g_cyl.bottom_radius = 0.030
	g_cyl.height = 0.26
	grip.mesh = g_cyl
	grip.material_override = grip_mat
	grip.position = Vector3(0, -0.16, 0)
	handle.add_child(grip)

	# Handle Knob / Butt
	var knob = MeshInstance3D.new()
	var k_box = BoxMesh.new()
	k_box.size = Vector3(0.048, 0.07, 0.055)
	knob.mesh = k_box
	knob.material_override = handle_mat
	knob.position = Vector3(0, -0.34, 0.01)
	handle.add_child(knob)

	# 2. Axe Head Assembly (Mounted at upper part of handle)
	var axe_head = Node3D.new()
	axe_head.name = "AxeHead"
	axe_head.position = Vector3(0, 0.46, 0)
	add_child(axe_head)

	# Socket (where wood passes through steel)
	var socket = MeshInstance3D.new()
	var s_box = BoxMesh.new()
	s_box.size = Vector3(0.056, 0.09, 0.08)
	socket.mesh = s_box
	socket.material_override = steel_mat
	axe_head.add_child(socket)

	# Poll / Butt (Back hammer side)
	var poll = MeshInstance3D.new()
	var p_box = BoxMesh.new()
	p_box.size = Vector3(0.048, 0.075, 0.065)
	poll.mesh = p_box
	poll.material_override = steel_mat
	poll.position = Vector3(0, 0, -0.065)
	axe_head.add_child(poll)

	# Main Blade Wedge (Flaring forward towards cutting edge)
	var blade = MeshInstance3D.new()
	var b_box = BoxMesh.new()
	b_box.size = Vector3(0.042, 0.16, 0.16)
	blade.mesh = b_box
	blade.material_override = steel_mat
	blade.position = Vector3(0, -0.02, 0.11)
	axe_head.add_child(blade)

	# Cutting Edge (Beveled sharp silver edge)
	var sharp_edge = MeshInstance3D.new()
	var se_box = BoxMesh.new()
	se_box.size = Vector3(0.014, 0.20, 0.065)
	sharp_edge.mesh = se_box
	sharp_edge.material_override = edge_mat
	sharp_edge.position = Vector3(0, -0.025, 0.205)
	axe_head.add_child(sharp_edge)
