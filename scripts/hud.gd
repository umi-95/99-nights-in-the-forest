extends CanvasLayer

const LobbyMgrScript = preload("res://scripts/lobby_manager.gd")

var day_label: Label
var health_bar: ProgressBar
var hunger_bar: ProgressBar
var btn_return_lobby: Button = null
var drop_btn: Button = null

# Campfire status HUD
var campfire_panel: PanelContainer = null
var campfire_status_label: Label = null

# Death Screen HUD
var death_panel: PanelContainer = null
var death_title: Label = null
var death_day_label: Label = null
var death_cause_label: Label = null
var death_return_btn: Button = null

# Victory Screen HUD (Day 99)
var victory_panel: PanelContainer = null
var victory_title: Label = null
var victory_desc: Label = null
var victory_continue_btn: Button = null

# Hotbar UI elements (7 slots)
var hotbar_container: HBoxContainer
var slot_panels: Array[PanelContainer] = []
var slot_labels: Array[Label] = []

# Backward-compatibility references for external code
var slot_panel_1: PanelContainer
var slot_panel_2: PanelContainer
var slot_title_1: Label
var slot_title_2: Label
var slot_count_1: Label = null
var slot_count_2: Label = null

# Interaction / Aim Prompt & Tree chop progress & Warning banner
var interaction_prompt: Label
var warning_banner: Label
var tree_chop_panel: PanelContainer
var tree_chop_bar: ProgressBar
var tree_chop_label: Label

var _player: CharacterBody3D
var _warning_timer: float = 0.0

# Styles for Hotbar Slots
var _active_slot_style: StyleBoxFlat
var _inactive_slot_style: StyleBoxFlat
var _hp_green_style: StyleBoxFlat
var _hp_yellow_style: StyleBoxFlat
var _hp_red_style: StyleBoxFlat

func _ready() -> void:
	setup_ui()

