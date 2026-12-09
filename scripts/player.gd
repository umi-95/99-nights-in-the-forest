extends CharacterBody3D

@export var walk_speed: float = 4.8
@export var sprint_speed: float = 7.8
@export var jump_velocity: float = 5.2
@export var mouse_sensitivity: float = 0.003

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity", 9.8)

# Survival / Health & Stamina
var max_health: float = 100.0
var health: float = 100.0
var max_stamina: float = 100.0
var stamina: float = 100.0
var stamina_drain_rate: float = 22.0
var stamina_regen_rate: float = 25.0
var is_sprinting: bool = false
var is_dead: bool = false
var last_damage_cause: String = ""

# Survival / Hunger System (Roblox 99 Nights in the Forest)
var max_hunger: float = 100.0
var hunger: float = 100.0
var hunger_drain_rate: float = 0.28   # Normal depletion over ~5-6 minutes
var hunger_sprint_rate: float = 0.72  # Depletes faster while sprinting

var _damage_overlay: ColorRect = null

# Damage screen vibration / camera shake & haptics
var _damage_trauma: float = 0.0
var _shake_timer: float = 0.0

# Step-up / low obstacle climbing without jumping (knee height: ~0.45m)
@export var max_step_height: float = 0.45

# Roblox Camera & Swipe Zoom (Standard 3rd person camera)
@export var min_zoom: float = 0.0
@export var max_zoom: float = 10.0
@export var default_zoom: float = 4.2
@export var zoom_step: float = 0.8

var target_zoom: float = 4.2
var current_zoom: float = 4.2
var is_first_person: bool = false

# Camera Node References
@onready var cam_pivot: Node3D = $CamPivot
@onready var spring_arm: SpringArm3D = $CamPivot/SpringArm3D
@onready var camera: Camera3D = $CamPivot/SpringArm3D/Camera3D

# Character Visuals & Animation
@onready var bacon_model: Node3D = $BaconCharacter
@onready var model_root: Node3D = $BaconCharacter/ModelRoot
@onready var left_arm: Node3D = $BaconCharacter/ModelRoot/LeftArmPivot
@onready var right_arm: Node3D = $BaconCharacter/ModelRoot/RightArmPivot
@onready var left_leg: Node3D = $BaconCharacter/ModelRoot/LeftLegPivot
@onready var right_leg: Node3D = $BaconCharacter/ModelRoot/RightLegPivot

var _walk_cycle: float = 0.0
var _is_rmb_dragging: bool = false
var _mouse_captured: bool = true

# ==============================================================================
# INVENTORY & EQUIPPED TOOLS («99 Nights in the Forest» Item System)
# In Lobby: Inventory is locked/empty (no items given).
# In Forest Match: Starting items granted («Старый мешок» & «Старый топор»).
# Slot 0: Hands Empty / Deselected
# Slot 1: [1] «Старый мешок» (Holds max 5 logs/saplings, eject with [F])
# Slot 2: [2] «Старый топор» (Chops trees)
# Slot 3: [3] «Саженец» (Planting sapling)
# ==============================================================================
var inventory_unlocked: bool = false # False in lobby, True in forest game!
var active_hotbar_slot: int = 0      # 0 = Empty hands, 1 = Bag, 2 = Axe, 3 = Sapling
var sack_tier: String = "old_sack"   # "old_sack" (5), "good_sack" (15), "giant_sack" (25)
var axe_tier: String = "old_axe"     # "old_axe", "good_axe", "strong_axe"
var sack_items: Array[String] = []   # Stores items in bag (LIFO: last in, first out on [F])
var sack_item_states: Array[Dictionary] = [] # Preserves item states: raw/cooked, wet/dry, key_color, kid_id
var sack_item_scenes: Dictionary = {} # Optional scene paths for custom dropped items
const MAX_SACK_CAPACITY: int = 5
var sack_logs: int = 0               # Synced with log count for backwards compatibility
var has_sapling: bool = false
var has_flashlight: bool = false
var flashlight_tier: String = "old_flashlight" # "old_flashlight", "strong_flashlight"
var flashlight_battery: float = 60.0
var flashlight_max_battery: float = 60.0
var flashlight_node: SpotLight3D = null

# Item Dragging / Moving System (Hold LMB on logs/items to drag)
var _is_dragging_item: bool = false
var _dragged_item: Node3D = null
var _dragged_item_data: Dictionary = {}
var _drag_distance: float = 3.2

# Visual tool nodes in Right Hand (No backpack on torso back!)
var _visual_axe: Node3D = null
var _visual_bag: Node3D = null
var _visual_sapling: Node3D = null
var _held_tool_root: Node3D = null

# First-Person Viewmodel nodes
var _fp_viewmodel: Node3D = null
var _fp_axe: Node3D = null
var _fp_bag: Node3D = null
var _fp_axe_orig_rot: Vector3 = Vector3.ZERO

# Raycasting / Aim detection
var _aim_target: Node = null
var _aim_collision_point: Vector3 = Vector3.ZERO
var _interaction_distance: float = 5.5
var _is_chopping_anim: bool = false
var _chop_anim_timer: float = 0.0
@export var chop_cooldown_duration: float = 0.8
var _chop_cooldown_timer: float = 0.0

# Procedural Audio for Chopping and Pickup
var _tool_sfx: AudioStreamPlayer3D = null

var remote_keys: Dictionary = {}

func _key_down(key: Key) -> bool:
	if has_meta("remote_control"):
		return remote_keys.get(key, false)
	return Input.is_key_pressed(key)

func _ready() -> void:
	add_to_group("player")
	scale = Vector3(0.8, 0.8, 0.8)
	floor_snap_length = 0.35
	floor_max_angle = deg_to_rad(50.0)
	target_zoom = default_zoom
	current_zoom = default_zoom
	capture_mouse()
	_setup_damage_overlay()
	_setup_hand_tools()
	_setup_fp_viewmodel()
	_setup_flashlight()
	_setup_audio()
	
	call_deferred("_check_initial_scene_mode")
	_update_equipped_tool_visibility()

func _check_initial_scene_mode() -> void:
	var current_scene_name = get_tree().current_scene.name if (get_tree() and get_tree().current_scene) else ""
	var is_forest = false
	if current_scene_name == "ForestMap" or get_parent().name == "ForestMap" or (get_tree().current_scene and get_tree().current_scene.find_child("Campfire", true, false) != null):
		is_forest = true
	elif get_tree().root.find_child("Campfire", true, false) != null:
		is_forest = true
		
	if is_forest:
		grant_starting_match_gear()
		var scene_root = get_tree().current_scene if (get_tree() and get_tree().current_scene) else get_parent()
		if scene_root:
			if not scene_root.find_child("BerryBush", true, false) and not get_tree().get_first_node_in_group("berry_bushes"):
				var bb_script = preload("res://scripts/berry_bush.gd")
				var bb = bb_script.new()
				bb.name = "BerryBush"
				bb.position = Vector3(4.2, 0.0, 4.2)
				scene_root.add_child(bb)
			if not scene_root.find_child("FlashlightPickup", true, false) and not get_tree().get_first_node_in_group("flashlight_pickups"):
				var fl_script = preload("res://scripts/flashlight_pickup.gd")
				var fl = fl_script.new()
				fl.name = "FlashlightPickup"
				fl.position = Vector3(-3.8, 1.12, 0.55)
				scene_root.add_child(fl)
	else:
		clear_inventory_on_lobby_return()
	_update_equipped_tool_visibility()

func _setup_audio() -> void:
	_tool_sfx = AudioStreamPlayer3D.new()
	_tool_sfx.name = "ToolSFX"
	_tool_sfx.max_distance = 18.0
	_tool_sfx.bus = "Master"
	add_child(_tool_sfx)

func _play_sound(type: String) -> void:
	if not _tool_sfx:
		return
	var sample_rate = 22050
	var duration = 0.18
	var freq = 280.0
	if type == "chop":
		duration = 0.22
		freq = 160.0
	elif type == "pickup":
		duration = 0.25
		freq = 520.0
	elif type == "tree_fell":
		duration = 0.55
		freq = 95.0
	elif type == "warning":
		duration = 0.22
		freq = 210.0
	elif type == "hurt":
		duration = 0.24
		freq = 110.0

	var total_samples = int(sample_rate * duration)
	var byte_data = PackedByteArray()
	byte_data.resize(total_samples * 2)

	for i in range(total_samples):
		var t = float(i) / float(sample_rate)
		var env = 1.0 - (float(i) / float(total_samples))
		var wave = 0.0
		if type == "chop":
			var pitch = freq * (1.0 - t * 2.0)
			wave = sin(TAU * pitch * t) * 0.7 + (randf() * 2.0 - 1.0) * 0.5 * env
		elif type == "pickup":
			wave = sin(TAU * freq * t) * 0.5 + sin(TAU * freq * 1.5 * t) * 0.4
		elif type == "tree_fell":
			wave = (randf() * 2.0 - 1.0) * env * 0.8 + sin(TAU * freq * t) * 0.4
		elif type == "warning":
			wave = sin(TAU * freq * t) * 0.6 + sin(TAU * (freq * 0.8) * t) * 0.4
		elif type == "hurt":
			var pitch = freq * (1.0 - t * 2.2)
			wave = sin(TAU * pitch * t) * 0.75 + (randf() * 2.0 - 1.0) * 0.45 * env
		var val = clamp(int(wave * env * 24000.0), -32767, 32767)
		byte_data.encode_s16(i * 2, val)

	var stream = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.stereo = false
	stream.data = byte_data

	_tool_sfx.stream = stream
	_tool_sfx.play()

func _setup_damage_overlay() -> void:
	var hud_root = find_child("Root", true, false)
	if hud_root:
		_damage_overlay = ColorRect.new()
		_damage_overlay.name = "DamageVignette"
		_damage_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
		_damage_overlay.color = Color(0.8, 0.05, 0.05, 0.0)
		_damage_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hud_root.add_child(_damage_overlay)

