extends Node3D
class_name KidItem

# ==============================================================================
# MISSING KID («Один из четырёх пропавших детей»)
# 4 Kids:
# • Dino Kid (Красный ключ, 5 волков с красными ошейниками, уровень костра 2-3)
# • Kraken Kid (Синий ключ, 4 альфа-волка с синими ошейниками, уровень костра 4-5)
# • Squid Kid (Жёлтый ключ, 2 медведя с жёлтыми ошейниками, уровень костра 5)
# • Koala Kid (Серый ключ, 6 медведей с серыми ошейниками, уровень костра 6)
#
# Process:
# 1. Cage unlocked with correct key
# 2. Pick up kid with [F] into sack
# 3. Physically carry and deliver to Campfire
# 4. Delivery updates poster & increments Dawn bonus!
# ==============================================================================

signal kid_rescued(kid_id: String)

@export var kid_id: String = "dino_kid" # "dino_kid", "kraken_kid", "squid_kid", "koala_kid"
@export var is_caged: bool = true
var is_rescued: bool = false
var is_collected: bool = false
var kid_name: String = "Ребёнок Dino"

var _collar_color: Color = Color(0.9, 0.2, 0.2)
var _key_required: String = "red_key"

func _ready() -> void:
	add_to_group("missing_kids")
	add_to_group("collectible_items")
	_calibrate()
	_build_visuals()

func _calibrate() -> void:
	match kid_id:
		"kraken_kid":
			kid_name = "Ребёнок Kraken"
			_collar_color = Color(0.2, 0.4, 0.9)
			_key_required = "blue_key"
		"squid_kid":
			kid_name = "Ребёнок Squid"
			_collar_color = Color(0.95, 0.85, 0.2)
			_key_required = "yellow_key"
		"koala_kid":
			kid_name = "Ребёнок Koala"
			_collar_color = Color(0.6, 0.6, 0.65)
			_key_required = "gray_key"
		_:
			kid_id = "dino_kid"
			kid_name = "Ребёнок Dino"
			_collar_color = Color(0.9, 0.2, 0.2)
			_key_required = "red_key"

	set_meta("item_id", kid_id)
	set_meta("item_name", kid_name)
	set_meta("kid_id", kid_id)

func _build_visuals() -> void:
	if find_child("KidModel", false, false):
		return

	var root = Node3D.new()
	root.name = "KidModel"
	add_child(root)

	var outfit_mat = StandardMaterial3D.new()
	outfit_mat.albedo_color = _collar_color

	var body = MeshInstance3D.new()
	var box = BoxMesh.new()
	box.size = Vector3(0.35, 0.60, 0.30)
	body.mesh = box
	body.material_override = outfit_mat
	body.position = Vector3(0, 0.30, 0)
	root.add_child(body)

	var col = CollisionShape3D.new()
	var box_col = BoxShape3D.new()
	box_col.size = box.size * 1.1
	col.shape = box_col
	col.position = body.position
	add_child(col)

func unlock_cage(key_id: String) -> bool:
	if not is_caged:
		return true
	if key_id != _key_required:
		print("KidItem: Wrong key! Required: %s, given: %s" % [_key_required, key_id])
		return false

	is_caged = false
	print("KidItem: Cage unlocked for %s!" % kid_name)
	return true

func _physics_process(_delta: float) -> void:
	if is_rescued or is_caged or is_collected:
		return

	# Check delivery to Campfire
	var camp = _find_campfire()
	if camp:
		var camp_pos = camp.global_position if camp.is_inside_tree() else camp.position
		var my_pos = global_position if is_inside_tree() else position
		camp_pos.y = my_pos.y
		if my_pos.distance_to(camp_pos) <= 6.0:
			deliver_to_campfire()

func _find_campfire() -> Node:
	if is_inside_tree() and get_tree():
		return get_tree().get_first_node_in_group("campfire")
	return null

func deliver_to_campfire() -> void:
	if is_rescued:
		return
	is_rescued = true
	add_to_group("rescued_kids")
	emit_signal("kid_rescued", kid_id)

	var tree = get_tree() if is_inside_tree() else null
	if tree:
		var p = tree.get_first_node_in_group("player")
		if p and p.has_method("show_hud_warning"):
			p.show_hud_warning("🎉 %s спасён и доставлен к костру! Бонус к рассвету +1." % kid_name, 5.0)

	print("KidItem: %s successfully delivered to campfire! Registered in rescued_kids." % kid_name)

func collect_by(player_node: Node) -> bool:
	if is_caged or is_rescued or is_collected:
		return false
	if not player_node:
		return false
	if player_node.has_method("add_to_bag"):
		if not player_node.add_to_bag(kid_id, kid_name, "res://scripts/kid_item.gd", {"kid_id": kid_id, "is_caged": false}):
			return false
	is_collected = true
	queue_free()
	return true
