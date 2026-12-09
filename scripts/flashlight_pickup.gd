extends StaticBody3D
class_name FlashlightPickup

# ==============================================================================
# FLASHLIGHT PICKUP («Старый фонарик» и «Сильный фонарик»)
# References from Wiki:
# • Старый фонарик (Old Flashlight): narrow black tube with yellow head and tail.
#   60s battery, 18m range, 35° spot angle.
# • Сильный фонарик (Strong Flashlight): large yellow body, top handle, wide black head.
#   120s battery, 28m range, 42° spot angle.
# ==============================================================================

@export var flashlight_tier: String = "old_flashlight" # "old_flashlight", "strong_flashlight"
var is_collected: bool = false

func _ready() -> void:
	add_to_group("collectible_items")
	add_to_group("flashlight_pickups")
	set_meta("item_id", flashlight_tier)
	set_meta("flashlight_tier", flashlight_tier)
	set_meta("item_name", "Сильный фонарик" if flashlight_tier == "strong_flashlight" else "Старый фонарик")
	_build_visuals()

func _build_visuals() -> void:
	if find_child("FlashlightModel", false, false):
		return

	var root = Node3D.new()
	root.name = "FlashlightModel"
	add_child(root)

	var yellow_mat = StandardMaterial3D.new()
	yellow_mat.albedo_color = Color(0.95, 0.78, 0.12)
	yellow_mat.roughness = 0.45

	var black_mat = StandardMaterial3D.new()
	black_mat.albedo_color = Color(0.12, 0.14, 0.16)
	black_mat.roughness = 0.85

	var lens_mat = StandardMaterial3D.new()
	lens_mat.albedo_color = Color(0.9, 0.95, 1.0)
	lens_mat.emission_enabled = true
	lens_mat.emission = Color(1.0, 0.95, 0.7)
	lens_mat.emission_energy_multiplier = 0.8

	if flashlight_tier == "strong_flashlight":
		# Strong Flashlight: Large yellow body, top handle, wide black head
		var body_inst = MeshInstance3D.new()
		var b_box = BoxMesh.new()
		b_box.size = Vector3(0.18, 0.22, 0.36)
		body_inst.mesh = b_box
		body_inst.material_override = yellow_mat
		body_inst.position = Vector3(0, 0.11, 0)
		root.add_child(body_inst)

		# Top handle
		var handle_inst = MeshInstance3D.new()
		var h_box = BoxMesh.new()
		h_box.size = Vector3(0.04, 0.08, 0.24)
		handle_inst.mesh = h_box
		handle_inst.material_override = black_mat
		handle_inst.position = Vector3(0, 0.26, 0)
		root.add_child(handle_inst)

		# Wide black head
		var head_inst = MeshInstance3D.new()
		var cyl = CylinderMesh.new()
		cyl.top_radius = 0.13
		cyl.bottom_radius = 0.10
		cyl.height = 0.14
		cyl.radial_segments = 14
		head_inst.mesh = cyl
		head_inst.material_override = black_mat
		head_inst.rotation_degrees = Vector3(90.0, 0, 0)
		head_inst.position = Vector3(0, 0.11, -0.25)
		root.add_child(head_inst)

		# Lens disc
		var lens_inst = MeshInstance3D.new()
		var l_cyl = CylinderMesh.new()
		l_cyl.top_radius = 0.125
		l_cyl.bottom_radius = 0.125
		l_cyl.height = 0.015
		lens_inst.mesh = l_cyl
		lens_inst.material_override = lens_mat
		lens_inst.rotation_degrees = Vector3(90.0, 0, 0)
		lens_inst.position = Vector3(0, 0.11, -0.32)
		root.add_child(lens_inst)

		var col = CollisionShape3D.new()
		var box_col = BoxShape3D.new()
		box_col.size = Vector3(0.30, 0.34, 0.50)
		col.shape = box_col
		col.position = Vector3(0, 0.14, -0.05)
		add_child(col)
	else:
		# Old Flashlight: Narrow black tube with yellow head and yellow tail
		var handle_inst = MeshInstance3D.new()
		var cyl = CylinderMesh.new()
		cyl.top_radius = 0.045
		cyl.bottom_radius = 0.045
		cyl.height = 0.30
		cyl.radial_segments = 12
		handle_inst.mesh = cyl
		handle_inst.material_override = black_mat
		handle_inst.rotation_degrees = Vector3(90.0, 0, 0)
		handle_inst.position = Vector3(0, 0.06, 0)
		root.add_child(handle_inst)

		# Yellow tail cap
		var tail_inst = MeshInstance3D.new()
		var t_cyl = CylinderMesh.new()
		t_cyl.top_radius = 0.048
		t_cyl.bottom_radius = 0.048
		t_cyl.height = 0.04
		tail_inst.mesh = t_cyl
		tail_inst.material_override = yellow_mat
		tail_inst.rotation_degrees = Vector3(90.0, 0, 0)
		tail_inst.position = Vector3(0, 0.06, 0.17)
		root.add_child(tail_inst)

		# Yellow head cone
		var head_inst = MeshInstance3D.new()
		var h_cyl = CylinderMesh.new()
		h_cyl.top_radius = 0.08
		h_cyl.bottom_radius = 0.05
		h_cyl.height = 0.10
		h_cyl.radial_segments = 12
		head_inst.mesh = h_cyl
		head_inst.material_override = yellow_mat
		head_inst.rotation_degrees = Vector3(90.0, 0, 0)
		head_inst.position = Vector3(0, 0.06, -0.19)
		root.add_child(head_inst)

		# Lens disc
		var lens_inst = MeshInstance3D.new()
		var l_cyl = CylinderMesh.new()
		l_cyl.top_radius = 0.075
		l_cyl.bottom_radius = 0.075
		l_cyl.height = 0.015
		lens_inst.mesh = l_cyl
		lens_inst.material_override = lens_mat
		lens_inst.rotation_degrees = Vector3(90.0, 0, 0)
		lens_inst.position = Vector3(0, 0.06, -0.245)
		root.add_child(lens_inst)

		var col = CollisionShape3D.new()
		var box_col = BoxShape3D.new()
		box_col.size = Vector3(0.22, 0.18, 0.42)
		col.shape = box_col
		col.position = Vector3(0, 0.06, -0.04)
		add_child(col)

func collect_by(player_node: Node) -> bool:
	if is_collected:
		return false
	if not player_node:
		return false

	is_collected = true
	if player_node.has_method("grant_flashlight"):
		player_node.grant_flashlight(flashlight_tier)
	elif "has_flashlight" in player_node:
		player_node.has_flashlight = true
		if "flashlight_tier" in player_node:
			player_node.flashlight_tier = flashlight_tier
		if player_node.has_method("show_hud_warning"):
			var n = "Сильный фонарик" if flashlight_tier == "strong_flashlight" else "Старый фонарик"
			player_node.show_hud_warning("🔦 %s подобран! [T] — Вкл/Выкл." % n)

	var col = find_child("CollisionShape3D", true, false) as CollisionShape3D
	if col:
		col.set_deferred("disabled", true)
	visible = false
	call_deferred("queue_free")
	return true