func _setup_hand_tools() -> void:
	if not right_arm:
		right_arm = find_child("RightArmPivot", true, false)
	if not left_arm:
		left_arm = find_child("LeftArmPivot", true, false)
	if not right_leg:
		right_leg = find_child("RightLegPivot", true, false)
	if not left_leg:
		left_leg = find_child("LeftLegPivot", true, false)
	if not model_root:
		model_root = find_child("ModelRoot", true, false)
	if not bacon_model:
		bacon_model = find_child("BaconCharacter", true, false)

	var rh = find_child("RightHand", true, false)
	if not rh:
		rh = right_arm
	if not rh:
		return

	_held_tool_root = rh.find_child("HandTools", true, false)
	if not _held_tool_root:
		_held_tool_root = Node3D.new()
		_held_tool_root.name = "HandTools"
		rh.add_child(_held_tool_root)

	_visual_axe = _held_tool_root.find_child("EquippedAxe", true, false) as Node3D
	if not _visual_axe:
		var AxeClass = load("res://scripts/item_visual_axe.gd")
		if AxeClass:
			_visual_axe = AxeClass.new()
			_visual_axe.name = "EquippedAxe"
			_visual_axe.position = Vector3(0.04, -0.06, 0.14)
			_visual_axe.rotation_degrees = Vector3(90.0, 180.0, 0.0)
			_visual_axe.visible = false
			_held_tool_root.add_child(_visual_axe)
	else:
		_visual_axe.position = Vector3(0.04, -0.06, 0.14)
		_visual_axe.rotation_degrees = Vector3(90.0, 180.0, 0.0)

	_visual_bag = _held_tool_root.find_child("HeldBag", true, false) as Node3D
	if not _visual_bag:
		var BagClass = load("res://scripts/item_visual_bag.gd")
		if BagClass:
			_visual_bag = BagClass.new()
			_visual_bag.name = "HeldBag"
			_visual_bag.position = Vector3(0.0, -0.05, 0.22)
			_visual_bag.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
			_visual_bag.visible = false
			_held_tool_root.add_child(_visual_bag)
	else:
		_visual_bag.position = Vector3(0.0, -0.05, 0.22)
		_visual_bag.rotation_degrees = Vector3(-90.0, 0.0, 0.0)

	_visual_sapling = _held_tool_root.find_child("HeldSapling", true, false) as Node3D
	if not _visual_sapling:
		var SaplingClass = load("res://scripts/sapling_item.gd")
		if SaplingClass:
			_visual_sapling = SaplingClass.new()
			_visual_sapling.name = "HeldSapling"
			_visual_sapling.position = Vector3(0.0, -0.10, -0.15)
			_visual_sapling.rotation_degrees = Vector3(90.0, 0.0, 0.0)
			_visual_sapling.scale = Vector3(0.65, 0.65, 0.65)
			_visual_sapling.visible = false
			_held_tool_root.add_child(_visual_sapling)
	else:
		_visual_sapling.position = Vector3(0.0, -0.10, -0.15)
		_visual_sapling.rotation_degrees = Vector3(90.0, 0.0, 0.0)

func _setup_fp_viewmodel() -> void:
	if not camera:
		return
	_fp_viewmodel = camera.find_child("FP_ViewModel", true, false) as Node3D
	if not _fp_viewmodel:
		_fp_viewmodel = Node3D.new()
		_fp_viewmodel.name = "FP_ViewModel"
		_fp_viewmodel.visible = false
		camera.add_child(_fp_viewmodel)

	_fp_axe = _fp_viewmodel.find_child("FP_Axe", true, false) as Node3D
	if not _fp_axe:
		var AxeClass = load("res://scripts/item_visual_axe.gd")
		if AxeClass:
			_fp_axe = AxeClass.new()
			_fp_axe.name = "FP_Axe"
			_fp_axe.position = Vector3(0.30, -0.22, -0.42)
			_fp_axe.rotation_degrees = Vector3(10.0, -95.0, 5.0)
			_fp_axe.scale = Vector3(0.85, 0.85, 0.85)
			_fp_viewmodel.add_child(_fp_axe)

	if _fp_axe:
		_fp_axe_orig_rot = _fp_axe.rotation_degrees

	_fp_bag = _fp_viewmodel.find_child("FP_Bag", true, false) as Node3D
	if not _fp_bag:
		var BagClass = load("res://scripts/item_visual_bag.gd")
		if BagClass:
			_fp_bag = BagClass.new()
			_fp_bag.name = "FP_Bag"
			_fp_bag.position = Vector3(0.25, -0.25, -0.42)
			_fp_bag.rotation_degrees = Vector3(10.0, -15.0, 15.0)
			_fp_bag.scale = Vector3(0.75, 0.75, 0.75)
			_fp_viewmodel.add_child(_fp_bag)

func _update_equipped_tool_visibility() -> void:
	# Third person hand tools (NO backpack on back!)
	if _visual_bag:
		_visual_bag.visible = (inventory_unlocked and active_hotbar_slot == 1)
	if _visual_axe:
		_visual_axe.visible = (inventory_unlocked and active_hotbar_slot == 2)
	if _visual_sapling:
		_visual_sapling.visible = (active_hotbar_slot == 3)

	# First person viewmodel
	if _fp_viewmodel:
		_fp_viewmodel.visible = is_first_person and inventory_unlocked and (active_hotbar_slot > 0)
		if _fp_bag:
			_fp_bag.visible = (active_hotbar_slot == 1)
		if _fp_axe:
			_fp_axe.visible = (active_hotbar_slot == 2)

# ==============================================================================
# MATCH CYCLE & INVENTORY METHODS
# ==============================================================================
func grant_starting_match_gear() -> void:
	inventory_unlocked = true
	is_dead = false
	health = max_health
	hunger = max_hunger
	stamina = max_stamina
	last_damage_cause = ""
	active_hotbar_slot = 0 # Starts with empty hands until slot [1] or [2] selected
	sack_tier = "old_sack"
	sack_items.clear()
	sack_item_states.clear()
	sack_item_scenes.clear()
	sack_logs = 0
	has_sapling = false
	if _visual_bag and _visual_bag.has_method("set_sack_tier"):
		_visual_bag.set_sack_tier("old_sack")
	capture_mouse()
	if camera:
		camera.current = true
	_update_equipped_tool_visibility()
	show_hud_warning("Возьми топор [2] и сруби дерево [ЛКМ]", 5.0)
	print("Match started: Player granted «Старый мешок» and «Старый топор»! Hands empty (slot 0).")

func clear_inventory_on_lobby_return() -> void:
	inventory_unlocked = false
	is_dead = false
	health = max_health
	hunger = max_hunger
	stamina = max_stamina
	last_damage_cause = ""
	active_hotbar_slot = 0
	sack_tier = "old_sack"
	sack_items.clear()
	sack_item_states.clear()
	sack_item_scenes.clear()
	sack_logs = 0
	has_sapling = false
	_is_dragging_item = false
	_dragged_item = null
	_dragged_item_data.clear()
	_update_equipped_tool_visibility()
	print("Returned to lobby: Player inventory cleared.")

func toggle_hotbar_slot(slot: int) -> void:
	if not inventory_unlocked:
		return
	if active_hotbar_slot == slot:
		# If already holding this tool, clicking/pressing again deselects it!
		select_hotbar_slot(0)
	else:
		select_hotbar_slot(slot)

func select_hotbar_slot(slot: int) -> void:
	if not inventory_unlocked and slot != 0:
		return
	if not _visual_bag or not _visual_axe:
		_setup_hand_tools()
	active_hotbar_slot = slot
	_update_equipped_tool_visibility()

func get_log_count() -> int:
	return sack_items.count("log")

func get_sapling_count() -> int:
	return sack_items.count("sapling")

func get_total_bag_items() -> int:
	return sack_items.size()

func get_sack_max_capacity() -> int:
	var gb = load("res://scripts/game_balance.gd")
	if gb and "SACK_CAPACITIES" in gb:
		return gb.SACK_CAPACITIES.get(sack_tier, 5)
	return 5

func upgrade_sack(new_tier: String) -> bool:
	sack_tier = new_tier
	if _visual_bag and _visual_bag.has_method("set_sack_tier"):
		_visual_bag.set_sack_tier(new_tier)
	var cap = get_sack_max_capacity()
	var tier_name = "Старый мешок"
	if new_tier == "good_sack":
		tier_name = "Хороший мешок"
	elif new_tier == "giant_sack":
		tier_name = "Гигантский мешок"
	show_hud_warning("🎒 Мешок улучшен: %s! Вместимость: %d предметов." % [tier_name, cap], 3.5)
	_play_sound("pickup")
	print("Player: Upgraded sack to %s (capacity %d). Current items preserved: %d" % [new_tier, cap, sack_items.size()])
	return true

func grant_axe(tier: String) -> void:
	axe_tier = tier
	if _visual_axe and _visual_axe.has_method("set_axe_tier"):
		_visual_axe.set_axe_tier(tier)
	if _fp_axe and _fp_axe.has_method("set_axe_tier"):
		_fp_axe.set_axe_tier(tier)
	var axe_name = "Старый топор"
	if tier == "good_axe":
		axe_name = "Хороший топор"
	elif tier == "strong_axe":
		axe_name = "Сильный топор"
	show_hud_warning("🪓 Получен %s!" % axe_name, 3.5)
	_play_sound("pickup")
	print("Player granted axe: %s" % tier)

func add_to_bag(item_id: String, item_name: String = "", scene_path: String = "", state_data: Dictionary = {}) -> bool:
	if not inventory_unlocked:
		return false
	var max_cap = get_sack_max_capacity()
	if sack_items.size() >= max_cap:
		show_hud_warning("⚠️ Мешок полон (%d/%d предметов)!" % [sack_items.size(), max_cap])
		_play_sound("warning")
		return false

	var normalized_id = "item"
	if item_id == "wood_log" or item_id == "log":
		normalized_id = "log"
	elif item_id == "tree_sapling" or item_id == "sapling":
		normalized_id = "sapling"
	elif item_id == "berries" or item_id == "berry":
		normalized_id = "berries"
	elif item_id == "coal":
		normalized_id = "coal"
	elif item_id == "fuel_canister":
		normalized_id = "fuel_canister"
	elif item_id == "oil_barrel":
		normalized_id = "oil_barrel"
	elif item_id.begins_with("raw_") or item_id.begins_with("cooked_") or item_id == "meat":
		normalized_id = item_id
	else:
		normalized_id = item_id

	if scene_path != "":
		sack_item_scenes[normalized_id] = scene_path

	sack_items.append(normalized_id)
	var entry := state_data.duplicate(true)
	if scene_path != "":
		entry["scene_path"] = scene_path
		entry["display_name"] = item_name
	sack_item_states.append(entry)
	sack_logs = get_log_count()
	has_sapling = (get_sapling_count() > 0)
	_play_sound("pickup")
	
	var display_name = item_name if item_name != "" else normalized_id
	print("Collected %s into sack! Total in sack: %d/%d (logs: %d, saplings: %d)" % [display_name, sack_items.size(), max_cap, get_log_count(), get_sapling_count()])
	return true

