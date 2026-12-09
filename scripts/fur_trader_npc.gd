extends StaticBody3D
class_name FurTraderNPC

# ==============================================================================
# FUR TRADER NPC («Торговец мехом»)
# Arrives on Physical Day 2 near camp; leaves at night, returns every 3-4 cycles.
# Tiered Barter Steps:
# • Ступень 1: Кроличья лапка -> Выбор 1 из 3: Хороший топор, Хороший мешок, Старый фонарик
# • Ступень 2: Шкура волка -> 3 капкана на кролика или боеприпасы
# • Ступень 3: Шкура альфа-волка -> Сильный фонарик или Гигантский мешок
# • Ступень 4: Шкура медведя -> Сильный топор
# ==============================================================================

signal barter_completed(step: int, chosen_reward: String)

@export var current_step: int = 1
var is_present: bool = false
var _trader_label: Label3D = null

const STEP_REQUIREMENTS = {
	1: { "trophy": "rabbit_paw", "name": "Кроличья лапка", "rewards": ["good_axe", "good_sack", "old_flashlight"] },
	2: { "trophy": "wolf_pelt", "name": "Шкура волка", "rewards": ["rabbit_trap", "fuel_canister"] },
	3: { "trophy": "alpha_wolf_pelt", "name": "Шкура альфа-волка", "rewards": ["strong_flashlight", "giant_sack"] },
	4: { "trophy": "bear_pelt", "name": "Шкура медведя", "rewards": ["strong_axe"] }
}

func _ready() -> void:
	add_to_group("fur_trader")
	_build_visuals()
	_update_display()
	_connect_day_night()

func _connect_day_night() -> void:
	var tree = get_tree() if is_inside_tree() else null
	if tree:
		var dn = tree.get_first_node_in_group("day_night") as DayNightCycle
		if dn:
			if not dn.day_started.is_connected(_on_day_started):
				dn.day_started.connect(_on_day_started)
			if not dn.night_started.is_connected(_on_night_started):
				dn.night_started.connect(_on_night_started)
			_check_presence(dn.physical_cycle_count, dn.is_day)

func _on_day_started(_day_num: int) -> void:
	var dn = get_tree().get_first_node_in_group("day_night") as DayNightCycle if is_inside_tree() else null
	var cycle = dn.physical_cycle_count if dn else 1
	_check_presence(cycle, true)

func _on_night_started(_day_num: int) -> void:
	# Trader packs up and leaves into forest at night!
	set_presence(false)

func _check_presence(cycle: int, is_day: bool) -> void:
	# Appears on Physical Day 2, then every 3-4 cycles during daytime
	if is_day and (cycle == 2 or (cycle > 2 and (cycle - 2) % 3 == 0)):
		set_presence(true)
	else:
		set_presence(false)

func set_presence(present: bool) -> void:
	is_present = present
	visible = is_present
	var col = find_child("CollisionShape3D", true, false) as CollisionShape3D
	if col:
		col.disabled = not is_present
	if is_present:
		_notify_group("🏕️ Торговец мехом прибыл в лагерь! Подойдите для обмена.")

func _notify_group(msg: String) -> void:
	var tree = get_tree() if is_inside_tree() else null
	if tree:
		var p = tree.get_first_node_in_group("player")
		if p and p.has_method("show_hud_warning"):
			p.show_hud_warning(msg, 4.0)

func _build_visuals() -> void:
	if find_child("TraderModel", false, false):
		return

	var root = Node3D.new()
	root.name = "TraderModel"
	add_child(root)

	var coat_mat = StandardMaterial3D.new()
	coat_mat.albedo_color = Color(0.24, 0.35, 0.22) # Hunter green coat
	coat_mat.roughness = 0.85

	var body = MeshInstance3D.new()
	var cyl = CylinderMesh.new()
	cyl.top_radius = 0.30
	cyl.bottom_radius = 0.35
	cyl.height = 1.4
	body.mesh = cyl
	body.material_override = coat_mat
	body.position = Vector3(0, 0.7, 0)
	root.add_child(body)

	_trader_label = Label3D.new()
	_trader_label.name = "TraderLabel"
	_trader_label.position = Vector3(0, 1.9, 0)
	_trader_label.font_size = 22
	_trader_label.outline_size = 5
	_trader_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(_trader_label)

	var col = CollisionShape3D.new()
	var col_cyl = CylinderShape3D.new()
	col_cyl.radius = 0.4
	col_cyl.height = 1.5
	col.shape = col_cyl
	col.position = Vector3(0, 0.75, 0)
	add_child(col)

func _update_display() -> void:
	if not _trader_label:
		return
	var req = STEP_REQUIREMENTS.get(current_step, {})
	var trophy_name = req.get("name", "Трофей")
	_trader_label.text = "🏹 ТОРГОВЕЦ МЕХОМ [E]\nТребуется: %s (Ступень %d)" % [trophy_name, current_step]

func get_required_trophy() -> String:
	var req = STEP_REQUIREMENTS.get(current_step, {})
	return req.get("trophy", "")

func can_barter(player_node: Node) -> bool:
	if not is_present or not player_node:
		return false
	var trophy = get_required_trophy()
	if "sack_items" in player_node:
		return player_node.sack_items.has(trophy)
	return false

func barter(player_node: Node, chosen_reward_id: String = "") -> bool:
	if not can_barter(player_node):
		return false

	var trophy = get_required_trophy()
	var req = STEP_REQUIREMENTS.get(current_step, {})
	var available_rewards = req.get("rewards", [])

	# Remove trophy from player sack
	var idx = player_node.sack_items.rfind(trophy)
	player_node.sack_items.remove_at(idx)
	if idx < player_node.sack_item_states.size():
		player_node.sack_item_states.remove_at(idx)

	# Select reward: use chosen or first available
	var reward = chosen_reward_id
	if reward == "" or not (reward in available_rewards):
		reward = available_rewards[0]

	# Grant selected reward
	match reward:
		"good_axe":
			if player_node.has_method("grant_axe"):
				player_node.grant_axe("good_axe")
		"strong_axe":
			if player_node.has_method("grant_axe"):
				player_node.grant_axe("strong_axe")
		"good_sack":
			if player_node.has_method("upgrade_sack"):
				player_node.upgrade_sack("good_sack")
		"giant_sack":
			if player_node.has_method("upgrade_sack"):
				player_node.upgrade_sack("giant_sack")
		"old_flashlight":
			if player_node.has_method("grant_flashlight"):
				player_node.grant_flashlight("old_flashlight")
		"strong_flashlight":
			if player_node.has_method("grant_flashlight"):
				player_node.grant_flashlight("strong_flashlight")
		_:
			if player_node.has_method("add_to_bag"):
				player_node.add_to_bag(reward)

	emit_signal("barter_completed", current_step, reward)
	print("FurTrader: Barter completed step %d! Player chose: %s" % [current_step, reward])

	# Advance to next tier
	if current_step < 4:
		current_step += 1
	_update_display()
	return true
