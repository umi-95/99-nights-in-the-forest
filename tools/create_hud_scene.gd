@tool
extends SceneTree

func _init():
	print("--- Building Clean, Complete HUD Scene with Old Bag & Old Axe Hotbar ---")
	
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
	
	# Glassmorphism panel stylebox
	var panel_sb = StyleBoxFlat.new()
	panel_sb.bg_color = Color(0.06, 0.08, 0.12, 0.75)
	panel_sb.border_width_bottom = 1
	panel_sb.border_width_left = 1
	panel_sb.border_width_right = 1
	panel_sb.border_width_top = 1
	panel_sb.border_color = Color(0.3, 0.4, 0.55, 0.4)
	panel_sb.corner_radius_bottom_left = 10
	panel_sb.corner_radius_bottom_right = 10
	panel_sb.corner_radius_top_left = 10
	panel_sb.corner_radius_top_right = 10
	panel_sb.shadow_color = Color(0, 0, 0, 0.4)
	panel_sb.shadow_size = 6
	panel_sb.content_margin_left = 14
	panel_sb.content_margin_right = 14
	panel_sb.content_margin_top = 8
	panel_sb.content_margin_bottom = 8
	
	# 1. TOP BAR: Compact Day / Night & Clock
	var top_bar = Control.new()
	top_bar.name = "TopBar"
	top_bar.set_anchors_preset(Control.PRESET_CENTER_TOP)
	top_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_ctrl.add_child(top_bar)
	
	var top_panel = PanelContainer.new()
	top_panel.name = "Panel"
	top_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_panel.add_theme_stylebox_override("panel", panel_sb)
	top_panel.custom_minimum_size = Vector2(160, 48)
	top_panel.position = Vector2(-80, 16)
	top_bar.add_child(top_panel)
	
	var hbox = HBoxContainer.new()
	hbox.name = "HBox"
	hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_theme_constant_override("separation", 12)
	top_panel.add_child(hbox)
	
	var icon_label = Label.new()
	icon_label.name = "IconLabel"
	icon_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon_label.text = "☀️"
	icon_label.add_theme_font_size_override("font_size", 22)
	hbox.add_child(icon_label)
	
	var vbox_text = VBoxContainer.new()
	vbox_text.name = "VBox"
	vbox_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox_text.add_theme_constant_override("separation", -2)
	hbox.add_child(vbox_text)
	
	var day_title = Label.new()
	day_title.name = "DayTitle"
	day_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	day_title.text = "DAY 1"
	day_title.add_theme_font_size_override("font_size", 14)
	vbox_text.add_child(day_title)
	
	var clock_label = Label.new()
	clock_label.name = "ClockLabel"
	clock_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	clock_label.text = "08:30"
	clock_label.add_theme_font_size_override("font_size", 12)
	clock_label.modulate = Color(0.8, 0.85, 0.95)
	vbox_text.add_child(clock_label)
	
	# 2. TOP RIGHT: Return to Lobby Button
	var btn_return_lobby = Button.new()
	btn_return_lobby.name = "ReturnToLobbyBtn"
	btn_return_lobby.text = "⮌ В ЛОББИ [L]"
	btn_return_lobby.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	btn_return_lobby.offset_left = -160
	btn_return_lobby.offset_top = 22
	btn_return_lobby.offset_right = -25
	btn_return_lobby.offset_bottom = 60
	btn_return_lobby.mouse_filter = Control.MOUSE_FILTER_STOP
	
	var b_style = StyleBoxFlat.new()
	b_style.bg_color = Color(0.1, 0.14, 0.22, 0.88)
	b_style.corner_radius_top_left = 8
	b_style.corner_radius_top_right = 8
	b_style.corner_radius_bottom_left = 8
	b_style.corner_radius_bottom_right = 8
	b_style.border_width_left = 1
	b_style.border_width_top = 1
	b_style.border_width_right = 1
	b_style.border_width_bottom = 1
	b_style.border_color = Color(0.3, 0.6, 0.9, 0.7)
	btn_return_lobby.add_theme_stylebox_override("normal", b_style)
	btn_return_lobby.add_theme_color_override("font_color", Color(1.0, 0.95, 0.8))
	btn_return_lobby.add_theme_font_size_override("font_size", 14)
	root_ctrl.add_child(btn_return_lobby)
	
	# 3. BOTTOM LEFT: Survival Status (Health & Stamina ONLY - Flashlight removed!)
	var bottom_left = Control.new()
	bottom_left.name = "BottomLeft"
	bottom_left.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	bottom_left.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_ctrl.add_child(bottom_left)
	
	var status_panel = PanelContainer.new()
	status_panel.name = "StatusPanel"
	status_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	status_panel.add_theme_stylebox_override("panel", panel_sb)
	status_panel.custom_minimum_size = Vector2(210, 68)
	status_panel.position = Vector2(24, -95)
	bottom_left.add_child(status_panel)
	
	var stat_vbox = VBoxContainer.new()
	stat_vbox.name = "VBox"
	stat_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stat_vbox.add_theme_constant_override("separation", 6)
	status_panel.add_child(stat_vbox)
	
	var h_label = Label.new()
	h_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h_label.text = "❤️ HEALTH"
	h_label.add_theme_font_size_override("font_size", 11)
	h_label.modulate = Color(0.9, 0.3, 0.3)
	stat_vbox.add_child(h_label)
	
	var hp_bar = ProgressBar.new()
	hp_bar.name = "HealthBar"
	hp_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hp_bar.value = 100.0
	hp_bar.show_percentage = false
	hp_bar.custom_minimum_size = Vector2(180, 8)
	var hp_fill = StyleBoxFlat.new()
	hp_fill.bg_color = Color(0.25, 0.82, 0.35)
	hp_fill.corner_radius_top_left = 3
	hp_fill.corner_radius_top_right = 3
	hp_fill.corner_radius_bottom_left = 3
	hp_fill.corner_radius_bottom_right = 3
	hp_bar.add_theme_stylebox_override("fill", hp_fill)
	stat_vbox.add_child(hp_bar)
	
	var s_label = Label.new()
	s_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	s_label.text = "⚡ STAMINA"
	s_label.add_theme_font_size_override("font_size", 11)
	s_label.modulate = Color(0.3, 0.75, 0.95)
	stat_vbox.add_child(s_label)
	
	var st_bar = ProgressBar.new()
	st_bar.name = "StaminaBar"
	st_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	st_bar.value = 100.0
	st_bar.show_percentage = false
	st_bar.custom_minimum_size = Vector2(180, 8)
	var st_fill = StyleBoxFlat.new()
	st_fill.bg_color = Color(0.2, 0.7, 0.95)
	st_fill.corner_radius_top_left = 3
	st_fill.corner_radius_top_right = 3
	st_fill.corner_radius_bottom_left = 3
	st_fill.corner_radius_bottom_right = 3
	st_bar.add_theme_stylebox_override("fill", st_fill)
	stat_vbox.add_child(st_bar)
	
	# 4. CENTER: Reticle / Crosshair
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
	
	# 5. CENTER PROMPT & TREE CHOPPING BAR
	var interaction_prompt = Label.new()
	interaction_prompt.name = "InteractionPrompt"
	interaction_prompt.set_anchors_preset(Control.PRESET_CENTER)
	interaction_prompt.offset_left = -250
	interaction_prompt.offset_top = 40
	interaction_prompt.offset_right = 250
	interaction_prompt.offset_bottom = 80
	interaction_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	interaction_prompt.add_theme_font_size_override("font_size", 16)
	interaction_prompt.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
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
	
	# 6. AUTHENTIC ROBLOX-STYLE INVENTORY HOTBAR (BOTTOM CENTER)
	var hotbar_container = HBoxContainer.new()
	hotbar_container.name = "HotbarContainer"
	hotbar_container.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	hotbar_container.offset_left = -210
	hotbar_container.offset_top = -125
	hotbar_container.offset_right = 210
	hotbar_container.offset_bottom = -50
	hotbar_container.add_theme_constant_override("separation", 16)
	hotbar_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_ctrl.add_child(hotbar_container)

	# Slot 1: [ 1 ] «Старый мешок»
	var slot1 = PanelContainer.new()
	slot1.name = "Slot1_Bag"
	slot1.custom_minimum_size = Vector2(210, 72)
	slot1.mouse_filter = Control.MOUSE_FILTER_STOP
	hotbar_container.add_child(slot1)
	
	var s1_hb = HBoxContainer.new()
	s1_hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	s1_hb.add_theme_constant_override("separation", 8)
	slot1.add_child(s1_hb)
	
	var sack_icon = TextureRect.new()
	sack_icon.name = "Icon"
	sack_icon.custom_minimum_size = Vector2(44, 44)
	sack_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sack_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var sack_tex = load("res://textures/ref_sack.png")
	if sack_tex:
		sack_icon.texture = sack_tex
	s1_hb.add_child(sack_icon)
	
	var s1_vb = VBoxContainer.new()
	s1_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	s1_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	s1_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s1_hb.add_child(s1_vb)
	
	var s1_title = Label.new()
	s1_title.name = "Title"
	s1_title.text = "[ 1 ] Старый мешок"
	s1_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	s1_title.add_theme_font_size_override("font_size", 13)
	s1_vb.add_child(s1_title)
	
	var s1_sub = Label.new()
	s1_sub.name = "Sub"
	s1_sub.text = "[Старый мешок: 0/5 брёвен]\n[E] Собрать бревно"
	s1_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	s1_sub.add_theme_font_size_override("font_size", 10)
	s1_sub.modulate = Color(0.85, 0.9, 0.95)
	s1_vb.add_child(s1_sub)

	# Slot 2: [ 2 ] «Старый топор»
	var slot2 = PanelContainer.new()
	slot2.name = "Slot2_Axe"
	slot2.custom_minimum_size = Vector2(210, 72)
	slot2.mouse_filter = Control.MOUSE_FILTER_STOP
	hotbar_container.add_child(slot2)
	
	var s2_hb = HBoxContainer.new()
	s2_hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	s2_hb.add_theme_constant_override("separation", 8)
	slot2.add_child(s2_hb)
	
	var axe_icon = TextureRect.new()
	axe_icon.name = "Icon"
	axe_icon.custom_minimum_size = Vector2(44, 44)
	axe_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	axe_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var axe_tex = load("res://textures/ref_axe.png")
	if axe_tex:
		axe_icon.texture = axe_tex
	s2_hb.add_child(axe_icon)
	
	var s2_vb = VBoxContainer.new()
	s2_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	s2_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	s2_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s2_hb.add_child(s2_vb)
	
	var s2_title = Label.new()
	s2_title.name = "Title"
	s2_title.text = "[ 2 ] Старый топор"
	s2_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	s2_title.add_theme_font_size_override("font_size", 13)
	s2_vb.add_child(s2_title)
	
	var s2_sub = Label.new()
	s2_sub.name = "Sub"
	s2_sub.text = "Рубка деревьев\n[ЛКМ] Рубить дерево"
	s2_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	s2_sub.add_theme_font_size_override("font_size", 10)
	s2_sub.modulate = Color(0.85, 0.9, 0.95)
	s2_vb.add_child(s2_sub)
	
	# 7. BOTTOM HINT
	var hint = Label.new()
	hint.name = "ControlsHint"
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint.text = "WASD: Передвижение | [1] Старый мешок | [2] Старый топор | ЛКМ: Рубить | E: Собрать бревно в мешок | ESC: Курсор"
	hint.add_theme_font_size_override("font_size", 11)
	hint.modulate = Color(0.8, 0.85, 0.9, 0.8)
	hint.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	hint.position = Vector2(-310, -28)
	root_ctrl.add_child(hint)
	
	set_owner_recursive(hud, hud)
	var pscene = PackedScene.new()
	var pack_res = pscene.pack(hud)
	if pack_res == OK:
		ResourceSaver.save(pscene, "res://scenes/ui/hud.tscn")
		print("Clean HUD scene with Old Bag & Old Axe saved to scenes/ui/hud.tscn!")
	else:
		print("Failed to pack HUD scene")
	quit()

func set_owner_recursive(node: Node, new_owner: Node):
	if node != new_owner:
		node.owner = new_owner
	for child in node.get_children():
		set_owner_recursive(child, new_owner)