func add_log_to_bag() -> bool:
	return add_to_bag("log", "Бревно")

func add_sapling_to_bag() -> bool:
	return add_to_bag("sapling", "Саженец")

func add_berries_to_bag() -> bool:
	return add_to_bag("berries", "Ягоды")

func pick_up_sapling() -> void:
	add_sapling_to_bag()

func remove_log_from_bag() -> bool:
	var idx = sack_items.rfind("log")
	if idx >= 0:
		sack_items.remove_at(idx)
		if idx < sack_item_states.size():
			sack_item_states.remove_at(idx)
		sack_logs = get_log_count()
		return true
	return false

func remove_sapling_from_bag() -> bool:
	var idx = sack_items.rfind("sapling")
	if idx >= 0:
		sack_items.remove_at(idx)
		if idx < sack_item_states.size():
			sack_item_states.remove_at(idx)
		has_sapling = (get_sapling_count() > 0)
		return true
	return false

# ==============================================================================
# ВЫТАСКИВАНИЕ ИЗ МЕШКА [F]: Выбрасывает наружу последний взятый предмет (LIFO)
# ==============================================================================
func drop_active_item() -> void:
	if sack_items.size() > 0:
		eject_last_item_from_bag()
	else:
		show_hud_warning("Инвентарь пуст")

func eat_food(amount: float = 100.0) -> void:
	hunger = min(max_hunger, hunger + amount)
	health = min(max_health, health + 10.0)
	show_hud_warning("🍇 Съедено! Сытость восстановлена (%d/%d)" % [int(hunger), int(max_hunger)])

func eject_last_item_from_bag() -> Node3D:
	if not inventory_unlocked:
		return null
	if sack_items.is_empty():
		show_hud_warning("🎒 Мешок пуст! Нечего вытаскивать.")
		_play_sound("warning")
		return null

	var item_type = sack_items.back()
	var item_state = sack_item_states.back() if sack_item_states.size() > 0 else {}

	var fwd = -global_transform.basis.z.normalized() if is_inside_tree() else -transform.basis.z.normalized()
	var spawn_pos = (global_position if is_inside_tree() else position) + fwd * 1.8 + Vector3(0, 0.45, 0)

	if is_inside_tree() and get_world_3d():
		var space_state = get_world_3d().direct_space_state
		var down_query = PhysicsRayQueryParameters3D.create(spawn_pos + Vector3(0, 1.5, 0), spawn_pos - Vector3(0, 4.0, 0))
		down_query.exclude = [self.get_rid()]
		var hit = space_state.intersect_ray(down_query)
		if hit and hit.has("position"):
			spawn_pos.y = hit.position.y + 0.16

	var parent_container = get_tree().current_scene if has_meta("remote_control") else get_parent()
	var spawned_node: Node3D = null

	if item_type == "log":
		var LogScript = preload("res://scripts/log_item.gd")
		var log_inst = LogScript.new()
		log_inst.name = "DroppedLog_%d" % randi()
		log_inst.position = spawn_pos
		log_inst.rotation.y = rotation.y + deg_to_rad(90.0)
		parent_container.add_child(log_inst)
		spawned_node = log_inst
		if log_inst is RigidBody3D:
			log_inst.freeze = false
			log_inst.sleeping = false
			log_inst.apply_central_impulse(fwd * 2.2 + Vector3(0, 1.2, 0))
		_play_sound("pickup")
		print("Ejected Log from sack to: ", spawn_pos)
	elif item_type == "sapling":
		var SaplingScript = preload("res://scripts/sapling_item.gd")
		var sapling_inst = SaplingScript.new()
		sapling_inst.name = "DroppedSapling_%d" % randi()
		sapling_inst.position = spawn_pos
		sapling_inst.rotation.y = rotation.y
		parent_container.add_child(sapling_inst)
		spawned_node = sapling_inst
		if sapling_inst is RigidBody3D:
			sapling_inst.freeze = false
			sapling_inst.sleeping = false
			sapling_inst.apply_central_impulse(fwd * 2.2 + Vector3(0, 1.2, 0))
		_play_sound("pickup")
		print("Ejected Sapling from sack to: ", spawn_pos)
	elif item_type == "berries":
		var BerryScript = preload("res://scripts/berry_item.gd")
		var berry_inst = BerryScript.new()
		berry_inst.name = "DroppedBerries_%d" % randi()
		berry_inst.position = spawn_pos
		berry_inst.rotation.y = rotation.y
		parent_container.add_child(berry_inst)
		spawned_node = berry_inst
		if berry_inst is RigidBody3D:
			berry_inst.freeze = false
			berry_inst.sleeping = false
			berry_inst.apply_central_impulse(fwd * 2.0 + Vector3(0, 1.0, 0))
		_play_sound("pickup")
		print("Ejected Berries from sack to: ", spawn_pos)
	elif item_type == "coal":
		var CoalScript = preload("res://scripts/coal_item.gd")
		var coal_inst = CoalScript.new()
		coal_inst.name = "DroppedCoal_%d" % randi()
		coal_inst.position = spawn_pos
		parent_container.add_child(coal_inst)
		spawned_node = coal_inst
		if coal_inst is RigidBody3D:
			coal_inst.freeze = false
			coal_inst.apply_central_impulse(fwd * 2.0 + Vector3(0, 1.0, 0))
		_play_sound("pickup")
	elif item_type == "fuel_canister":
		var CanisterScript = preload("res://scripts/fuel_canister_item.gd")
		var can_inst = CanisterScript.new()
		can_inst.name = "DroppedCanister_%d" % randi()
		can_inst.position = spawn_pos
		parent_container.add_child(can_inst)
		spawned_node = can_inst
		if can_inst is RigidBody3D:
			can_inst.freeze = false
			can_inst.apply_central_impulse(fwd * 2.0 + Vector3(0, 1.0, 0))
		_play_sound("pickup")
	elif item_type == "oil_barrel":
		var BarrelScript = preload("res://scripts/oil_barrel_item.gd")
		var bar_inst = BarrelScript.new()
		bar_inst.name = "DroppedBarrel_%d" % randi()
		bar_inst.position = spawn_pos
		parent_container.add_child(bar_inst)
		spawned_node = bar_inst
		if bar_inst is RigidBody3D:
			bar_inst.freeze = false
			bar_inst.apply_central_impulse(fwd * 2.0 + Vector3(0, 1.0, 0))
		_play_sound("pickup")
	elif item_type.begins_with("raw_") or item_type.begins_with("cooked_") or item_type == "meat":
		var MeatScript = preload("res://scripts/meat_item.gd")
		var meat_inst = MeatScript.new()
		meat_inst.name = "DroppedMeat_%d" % randi()
		meat_inst.food_type = item_type
		meat_inst.position = spawn_pos
		parent_container.add_child(meat_inst)
		spawned_node = meat_inst
		if item_state and item_state.size() > 0:
			meat_inst.restore_state(item_state)
		if meat_inst is RigidBody3D:
			meat_inst.freeze = false
			meat_inst.apply_central_impulse(fwd * 2.0 + Vector3(0, 1.0, 0))
		_play_sound("pickup")
	else:
		var path: String = item_state.get("scene_path", sack_item_scenes.get(item_type, ""))
		if path != "" and ResourceLoader.exists(path):
			var res = load(path)
			if res is PackedScene:
				spawned_node = res.instantiate()
			elif res is GDScript:
				spawned_node = res.new()
			if spawned_node:
				if spawned_node is ScrapItem:
					spawned_node.scrap_type = item_type
				elif spawned_node is TrophyItem:
					spawned_node.trophy_type = item_type
				elif spawned_node is KidItem:
					spawned_node.kid_id = item_type
					spawned_node.is_caged = item_state.get("is_caged", false)
				elif spawned_node is StaticBody3D and not spawned_node.get_script():
					spawned_node.set_script(preload("res://scripts/collectible_item.gd"))
				if spawned_node is CollectibleItem:
					spawned_node.item_id = item_type
					spawned_node.item_name = item_state.get("display_name", item_type)
				spawned_node.name = "DroppedItem_%d" % randi()
				spawned_node.position = spawn_pos
				parent_container.add_child(spawned_node)
				if item_state and spawned_node.has_method("restore_state"):
					spawned_node.restore_state(item_state)
				if spawned_node is RigidBody3D:
					spawned_node.freeze = false
					spawned_node.sleeping = false
					spawned_node.apply_central_impulse(fwd * 2.0 + Vector3(0, 1.0, 0))
				_play_sound("pickup")

	# Restore state attributes on node if generic
	if spawned_node and item_state.size() > 0:
		if item_state.has("is_wet") and "is_wet" in spawned_node:
			spawned_node.is_wet = item_state["is_wet"]
		if item_state.has("key_color") and "key_color" in spawned_node:
			spawned_node.key_color = item_state["key_color"]
		if item_state.has("kid_id") and "kid_id" in spawned_node:
			spawned_node.kid_id = item_state["kid_id"]

	if spawned_node:
		sack_items.pop_back()
		if not sack_item_states.is_empty():
			sack_item_states.pop_back()
		sack_logs = get_log_count()
		has_sapling = get_sapling_count() > 0
	else:
		show_hud_warning("Не удалось выложить предмет.")
	return spawned_node

