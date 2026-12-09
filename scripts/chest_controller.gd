extends StaticBody3D
class_name ChestController

# ==============================================================================
# CHEST CONTROLLER («Сундуки с добычей»)
# References from Russian Wiki:
# • Старый сундук (Old Chest): коричневые доски и светлые металлические углы
# • Обычный сундук (Normal Chest): тёмный корпус с фиолетовыми полосами (Хороший топор/мешок)
# • Золотой сундук (Gold Chest): золотой корпус (Сильный топор, Гигантский мешок)
# • Рубиновый сундук (Ruby Chest): рубиновый корпус с драгоценными камнями
#
# States:
# • CLOSED -> OPENING -> OPEN
# • Separate lid hinged at the rear, front latch.
# • Yields loot exactly ONCE upon opening.
# ==============================================================================

signal chest_opened(tier: String, loot: Array)

enum State { CLOSED, OPENING, OPEN }

@export var chest_tier: String = "old_chest" # "old_chest", "normal_chest", "gold_chest", "ruby_chest"
var current_state: State = State.CLOSED
var is_opened: bool = false

var _lid_pivot: Node3D = null
var _latch_mesh: MeshInstance3D = null

const LOOT_TABLES = {
	"old_chest": [
		{ "id": "log", "name": "Бревно", "scene": "res://scripts/log_item.gd", "weight": 40 },
		{ "id": "berries", "name": "Ягоды", "scene": "res://scripts/berry_item.gd", "weight": 35 },
		{ "id": "metal_sheet", "name": "Лист металла", "scene": "res://scripts/scrap_item.gd", "weight": 25 }
	],
	"normal_chest": [
		{ "id": "good_axe", "name": "Хороший топор", "action": "grant_good_axe", "weight": 35 },
		{ "id": "good_sack", "name": "Хороший мешок", "action": "grant_good_sack", "weight": 35 },
		{ "id": "old_flashlight", "name": "Старый фонарик", "scene": "res://scripts/flashlight_pickup.gd", "weight": 30 }
	],
	"gold_chest": [
		{ "id": "strong_axe", "name": "Сильный топор", "action": "grant_strong_axe", "weight": 30 },
		{ "id": "giant_sack", "name": "Гигантский мешок", "action": "grant_giant_sack", "weight": 30 },
		{ "id": "coal", "name": "Уголь", "scene": "res://scripts/coal_item.gd", "weight": 20 },
		{ "id": "oil_barrel", "name": "Нефтяная бочка", "scene": "res://scripts/oil_barrel_item.gd", "weight": 20 }
	],
	"ruby_chest": [
		{ "id": "strong_flashlight", "name": "Сильный фонарик", "scene": "res://scripts/flashlight_pickup.gd", "weight": 40 },
		{ "id": "giant_sack", "name": "Гигантский мешок", "action": "grant_giant_sack", "weight": 30 },
		{ "id": "oil_barrel", "name": "Нефтяная бочка", "scene": "res://scripts/oil_barrel_item.gd", "weight": 30 }
	]
}

func _ready() -> void:
	add_to_group("chests")
	add_to_group("interactable")
	_build_visuals()

