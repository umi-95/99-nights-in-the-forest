extends RigidBody3D
class_name TrophyItem

# ==============================================================================
# TROPHY ITEM («Трофеи охоты»)
# Trophies for Fur Trader Barter:
# • rabbit_paw: Кроличья лапка (Tier 1 barter)
# • wolf_pelt: Шкура волка (Tier 2 barter)
# • alpha_wolf_pelt: Шкура альфа-волка (Tier 3 barter)
# • bear_pelt: Медвежья шкура (Tier 4 barter)
# ==============================================================================

@export var trophy_type: String = "rabbit_paw"
var is_collected: bool = false
var item_name: String = "Кроличья лапка"

func _ready() -> void:
	add_to_group("collectible_items")
	add_to_group("trophies")
	_calibrate()
	_build_visuals()

func _calibrate() -> void:
	match trophy_type:
		"wolf_pelt":
			item_name = "Шкура волка"
		"alpha_wolf_pelt":
			item_name = "Шкура альфа-волка"
		"bear_pelt":
			item_name = "Шкура медведя"
		_:
			trophy_type = "rabbit_paw"
			item_name = "Кроличья лапка"

	set_meta("item_id", trophy_type)
	set_meta("item_name", item_name)
	set_meta("trophy_type", trophy_type)

func _build_visuals() -> void:
	if find_child("TrophyModel", false, false):
		return

	var root = Node3D.new()
	root.name = "TrophyModel"
	add_child(root)

	var mat = StandardMaterial3D.new()
	var mesh = BoxMesh.new()

	match trophy_type:
		"wolf_pelt":
			mat.albedo_color = Color(0.40, 0.40, 0.42)
			mesh.size = Vector3(0.45, 0.05, 0.65)
		"alpha_wolf_pelt":
			mat.albedo_color = Color(0.22, 0.28, 0.48)
			mesh.size = Vector3(0.55, 0.06, 0.75)
		"bear_pelt":
			mat.albedo_color = Color(0.28, 0.18, 0.12)
			mesh.size = Vector3(0.85, 0.08, 1.10)
		_: # rabbit_paw
			mat.albedo_color = Color(0.92, 0.90, 0.85)
			mesh.size = Vector3(0.12, 0.08, 0.16)

	var m_inst = MeshInstance3D.new()
	m_inst.mesh = mesh
	m_inst.material_override = mat
	m_inst.position = Vector3(0, mesh.size.y * 0.5, 0)
	root.add_child(m_inst)

	var col = CollisionShape3D.new()
	var col_box = BoxShape3D.new()
	col_box.size = mesh.size * 1.1
	col.shape = col_box
	col.position = m_inst.position
	add_child(col)

func collect_by(player_node: Node) -> bool:
	if is_collected:
		return false
	if not player_node:
		return false
	if player_node.has_method("add_to_bag"):
		if not player_node.add_to_bag(trophy_type, item_name, "res://scripts/trophy_item.gd", {"trophy_type": trophy_type}):
			return false
	is_collected = true
	queue_free()
	return true