# ==============================================================================
# FLASHLIGHT SYSTEM (SpotLight3D «Flashlight» for blinding The Deer)
# ==============================================================================
func _setup_flashlight() -> void:
	if find_child("Flashlight", true, false):
		flashlight_node = find_child("Flashlight", true, false) as SpotLight3D
		return
	var fl = SpotLight3D.new()
	fl.name = "Flashlight"
	fl.spot_range = 18.0
	fl.spot_angle = 35.0
	fl.light_energy = 2.2
	fl.light_color = Color(1.0, 0.96, 0.85)
	fl.shadow_enabled = true
	fl.visible = false
	if camera:
		camera.add_child(fl)
	else:
		add_child(fl)
	flashlight_node = fl

func grant_flashlight(tier: String = "old_flashlight") -> void:
	has_flashlight = true
	flashlight_tier = tier
	if not flashlight_node:
		_setup_flashlight()

	if flashlight_tier == "strong_flashlight":
		flashlight_max_battery = 120.0
		flashlight_battery = 120.0
		flashlight_node.spot_range = 28.0
		flashlight_node.spot_angle = 42.0
		flashlight_node.light_energy = 3.6
		show_hud_warning("🔦 Сильный фонарик получен! [T] — Вкл/Выкл.", 4.0)
	else:
		flashlight_max_battery = 60.0
		flashlight_battery = 60.0
		flashlight_node.spot_range = 18.0
		flashlight_node.spot_angle = 35.0
		flashlight_node.light_energy = 2.2
		show_hud_warning("🔦 Старый фонарик подобран! [T] — Вкл/Выкл.", 4.0)

	flashlight_node.visible = true
	_play_sound("pickup")
	print("Player granted %s!" % flashlight_tier)

func toggle_flashlight() -> void:
	if not has_flashlight:
		show_hud_warning("🔦 У вас нет фонарика! Найдите его возле верстака.", 2.5)
		_play_sound("warning")
		return
	if not flashlight_node:
		_setup_flashlight()
	if not flashlight_node.visible and flashlight_battery <= 0.0:
		show_hud_warning("🔋 Батарея разряжена! Зарядите у горящего костра.", 2.5)
		_play_sound("warning")
		return
	flashlight_node.visible = not flashlight_node.visible
	var pct = int((flashlight_battery / max(1.0, flashlight_max_battery)) * 100.0)
	var state_str = "ВКЛЮЧЁН (%d%%)" % pct if flashlight_node.visible else "ВЫКЛЮЧЕН"
	show_hud_warning("🔦 Фонарик: %s" % state_str, 2.0)
	_play_sound("pickup")

# ==============================================================================
# ПЕРЕДВИЖЕНИЕ ПРЕДМЕТОВ (HOLD LMB DRAG PHYSICS)
# ==============================================================================
func _is_draggable_item(node: Node) -> bool:
	if not node or not is_instance_valid(node):
		return false
	if node is LogItem or node.is_in_group("logs"):
		return true
	if node is SaplingItem or node.is_in_group("saplings"):
		if "is_planted" in node and node.is_planted:
			return false # Нельзя двигать уже посаженные деревья!
		return true
	if node.is_in_group("draggable") or node.is_in_group("fuel_items") or node.is_in_group("meat_items") or node.is_in_group("scrap_items"):
		return true
	if "name" in node:
		var n = str(node.name)
		if n.begins_with("Log") or n.begins_with("DroppedLog"):
			return true
		if (n.begins_with("Sapling") or n.begins_with("DroppedSapling")) and not ("Planted" in n):
			return true
		if n.begins_with("Dropped"):
			return true
	return false

func _start_dragging_item(item: Node) -> void:
	var n3d = item as Node3D
	if not n3d and item.get_parent() is Node3D:
		n3d = item.get_parent() as Node3D
	if not n3d:
		return

	if _is_dragging_item and _dragged_item:
		_stop_dragging_item()

	_is_dragging_item = true
	_dragged_item = n3d

	# Cancel any running fall animation on this item if picked up mid-air
	if _dragged_item.has_meta("fall_tween"):
		var old_tw = _dragged_item.get_meta("fall_tween") as Tween
		if old_tw and old_tw.is_valid():
			old_tw.kill()
		_dragged_item.remove_meta("fall_tween")

	if _dragged_item is RigidBody3D:
		_dragged_item.freeze = true
		_dragged_item.linear_velocity = Vector3.ZERO
		_dragged_item.angular_velocity = Vector3.ZERO

	# Disable collision while picked up / held so player can move freely without collision
	_disable_dragged_item_collision(_dragged_item)

	if camera:
		_drag_distance = clamp(camera.global_position.distance_to(_dragged_item.global_position), 2.2, 5.5)
	else:
		_drag_distance = 3.2

	_play_sound("pickup")
	print("Started dragging item (collision disabled): ", _dragged_item.name)

func _disable_dragged_item_collision(node: Node3D) -> void:
	if not node or not is_instance_valid(node):
		return

	var should_save = not node.has_meta("_saved_collision_data")
	var saved_data := {
		"shapes": []
	}

	if node is CollisionObject3D:
		if should_save:
			saved_data["layer"] = node.collision_layer
			saved_data["mask"] = node.collision_mask
		node.collision_layer = 0
		node.collision_mask = 0
		add_collision_exception_with(node)
		node.add_collision_exception_with(self)

	var stack: Array[Node] = [node]
	while not stack.is_empty():
		var curr = stack.pop_back()
		if curr is CollisionShape3D or curr is CollisionPolygon3D:
			if should_save:
				saved_data["shapes"].append({
					"node": curr,
					"disabled": curr.disabled
				})
			curr.set_deferred("disabled", true)
		elif curr != node and curr is CollisionObject3D:
			if should_save:
				if not saved_data.has("child_bodies"):
					saved_data["child_bodies"] = []
				saved_data["child_bodies"].append({
					"node": curr,
					"layer": curr.collision_layer,
					"mask": curr.collision_mask
				})
			curr.collision_layer = 0
			curr.collision_mask = 0
			add_collision_exception_with(curr)
			curr.add_collision_exception_with(self)
		for child in curr.get_children():
			stack.append(child)

	if should_save:
		node.set_meta("_saved_collision_data", saved_data)

func _restore_dragged_item_collision(item: Node3D) -> void:
	if not item or not is_instance_valid(item):
		return

	if item.has_meta("_saved_collision_data"):
		var saved_data = item.get_meta("_saved_collision_data")
		item.remove_meta("_saved_collision_data")
		if item is CollisionObject3D:
			item.collision_layer = saved_data.get("layer", 1)
			item.collision_mask = saved_data.get("mask", 1)
		for cb in saved_data.get("child_bodies", []):
			var cb_node = cb.get("node")
			if cb_node and is_instance_valid(cb_node):
				cb_node.collision_layer = cb.get("layer", 1)
				cb_node.collision_mask = cb.get("mask", 1)
		for s_info in saved_data.get("shapes", []):
			var shp = s_info.get("node")
			if shp and is_instance_valid(shp):
				shp.set_deferred("disabled", s_info.get("disabled", false))
	else:
		if item is CollisionObject3D:
			item.collision_layer = 1
			item.collision_mask = 1
		for child in item.get_children():
			if child is CollisionShape3D or child is CollisionPolygon3D:
				child.set_deferred("disabled", false)

	# Keep mutual collision exception with player briefly to prevent pushing player
	if is_inside_tree():
		var timer = get_tree().create_timer(0.35)
		timer.timeout.connect(func():
			if is_instance_valid(item) and item is CollisionObject3D:
				remove_collision_exception_with(item)
				item.remove_collision_exception_with(self)
		)

func _stop_dragging_item() -> void:
	if not _is_dragging_item or not _dragged_item:
		_is_dragging_item = false
		_dragged_item = null
		return

	var item = _dragged_item
	_is_dragging_item = false
	_dragged_item = null
	_dragged_item_data.clear()

	if not is_instance_valid(item):
		return

	var is_log = (item is LogItem or item.is_in_group("logs") or "Log" in item.name)

	# If dropping a log near Campfire, feed it directly!
	if is_log:
		var campfire = get_tree().get_first_node_in_group("campfire")
		if not campfire and get_parent():
			campfire = get_parent().get_node_or_null("Campfire")
		if campfire and campfire.has_method("add_log"):
			var camp_pos = campfire.global_position if campfire.is_inside_tree() else campfire.position
			var log_pos = item.global_position if item.is_inside_tree() else item.position
			var d_camp = Vector2(camp_pos.x - log_pos.x, camp_pos.z - log_pos.z).length()
			if d_camp <= 2.2:
				if item.has_meta("_saved_collision_data"):
					item.remove_meta("_saved_collision_data")
				item.queue_free()
				campfire.add_log(1)
				_play_sound("pickup")
				show_hud_warning("🔥 Бревно добавлено в костёр!")
				return

		# If dropping a log near Shredder hopper, shred it directly!
		var shredder = get_tree().get_first_node_in_group("shredder")
		if not shredder and get_parent():
			shredder = get_parent().get_node_or_null("Shredder")
		if shredder and shredder.has_method("feed_log"):
			var shred_pos = shredder.global_position if shredder.is_inside_tree() else shredder.position
			var log_pos = item.global_position if item.is_inside_tree() else item.position
			var d_shred = Vector2(shred_pos.x - log_pos.x, shred_pos.z - log_pos.z).length()
			if d_shred <= 2.0:
				if item.has_meta("_saved_collision_data"):
					item.remove_meta("_saved_collision_data")
				item.queue_free()
				shredder.feed_log()
				_play_sound("pickup")
				show_hud_warning("⚙️ Бревно переработано в шредере! +1 дерево в верстак.")
				return

	# Smooth falling down to the ground (No sudden snapping!)
	var current_pos = item.global_position
	var horiz_drift = Vector3(velocity.x, 0.0, velocity.z) * 0.04
	if horiz_drift.length() > 0.3:
		horiz_drift = horiz_drift.normalized() * 0.3

	var landing_xz = current_pos
	if horiz_drift.length() > 0.01 and is_inside_tree() and get_world_3d():
		var space_state = get_world_3d().direct_space_state
		var h_query = PhysicsRayQueryParameters3D.create(current_pos, current_pos + horiz_drift)
		h_query.exclude = [self.get_rid()]
		if item is CollisionObject3D:
			h_query.exclude.append(item.get_rid())
		if not space_state.intersect_ray(h_query):
			landing_xz = current_pos + horiz_drift

	var target_y = current_pos.y
	var ground_found = false

	if is_inside_tree() and get_world_3d():
		var space_state = get_world_3d().direct_space_state
		var down_query = PhysicsRayQueryParameters3D.create(
			landing_xz + Vector3(0, 0.4, 0),
			landing_xz - Vector3(0, 25.0, 0)
		)
		down_query.exclude = [self.get_rid()]
		if item is CollisionObject3D:
			down_query.exclude.append(item.get_rid())
		var hit = space_state.intersect_ray(down_query)
		if hit and hit.has("position"):
			ground_found = true
			var y_offset = 0.0
			if item is LogItem or (is_log and item is RigidBody3D):
				y_offset = 0.16
			elif item is SaplingItem:
				y_offset = 0.02
			target_y = hit.position.y + y_offset

	var drop_distance = current_pos.y - target_y

	# If already at/below ground level, settle immediately
	if not ground_found or drop_distance <= 0.02:
		if ground_found:
			item.global_position = Vector3(landing_xz.x, target_y, landing_xz.z)
		_restore_dragged_item_collision(item)
		if item is RigidBody3D:
			if is_log:
				item.freeze = true
				item.linear_velocity = Vector3.ZERO
				item.angular_velocity = Vector3.ZERO
			else:
				item.freeze = false
				item.sleeping = false
		print("Dropped item settled at ground level: ", item.name)
		return

	# Smooth fall under gravity with quadratic acceleration
	var fall_time = clamp(sqrt(2.0 * drop_distance / 9.8), 0.14, 0.65)
	var tw = item.create_tween()
	item.set_meta("fall_tween", tw)

	tw.tween_property(item, "global_position:y", target_y, fall_time).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

	if landing_xz.distance_to(current_pos) > 0.01:
		tw.parallel().tween_property(item, "global_position:x", landing_xz.x, fall_time)
		tw.parallel().tween_property(item, "global_position:z", landing_xz.z, fall_time)

	tw.tween_callback(func():
		if not is_instance_valid(item):
			return
		if item.has_meta("fall_tween"):
			item.remove_meta("fall_tween")
		item.global_position.y = target_y
		_restore_dragged_item_collision(item)
		if item is RigidBody3D:
			if is_log:
				item.freeze = true
				item.linear_velocity = Vector3.ZERO
				item.angular_velocity = Vector3.ZERO
			else:
				item.freeze = false
				item.sleeping = false
				item.linear_velocity = Vector3.ZERO
				item.angular_velocity = Vector3.ZERO
		print("Item finished smooth fall and landed: ", item.name)
	)

	print("Stopped dragging item: ", item.name)