func setup_ui() -> void:
	if hotbar_container and slot_panels.size() >= 2 and death_panel and campfire_panel:
		return

	# 1. Setup Theme Styles
	if not _active_slot_style:
		_active_slot_style = StyleBoxFlat.new()
		_active_slot_style.bg_color = Color(0.18, 0.20, 0.24, 0.75)
		_active_slot_style.corner_radius_top_left = 6
		_active_slot_style.corner_radius_top_right = 6
		_active_slot_style.corner_radius_bottom_left = 6
		_active_slot_style.corner_radius_bottom_right = 6
		_active_slot_style.border_width_left = 3
		_active_slot_style.border_width_top = 3
		_active_slot_style.border_width_right = 3
		_active_slot_style.border_width_bottom = 3
		_active_slot_style.border_color = Color(1.0, 1.0, 1.0, 0.96) # Crisp white highlight frame
		_active_slot_style.shadow_color = Color(1.0, 1.0, 1.0, 0.25)
		_active_slot_style.shadow_size = 4

	if not _inactive_slot_style:
		_inactive_slot_style = StyleBoxFlat.new()
		_inactive_slot_style.bg_color = Color(0.14, 0.16, 0.18, 0.55)
		_inactive_slot_style.corner_radius_top_left = 6
		_inactive_slot_style.corner_radius_top_right = 6
		_inactive_slot_style.corner_radius_bottom_left = 6
		_inactive_slot_style.corner_radius_bottom_right = 6
		_inactive_slot_style.border_width_left = 1
		_inactive_slot_style.border_width_top = 1
		_inactive_slot_style.border_width_right = 1
		_inactive_slot_style.border_width_bottom = 1
		_inactive_slot_style.border_color = Color(0.32, 0.35, 0.38, 0.5)

	# Health bar colors
	if not _hp_green_style:
		_hp_green_style = StyleBoxFlat.new()
		_hp_green_style.bg_color = Color(0.28, 0.88, 0.25, 1.0)
		_hp_green_style.corner_radius_top_left = 2
		_hp_green_style.corner_radius_top_right = 2
		_hp_green_style.corner_radius_bottom_left = 2
		_hp_green_style.corner_radius_bottom_right = 2

	if not _hp_yellow_style:
		_hp_yellow_style = StyleBoxFlat.new()
		_hp_yellow_style.bg_color = Color(0.96, 0.82, 0.15, 1.0)
		_hp_yellow_style.corner_radius_top_left = 2
		_hp_yellow_style.corner_radius_top_right = 2
		_hp_yellow_style.corner_radius_bottom_left = 2
		_hp_yellow_style.corner_radius_bottom_right = 2

	if not _hp_red_style:
		_hp_red_style = StyleBoxFlat.new()
		_hp_red_style.bg_color = Color(0.92, 0.22, 0.20, 1.0)
		_hp_red_style.corner_radius_top_left = 2
		_hp_red_style.corner_radius_top_right = 2
		_hp_red_style.corner_radius_bottom_left = 2
		_hp_red_style.corner_radius_bottom_right = 2

	# 2. Find Nodes
	day_label = find_child("DayTitle", true, false) as Label
	health_bar = find_child("HealthBar", true, false) as ProgressBar
	hunger_bar = find_child("HungerBar", true, false) as ProgressBar

	btn_return_lobby = find_child("ReturnToLobbyBtn", true, false) as Button
	if btn_return_lobby and not btn_return_lobby.pressed.is_connected(_on_return_to_lobby_pressed):
		btn_return_lobby.pressed.connect(_on_return_to_lobby_pressed)

	drop_btn = find_child("DropBtn", true, false) as Button
	if drop_btn and not drop_btn.pressed.is_connected(_on_drop_btn_pressed):
		drop_btn.pressed.connect(_on_drop_btn_pressed)

	hotbar_container = find_child("HotbarContainer", true, false) as HBoxContainer
	slot_panels.clear()
	slot_labels.clear()

	if hotbar_container:
		var slot1 = hotbar_container.get_node_or_null("Slot1_Bag") as PanelContainer
		var slot2 = hotbar_container.get_node_or_null("Slot2_Axe") as PanelContainer
		if slot1:
			slot_panels.append(slot1)
			var lbl = slot1.find_child("Title", true, false) as Label
			slot_labels.append(lbl)
			if not slot1.gui_input.is_connected(func(event): _on_slot_gui_input(event, 1)):
				slot1.gui_input.connect(func(event): _on_slot_gui_input(event, 1))
		if slot2:
			slot_panels.append(slot2)
			var lbl = slot2.find_child("Title", true, false) as Label
			slot_labels.append(lbl)
			if not slot2.gui_input.is_connected(func(event): _on_slot_gui_input(event, 2)):
				slot2.gui_input.connect(func(event): _on_slot_gui_input(event, 2))

	if slot_panels.size() >= 1:
		slot_panel_1 = slot_panels[0]
		slot_title_1 = slot_labels[0]
	if slot_panels.size() >= 2:
		slot_panel_2 = slot_panels[1]
		slot_title_2 = slot_labels[1]

	interaction_prompt = find_child("InteractionPrompt", true, false) as Label
	warning_banner = find_child("WarningBanner", true, false) as Label
	tree_chop_panel = find_child("TreeChopPanel", true, false) as PanelContainer
	if tree_chop_panel:
		tree_chop_label = tree_chop_panel.find_child("TreeChopLabel", true, false) as Label
		tree_chop_bar = tree_chop_panel.find_child("TreeChopBar", true, false) as ProgressBar

	# Connect to DayNightCycle
	var tree = get_tree() if is_inside_tree() else null
	var cycle = tree.root.find_child("DayNightCycle", true, false) if tree and tree.root else null
	if cycle and cycle.has_signal("time_updated"):
		if not cycle.is_connected("time_updated", Callable(self, "_on_time_updated")):
			cycle.connect("time_updated", Callable(self, "_on_time_updated"))

	# Find player
	_player = get_parent() as CharacterBody3D
	if not _player and tree and tree.root:
		_player = tree.root.find_child("Player", true, false) as CharacterBody3D

	# Campfire Status Panel
	if not campfire_panel:
		campfire_panel = PanelContainer.new()
		campfire_panel.name = "CampfirePanel"
		var camp_style = StyleBoxFlat.new()
		camp_style.bg_color = Color(0.1, 0.12, 0.16, 0.75)
		camp_style.corner_radius_top_left = 6
		camp_style.corner_radius_top_right = 6
		camp_style.corner_radius_bottom_left = 6
		camp_style.corner_radius_bottom_right = 6
		camp_style.border_width_left = 1
		camp_style.border_width_top = 1
		camp_style.border_width_right = 1
		camp_style.border_width_bottom = 1
		camp_style.border_color = Color(0.9, 0.6, 0.2, 0.6)
		campfire_panel.add_theme_stylebox_override("panel", camp_style)
		campfire_panel.position = Vector2(20, 95)
		campfire_panel.custom_minimum_size = Vector2(180, 32)
		
		campfire_status_label = Label.new()
		campfire_status_label.name = "CampfireStatusLabel"
		campfire_status_label.text = "🔥 Костёр Ур. 1"
		campfire_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		campfire_status_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		campfire_status_label.add_theme_font_size_override("font_size", 14)
		campfire_panel.add_child(campfire_status_label)
		add_child(campfire_panel)

	# Death Screen Overlay
	if not death_panel:
		death_panel = PanelContainer.new()
		death_panel.name = "DeathScreenOverlay"
		death_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
		var death_bg = StyleBoxFlat.new()
		death_bg.bg_color = Color(0.04, 0.02, 0.02, 0.92)
		death_panel.add_theme_stylebox_override("panel", death_bg)
		death_panel.visible = false
		
		var death_center = CenterContainer.new()
		death_center.set_anchors_preset(Control.PRESET_FULL_RECT)
		death_panel.add_child(death_center)
		
		var death_vbox = VBoxContainer.new()
		death_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
		death_vbox.add_theme_constant_override("separation", 16)
		death_center.add_child(death_vbox)
		
		death_title = Label.new()
		death_title.name = "DeathTitle"
		death_title.text = "ВЫ ПОГИБЛИ"
		death_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		death_title.add_theme_font_size_override("font_size", 44)
		death_title.modulate = Color(0.95, 0.15, 0.15)
		death_vbox.add_child(death_title)
		
		death_day_label = Label.new()
		death_day_label.name = "DeathDayLabel"
		death_day_label.text = "День: 1"
		death_day_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		death_day_label.add_theme_font_size_override("font_size", 22)
		death_day_label.modulate = Color(0.85, 0.88, 0.92)
		death_vbox.add_child(death_day_label)
		
		death_cause_label = Label.new()
		death_cause_label.name = "DeathCauseLabel"
		death_cause_label.text = "Причина гибели: Полученный урон"
		death_cause_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		death_cause_label.add_theme_font_size_override("font_size", 20)
		death_cause_label.modulate = Color(1.0, 0.75, 0.35)
		death_vbox.add_child(death_cause_label)
		
		var spacer = Control.new()
		spacer.custom_minimum_size = Vector2(0, 14)
		death_vbox.add_child(spacer)
		
		death_return_btn = Button.new()
		death_return_btn.name = "DeathReturnBtn"
		death_return_btn.text = "«Вернуться в лобби»"
		death_return_btn.custom_minimum_size = Vector2(250, 50)
		death_return_btn.add_theme_font_size_override("font_size", 18)
		death_return_btn.pressed.connect(_on_return_to_lobby_pressed)
		death_vbox.add_child(death_return_btn)
		
		add_child(death_panel)

	# 7. Setup Day 99 Victory Screen Panel
	if not victory_panel:
		victory_panel = PanelContainer.new()
		victory_panel.name = "VictoryScreenPanel"
		victory_panel.visible = false
		victory_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
		
		var v_bg = StyleBoxFlat.new()
		v_bg.bg_color = Color(0.04, 0.08, 0.14, 0.92)
		victory_panel.add_theme_stylebox_override("panel", v_bg)
		
		var v_center = CenterContainer.new()
		v_center.set_anchors_preset(Control.PRESET_FULL_RECT)
		victory_panel.add_child(v_center)
		
		var v_vbox = VBoxContainer.new()
		v_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
		v_vbox.add_theme_constant_override("separation", 18)
		v_center.add_child(v_vbox)
		
		victory_title = Label.new()
		victory_title.name = "VictoryTitle"
		victory_title.text = "🏆 ПОБЕДА! ВЫ ПЕРЕЖИЛИ 99 ДНЕЙ!"
		victory_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		victory_title.add_theme_font_size_override("font_size", 42)
		victory_title.modulate = Color(1.0, 0.88, 0.25)
		v_vbox.add_child(victory_title)
		
		victory_desc = Label.new()
		victory_desc.name = "VictoryDesc"
		victory_desc.text = "Вы выжили в диком лесу и спасли лагерь!\nМожно продолжить забег в свободном режиме."
		victory_desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		victory_desc.add_theme_font_size_override("font_size", 22)
		victory_desc.modulate = Color(0.85, 0.92, 1.0)
		v_vbox.add_child(victory_desc)
		
		victory_continue_btn = Button.new()
		victory_continue_btn.name = "VictoryContinueBtn"
		victory_continue_btn.text = "Продолжить забег (Свободная игра)"
		victory_continue_btn.custom_minimum_size = Vector2(320, 52)
		victory_continue_btn.add_theme_font_size_override("font_size", 18)
		victory_continue_btn.pressed.connect(func():
			if victory_panel:
				victory_panel.visible = false
			if _player:
				_player.capture_mouse()
		)
		v_vbox.add_child(victory_continue_btn)
		
		add_child(victory_panel)

