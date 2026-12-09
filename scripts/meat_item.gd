extends RigidBody3D
class_name MeatItem

# ==============================================================================
# MEAT ITEM («Кусочек мяса» / «Стейк»)
# Food Nutrition & Physical Campfire Cooking:
# • Raw Morsel (Кусочек мяса): +20 hunger, deals 5 damage on eating raw. Cook time: 6.0s.
# • Cooked Morsel (Жареный кусочек): +40 hunger, heals 12 HP.
# • Raw Steak (Стейк): +35 hunger, deals 10 damage on eating raw. Cook time: 9.0s.
# • Cooked Steak (Жареный стейк): +85 hunger, heals 25 HP.
#
# Physical Cooking:
# When placed near a lit campfire perimeter, cooks over time and turns golden brown!
# If the fire is extinguished mid-cooking, progress pauses.
# ==============================================================================

signal item_cooked(food_type)

@export var food_type: String = "raw_morsel" # "raw_morsel", "cooked_morsel", "raw_steak", "cooked_steak"
@export var is_cooked: bool = false
@export var cook_time: float = 6.0

var cook_progress: float = 0.0
var is_collected: bool = false

var _meat_mesh: MeshInstance3D = null
var _meat_mat: StandardMaterial3D = null

func _ready() -> void:
	add_to_group("collectible_items")
	add_to_group("food_items")
	add_to_group("meat_items")
	
	if food_type == "raw_steak" or food_type == "cooked_steak":
		cook_time = 9.0
	else:
		cook_time = 6.0

	if food_type.begins_with("cooked_"):
		is_cooked = true

	_build_visuals()
	_update_metadata()

func _update_metadata() -> void:
	var display_name = "Сырой кусочек мяса"
	if food_type == "cooked_morsel":
		display_name = "Жареный кусочек мяса"
	elif food_type == "raw_steak":
		display_name = "Сырой стейк"
	elif food_type == "cooked_steak":
		display_name = "Жареный стейк"

	set_meta("item_id", food_type)
	set_meta("item_name", display_name)
	set_meta("food_type", food_type)
	set_meta("is_cooked", is_cooked)

func _build_visuals() -> void:
	if find_child("MeatModel", false, false):
		return

	var root = Node3D.new()
	root.name = "MeatModel"
	add_child(root)

	_meat_mat = StandardMaterial3D.new()
	_apply_material_color()

	_meat_mesh = MeshInstance3D.new()
	_meat_mesh.name = "MeatMesh"
	var box = BoxMesh.new()
	if food_type.ends_with("steak"):
		box.size = Vector3(0.36, 0.12, 0.28) # Larger steak slab
	else:
		box.size = Vector3(0.22, 0.09, 0.18) # Smaller morsel cut
	_meat_mesh.mesh = box
	_meat_mesh.material_override = _meat_mat
	_meat_mesh.position = Vector3(0, box.size.y * 0.5, 0)
	root.add_child(_meat_mesh)

	var col = CollisionShape3D.new()
	var box_col = BoxShape3D.new()
	box_col.size = box.size * 1.15
	col.shape = box_col
	col.position = _meat_mesh.position
	add_child(col)

func _apply_material_color() -> void:
	if not _meat_mat:
		return
	if is_cooked:
		# Roasted golden-brown
		_meat_mat.albedo_color = Color(0.52, 0.30, 0.14)
		_meat_mat.roughness = 0.85
	else:
		# Fresh raw red/pink meat with slight sheen
		_meat_mat.albedo_color = Color(0.85, 0.22, 0.22)
		_meat_mat.roughness = 0.55

func set_cooked() -> void:
	if is_cooked:
		return
	is_cooked = true
	if food_type == "raw_steak":
		food_type = "cooked_steak"
	else:
		food_type = "cooked_morsel"

	_apply_material_color()
	_update_metadata()
	emit_signal("item_cooked", food_type)
	print("MeatItem: Cooked into %s!" % food_type)

func _physics_process(delta: float) -> void:
	if is_cooked or is_collected:
		return

	# Check cooking near lit campfire
	var camp = _find_campfire()
	if not camp:
		return

	var camp_pos = camp.global_position if camp.is_inside_tree() else camp.position
	var my_pos = global_position if is_inside_tree() else position
	camp_pos.y = my_pos.y
	var dist = my_pos.distance_to(camp_pos)

	var is_lit = true
	if "is_lit" in camp:
		is_lit = camp.is_lit

	# Cooking perimeter: 1.2m to 4.0m from campfire center
	if is_lit and dist >= 1.2 and dist <= 4.0:
		cook_progress += delta
		if cook_progress >= cook_time:
			set_cooked()

func _find_campfire() -> Node:
	if is_inside_tree() and get_tree():
		var c = get_tree().get_first_node_in_group("campfire")
		if c:
			return c
	return null

func get_state() -> Dictionary:
	return {
		"food_type": food_type,
		"is_cooked": is_cooked,
		"cook_progress": cook_progress,
		"cook_time": cook_time
	}

func restore_state(state: Dictionary) -> void:
	if state.has("food_type"):
		food_type = state["food_type"]
	if state.has("is_cooked") and state["is_cooked"]:
		set_cooked()
	if state.has("cook_progress"):
		cook_progress = state["cook_progress"]
	_update_metadata()

func collect_by(player_node: Node) -> bool:
	if is_collected:
		return false
	if not player_node:
		return false
	if player_node.has_method("add_to_bag"):
		var state_data = get_state()
		var d_name = "Жареное мясо" if is_cooked else "Сырое мясо"
		if not player_node.add_to_bag(food_type, d_name, "res://scripts/meat_item.gd", state_data):
			return false
	is_collected = true
	queue_free()
	return true

func eat_by(player_node: Node) -> bool:
	if is_collected:
		return false
	if not player_node:
		return false

	is_collected = true
	if is_cooked:
		if food_type == "cooked_steak":
			player_node.hunger = min(player_node.max_hunger, player_node.hunger + 85.0)
			player_node.health = min(player_node.max_health, player_node.health + 25.0)
			if player_node.has_method("show_hud_warning"):
				player_node.show_hud_warning("🥩 Съеден жареный стейк! (+85 сытости, +25 HP)", 3.0)
		else:
			player_node.hunger = min(player_node.max_hunger, player_node.hunger + 40.0)
			player_node.health = min(player_node.max_health, player_node.health + 12.0)
			if player_node.has_method("show_hud_warning"):
				player_node.show_hud_warning("🍗 Съеден жареный кусочек мяса! (+40 сытости, +12 HP)", 3.0)
	else:
		# Raw meat penalties: eating raw morsel deals 5 HP damage, raw steak deals 10 HP
		var dmg = 10.0 if food_type == "raw_steak" else 5.0
		var h_gain = 35.0 if food_type == "raw_steak" else 20.0
		player_node.hunger = min(player_node.max_hunger, player_node.hunger + h_gain)
		if player_node.has_method("take_damage"):
			player_node.take_damage(dmg, false, "Пищевое отравление (сырое мясо)")
		if player_node.has_method("show_hud_warning"):
			player_node.show_hud_warning("🤢 Вы съели сырое мясо! (+%d сытости, -%d HP урона)", 3.5)

	queue_free()
	return true