func _update_dragged_item(delta: float) -> void:
	if not _is_dragging_item or not _dragged_item or not is_instance_valid(_dragged_item):
		_is_dragging_item = false
		_dragged_item = null
		_dragged_item_data.clear()
		return

	if not camera or not is_inside_tree():
		return

	var space_state = get_world_3d().direct_space_state
	var ray_origin = camera.global_position
	var ray_dir = -camera.global_transform.basis.z.normalized()
	var max_carry_dist = _drag_distance

	var ray_end = ray_origin + ray_dir * (max_carry_dist + 3.0)
	var query = PhysicsRayQueryParameters3D.create(ray_origin, ray_end)
	query.exclude = [self.get_rid()]
	if _dragged_item is CollisionObject3D:
		query.exclude.append(_dragged_item.get_rid())
	for child in _dragged_item.get_children():
		if child is CollisionObject3D:
			query.exclude.append(child.get_rid())

	var hit = space_state.intersect_ray(query)
	var target_pos: Vector3 = Vector3.ZERO

	if hit and hit.has("position"):
		var dist_to_hit = ray_origin.distance_to(hit.position)
		var clamped_dist = min(dist_to_hit, max_carry_dist)
		target_pos = ray_origin + ray_dir * clamped_dist
		if target_pos.y < hit.position.y + 0.22:
			target_pos.y = hit.position.y + 0.22
	else:
		target_pos = ray_origin + ray_dir * max_carry_dist

	# Prevent clipping inside player body
	var to_target = target_pos - global_position
	to_target.y = 0.0
	if to_target.length() < 1.4:
		var fwd = -global_transform.basis.z.normalized()
		target_pos = global_position + fwd * 1.5 + Vector3(0, target_pos.y - global_position.y, 0)

	_dragged_item.global_position = _dragged_item.global_position.lerp(target_pos, delta * 20.0)

func show_hud_warning(text: String, duration: float = 2.2) -> void:
	var hud = find_child("HUD", true, false)
	if hud and hud.has_method("show_warning"):
		hud.show_warning(text, duration)

func take_damage(amount: float, flash_red: bool = true, cause: String = "") -> void:
	if is_dead:
		return
	if cause != "":
		last_damage_cause = cause
	elif last_damage_cause == "":
		last_damage_cause = "Полученный урон"

	health = max(0.0, health - amount)
	if flash_red and _damage_overlay:
		_damage_overlay.color.a = min(0.65, _damage_overlay.color.a + 0.5)

	# Damage vibration: Camera Shake + Gamepad Rumble + Device Haptics
	if flash_red or amount >= 1.0:
		var trauma_add = clamp(amount / 20.0, 0.35, 1.0)
		_damage_trauma = clamp(_damage_trauma + trauma_add, 0.0, 1.0)

		# Gamepad rumble vibration
		Input.start_joy_vibration(0, 0.6 * _damage_trauma, 0.85 * _damage_trauma, 0.26)

		# Mobile / handheld vibration
		Input.vibrate_handheld(int(clamp(amount * 15.0, 160.0, 400.0)))

		# Procedural impact / hurt sound
		_play_sound("hurt")

	if health <= 0.0:
		_die()

func _die() -> void:
	if is_dead:
		return
	is_dead = true
	health = 0.0
	velocity = Vector3.ZERO
	release_mouse()

	# Stop dragging if active
	if _is_dragging_item and _dragged_item:
		_stop_dragging_item()

	# Query current day number
	var day_num = 1
	var dnc = get_tree().get_first_node_in_group("day_night") if is_inside_tree() else null
	if dnc and "day_number" in dnc:
		day_num = dnc.day_number

	# Show death screen on HUD
	var hud = find_child("HUD", true, false)
	if not hud and is_inside_tree() and get_tree().current_scene:
		hud = get_tree().current_scene.find_child("HUD", true, false)
	if not hud and is_inside_tree() and get_tree().root:
		hud = get_tree().root.find_child("HUD", true, false)
	if hud and hud.has_method("show_death_screen"):
		hud.show_death_screen(day_num, last_damage_cause)
	print("Player died! Cause: %s on Day %d" % [last_damage_cause, day_num])

func _has_capture() -> bool:
	return _mouse_captured if has_meta("remote_control") else Input.mouse_mode == Input.MOUSE_MODE_CAPTURED

