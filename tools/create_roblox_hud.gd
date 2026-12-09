@tool
extends SceneTree

func _init():
	print("--- Building 1:1 Roblox 99 Nights in the Forest Authentic HUD Scene ---")
	
	var hud = CanvasLayer.new()
	hud.name = "HUD"
	var hud_script = load("res://scripts/hud.gd")
	hud.set_script(hud_script)
	
	# Root container
	var root_ctrl = Control.new()
	root_ctrl.name = "Root"
	root_ctrl.set_anchors_preset(Control.PRESET_FULL_RECT)
	root_ctrl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(root_ctrl)
	
	# --------------------------------------------------------------------------
	# 1. TOP CENTER: "Day 21" (Clean text, NO time, NO sun/moon icon)
	# --------------------------------------------------------------------------
	var day_label = Label.new()
	day_label.name = "DayTitle"
	day_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	day_label.offset_left = -150
	day_label.offset_top = 16
	day_label.offset_right = 150
	day_label.offset_bottom = 48
	day_label.text = "Day 1"
	day_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	day_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	day_label.add_theme_font_size_override("font_size", 22)
	day_label.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 0.96))
	day_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.85))
	day_label.add_theme_constant_override("outline_size", 3)
	day_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_ctrl.add_child(day_label)
	
	# --------------------------------------------------------------------------
	# 2. TOP RIGHT: Compact Roblox Health Bar
	# --------------------------------------------------------------------------
	var hp_bg_panel = PanelContainer.new()
	hp_bg_panel.name = "HealthContainer"
	hp_bg_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	hp_bg_panel.offset_left = -148
	hp_bg_panel.offset_top = 18
	hp_bg_panel.offset_right = -24
	hp_bg_panel.offset_bottom = 32
	hp_bg_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	var hp_bg_style = StyleBoxFlat.new()
	hp_bg_style.bg_color = Color(0.10, 0.12, 0.14, 0.85)
	hp_bg_style.corner_radius_top_left = 2
	hp_bg_style.corner_radius_top_right = 2
	hp_bg_style.corner_radius_bottom_left = 2
	hp_bg_style.corner_radius_bottom_right = 2
	hp_bg_style.border_width_left = 1
	hp_bg_style.border_width_top = 1
	hp_bg_style.border_width_right = 1
	hp_bg_style.border_width_bottom = 1
	hp_bg_style.border_color = Color(0.25, 0.28, 0.32, 0.7)
	hp_bg_panel.add_theme_stylebox_override("panel", hp_bg_style)
	root_ctrl.add_child(hp_bg_panel)
	
	var hp_bar = ProgressBar.new()
	hp_bar.name = "HealthBar"
	hp_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hp_bar.value = 100.0
	hp_bar.show_percentage = false
	hp_bar.custom_minimum_size = Vector2(120, 10)
	
	var hp_fill = StyleBoxFlat.new()
	hp_fill.bg_color = Color(0.28, 0.88, 0.25, 1.0) # Bright lime green
	hp_fill.corner_radius_top_left = 2
	hp_fill.corner_radius_top_right = 2
	hp_fill.corner_radius_bottom_left = 2
	hp_fill.corner_radius_bottom_right = 2
	hp_bar.add_theme_stylebox_override("fill", hp_fill)
	
	var hp_empty = StyleBoxFlat.new()
	hp_empty.bg_color = Color(0, 0, 0, 0)
	hp_bar.add_theme_stylebox_override("background", hp_empty)
	hp_bg_panel.add_child(hp_bar)
	
	# --------------------------------------------------------------------------
	# 3. TOP LEFT: Sleek Return to Lobby Button
	# --------------------------------------------------------------------------
	var btn_return_lobby = Button.new()
	btn_return_lobby.name = "ReturnToLobbyBtn"
	btn_return_lobby.text = "⮌ В ЛОББИ [L]"
	btn_return_lobby.set_anchors_preset(Control.PRESET_TOP_LEFT)
	btn_return_lobby.offset_left = 20
	btn_return_lobby.offset_top = 16
	btn_return_lobby.offset_right = 145
	btn_return_lobby.offset_bottom = 44
	btn_return_lobby.mouse_filter = Control.MOUSE_FILTER_STOP
	
	var b_style = StyleBoxFlat.new()
	b_style.bg_color = Color(0.12, 0.15, 0.20, 0.8)
	b_style.corner_radius_top_left = 6
	b_style.corner_radius_top_right = 6
	b_style.corner_radius_bottom_left = 6
	b_style.corner_radius_bottom_right = 6
	b_style.border_width_left = 1
	b_style.border_width_top = 1
	b_style.border_width_right = 1
	b_style.border_width_bottom = 1
	b_style.border_color = Color(0.3, 0.45, 0.65, 0.6)
	btn_return_lobby.add_theme_stylebox_override("normal", b_style)
	btn_return_lobby.add_theme_color_override("font_color", Color(0.9, 0.95, 1.0, 0.9))
	btn_return_lobby.add_theme_font_size_override("font_size", 12)
	root_ctrl.add_child(btn_return_lobby)
	
	# --------------------------------------------------------------------------
	# --------------------------------------------------------------------------
	# 4. MIDDLE LEFT: Compact Sleek Orange Hunger Bar with 🍴 Icon
	# --------------------------------------------------------------------------
	var hunger_container = PanelContainer.new()
	hunger_container.name = "HungerContainer"
	hunger_container.set_anchors_preset(Control.PRESET_CENTER_LEFT)
	hunger_container.offset_left = 20
	hunger_container.offset_top = -10
	hunger_container.offset_right = 180
	hunger_container.offset_bottom = 10
	hunger_container.grow_vertical = Control.GROW_DIRECTION_BOTH
	hunger_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	var hunger_panel_style = StyleBoxFlat.new()
	hunger_panel_style.bg_color = Color(0.10, 0.11, 0.13, 0.85)
	hunger_panel_style.corner_radius_top_left = 2
	hunger_panel_style.corner_radius_top_right = 2
	hunger_panel_style.corner_radius_bottom_left = 2
	hunger_panel_style.corner_radius_bottom_right = 2
	hunger_panel_style.border_width_left = 1
	hunger_panel_style.border_width_top = 1
	hunger_panel_style.border_width_right = 1
	hunger_panel_style.border_width_bottom = 1
	hunger_panel_style.border_color = Color(0.25, 0.28, 0.32, 0.6)
	hunger_container.add_theme_stylebox_override("panel", hunger_panel_style)
	root_ctrl.add_child(hunger_container)
	
	var hunger_hbox = HBoxContainer.new()
	hunger_hbox.name = "HBox"
	hunger_hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hunger_hbox.add_theme_constant_override("separation", 0)
	hunger_container.add_child(hunger_hbox)
	
	# Fork & Knife Icon Box
	var fork_panel = PanelContainer.new()
	fork_panel.name = "IconBox"
	fork_panel.custom_minimum_size = Vector2(20, 20)
	fork_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fork_sb = StyleBoxFlat.new()
	fork_sb.bg_color = Color(0.96, 0.44, 0.13, 1.0) # Matching Roblox orange
	fork_sb.corner_radius_top_left = 2
	fork_sb.corner_radius_bottom_left = 2
	fork_panel.add_theme_stylebox_override("panel", fork_sb)
	hunger_hbox.add_child(fork_panel)
	
	var fork_icon = Label.new()
	fork_icon.name = "ForkIcon"
	fork_icon.text = "🍴"
	fork_icon.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	fork_icon.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	fork_icon.add_theme_font_size_override("font_size", 11)
	fork_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fork_panel.add_child(fork_icon)
	
	var hunger_bar = ProgressBar.new()
	hunger_bar.name = "HungerBar"
	hunger_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hunger_bar.max_value = 100.0
	hunger_bar.value = 100.0
	hunger_bar.show_percentage = false
	hunger_bar.custom_minimum_size = Vector2(140, 20)
	hunger_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	
	var hunger_fill = StyleBoxFlat.new()
	hunger_fill.bg_color = Color(0.96, 0.44, 0.13, 1.0) # Vivid Roblox Orange #FA731F
	hunger_fill.corner_radius_top_right = 2
	hunger_fill.corner_radius_bottom_right = 2
	hunger_bar.add_theme_stylebox_override("fill", hunger_fill)
	
	var hunger_empty = StyleBoxFlat.new()
	hunger_empty.bg_color = Color(0.08, 0.09, 0.11, 0.9)
	hunger_empty.corner_radius_top_right = 2
	hunger_empty.corner_radius_bottom_right = 2
	hunger_bar.add_theme_stylebox_override("background", hunger_empty)
	hunger_hbox.add_child(hunger_bar)
	
	# --------------------------------------------------------------------------
	# 5. CENTER: Crosshair & Interaction Prompts
	# --------------------------------------------------------------------------
	var center = CenterContainer.new()
	center.name = "Center"
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_ctrl.add_child(center)
	
	var crosshair = ColorRect.new()
	crosshair.name = "Crosshair"
	crosshair.custom_minimum_size = Vector2(4, 4)
	crosshair.color = Color(1, 1, 1, 0.6)
	crosshair.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(crosshair)
	
	var interaction_prompt = Label.new()
	interaction_prompt.name = "InteractionPrompt"
	interaction_prompt.set_anchors_preset(Control.PRESET_CENTER)
	interaction_prompt.offset_left = -260
	interaction_prompt.offset_top = 45
	interaction_prompt.offset_right = 260
	interaction_prompt.offset_bottom = 85
	interaction_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	interaction_prompt.add_theme_font_size_override("font_size", 15)
	interaction_prompt.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	interaction_prompt.add_theme_constant_override("outline_size", 4)
	interaction_prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	interaction_prompt.text = ""
	root_ctrl.add_child(interaction_prompt)
	
	var warning_banner = Label.new()
	warning_banner.name = "WarningBanner"
	warning_banner.set_anchors_preset(Control.PRESET_CENTER)
	warning_banner.offset_left = -250
	warning_banner.offset_top = 8
	warning_banner.offset_right = 250
	warning_banner.offset_bottom = 36
	warning_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	warning_banner.add_theme_font_size_override("font_size", 15)
	warning_banner.add_theme_color_override("font_outline_color", Color.BLACK)
	warning_banner.add_theme_constant_override("outline_size", 4)
	warning_banner.modulate = Color(1.0, 0.35, 0.35)
	warning_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	warning_banner.text = ""
	warning_banner.visible = false
	root_ctrl.add_child(warning_banner)
	
	var tree_chop_panel = PanelContainer.new()
	tree_chop_panel.name = "TreeChopPanel"
	tree_chop_panel.set_anchors_preset(Control.PRESET_CENTER)
	tree_chop_panel.offset_left = -120
	tree_chop_panel.offset_top = 85
	tree_chop_panel.offset_right = 120
	tree_chop_panel.offset_bottom = 125
	tree_chop_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tree_chop_panel.visible = false
	
	var tcp_sb = StyleBoxFlat.new()
	tcp_sb.bg_color = Color(0.08, 0.1, 0.14, 0.88)
	tcp_sb.corner_radius_top_left = 6
	tcp_sb.corner_radius_top_right = 6
	tcp_sb.corner_radius_bottom_left = 6
	tcp_sb.corner_radius_bottom_right = 6
	tcp_sb.border_width_left = 1
	tcp_sb.border_width_top = 1
	tcp_sb.border_width_right = 1
	tcp_sb.border_width_bottom = 1
	tcp_sb.border_color = Color(0.4, 0.6, 0.8, 0.6)
	tree_chop_panel.add_theme_stylebox_override("panel", tcp_sb)
	
	var tcp_vb = VBoxContainer.new()
	tcp_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tcp_vb.add_theme_constant_override("separation", 2)
	tree_chop_panel.add_child(tcp_vb)
	
	var tcp_lbl = Label.new()
	tcp_lbl.name = "TreeChopLabel"
	tcp_lbl.text = "Рубка дерева: 0 / 14 ударов"
	tcp_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tcp_lbl.add_theme_font_size_override("font_size", 11)
	tcp_vb.add_child(tcp_lbl)
	
	var tcp_bar = ProgressBar.new()
	tcp_bar.name = "TreeChopBar"
	tcp_bar.max_value = 14.0
	tcp_bar.value = 0.0
	tcp_bar.show_percentage = false
	tcp_bar.custom_minimum_size = Vector2(220, 8)
	var fill_sb = StyleBoxFlat.new()
	fill_sb.bg_color = Color(0.95, 0.65, 0.15)
	fill_sb.corner_radius_top_left = 3
	fill_sb.corner_radius_top_right = 3
	fill_sb.corner_radius_bottom_left = 3
	fill_sb.corner_radius_bottom_right = 3
	tcp_bar.add_theme_stylebox_override("fill", fill_sb)
	tcp_vb.add_child(tcp_bar)
	root_ctrl.add_child(tree_chop_panel)
	
	# --------------------------------------------------------------------------
	# 6. BOTTOM CENTER: Exactly 2-Slot Roblox Hotbar: [old sack] [old axe]
	# --------------------------------------------------------------------------
	var hotbar_container = HBoxContainer.new()
	hotbar_container.name = "HotbarContainer"
	hotbar_container.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	hotbar_container.offset_left = -95
	hotbar_container.offset_top = -88
	hotbar_container.offset_right = 95
	hotbar_container.offset_bottom = -22
	hotbar_container.alignment = BoxContainer.ALIGNMENT_CENTER
	hotbar_container.add_theme_constant_override("separation", 10)
	hotbar_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_ctrl.add_child(hotbar_container)

	var slot_configs = [
		{"name": "Slot1_Bag", "title": "old sack"},
		{"name": "Slot2_Axe", "title": "old axe"}
	]
	
	for i in range(slot_configs.size()):
		var cfg = slot_configs[i]
		
		var slot_panel = PanelContainer.new()
		slot_panel.name = cfg["name"]
		slot_panel.custom_minimum_size = Vector2(86, 64)
		slot_panel.mouse_filter = Control.MOUSE_FILTER_STOP
		
		var s_style = StyleBoxFlat.new()
		s_style.bg_color = Color(0.14, 0.16, 0.18, 0.60)
		s_style.corner_radius_top_left = 6
		s_style.corner_radius_top_right = 6
		s_style.corner_radius_bottom_left = 6
		s_style.corner_radius_bottom_right = 6
		s_style.border_width_left = 1
		s_style.border_width_top = 1
		s_style.border_width_right = 1
		s_style.border_width_bottom = 1
		s_style.border_color = Color(0.32, 0.35, 0.38, 0.5)
		slot_panel.add_theme_stylebox_override("panel", s_style)
		
		var slot_label = Label.new()
		slot_label.name = "Title"
		slot_label.text = cfg["title"]
		slot_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		slot_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		slot_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		slot_label.add_theme_font_size_override("font_size", 13)
		slot_label.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 0.95))
		slot_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot_panel.add_child(slot_label)
		
		hotbar_container.add_child(slot_panel)

	# --------------------------------------------------------------------------
	# 7. BOTTOM RIGHT: Roblox "Drop [ ⌫ Backspace ]" Button
	# --------------------------------------------------------------------------
	var drop_container = HBoxContainer.new()
	drop_container.name = "DropContainer"
	drop_container.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	drop_container.offset_left = -175
	drop_container.offset_top = -65
	drop_container.offset_right = -20
	drop_container.offset_bottom = -25
	drop_container.alignment = BoxContainer.ALIGNMENT_END
	drop_container.add_theme_constant_override("separation", 8)
	drop_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_ctrl.add_child(drop_container)
	
	var drop_label = Label.new()
	drop_label.name = "DropLabel"
	drop_label.text = "Drop"
	drop_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	drop_label.add_theme_font_size_override("font_size", 13)
	drop_label.add_theme_color_override("font_color", Color(0.9, 0.92, 0.96, 0.9))
	drop_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	drop_container.add_child(drop_label)
	
	var drop_btn = Button.new()
	drop_btn.name = "DropBtn"
	drop_btn.text = "⌫ Backspace"
	drop_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	var drop_style = StyleBoxFlat.new()
	drop_style.bg_color = Color(0.95, 0.95, 0.97, 0.92) # Clean white key style
	drop_style.corner_radius_top_left = 5
	drop_style.corner_radius_top_right = 5
	drop_style.corner_radius_bottom_left = 5
	drop_style.corner_radius_bottom_right = 5
	drop_style.content_margin_left = 8
	drop_style.content_margin_right = 8
	drop_style.content_margin_top = 4
	drop_style.content_margin_bottom = 4
	drop_btn.add_theme_stylebox_override("normal", drop_style)
	drop_btn.add_theme_color_override("font_color", Color(0.12, 0.12, 0.14, 1.0))
	drop_btn.add_theme_font_size_override("font_size", 11)
	drop_container.add_child(drop_btn)

	# --------------------------------------------------------------------------
	# Set Owner recursively on all children for PackedScene
	# --------------------------------------------------------------------------
	var nodes_to_assign: Array[Node] = [root_ctrl]
	while not nodes_to_assign.is_empty():
		var n = nodes_to_assign.pop_back()
		n.owner = hud
		for c in n.get_children():
			nodes_to_assign.append(c)

	# --------------------------------------------------------------------------
	# Save Scene to res://scenes/ui/hud.tscn
	# --------------------------------------------------------------------------
	var packed = PackedScene.new()
	var pack_err = packed.pack(hud)
	if pack_err == OK:
		var save_err = ResourceSaver.save(packed, "res://scenes/ui/hud.tscn")
		if save_err == OK:
			print("✅ Successfully built and saved res://scenes/ui/hud.tscn!")
		else:
			printerr("Failed to save hud.tscn: ", save_err)
	else:
		printerr("Failed to pack hud: ", pack_err)
		
	hud.free()
	quit()
