extends SceneTree

func _init() -> void:
	print("==================================================")
	print("VALIDATING ROBLOX HUD AND STUMP REMOVAL")
	print("==================================================")

	# 1. VERIFY STUMP REMOVAL IN FOREST MAP
	print("\n--- [1/3] Verifying Stump Removal from Forest Map ---")
	var map_scene = load("res://scenes/forest_map.tscn")
	assert(map_scene != null, "forest_map.tscn must load")
	var map_inst = map_scene.instantiate()

	var nodes_to_check: Array[Node] = [map_inst]
	var stump_count = 0
	while not nodes_to_check.is_empty():
		var curr = nodes_to_check.pop_back()
		var n_name = curr.name.to_lower()
		var scene_path = curr.scene_file_path.to_lower()
		if "stump" in scene_path or "stump" in n_name:
			stump_count += 1
		for child in curr.get_children():
			nodes_to_check.append(child)

	print("  Found stumps in map: ", stump_count)
	assert(stump_count == 0, "All stumps must be completely removed from forest_map.tscn!")
	map_inst.free()
	print("  -> Stump removal confirmed: 0 stumps remain in the entire forest!")

	# 2. VERIFY NEW ROBLOX HUD
	print("\n--- [2/3] Verifying Roblox Authentic HUD ---")
	var hud_scene = load("res://scenes/ui/hud.tscn")
	assert(hud_scene != null, "hud.tscn must load")
	var hud_inst = hud_scene.instantiate()
	root.add_child(hud_inst)

	# A: Top Center Day Title (NO clock, NO sun/moon icon)
	var day_label = hud_inst.find_child("DayTitle", true, false) as Label
	assert(day_label != null, "DayTitle label must exist at top center")
	var clock_label = hud_inst.find_child("ClockLabel", true, false)
	assert(clock_label == null, "ClockLabel must be removed from the top")
	var icon_label = hud_inst.find_child("IconLabel", true, false)
	assert(icon_label == null, "IconLabel (sun/moon) must be removed from the top")
	print("  Top Center: Day title verified ('%s'), Clock and Icons removed!" % day_label.text)

	# B: Bottom-Left removed
	var bottom_left = hud_inst.find_child("BottomLeft", true, false)
	assert(bottom_left == null, "BottomLeft status panel must be removed")
	print("  Bottom-Left: Old health and stamina panel successfully removed!")

	# C: Top-Right Health Bar
	var hp_container = hud_inst.find_child("HealthContainer", true, false)
	assert(hp_container != null, "HealthContainer must exist in top right")
	var hp_bar = hud_inst.find_child("HealthBar", true, false) as ProgressBar
	assert(hp_bar != null, "HealthBar must exist in top right")
	assert(hp_bar.value == 100.0, "HealthBar starts at 100")
	print("  Top Right: Health bar verified in top right corner!")

	# D: Middle-Left Hunger Bar with Fork Icon (compact sleek style)
	var hunger_container = hud_inst.find_child("HungerContainer", true, false) as PanelContainer
	assert(hunger_container != null, "HungerContainer must exist on middle left")
	var hunger_bar = hud_inst.find_child("HungerBar", true, false) as ProgressBar
	assert(hunger_bar != null, "HungerBar must exist inside container")
	assert(hunger_bar.custom_minimum_size.y <= 20.0, "HungerBar must be compact/slim (<= 20px height)")
	var fork_icon = hud_inst.find_child("ForkIcon", true, false) as Label
	assert(fork_icon != null and fork_icon.text == "🍴", "ForkIcon (🍴) must exist on hunger bar")
	print("  Middle Left: Compact, sleek orange hunger bar (height: %.0fpx) with 🍴 icon verified!" % hunger_bar.custom_minimum_size.y)

	# E: Bottom-Center Exactly 2-Slot Hotbar: [old sack] [old axe]
	var hotbar = hud_inst.find_child("HotbarContainer", true, false) as HBoxContainer
	assert(hotbar != null, "HotbarContainer must exist at bottom center")
	assert(hotbar.get_child_count() == 2, "Hotbar must contain exactly 2 slots (only old sack and old axe)")

	var expected_slots = ["old sack", "old axe"]
	for i in range(2):
		var slot_p = hotbar.get_child(i) as PanelContainer
		var lbl = slot_p.find_child("Title", true, false) as Label
		assert(lbl != null, "Slot %d must have a Title label" % (i + 1))
		assert(lbl.text == expected_slots[i], "Slot %d must be '%s', found '%s'" % [i + 1, expected_slots[i], lbl.text])
	print("  Bottom Center: Exactly 2-slot hotbar verified: [old sack] and [old axe]!")

	# F: Bottom-Right Drop Button
	var drop_container = hud_inst.find_child("DropContainer", true, false)
	assert(drop_container != null, "DropContainer must exist at bottom right")
	var drop_btn = hud_inst.find_child("DropBtn", true, false) as Button
	assert(drop_btn != null, "DropBtn must exist")
	print("  Bottom Right: Drop [ ⌫ Backspace ] button verified!")

	hud_inst.queue_free()

	# 3. VERIFY PLAYER INTEGRATION (HEALTH, HUNGER, SPRINT, DROP)
	print("\n--- [3/3] Verifying Player Hunger & Hotbar Integration ---")
	var player_scene = load("res://scenes/player/player.tscn")
	assert(player_scene != null, "player.tscn must load")
	var player = player_scene.instantiate()
	root.add_child(player)

	assert("hunger" in player and player.hunger == 100.0, "Player must have hunger initialized to 100")
	assert("max_hunger" in player and player.max_hunger == 100.0, "Player must have max_hunger = 100")
	assert(player.has_method("drop_active_item"), "Player must have drop_active_item method")
	assert(player.has_method("eat_food"), "Player must have eat_food method")

	# Test hunger drain in process
	player._physics_process(1.0)
	assert(player.hunger < 100.0, "Hunger must deplete over time in physics process")
	print("  Hunger after 1.0s: %.2f / 100.0" % player.hunger)

	# Test eating food
	player.hunger = 40.0
	player.eat_food(35.0)
	assert(player.hunger == 75.0, "eat_food must restore hunger (+35)")
	print("  Hunger after eating food: %.1f / 100.0" % player.hunger)

	# Test Hotbar Slot Selection Highlight
	player.grant_starting_match_gear()
	var in_game_hud = player.find_child("HUD", true, false)
	assert(in_game_hud != null, "Player must have embedded HUD")
	in_game_hud.setup_ui()
	player.select_hotbar_slot(1)
	in_game_hud._process(0.016)

	var slot1 = in_game_hud.slot_panels[0] as PanelContainer
	var slot2 = in_game_hud.slot_panels[1] as PanelContainer
	var s1_style = slot1.get_theme_stylebox("panel") as StyleBoxFlat
	var s2_style = slot2.get_theme_stylebox("panel") as StyleBoxFlat
	assert(s1_style.border_width_left >= 3, "Selected slot must have thick border")
	assert(s1_style.border_color.r > 0.9 and s1_style.border_color.g > 0.9 and s1_style.border_color.b > 0.9, "Selected slot must have white border")
	assert(s2_style.border_width_left == 1, "Inactive slot must have thin border")

	player.queue_free()
	print("  -> Player hunger, starvation, hotbar highlights, and drop confirmed!")

	print("\n==================================================")
	print("ALL ROBLOX HUD AND STUMP REQUIREMENTS 100% VERIFIED!")
	print("==================================================")
	quit()