func capture_mouse() -> void:
	if not has_meta("remote_control"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_mouse_captured = true

func release_mouse() -> void:
	if not has_meta("remote_control"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_mouse_captured = false

func _mark_input_handled() -> void:
	if is_inside_tree():
		var vp = get_viewport()
		if vp:
			vp.set_input_as_handled()

func _input(event: InputEvent) -> void:
	# Clicking window recaptures mouse
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT and not _has_capture():
			capture_mouse()
			_mark_input_handled()
			return

	# Keyboard hotkeys
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			if _has_capture():
				release_mouse()
			else:
				capture_mouse()
			_mark_input_handled()
			return
		# Toggle [1] «Good Sack»
		elif event.keycode == KEY_1:
			toggle_hotbar_slot(1)
			_mark_input_handled()
			return
		# Toggle [2] «Good Axe»
		elif event.keycode == KEY_2:
			toggle_hotbar_slot(2)
			_mark_input_handled()
			return
		# Toggle [3] «Sapling» / «Rifle»
		elif event.keycode == KEY_3:
			toggle_hotbar_slot(3)
			_mark_input_handled()
			return
		# Hotbar slots 4 to 7
		elif event.keycode == KEY_4:
			toggle_hotbar_slot(4)
			_mark_input_handled()
			return
		elif event.keycode == KEY_5:
			toggle_hotbar_slot(5)
			_mark_input_handled()
			return
		elif event.keycode == KEY_6:
			toggle_hotbar_slot(6)
			_mark_input_handled()
			return
		elif event.keycode == KEY_7:
			toggle_hotbar_slot(7)
			_mark_input_handled()
			return
		# [Backspace] Drop active item / eject from sack
		elif event.keycode == KEY_BACKSPACE:
			drop_active_item()
			_mark_input_handled()
			return
		# [F] Взаимодействие с мешком: Забрать предмет прямо под прицелом ИЛИ выбросить последний взятый
		elif event.keycode == KEY_F:
			var target_item = null
			if _aim_target and _is_pickup_candidate(_aim_target):
				target_item = _aim_target
			if target_item:
				_collect_targeted_item(target_item)
			else:
				eject_last_item_from_bag()
			_mark_input_handled()
			return
		# [E] Взаимодействие: Посадка саженца ИЛИ загрузка бревна в костёр/шредер (НЕ забирает предметы)
		elif event.keycode == KEY_E:
			_handle_e_interaction()
			_mark_input_handled()
			return
		elif event.keycode == KEY_T:
			toggle_flashlight()
			_mark_input_handled()
			return

	# Left-Click: Item Dragging OR Axe Chop action
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				if _has_capture():
					# Если смотрим на передвигаемый предмет (бревно, саженец и т.д.) - начинаем перетаскивание!
					if _aim_target and _is_draggable_item(_aim_target):
						_start_dragging_item(_aim_target)
						_mark_input_handled()
						return
					elif active_hotbar_slot == 2:
						_perform_axe_chop()
						_mark_input_handled()
						return
			else:
				# Отпустили ЛКМ: если перетаскивали предмет, аккуратно опускаем его
				if _is_dragging_item:
					_stop_dragging_item()
					_mark_input_handled()
					return

	# Right-click drag state (Roblox style camera control)
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			_is_rmb_dragging = event.pressed

	# --- ROBLOX SWIPE & SCROLL VIEW SWITCHING ---
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			target_zoom = clamp(target_zoom - zoom_step, min_zoom, max_zoom)
			_mark_input_handled()
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			target_zoom = clamp(target_zoom + zoom_step, min_zoom, max_zoom)
			_mark_input_handled()

	# Trackpad 2-finger Pan / Swipe gesture
	if event is InputEventPanGesture:
		target_zoom = clamp(target_zoom + event.delta.y * 0.18, min_zoom, max_zoom)
		_mark_input_handled()

	# Trackpad Pinch / Magnify gesture
	if event is InputEventMagnifyGesture:
		var factor = event.factor - 1.0
		target_zoom = clamp(target_zoom - factor * 3.5, min_zoom, max_zoom)
		_mark_input_handled()

	# --- CAMERA ORBIT ROTATION ---
	if event is InputEventMouseMotion:
		if _has_capture() or _is_rmb_dragging or _mouse_captured:
			rotate_y(-event.relative.x * mouse_sensitivity)
			cam_pivot.rotate_x(-event.relative.y * mouse_sensitivity)
			cam_pivot.rotation.x = clamp(cam_pivot.rotation.x, deg_to_rad(-75.0), deg_to_rad(75.0))
			_mark_input_handled()

func _perform_axe_chop() -> void:
	# 0.8 second cooldown: cannot strike for 0.8 seconds after each click
	if _chop_cooldown_timer > 0.0:
		return
	_chop_cooldown_timer = chop_cooldown_duration
	_is_chopping_anim = true
	_chop_anim_timer = 0.35
	_play_sound("chop")
	
	# 1. Поиск дерева СТРОГО в зоне рубки (~20 см от тела игрока)
	var tree_hit: Node = _find_closest_tree_target()
	
	# 2. Если на прицеле дерево, рубить его можно ТОЛЬКО если игрок подошел на ~20 см к стволу
	if not tree_hit and _aim_target:
		var candidate = _aim_target
		if not (candidate is ChoppableTree or candidate.is_in_group("choppable") or candidate.has_method("hit_with_axe")):
			if candidate.get_parent() and (candidate.get_parent() is ChoppableTree or candidate.get_parent().has_method("hit_with_axe")):
				candidate = candidate.get_parent()
		if candidate and _is_tree_in_melee_reach(candidate):
			tree_hit = candidate

	if tree_hit and tree_hit.has_method("hit_with_axe"):
		var result = tree_hit.hit_with_axe(axe_tier)
		if result >= 13:
			_play_sound("tree_fell")

func _collect_targeted_item(target: Node) -> bool:
	if not is_instance_valid(target) or target.is_queued_for_deletion():
		return false
	if not inventory_unlocked:
		return false
	if "is_planted" in target and target.is_planted:
		return false

	var collected := false
	if target.has_method("collect_by"):
		collected = target.collect_by(self)
	elif target is LogItem or target.is_in_group("logs") or "Log" in target.name:
		var ok = add_log_to_bag()
		if ok:
			target.queue_free()
		collected = ok
	elif target is SaplingItem or target.is_in_group("saplings") or "Sapling" in target.name:
		var ok = add_sapling_to_bag()
		if ok:
			target.queue_free()
		collected = ok

	if collected:
		if target.has_meta("fall_tween"):
			var old_tw = target.get_meta("fall_tween") as Tween
			if old_tw and old_tw.is_valid():
				old_tw.kill()
			target.remove_meta("fall_tween")
		if _is_dragging_item and (_dragged_item == target or _dragged_item == target.get_parent()):
			_is_dragging_item = false
			_dragged_item = null
			_dragged_item_data.clear()

	return collected

func _handle_e_interaction() -> void:
	var target = _aim_target

	# 0. Looking at Chest -> Open chest!
	if target and (target is ChestController or target.is_in_group("chests") or target.has_method("open_chest")):
		if target.has_method("open_chest"):
			target.open_chest(self)
			_play_sound("pickup")
			return

	# 1. Looking at BerryBush -> Harvest berries into sack!
	if target and (target is BerryBush or target.is_in_group("berry_bushes")):
		if target.has_method("harvest"):
			target.harvest(self)
			_play_sound("pickup")
			return

	# 2. Looking at MeatItem or BerryItem -> Eat food directly!
	if target and (target is BerryItem or target.is_in_group("berries") or target.is_in_group("food")):
		if target.has_method("eat_by"):
			target.eat_by(self)
			_play_sound("pickup")
			return
	if target and (target is MeatItem or target.is_in_group("meat_items")):
		if target.has_method("eat_by"):
			target.eat_by(self)
			_play_sound("pickup")
			return

	# 3. Looking directly at an unplanted Sapling -> Plant it in the ground!
	if target and (target is SaplingItem or target.is_in_group("saplings") or "Sapling" in target.name):
		if "is_planted" in target and target.is_planted:
			show_hud_warning("🌲 Саженец уже посажен и растёт!")
			return
		if target.has_method("plant_in_ground"):
			target.plant_in_ground()
			_play_sound("pickup")
			show_hud_warning("🌱 Саженец успешно посажен в землю!")
			return

	# 4. Looking at Campfire -> Feed fuel (coal, canister, barrel, or wood log) into campfire
	if target and (target.is_in_group("campfire") or "Campfire" in target.name or target.has_method("add_fuel") or target.has_method("add_log")):
		# Prioritize special fuels if present
		var fuel_fed = false
		for f_id in ["coal", "fuel_canister", "oil_barrel"]:
			if sack_items.has(f_id):
				var idx = sack_items.rfind(f_id)
				sack_items.remove_at(idx)
				if idx < sack_item_states.size():
					sack_item_states.remove_at(idx)
				if target.has_method("add_fuel"):
					target.add_fuel(f_id, 1)
				elif target.has_method("add_log"):
					target.add_log(1)
				_play_sound("pickup")
				show_hud_warning("🔥 Топливо (%s) загружено в костёр!" % f_id)
				fuel_fed = true
				break
		if fuel_fed:
			return

		if get_log_count() > 0:
			if remove_log_from_bag():
				var pct_added = target.get_percent_per_log() if target.has_method("get_percent_per_log") else 1.0
				if target.has_method("add_fuel"):
					target.add_fuel("wood_log", 1)
				else:
					target.add_log(1)
				_play_sound("pickup")
				show_hud_warning("🔥 Бревно добавлено в костёр! (+%.1f%%)" % pct_added)
				return
		else:
			show_hud_warning("⚠️ В мешке нет топлива или брёвен для костра!")
			_play_sound("warning")
			return

	# 5. Looking at Shredder -> Feed scrap or wood log into shredder
	if target and (target.is_in_group("shredder") or "Shredder" in target.name or target.has_method("feed_log") or target.has_method("feed_scrap")):
		# Check for scrap in bag
		var scrap_found = false
		for i in range(sack_items.size() - 1, -1, -1):
			var it = sack_items[i]
			if it in ["metal_sheet", "old_radio", "broken_fan", "metal_chair", "engine_block"]:
				var it_state = sack_item_states[i] if i < sack_item_states.size() else {}
				var yield_amt = it_state.get("scrap_yield", 1)
				sack_items.remove_at(i)
				if i < sack_item_states.size():
					sack_item_states.remove_at(i)
				if target.has_method("feed_scrap"):
					target.feed_scrap(it, yield_amt)
				_play_sound("pickup")
				show_hud_warning("⚙️ Лом переработан! +%d металлолома в верстак." % yield_amt)
				scrap_found = true
				break
		if scrap_found:
			return

		if get_log_count() > 0:
			if remove_log_from_bag():
				target.feed_log()
				_play_sound("pickup")
				show_hud_warning("⚙️ Бревно переработано! +1 материал дерева добавлен в верстак.")
				return
		else:
			show_hud_warning("⚠️ В мешке нет брёвен или лома для измельчителя!")
			_play_sound("warning")
			return

	# 6. If holding sapling (or has sapling in bag) and looking at ground -> Plant sapling from bag!
	if (active_hotbar_slot == 3 or has_sapling or get_sapling_count() > 0) and _aim_collision_point != Vector3.ZERO:
		if remove_sapling_from_bag():
			_spawn_and_plant_sapling_at(_aim_collision_point)
			_play_sound("pickup")
			show_hud_warning("🌱 Саженец из мешка посажен в землю!")
			return

	# 7. If has berries in sack and pressed [E] without other targets -> Eat berry from sack!
	if sack_items.has("berries"):
		var idx = sack_items.rfind("berries")
		sack_items.remove_at(idx)
		sack_item_states.remove_at(idx)
		eat_food(100.0)
		_play_sound("pickup")
		return

func _spawn_and_plant_sapling_at(pos: Vector3) -> void:
	var SaplingScript = preload("res://scripts/sapling_item.gd")
	var sapling_inst = SaplingScript.new()
	sapling_inst.position = pos
	sapling_inst.rotation = Vector3.ZERO
	sapling_inst.name = "PlantedSapling_%d" % randi()
	var parent_map = get_tree().current_scene if has_meta("remote_control") else get_parent()
	parent_map.add_child(sapling_inst)
	sapling_inst.plant_in_ground()

func _is_pickup_candidate(node: Node) -> bool:
	if not node:
		return false
	if "is_planted" in node and node.is_planted:
		return false
	if node is LogItem or node.is_in_group("logs"):
		return true
	if node is SaplingItem or node.is_in_group("saplings"):
		return true
	if node is BerryItem or node.is_in_group("berries") or node.is_in_group("food"):
		return true
	if node is FlashlightPickup or node.is_in_group("flashlight_pickups"):
		return true
	if node is CoalItem or node.is_in_group("coal_items") or node.is_in_group("fuel_items"):
		return true
	if node is MeatItem or node.is_in_group("meat_items"):
		return true
	if node is ScrapItem or node.is_in_group("scrap_items"):
		return true
	if node is CollectibleItem or node.is_in_group("collectible_items"):
		return true
	if node.name.begins_with("Log") or node.name.begins_with("DroppedLog"):
		return true
	if (node.name.begins_with("Sapling") or node.name.begins_with("DroppedSapling")) and not ("Planted" in node.name):
		return true
	return false

func _pickup_aimed_item(item_node: Node) -> void:
	_handle_e_interaction()

func _process(delta: float) -> void:
	# Smooth camera zoom interpolation (Do NOT lock or force first-person)
	current_zoom = lerp(current_zoom, target_zoom, delta * 14.0)
	var was_first_person = is_first_person
	is_first_person = (current_zoom <= 0.45)
	
	if was_first_person != is_first_person:
		_update_equipped_tool_visibility()
	
	if spring_arm:
		spring_arm.spring_length = 0.0 if is_first_person else current_zoom
		
	# Toggle Bacon model visibility in First Person vs Third Person
	if bacon_model:
		bacon_model.visible = not is_first_person
		
	# Fade damage vignette
	if _damage_overlay and _damage_overlay.color.a > 0.0:
		_damage_overlay.color.a = move_toward(_damage_overlay.color.a, 0.0, delta * 2.2)

	# Damage screen vibration & camera shake
	if _damage_trauma > 0.0:
		_damage_trauma = move_toward(_damage_trauma, 0.0, delta * 2.8)
		_shake_timer += delta * 52.0
		var shake = _damage_trauma * _damage_trauma
		if camera:
			camera.h_offset = (sin(_shake_timer * 1.3) + sin(_shake_timer * 2.9)) * 0.075 * shake
			camera.v_offset = (cos(_shake_timer * 1.7) + sin(_shake_timer * 3.3)) * 0.055 * shake
			camera.rotation.z = sin(_shake_timer * 2.1) * deg_to_rad(2.4) * shake
	else:
		_shake_timer = 0.0
		if camera:
			camera.h_offset = move_toward(camera.h_offset, 0.0, delta * 3.0)
			camera.v_offset = move_toward(camera.v_offset, 0.0, delta * 3.0)
			camera.rotation.z = move_toward(camera.rotation.z, 0.0, delta * 5.0)
		
	# Update chop cooldown timer
	if _chop_cooldown_timer > 0.0:
		_chop_cooldown_timer -= delta
		if _chop_cooldown_timer < 0.0:
			_chop_cooldown_timer = 0.0

	# Update chop animation timer & viewmodel slash
	if _is_chopping_anim:
		_chop_anim_timer -= delta
		if is_first_person and _fp_axe:
			var chop_p = 1.0 - (_chop_anim_timer / 0.35)
			var slash_rot = _fp_axe_orig_rot + Vector3(sin(chop_p * PI) * -45.0, 0, sin(chop_p * PI) * -30.0)
			_fp_axe.rotation_degrees = slash_rot
		if _chop_anim_timer <= 0.0:
			_is_chopping_anim = false
			if is_first_person and _fp_axe:
				_fp_axe.rotation_degrees = _fp_axe_orig_rot
			
	# Flashlight battery drain and campfire recharge
	if has_flashlight and flashlight_node:
		if flashlight_node.visible:
			flashlight_battery = max(0.0, flashlight_battery - delta)
			if flashlight_battery <= 0.0:
				flashlight_node.visible = false
				show_hud_warning("🔋 Батарея фонарика разрядилась! Зарядите у горящего костра.", 3.5)

		# Campfire recharge check: standing near lit campfire recharges battery!
		var campfire = get_tree().get_first_node_in_group("campfire") if is_inside_tree() else null
		if campfire and "is_lit" in campfire and campfire.is_lit:
			var c_pos = campfire.global_position if campfire.is_inside_tree() else campfire.position
			var p_pos = global_position if is_inside_tree() else position
			c_pos.y = p_pos.y
			if p_pos.distance_to(c_pos) <= 10.0 and flashlight_battery < flashlight_max_battery:
				var rech_rate = 14.0 if flashlight_tier == "strong_flashlight" else 8.0
				flashlight_battery = min(flashlight_max_battery, flashlight_battery + rech_rate * delta)

	# Update Raycast aim strictly through central crosshair / cursor
	_update_raycast_aim()

func _update_raycast_aim() -> void:
	if not camera or not is_inside_tree():
		return
		
	var space_state = get_world_3d().direct_space_state
	var ray_origin = camera.global_position
	var ray_dir = -camera.global_transform.basis.z.normalized()
	var ray_length = max(24.0, current_zoom + 10.0)
	var ray_end = ray_origin + ray_dir * ray_length
	
	var query = PhysicsRayQueryParameters3D.create(ray_origin, ray_end)
	query.exclude = [self.get_rid()]
	if _is_dragging_item and _dragged_item:
		if _dragged_item is CollisionObject3D:
			query.exclude.append(_dragged_item.get_rid())
	query.collide_with_areas = true
	query.collide_with_bodies = true
	
	var result = space_state.intersect_ray(query)
	if result and result.has("collider"):
		var hit_pos: Vector3 = result.position
		var hit_node = _resolve_interactive_node(result.collider)
		var dist = global_position.distance_to(hit_pos)
		# Дерево считается целью по курсору ТОЛЬКО в зоне рубки (~20 см от тела игрока)
		if hit_node and (hit_node is ChoppableTree or hit_node.is_in_group("choppable")):
			if _is_tree_in_melee_reach(hit_node):
				_aim_target = hit_node
				_aim_collision_point = hit_pos
				return
		elif dist <= _interaction_distance:
			_aim_target = hit_node
			_aim_collision_point = hit_pos
			return
			
	# STRICT CROSSHAIR ONLY: No proximity auto-targeting for items!
	# Player must look directly through the central crosshair at the item to interact with it.
	_aim_target = null
	_aim_collision_point = Vector3.ZERO

func _resolve_interactive_node(node: Node) -> Node:
	if not node:
		return null
	var cur = node
	while cur and cur != get_tree().current_scene and cur != get_tree().root:
		if cur is LogItem or cur.is_in_group("logs") or cur.name.begins_with("DroppedLog") or cur.name.begins_with("Log"):
			return cur
		if cur is SaplingItem or cur.is_in_group("saplings") or cur.name.begins_with("DroppedSapling") or cur.name.begins_with("Sapling"):
			return cur
		if cur is ChoppableTree or cur.is_in_group("choppable"):
			return cur
		if cur is CollectibleItem or cur.is_in_group("collectible_items"):
			return cur
		if cur.is_in_group("campfire") or cur.name == "Campfire" or cur.has_method("add_log"):
			return cur
		if cur.is_in_group("shredder") or cur.name == "Shredder" or cur.has_method("feed_log"):
			return cur
		if cur.is_in_group("workbench") or cur.name == "Workbench" or cur.has_method("add_wood_material"):
			return cur
		cur = cur.get_parent()
	return node

func _get_tree_trunk_radius(tree: Node) -> float:
	if not tree:
		return 0.45
	var col = tree.find_child("CollisionShape3D", true, false) as CollisionShape3D
	if col and col.shape:
		if col.shape is CylinderShape3D:
			return col.shape.radius
		elif col.shape is CapsuleShape3D:
			return col.shape.radius
		elif col.shape is BoxShape3D:
			return max(col.shape.size.x, col.shape.size.z) * 0.5
	return 0.45

func _is_tree_in_melee_reach(tree: Node) -> bool:
	if not tree or not is_instance_valid(tree) or not (tree is Node3D):
		return false
	var p_pos = global_position if is_inside_tree() else position
	var t_pos = tree.global_position if tree.is_inside_tree() else tree.position
	var dy = abs(t_pos.y - p_pos.y)
	if dy > 2.5:
		return false
	var trunk_r = _get_tree_trunk_radius(tree)
	var to_t = t_pos - p_pos
	to_t.y = 0.0
	var dist = to_t.length()
	# Зона рубки дерева: около 20 см от тела игрока (радиус капсулы игрока 0.45м + радиус ствола + 0.25м)
	var max_reach = 0.45 + trunk_r + 0.25
	return dist <= max_reach

func _find_closest_tree_target() -> Node:
	if not is_inside_tree():
		return null
	var trees = get_tree().get_nodes_in_group("choppable")
	if trees.is_empty():
		trees = get_tree().get_nodes_in_group("trees")
	var best_tree: Node = null
	var best_score: float = 9999.0
	
	# Направления взгляда и тела
	var cam_fwd = Vector3.ZERO
	if camera:
		cam_fwd = -camera.global_transform.basis.z
		cam_fwd.y = 0.0
		if not cam_fwd.is_zero_approx():
			cam_fwd = cam_fwd.normalized()
		
	var body_fwd = -global_transform.basis.z
	body_fwd.y = 0.0
	if not body_fwd.is_zero_approx():
		body_fwd = body_fwd.normalized()
	
	var model_fwd = Vector3.ZERO
	if bacon_model:
		model_fwd = -bacon_model.global_transform.basis.z
		model_fwd.y = 0.0
		if not model_fwd.is_zero_approx():
			model_fwd = model_fwd.normalized()

	var p_pos = global_position if is_inside_tree() else position

	for t in trees:
		if not is_instance_valid(t) or not (t is Node3D) or t.get("is_fallen"):
			continue
			
		var t_pos = t.global_position if t.is_inside_tree() else t.position
		var dy = abs(t_pos.y - p_pos.y)
		if dy > 2.5:
			continue
			
		var to_t = t_pos - p_pos
		to_t.y = 0.0
		var dist = to_t.length()
		
		# Зона рубки дерева: строго ~20 см от тела игрока (радиус игрока 0.45 + ствол + 0.25м)
		var trunk_r = _get_tree_trunk_radius(t)
		var max_reach = 0.45 + trunk_r + 0.25
		
		if dist <= max_reach:
			var dir = to_t.normalized()
			var dot_cam = cam_fwd.dot(dir) if cam_fwd != Vector3.ZERO else 0.0
			var dot_body = body_fwd.dot(dir) if body_fwd != Vector3.ZERO else 0.0
			var dot_model = model_fwd.dot(dir) if model_fwd != Vector3.ZERO else 0.0
			var max_dot = max(dot_cam, max(dot_body, dot_model))
			if max_dot < -0.3:
				continue
			
			var score = dist - max_dot * 0.3
			if score < best_score:
				best_score = score
				best_tree = t

	return best_tree

func _find_closest_interaction_target() -> Node:
	if not is_inside_tree():
		return null
	var forward = -transform.basis.z.normalized()
	
	# If Axe is active, prioritize trees in front of player
	if active_hotbar_slot == 2:
		var trees = get_tree().get_nodes_in_group("choppable")
		var best_tree: Node = null
		var min_d = 4.8
		for t in trees:
			if t is Node3D and not t.get("is_fallen"):
				var to_t = (t.global_position - global_position)
				to_t.y = 0.0
				var dist = to_t.length()
				if dist < min_d and forward.dot(to_t.normalized()) > 0.25:
					min_d = dist
					best_tree = t
		if best_tree:
			return best_tree

	# Collectible items on ground (logs, saplings, items)
	var items = get_tree().get_nodes_in_group("collectible_items")
	var best_item: Node = null
	var min_item_d = 4.0
	for item in items:
		if item is Node3D and is_instance_valid(item):
			if "is_planted" in item and item.is_planted:
				continue
			var to_item = (item.global_position - global_position)
			to_item.y = 0.0
			var dist = to_item.length()
			if dist < min_item_d and forward.dot(to_item.normalized()) > 0.2:
				min_item_d = dist
				best_item = item
	if best_item:
		return best_item
		
	return null

func _handle_step_up(delta: float, wish_dir: Vector3, current_speed: float) -> void:
	if not is_on_floor() or wish_dir.is_zero_approx():
		return

	var step_dist = max(current_speed * delta, 0.18)
	var move_vec = wish_dir * step_dist

	# 1. Check if moving forward hits a steep obstacle (not a gentle walkable slope)
	var col_fwd = KinematicCollision3D.new()
	var blocked = test_move(global_transform, move_vec, col_fwd)
	if not blocked and not is_on_wall():
		return
	if blocked and col_fwd.get_normal().y >= 0.72:
		return

	# 2. Check head clearance above player
	if test_move(global_transform, Vector3(0, max_step_height, 0)):
		return

	# 3. Check if obstacle is below knee height:
	# Moving forward at knee height (max_step_height) in world space must be clear
	var xform_up = global_transform
	xform_up.origin.y += max_step_height
	if test_move(xform_up, move_vec):
		# Obstacle reaches knee height or higher -> cannot step up without jumping
		return

	# 4. Cast down from elevated forward position to find the obstacle's top surface
	var xform_fwd = xform_up
	xform_fwd.origin += move_vec
	var col_down = KinematicCollision3D.new()
	var down_dist = max_step_height + 0.1
	var found_step = false
	var step_rise = 0.0

	if test_move(xform_fwd, Vector3(0, -down_dist, 0), col_down):
		var normal = col_down.get_normal()
		if normal.y >= 0.5: # Walkable top surface
			step_rise = max_step_height + col_down.get_travel().y
			if step_rise > 0.02 and step_rise <= max_step_height:
				found_step = true

	# 5. Fallback raycast in front if capsule bottom missed a thin or curved edge
	if not found_step and is_inside_tree() and get_world_3d():
		var space_state = get_world_3d().direct_space_state
		var check_pos = global_position + wish_dir * 0.35
		var ray_from = check_pos + Vector3(0, max_step_height + 0.05, 0)
		var ray_to = check_pos - Vector3(0, 0.1, 0)
		var query = PhysicsRayQueryParameters3D.create(ray_from, ray_to)
		query.exclude = [self.get_rid()]
		if _is_dragging_item and _dragged_item and _dragged_item is CollisionObject3D:
			query.exclude.append(_dragged_item.get_rid())
		var hit = space_state.intersect_ray(query)
		if hit and hit.has("position") and hit.has("normal"):
			if hit.normal.y >= 0.5:
				var hit_rise = hit.position.y - global_position.y
				if hit_rise > 0.02 and hit_rise <= max_step_height:
					step_rise = hit_rise
					found_step = true

	if found_step:
		global_position.y += step_rise
		if velocity.y < 0.0:
			velocity.y = 0.0

func _physics_process(delta: float) -> void:
	if is_dead:
		velocity.x = 0.0
		velocity.z = 0.0
		if not is_on_floor():
			velocity.y -= gravity * delta
		move_and_slide()
		return

	# Gravity
	if not is_on_floor():
		velocity.y -= gravity * delta

	# Jump
	if _key_down(KEY_SPACE) and is_on_floor():
		velocity.y = jump_velocity

	# Movement inputs
	var input_dir := Vector2.ZERO
	if _key_down(KEY_W) or _key_down(KEY_UP):
		input_dir.y -= 1.0
	if _key_down(KEY_S) or _key_down(KEY_DOWN):
		input_dir.y += 1.0
	if _key_down(KEY_A) or _key_down(KEY_LEFT):
		input_dir.x -= 1.0
	if _key_down(KEY_D) or _key_down(KEY_RIGHT):
		input_dir.x += 1.0
	input_dir = input_dir.normalized()

	# Stamina & Sprinting
	var wants_sprint = _key_down(KEY_SHIFT) and input_dir != Vector2.ZERO
	if wants_sprint and stamina > 5.0:
		is_sprinting = true
		stamina = max(0.0, stamina - stamina_drain_rate * delta)
	else:
		is_sprinting = false
		stamina = min(max_stamina, stamina + stamina_regen_rate * delta)

	# Hunger Depletion & Starvation Damage (Only during active match, never in lobby!)
	if inventory_unlocked and not is_dead:
		var h_drain = hunger_sprint_rate if is_sprinting else hunger_drain_rate
		hunger = max(0.0, hunger - h_drain * delta)
		if hunger <= 0.0:
			take_damage(2.0 * delta, false, "Истощение (Голод)")

	var current_speed = sprint_speed if is_sprinting else walk_speed

	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * current_speed
		velocity.z = direction.z * current_speed
		
		# Rotate Bacon character model towards movement direction in Third Person
		if not is_first_person and bacon_model:
			var target_rot = atan2(-input_dir.x, -input_dir.y)
			bacon_model.rotation.y = lerp_angle(bacon_model.rotation.y, target_rot, delta * 12.0)
	else:
		velocity.x = move_toward(velocity.x, 0, current_speed * 10.0 * delta)
		velocity.z = move_toward(velocity.z, 0, current_speed * 10.0 * delta)

	# Auto-climb / step up obstacles below knee height without jumping
	if direction:
		_handle_step_up(delta, direction, current_speed)

	move_and_slide()
	
	# Push RigidBody3D objects (small dropped items), NEVER push logs!
	for i in range(get_slide_collision_count()):
		var col = get_slide_collision(i)
		var collider = col.get_collider()
		if collider is RigidBody3D and not collider.freeze:
			# Logs cannot be pushed by player
			if collider is LogItem or collider.is_in_group("logs") or "Log" in collider.name:
				continue
			var push_dir = -col.get_normal()
			push_dir.y = 0.0
			if push_dir.length_squared() > 0.0001:
				push_dir = push_dir.normalized()
				var push_force = max(3.5, current_speed * 2.5)
				collider.apply_impulse(push_dir * push_force * delta * 15.0, col.get_position() - collider.global_position)
	
	# Update dragged item physics position (Hold LMB Drag)
	if _is_dragging_item:
		_update_dragged_item(delta)
	
	# Animate Bacon Character limbs (Roblox R6 walk cycle + strictly 90° arm pose)
	_animate_bacon(delta, input_dir != Vector2.ZERO and is_on_floor(), not is_on_floor())

# ==============================================================================
# ANIMATION: STRICT 90-DEGREE OUTSTRETCHED ARM HOLDING POSE
# As soon as player holds ANY item, right arm is strictly raised 90° horizontally!
# When unequipped (hands empty), arm smoothly drops down.
# Walking/running animations of legs and left arm continue smoothly.
# ==============================================================================
func _animate_bacon(delta: float, is_moving: bool, is_in_air: bool) -> void:
	if not left_arm or not right_arm or not left_leg or not right_leg:
		return

	var is_holding_any_tool: bool = (inventory_unlocked and active_hotbar_slot > 0)
	var chop_prog: float = (1.0 - (_chop_anim_timer / 0.35)) if _is_chopping_anim else 0.0

	# --- RIGHT ARM POSE (STRICT 90° HORIZONTAL PRESENTATION VIA ARM POSE CONTROLLER) ---
	const ArmPoseScript = preload("res://scripts/arm_pose_controller.gd")
	ArmPoseScript.apply_right_arm_pose(
		delta,
		right_arm,
		is_holding_any_tool,
		_is_chopping_anim,
		chop_prog,
		is_moving,
		_walk_cycle,
		is_in_air
	)

	# --- LEGS & LEFT ARM ANIMATION (NORMAL WALK / RUN CYCLE) ---
	if is_in_air:
		left_arm.rotation.x = lerp_angle(left_arm.rotation.x, deg_to_rad(130.0), delta * 12.0)
		left_arm.rotation.z = lerp_angle(left_arm.rotation.z, deg_to_rad(-15.0), delta * 12.0)
		left_leg.rotation.x = lerp_angle(left_leg.rotation.x, deg_to_rad(-25.0), delta * 12.0)
		right_leg.rotation.x = lerp_angle(right_leg.rotation.x, deg_to_rad(20.0), delta * 12.0)
		if model_root:
			model_root.position.y = lerp(model_root.position.y, 0.05, delta * 10.0)
	elif is_moving:
		var speed_mult = 1.4 if is_sprinting else 1.0
		_walk_cycle += delta * 11.0 * speed_mult
		var swing = sin(_walk_cycle) * 0.65
		
		left_arm.rotation.x = -swing * 0.5
		left_arm.rotation.z = lerp_angle(left_arm.rotation.z, 0.0, delta * 10.0)
		left_leg.rotation.x = swing * 0.65
		right_leg.rotation.x = -swing * 0.65
		
		if model_root:
			model_root.position.y = abs(sin(_walk_cycle * 2.0)) * 0.04
	else:
		_walk_cycle = 0.0
		left_arm.rotation.x = lerp_angle(left_arm.rotation.x, 0.0, delta * 10.0)
		left_arm.rotation.z = lerp_angle(left_arm.rotation.z, 0.0, delta * 10.0)
		left_leg.rotation.x = lerp_angle(left_leg.rotation.x, 0.0, delta * 10.0)
		right_leg.rotation.x = lerp_angle(right_leg.rotation.x, 0.0, delta * 10.0)
		if model_root:
			model_root.position.y = lerp(model_root.position.y, 0.0, delta * 10.0)