func _on_slot_gui_input(event: InputEvent, slot_index: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if _player and _player.has_method("toggle_hotbar_slot"):
			_player.toggle_hotbar_slot(slot_index)

func _on_drop_btn_pressed() -> void:
	if _player and _player.has_method("drop_active_item"):
		_player.drop_active_item()

func show_warning(text: String, duration: float = 2.2) -> void:
	if warning_banner:
		warning_banner.text = text
		warning_banner.visible = true
		_warning_timer = duration

func _process(delta: float) -> void:
	if not hotbar_container:
		setup_ui()

	if not _player:
		var tree = get_tree() if is_inside_tree() else null
		_player = get_parent() as CharacterBody3D
		if not _player and tree and tree.root:
			_player = tree.root.find_child("Player", true, false) as CharacterBody3D

	# Warning banner timer
	if _warning_timer > 0.0:
		_warning_timer -= delta
		if _warning_timer <= 0.0 and warning_banner:
			warning_banner.visible = false

	if _player:
		# Update health bar with green / yellow / red color transitions
		if health_bar and "health" in _player:
			var hp = _player.health
			health_bar.value = hp
			if hp > 50.0:
				health_bar.add_theme_stylebox_override("fill", _hp_green_style)
			elif hp > 25.0:
				health_bar.add_theme_stylebox_override("fill", _hp_yellow_style)
			else:
				health_bar.add_theme_stylebox_override("fill", _hp_red_style)

		# Update hunger bar
		if hunger_bar and "hunger" in _player:
			hunger_bar.value = _player.hunger

		# Update Hotbar & Selected Slot styles
		_update_hotbar_display()
		_update_interaction_prompts()
		_update_campfire_status_display()

func _update_hotbar_display() -> void:
	if not hotbar_container:
		return

	# In Lobby: Inventory is locked / empty, hide hotbar
	if _player and "inventory_unlocked" in _player and not _player.inventory_unlocked:
		hotbar_container.visible = false
		return
	else:
		hotbar_container.visible = true

	var active_slot = 0
	if "active_hotbar_slot" in _player:
		active_slot = _player.active_hotbar_slot

	var total_items = 0
	if _player.has_method("get_total_bag_items"):
		total_items = _player.get_total_bag_items()

	# Update Slot Titles (Exactly 2 slots: old sack and old axe)
	if slot_labels.size() >= 1 and slot_labels[0]:
		slot_labels[0].text = "%s\n(%d/%d)" % [_player.sack_tier.replace("_", " "), total_items, _player.get_sack_max_capacity()]

	if slot_labels.size() >= 2 and slot_labels[1]:
		slot_labels[1].text = _player.axe_tier.replace("_", " ")

	# Apply white highlight frame to active slot, inactive style to others
	for i in range(slot_panels.size()):
		var slot_p = slot_panels[i]
		var is_active = (active_slot == (i + 1))
		if is_active:
			slot_p.add_theme_stylebox_override("panel", _active_slot_style)
			if i < slot_labels.size() and slot_labels[i]:
				slot_labels[i].modulate = Color(1.0, 1.0, 1.0, 1.0)
		else:
			slot_p.add_theme_stylebox_override("panel", _inactive_slot_style)
			if i < slot_labels.size() and slot_labels[i]:
				slot_labels[i].modulate = Color(0.85, 0.88, 0.92, 0.85)

func _update_interaction_prompts() -> void:
	if not interaction_prompt or not _player:
		return

	# State when dragging an item
	if "_is_dragging_item" in _player and _player._is_dragging_item:
		interaction_prompt.text = "🖐️ [Зажата ЛКМ] Перемещение предмета..."
		interaction_prompt.modulate = Color(1.0, 0.88, 0.25)
		if tree_chop_panel:
			tree_chop_panel.visible = false
		return

	var target = null
	if "_aim_target" in _player:
		target = _player._aim_target

	var active_slot = 0
	if "active_hotbar_slot" in _player:
		active_slot = _player.active_hotbar_slot

	# Если выбран топор, проверяем ближайшее дерево в зоне досягаемости даже если прицел не прямо на стволе!
	if active_slot == 2 and (not target or not (target is ChoppableTree or target.is_in_group("choppable") or target.has_method("hit_with_axe"))):
		if _player.has_method("_find_closest_tree_target"):
			var nearby_tree = _player._find_closest_tree_target()
			if nearby_tree:
				target = nearby_tree

	var total_items = _player.get_total_bag_items() if _player.has_method("get_total_bag_items") else 0

	if target:
		if target is ChoppableTree or target.is_in_group("choppable") or target.has_method("hit_with_axe"):
			var hits = target.hits_taken if ("hits_taken" in target) else 0
			var max_h = target.max_hits if ("max_hits" in target) else 14
			if active_slot == 2:
				interaction_prompt.text = "🪓 [ЛКМ] Рубить дерево (%d / %d)" % [hits, max_h]
				interaction_prompt.modulate = Color(1.0, 0.85, 0.25)
			else:
				interaction_prompt.text = "🌲 Дерево (Нажмите [2] чтобы взять топор)"
				interaction_prompt.modulate = Color(0.85, 0.85, 0.85)

			if tree_chop_panel and tree_chop_bar and tree_chop_label:
				tree_chop_panel.visible = true
				tree_chop_bar.max_value = max_h
				tree_chop_bar.value = hits
				tree_chop_label.text = "Рубка дерева: %d / %d" % [hits, max_h]
		elif target is LogItem or target.is_in_group("logs") or ("name" in target and "Log" in target.name):
			var capacity: int = _player.get_sack_max_capacity()
			if total_items >= capacity:
				interaction_prompt.text = "⚠️ Мешок полон (%d/%d) | 🖐️ [ЛКМ] Передвинуть" % [total_items, capacity]
				interaction_prompt.modulate = Color(1.0, 0.4, 0.4)
			else:
				interaction_prompt.text = "🎒 [F] Собрать в мешок (%d/%d) | 🖐️ [ЛКМ] Передвинуть" % [total_items, capacity]
				interaction_prompt.modulate = Color(0.35, 1.0, 0.55)
			if tree_chop_panel:
				tree_chop_panel.visible = false
		elif target is SaplingItem or target.is_in_group("saplings") or ("name" in target and "Sapling" in target.name):
			if ("is_planted" in target and target.is_planted) or (target.has_method("is_planted") and target.is_planted()):
				interaction_prompt.text = "🌲 Посаженный саженец (Растёт...)"
				interaction_prompt.modulate = Color(0.4, 0.95, 0.5)
			else:
				interaction_prompt.text = "🌱 [E] Посадить саженец | 🎒 [F] В мешок | 🖐️ [ЛКМ] Передвинуть"
				interaction_prompt.modulate = Color(0.4, 0.95, 0.55)
			if tree_chop_panel:
				tree_chop_panel.visible = false
		elif target.is_in_group("berry_bushes") or target is BerryBush:
			var harvested = target.is_harvested if ("is_harvested" in target) else false
			if harvested:
				interaction_prompt.text = "🌿 Куст (Ягоды уже собраны)"
				interaction_prompt.modulate = Color(0.65, 0.75, 0.65)
			else:
				interaction_prompt.text = "🍇 [E] Собрать ягоды"
				interaction_prompt.modulate = Color(1.0, 0.35, 0.55)
			if tree_chop_panel:
				tree_chop_panel.visible = false
		elif target.is_in_group("berries") or target.is_in_group("food") or target is BerryItem:
			interaction_prompt.text = "🍇 [E] Съесть ягоды  •  [F] В мешок"
			interaction_prompt.modulate = Color(1.0, 0.45, 0.55)
			if tree_chop_panel:
				tree_chop_panel.visible = false
		elif target.is_in_group("flashlight_pickups") or target is FlashlightPickup:
			interaction_prompt.text = "🔦 [F] Взять фонарик"
			interaction_prompt.modulate = Color(1.0, 0.9, 0.3)
			if tree_chop_panel:
				tree_chop_panel.visible = false
		elif target.is_in_group("campfire") or target.name == "Campfire" or target.has_method("add_log"):
			var log_cnt = _player.get_log_count() if _player.has_method("get_log_count") else 0
			var is_lit_fire = target.get("is_lit") if ("is_lit" in target) else true
			var c_level = target.get("level") if ("level" in target) else 1
			var fuel_time = target.get("burn_fuel") if ("burn_fuel" in target) else 0.0
			if not is_lit_fire:
				if log_cnt > 0:
					interaction_prompt.text = "🔥 [E] Зажечь костёр бревном (Ур. %d)" % c_level
					interaction_prompt.modulate = Color(1.0, 0.65, 0.2)
				else:
					interaction_prompt.text = "🔥 Костёр потушен (Нужно бревно чтобы зажечь)"
					interaction_prompt.modulate = Color(0.85, 0.65, 0.5)
			else:
				if log_cnt > 0:
					interaction_prompt.text = "🔥 [E] Добавить бревно | Ур. %d | Топливо: %d с" % [c_level, int(fuel_time)]
					interaction_prompt.modulate = Color(1.0, 0.75, 0.25)
				else:
					interaction_prompt.text = "🔥 Костёр Ур. %d (Топливо: %d с) [Нужно бревно]" % [c_level, int(fuel_time)]
					interaction_prompt.modulate = Color(0.85, 0.75, 0.6)
			if tree_chop_panel:
				tree_chop_panel.visible = false
		elif target.is_in_group("shredder") or target.name == "Shredder" or target.has_method("feed_log"):
			var log_cnt = _player.get_log_count() if _player.has_method("get_log_count") else 0
			if log_cnt > 0:
				interaction_prompt.text = "⚙️ [E] Загрузить бревно в измельчитель"
				interaction_prompt.modulate = Color(0.96, 0.85, 0.2)
			else:
				interaction_prompt.text = "⚙️ Измельчитель (Нужны брёвна для переработки)"
				interaction_prompt.modulate = Color(0.85, 0.85, 0.85)
			if tree_chop_panel:
				tree_chop_panel.visible = false
		elif target.is_in_group("workbench") or target.name == "Workbench" or target.has_method("get_wood_materials"):
			var mats = target.get_wood_materials() if target.has_method("get_wood_materials") else 0
			interaction_prompt.text = "🛠️ Верстак (Материалы дерева: %d шт.)" % mats
			interaction_prompt.modulate = Color(0.4, 0.85, 1.0)
			if tree_chop_panel:
				tree_chop_panel.visible = false
		elif target is CollectibleItem or target.is_in_group("collectible_items"):
			var iname = "предмет"
			if target.has_meta("item_name"):
				iname = str(target.get_meta("item_name"))
			interaction_prompt.text = "🎒 [F] Забрать (%s)" % iname
			interaction_prompt.modulate = Color(0.85, 0.95, 1.0)
			if tree_chop_panel:
				tree_chop_panel.visible = false
		else:
			interaction_prompt.text = ""
			if tree_chop_panel:
				tree_chop_panel.visible = false
	else:
		interaction_prompt.text = ""
		if tree_chop_panel:
			tree_chop_panel.visible = false

func _on_time_updated(_elapsed: float, _total: float, _is_day: bool, _time_left: float, _clock_str: String, day_num: int) -> void:
	if day_label:
		day_label.text = "Day %d" % day_num

func _mark_input_handled() -> void:
	if is_inside_tree():
		var vp = get_viewport()
		if vp:
			vp.set_input_as_handled()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_L:
			_mark_input_handled()
			_on_return_to_lobby_pressed()

func _on_return_to_lobby_pressed() -> void:
	if _player and _player.has_meta("remote_control"):
		var session = get_node("/root/ForestSession")
		if session.guest_id:
			multiplayer.multiplayer_peer.disconnect_peer(session.guest_id, false)
		return
	if _player:
		_player.release_mouse()
	var tree = get_tree()
	if tree and tree.root and tree.root.has_node("LobbyManager"):
		tree.root.get_node("LobbyManager").return_to_lobby()
	else:
		LobbyMgrScript.get_instance().return_to_lobby()

func _update_campfire_status_display() -> void:
	if not campfire_status_label:
		return
	var tree = get_tree() if is_inside_tree() else null
	if not tree or not tree.current_scene:
		return
	var camp = tree.current_scene.find_child("Campfire", true, false)
	if not camp and tree.root:
		camp = tree.root.find_child("Campfire", true, false)
	if camp and "level" in camp and "burn_fuel" in camp:
		if campfire_panel:
			campfire_panel.visible = true
		var is_lit = camp.is_lit if ("is_lit" in camp) else true
		var lvl = camp.level
		var fuel = int(camp.burn_fuel)
		if is_lit:
			campfire_status_label.text = "🔥 Костёр Ур. %d: %d с" % [lvl, fuel]
			campfire_status_label.modulate = Color(1.0, 0.85, 0.3)
		else:
			campfire_status_label.text = "💨 Костёр Ур. %d: ПОТУХ" % lvl
			campfire_status_label.modulate = Color(0.9, 0.4, 0.4)
	else:
		if campfire_panel:
			campfire_panel.visible = false

func show_death_screen(day_num: int, cause_of_death: String = "") -> void:
	if not death_panel:
		setup_ui()
	if death_day_label:
		death_day_label.text = "День: %d" % day_num
	if death_cause_label:
		var c = cause_of_death if cause_of_death != "" else "Неизвестный источник"
		death_cause_label.text = "Причина гибели: %s" % c
	if death_panel:
		death_panel.visible = true
	if _player:
		_player.release_mouse()

func show_victory_screen(day_num: int, rescued_kids_count: int = 0) -> void:
	if not victory_panel:
		setup_ui()
	if victory_desc:
		victory_desc.text = "Достигнут день %d! Спасено детей: %d / 4.\nВы можете продолжить забег в свободном режиме!" % [day_num, rescued_kids_count]
	if victory_panel:
		victory_panel.visible = true
	if _player:
		_player.release_mouse()
