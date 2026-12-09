extends StaticBody3D
class_name BerryBush

# ==============================================================================
# BERRY BUSH (Ягодный куст)
# Placed in the starting clearing of the forest.
# Visually recognizable with vibrant red berry clusters.
# Aiming at the bush displays "🍇 [E] Собрать ягоды".
# Upon harvest, berries disappear and the bush visibly looks stripped/empty.
# ==============================================================================

@export var is_harvested: bool = false
var _berry_cluster: Node3D = null

func _ready() -> void:
	add_to_group("berry_bushes")
	add_to_group("food_sources")
	_build_visuals()

func _build_visuals() -> void:
	# Avoid rebuilding if already present
	if find_child("FoliageMesh", true, false):
		_berry_cluster = find_child("BerryCluster", true, false)
		return

	var bush_root = Node3D.new()
	bush_root.name = "BushVisuals"
	add_child(bush_root)

	var foliage_mat = StandardMaterial3D.new()
	foliage_mat.albedo_color = Color(0.12, 0.48, 0.18) # Forest green foliage
	foliage_mat.roughness = 0.85

	var berry_mat = StandardMaterial3D.new()
	berry_mat.albedo_color = Color(0.95, 0.08, 0.20) # Vivid bright red ripe berries
	berry_mat.roughness = 0.35
	berry_mat.emission_enabled = true
	berry_mat.emission = Color(0.45, 0.04, 0.08)
	berry_mat.emission_energy_multiplier = 0.6

	# 1. Main bush foliage blocks (Stylized Roblox voxel bush)
	var main_box = BoxMesh.new()
	main_box.size = Vector3(1.2, 0.85, 1.2)
	var m_inst = MeshInstance3D.new()
	m_inst.name = "FoliageMesh"
	m_inst.mesh = main_box
	m_inst.material_override = foliage_mat
	m_inst.position = Vector3(0, 0.45, 0)
	bush_root.add_child(m_inst)

	var top_box = BoxMesh.new()
	top_box.size = Vector3(0.85, 0.5, 0.85)
	var t_inst = MeshInstance3D.new()
	t_inst.mesh = top_box
	t_inst.material_override = foliage_mat
	t_inst.position = Vector3(0, 0.85, 0)
	bush_root.add_child(t_inst)

	# 2. Berry cluster (Clearly recognizable ripe berries protruding from bush)
	_berry_cluster = Node3D.new()
	_berry_cluster.name = "BerryCluster"
	bush_root.add_child(_berry_cluster)

	var berry_offsets = [
		Vector3(0.55, 0.60, 0.20),
		Vector3(0.48, 0.72, -0.25),
		Vector3(-0.55, 0.55, 0.15),
		Vector3(-0.45, 0.75, -0.30),
		Vector3(0.20, 0.88, 0.45),
		Vector3(-0.22, 0.92, -0.42),
		Vector3(0.15, 1.05, 0.15),
		Vector3(-0.15, 1.02, -0.10)
	]

	for i in range(berry_offsets.size()):
		var b_sphere = SphereMesh.new()
		b_sphere.radius = 0.09
		b_sphere.height = 0.18
		b_sphere.radial_segments = 10
		b_sphere.rings = 6
		var b_inst = MeshInstance3D.new()
		b_inst.mesh = b_sphere
		b_inst.material_override = berry_mat
		b_inst.position = berry_offsets[i]
		_berry_cluster.add_child(b_inst)

	# 3. Collision shape for crosshair aim detection & obstacle
	if not find_child("CollisionShape3D", false, false):
		var col = CollisionShape3D.new()
		col.name = "CollisionShape3D"
		var box = BoxShape3D.new()
		box.size = Vector3(1.3, 1.1, 1.3)
		col.shape = box
		col.position = Vector3(0, 0.55, 0)
		add_child(col)

	_update_visual_state()

func _update_visual_state() -> void:
	if _berry_cluster:
		_berry_cluster.visible = not is_harvested

func harvest(player: Node) -> bool:
	if is_harvested:
		if player and player.has_method("show_hud_warning"):
			player.show_hud_warning("🌿 На кусте больше нет ягод!")
		return false

	if not player:
		return false

	var ok = false
	if player.has_method("add_to_bag"):
		ok = player.add_to_bag("berries", "Ягоды", "res://scripts/berry_item.gd")
	elif player.has_method("add_berries_to_bag"):
		ok = player.add_berries_to_bag()

	if ok:
		is_harvested = true
		_update_visual_state()
		if player.has_method("show_hud_warning"):
			player.show_hud_warning("🍇 Собраны сочные лесные ягоды! (Восстанавливают сытость)")
		print("Player harvested berries from BerryBush at ", position)
		return true

	return false
