extends RigidBody3D
class_name ScrapItem

# ==============================================================================
# SCRAP ITEM («Металлолом / Детали»)
# Table of Scrap Tiers from Wiki (bolt badges):
# • 1 bolt (Лист металла): 1 scrap yield
# • 2 bolts (Старое радио / Сломанный вентилятор): 3 scrap yield
# • 3 bolts (Металлический стул): 5 scrap yield
# • 4 bolts (Блок двигателя): 8 scrap yield
#
# Processed in Shredder to deposit scrap into shared Workbench budget.
# ==============================================================================

@export var scrap_type: String = "metal_sheet" # "metal_sheet", "old_radio", "broken_fan", "metal_chair", "engine_block"
var bolts: int = 1
var scrap_yield: int = 1
var is_collected: bool = false
var item_name: String = "Лист металла"

func _ready() -> void:
	add_to_group("collectible_items")
	add_to_group("scrap_items")
	_calibrate_scrap_type()
	_build_visuals()
	set_meta("item_id", scrap_type)
	set_meta("item_name", item_name)
	set_meta("bolts", bolts)
	set_meta("scrap_yield", scrap_yield)

func _calibrate_scrap_type() -> void:
	match scrap_type:
		"old_radio":
			item_name = "Старое радио"
			bolts = 2
			scrap_yield = 3
		"broken_fan":
			item_name = "Сломанный вентилятор"
			bolts = 2
			scrap_yield = 3
		"metal_chair":
			item_name = "Металлический стул"
			bolts = 3
			scrap_yield = 5
		"engine_block":
			item_name = "Блок двигателя"
			bolts = 4
			scrap_yield = 8
		_:
			scrap_type = "metal_sheet"
			item_name = "Лист металла"
			bolts = 1
			scrap_yield = 1

func _build_visuals() -> void:
	if find_child("ScrapModel", false, false):
		return

	var root = Node3D.new()
	root.name = "ScrapModel"
	add_child(root)

	var metal_mat = StandardMaterial3D.new()
	metal_mat.albedo_color = Color(0.65, 0.68, 0.72)
	metal_mat.metallic = 0.85
	metal_mat.roughness = 0.45

	var rust_mat = StandardMaterial3D.new()
	rust_mat.albedo_color = Color(0.55, 0.38, 0.28)
	rust_mat.roughness = 0.8

	var m_inst = MeshInstance3D.new()
	var box = BoxMesh.new()

	match scrap_type:
		"old_radio":
			box.size = Vector3(0.32, 0.24, 0.16)
			m_inst.material_override = rust_mat
		"broken_fan":
			box.size = Vector3(0.28, 0.32, 0.28)
			m_inst.material_override = metal_mat
		"metal_chair":
			box.size = Vector3(0.42, 0.54, 0.42)
			m_inst.material_override = metal_mat
		"engine_block":
			box.size = Vector3(0.50, 0.38, 0.38)
			m_inst.material_override = rust_mat
		_: # metal_sheet
			box.size = Vector3(0.45, 0.04, 0.35)
			m_inst.material_override = metal_mat

	m_inst.mesh = box
	m_inst.position = Vector3(0, box.size.y * 0.5, 0)
	root.add_child(m_inst)

	var col = CollisionShape3D.new()
	var box_col = BoxShape3D.new()
	box_col.size = box.size * 1.05
	col.shape = box_col
	col.position = m_inst.position
	add_child(col)

func collect_by(player_node: Node) -> bool:
	if is_collected:
		return false
	if not player_node:
		return false
	if player_node.has_method("add_to_bag"):
		if not player_node.add_to_bag(scrap_type, item_name, "res://scripts/scrap_item.gd", {"bolts": bolts, "scrap_yield": scrap_yield}):
			return false
	is_collected = true
	queue_free()
	return true