func _build_visuals() -> void:
	if find_child("ChestBody", false, false):
		return

	var root = Node3D.new()
	root.name = "ChestModel"
	add_child(root)

	var wood_mat = StandardMaterial3D.new()
	var trim_mat = StandardMaterial3D.new()

	match chest_tier:
		"normal_chest":
			wood_mat.albedo_color = Color(0.20, 0.20, 0.22) # Dark charcoal body
			wood_mat.roughness = 0.8
			trim_mat.albedo_color = Color(0.55, 0.20, 0.75) # Purple reinforcing bands
			trim_mat.metallic = 0.6
		"gold_chest":
			wood_mat.albedo_color = Color(0.85, 0.68, 0.15) # Gilded gold wood
			wood_mat.metallic = 0.75
			wood_mat.roughness = 0.35
			trim_mat.albedo_color = Color(0.98, 0.88, 0.40) # Bright polished gold
			trim_mat.metallic = 0.95
		"ruby_chest":
			wood_mat.albedo_color = Color(0.72, 0.12, 0.20) # Deep ruby red
			wood_mat.roughness = 0.4
			wood_mat.metallic = 0.4
			trim_mat.albedo_color = Color(0.95, 0.25, 0.35) # Glowing ruby trim
			trim_mat.emission_enabled = true
			trim_mat.emission = Color(0.85, 0.15, 0.25)
			trim_mat.emission_energy_multiplier = 0.6
		_: # "old_chest"
			wood_mat.albedo_color = Color(0.48, 0.32, 0.18) # Brown wooden planks
			wood_mat.roughness = 0.9
			trim_mat.albedo_color = Color(0.75, 0.78, 0.82) # Bright metal corner brackets
			trim_mat.metallic = 0.8
			trim_mat.roughness = 0.4

	# 1. Main Chest Base Box
	var chest_body = MeshInstance3D.new()
	chest_body.name = "ChestBody"
	var b_mesh = BoxMesh.new()
	b_mesh.size = Vector3(0.80, 0.40, 0.52)
	chest_body.mesh = b_mesh
	chest_body.material_override = wood_mat
	chest_body.position = Vector3(0, 0.20, 0)
	root.add_child(chest_body)

	# Trim corners on base
	var trim_base = MeshInstance3D.new()
	var t_mesh = BoxMesh.new()
	t_mesh.size = Vector3(0.82, 0.08, 0.54)
	trim_base.mesh = t_mesh
	trim_base.material_override = trim_mat
	trim_base.position = Vector3(0, 0.04, 0)
	root.add_child(trim_base)

	# 2. Rear Hinge & Lid Pivot
	_lid_pivot = Node3D.new()
	_lid_pivot.name = "LidPivot"
	# Positioned at rear-top edge of base box
	_lid_pivot.position = Vector3(0, 0.40, -0.26)
	root.add_child(_lid_pivot)

	# Lid Mesh
	var lid_mesh = MeshInstance3D.new()
	lid_mesh.name = "ChestLid"
	var l_box = BoxMesh.new()
	l_box.size = Vector3(0.82, 0.14, 0.54)
	lid_mesh.mesh = l_box
	lid_mesh.material_override = wood_mat
	# Center of lid is offset forward from rear hinge
	lid_mesh.position = Vector3(0, 0.07, 0.27)
	_lid_pivot.add_child(lid_mesh)

	# Front latch
	_latch_mesh = MeshInstance3D.new()
	_latch_mesh.name = "LatchMesh"
	var lat_box = BoxMesh.new()
	lat_box.size = Vector3(0.12, 0.10, 0.06)
	_latch_mesh.mesh = lat_box
	_latch_mesh.material_override = trim_mat
	_latch_mesh.position = Vector3(0, 0.02, 0.55)
	_lid_pivot.add_child(_latch_mesh)

	# Collision Shape
	var col = CollisionShape3D.new()
	var col_box = BoxShape3D.new()
	col_box.size = Vector3(0.86, 0.56, 0.58)
	col.shape = col_box
	col.position = Vector3(0, 0.28, 0)
	add_child(col)

func open_chest(player_node: Node = null) -> bool:
	if is_opened or current_state != State.CLOSED:
		return false

	current_state = State.OPENING
	is_opened = true

	# Lid opening animation (rotates backwards around rear hinge by 105 degrees)
	if _lid_pivot:
		var tw = create_tween()
		tw.tween_property(_lid_pivot, "rotation_degrees:x", -105.0, 0.65).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_callback(func(): current_state = State.OPEN)

	var dropped_loot = _dispense_loot(player_node)
	emit_signal("chest_opened", chest_tier, dropped_loot)
	print("ChestController: %s opened! Dispensed loot: %s" % [chest_tier, str(dropped_loot)])
	return true

func _dispense_loot(player_node: Node) -> Array:
	var loot_list = LOOT_TABLES.get(chest_tier, LOOT_TABLES["old_chest"])
	var reward = loot_list[randi() % loot_list.size()]
	var dropped_names: Array = []

	var spawn_pos = global_position + global_transform.basis.z.normalized() * 0.9 + Vector3(0, 0.35, 0)
	var parent_map = get_parent() if get_parent() else get_tree().current_scene

	# Check special action rewards (Axe / Sack upgrades)
	if reward.has("action") and player_node:
		var act = reward["action"]
		if act == "grant_good_axe" and player_node.has_method("grant_axe"):
			player_node.grant_axe("good_axe")
			dropped_names.append("Хороший топор")
		elif act == "grant_strong_axe" and player_node.has_method("grant_axe"):
			player_node.grant_axe("strong_axe")
			dropped_names.append("Сильный топор")
		elif act == "grant_good_sack" and player_node.has_method("upgrade_sack"):
			player_node.upgrade_sack("good_sack")
			dropped_names.append("Хороший мешок")
		elif act == "grant_giant_sack" and player_node.has_method("upgrade_sack"):
			player_node.upgrade_sack("giant_sack")
			dropped_names.append("Гигантский мешок")
	elif reward.has("scene"):
		var s_path = reward["scene"]
		if ResourceLoader.exists(s_path):
			var res = load(s_path)
			var node: Node3D = null
			if res is PackedScene:
				node = res.instantiate()
			elif res is GDScript:
				node = res.new()
			if node:
				if "flashlight_tier" in node and reward.get("id", "").ends_with("flashlight"):
					node.flashlight_tier = reward["id"]
				node.position = spawn_pos
				parent_map.add_child(node)
				dropped_names.append(reward.get("name", "Предмет"))

	if player_node and player_node.has_method("show_hud_warning"):
		var loot_str = ", ".join(dropped_names) if dropped_names.size() > 0 else reward.get("name", "Добыча")
		player_node.show_hud_warning("📦 Сундук открыт! Получено: %s" % loot_str, 3.5)

	return dropped_names
