extends RigidBody3D
class_name CultistStoneItem

# ==============================================================================
# CULTIST STONE ITEM («Камень культистов»)
# Drops upon defeating a Cultist Raid.
# Used in Workbench upgrades (Lvl 3 -> 4 requires 2 stones) and Giant Bed (1 stone).
# ==============================================================================

var is_collected: bool = false
var item_id: String = "cultist_stone"
var item_name: String = "Камень культистов"

func _ready() -> void:
	add_to_group("collectible_items")
	add_to_group("cultist_stones")
	set_meta("item_id", item_id)
	set_meta("item_name", item_name)
	_build_visuals()

func _build_visuals() -> void:
	if find_child("StoneModel", false, false):
		return

	var root = Node3D.new()
	root.name = "StoneModel"
	add_child(root)

	var stone_mat = StandardMaterial3D.new()
	stone_mat.albedo_color = Color(0.20, 0.10, 0.32) # Dark occult purple
	stone_mat.emission_enabled = true
	stone_mat.emission = Color(0.65, 0.15, 0.85) # Glowing violet rune
	stone_mat.emission_energy_multiplier = 1.2
	stone_mat.roughness = 0.6

	var m_inst = MeshInstance3D.new()
	var prism = CylinderMesh.new()
	prism.top_radius = 0.08
	prism.bottom_radius = 0.14
	prism.height = 0.28
	prism.radial_segments = 6 # Hexagonal runic crystal
	m_inst.mesh = prism
	m_inst.material_override = stone_mat
	m_inst.position = Vector3(0, 0.14, 0)
	root.add_child(m_inst)

	var col = CollisionShape3D.new()
	var s_col = SphereShape3D.new()
	s_col.radius = 0.18
	col.shape = s_col
	col.position = m_inst.position
	add_child(col)

func collect_by(player_node: Node) -> bool:
	if is_collected:
		return false
	if not player_node:
		return false

	is_collected = true
	var parent_tree = get_tree() if is_inside_tree() else null
	if parent_tree:
		var wb = parent_tree.get_first_node_in_group("workbench") as WorkbenchController
		if wb:
			wb.add_cultist_stone(1)
	if player_node.has_method("show_hud_warning"):
		player_node.show_hud_warning("🔮 Камень культистов подобран и добавлен в верстак!", 3.5)
	queue_free()
	return true
