extends Node3D

# ==============================================================================
# LOBBY CONTROLLER & AUTHENTIC HUD (Matching Reference Image 5)
# Implements:
#  1. Authentic Roblox UI overlay:
#     - Bottom-left Cyan Gem counter: [ 💎 0  + ]
#     - Left action buttons: [📜 ЗАНЯТИЯ] and [⭐]
#     - Top-left Roblox topbar buttons: [≡] and [🗨️]
#  2. Teleportation Zone Queue HUD:
#     - Appears when player steps into the red "Телепортация" pad on the right.
#     - Controls: Start Game (in any minute), Add/Remove simulated party members, Exit.
# ==============================================================================

@onready var player: CharacterBody3D = $Player
var hud_layer: CanvasLayer = null

# Roblox Screen UI Elements
var gem_counter_panel: PanelContainer = null
var tasks_button: Button = null
var medal_button: Button = null
var roblox_menu_btn: Button = null
var roblox_chat_btn: Button = null

# Teleport Queue Card (Appears only when standing on the red pad)
var active_card: PanelContainer = null
var card_title: Label = null
var card_desc: Label = null
var card_capacity: Label = null
var card_progress: ProgressBar = null
var card_host_badge: Label = null

var btn_start_game: Button = null
var btn_add_bot: Button = null
var btn_remove_bot: Button = null
var btn_fill_5: Button = null
var btn_leave_zone: Button = null

var launch_overlay: ColorRect = null
var launch_label: Label = null
var launch_spinner: Label = null
var _audio_player: AudioStreamPlayer = null
var _is_counting_down: bool = false
var _countdown_time_left: float = 0.0
const COUNTDOWN_DURATION: float = 3.0

const LobbyMgrScript = preload("res://scripts/lobby_manager.gd")

func _get_mgr() -> Node:
	var tree = get_tree() if is_inside_tree() else null
	if tree and tree.root and tree.root.has_node("LobbyManager"):
		return tree.root.get_node("LobbyManager")
	return LobbyMgrScript.get_instance()

func _ready() -> void:
	_setup_audio()
	_setup_hud()
	
	var mgr = _get_mgr()
	if mgr:
		if not mgr.zone_updated.is_connected(_on_zone_updated):
			mgr.zone_updated.connect(_on_zone_updated)
		if not mgr.game_launching.is_connected(_on_game_launching):
			mgr.game_launching.connect(_on_game_launching)
		
	_update_hud_state()

func _setup_audio() -> void:
	_audio_player = AudioStreamPlayer.new()
	_audio_player.name = "LobbySFX"
	add_child(_audio_player)

func _play_sfx(frequency: float, duration: float, type: String = "sine") -> void:
	var sample_rate = 22050
	var total_samples = int(sample_rate * duration)
	var byte_data = PackedByteArray()
	byte_data.resize(total_samples * 2)
	
	for i in range(total_samples):
		var t = float(i) / float(sample_rate)
		var env = 1.0 - (float(i) / float(total_samples))
		var wave = sin(TAU * frequency * t)
		if type == "fanfare":
			wave = sin(TAU * frequency * t) * 0.7 + sin(TAU * frequency * 1.5 * t) * 0.3
		var val = clamp(int(wave * env * 24000.0), -32767, 32767)
		byte_data.encode_s16(i * 2, val)
		
	var stream = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.stereo = false
	stream.data = byte_data
	
	_audio_player.stream = stream
	_audio_player.play()

func _setup_hud() -> void:
	if not hud_layer:
		hud_layer = CanvasLayer.new()
		hud_layer.name = "LobbyHUD"
		add_child(hud_layer)
		
	var root = Control.new()
	root.name = "Root"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_layer.add_child(root)
	
	# --------------------------------------------------------------------------
	# A. TOP LEFT: ROBLOX TOPBAR ICONS [ ≡ ] [ 🗨️ ]
	# --------------------------------------------------------------------------
	var topbar_hbox = HBoxContainer.new()
	topbar_hbox.set_anchors_preset(Control.PRESET_TOP_LEFT)
	topbar_hbox.offset_left = 18
	topbar_hbox.offset_top = 14
	topbar_hbox.offset_right = 160
	topbar_hbox.offset_bottom = 54
	topbar_hbox.add_theme_constant_override("separation", 10)
	root.add_child(topbar_hbox)
	
	roblox_menu_btn = Button.new()
	roblox_menu_btn.text = "≡"
	roblox_menu_btn.custom_minimum_size = Vector2(40, 40)
	roblox_menu_btn.add_theme_font_size_override("font_size", 24)
	topbar_hbox.add_child(roblox_menu_btn)
	
	roblox_chat_btn = Button.new()
	roblox_chat_btn.text = "💬"
	roblox_chat_btn.custom_minimum_size = Vector2(40, 40)
	roblox_chat_btn.add_theme_font_size_override("font_size", 20)
	topbar_hbox.add_child(roblox_chat_btn)
	
	# --------------------------------------------------------------------------
	# B. LEFT SIDE BUTTONS: [📜 ЗАНЯТИЯ] and [⭐ МЕДАЛЬ]
	# --------------------------------------------------------------------------
	var left_vbox = VBoxContainer.new()
	left_vbox.set_anchors_preset(Control.PRESET_CENTER_LEFT)
	left_vbox.offset_left = 18
	left_vbox.offset_top = -140
	left_vbox.offset_right = 125
	left_vbox.offset_bottom = 60
	left_vbox.add_theme_constant_override("separation", 16)
	root.add_child(left_vbox)
	
	tasks_button = Button.new()
	tasks_button.text = "📜\nзанятия"
	tasks_button.custom_minimum_size = Vector2(65, 65)
	tasks_button.add_theme_font_size_override("font_size", 13)
	left_vbox.add_child(tasks_button)
	
	medal_button = Button.new()
	medal_button.text = "⭐"
	medal_button.custom_minimum_size = Vector2(65, 65)
	medal_button.add_theme_font_size_override("font_size", 30)
	left_vbox.add_child(medal_button)
	
	# --------------------------------------------------------------------------
	# C. BOTTOM LEFT: CYAN GEM COUNTER [ 💎 0  + ] (Matching Screenshot)
	# --------------------------------------------------------------------------
	gem_counter_panel = PanelContainer.new()
	gem_counter_panel.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	gem_counter_panel.offset_left = 18
	gem_counter_panel.offset_bottom = -18
	gem_counter_panel.offset_right = 145
	gem_counter_panel.offset_top = -74
	
	var gem_style = StyleBoxFlat.new()
	gem_style.bg_color = Color(0.04, 0.12, 0.22, 0.88)
	gem_style.corner_radius_top_left = 18
	gem_style.corner_radius_top_right = 18
	gem_style.corner_radius_bottom_left = 18
	gem_style.corner_radius_bottom_right = 18
	gem_style.border_width_left = 3
	gem_style.border_width_top = 3
	gem_style.border_width_right = 3
	gem_style.border_width_bottom = 3
	gem_style.border_color = Color(0.12, 0.75, 1.0, 0.95)
	gem_counter_panel.add_theme_stylebox_override("panel", gem_style)
	root.add_child(gem_counter_panel)
	
	var gem_hbox = HBoxContainer.new()
	gem_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	gem_hbox.add_theme_constant_override("separation", 8)
	gem_counter_panel.add_child(gem_hbox)
	
	var gem_icon = Label.new()
	gem_icon.text = "💎"
	gem_icon.add_theme_font_size_override("font_size", 28)
	gem_hbox.add_child(gem_icon)
	
	var gem_val = Label.new()
	gem_val.text = "0"
	gem_val.add_theme_font_size_override("font_size", 26)
	gem_val.add_theme_color_override("font_color", Color.WHITE)
	gem_hbox.add_child(gem_val)
	
	var plus_btn = Button.new()
	plus_btn.text = "+"
	plus_btn.custom_minimum_size = Vector2(28, 28)
	plus_btn.add_theme_font_size_override("font_size", 20)
	
	var plus_style = StyleBoxFlat.new()
	plus_style.bg_color = Color(0.15, 0.80, 0.30)
	plus_style.corner_radius_top_left = 6
	plus_style.corner_radius_top_right = 6
	plus_style.corner_radius_bottom_left = 6
	plus_style.corner_radius_bottom_right = 6
	plus_btn.add_theme_stylebox_override("normal", plus_style)
	plus_btn.add_theme_stylebox_override("hover", plus_style)
	plus_btn.add_theme_color_override("font_color", Color.WHITE)
	gem_hbox.add_child(plus_btn)
	
	# --------------------------------------------------------------------------
	# D. TELEPORTATION QUEUE HUD (Appears when player enters red zone)
	# --------------------------------------------------------------------------
	active_card = PanelContainer.new()
	active_card.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	active_card.offset_left = 180
	active_card.offset_right = -180
	active_card.offset_top = -195
	active_card.offset_bottom = -25
	active_card.visible = false
	
	var card_style = StyleBoxFlat.new()
	card_style.bg_color = Color(0.06, 0.04, 0.08, 0.94)
	card_style.corner_radius_bottom_left = 16
	card_style.corner_radius_bottom_right = 16
	card_style.corner_radius_top_left = 16
	card_style.corner_radius_top_right = 16
	card_style.border_width_left = 3
	card_style.border_width_top = 3
	card_style.border_width_right = 3
	card_style.border_width_bottom = 3
	card_style.border_color = Color(1.0, 0.25, 0.2, 0.9)
	active_card.add_theme_stylebox_override("panel", card_style)
	root.add_child(active_card)
	
	var card_vbox = VBoxContainer.new()
	card_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	card_vbox.add_theme_constant_override("separation", 6)
	active_card.add_child(card_vbox)
	
	var header_hbox = HBoxContainer.new()
	header_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	header_hbox.add_theme_constant_override("separation", 15)
	card_vbox.add_child(header_hbox)
	
	card_title = Label.new()
	card_title.text = "🔥 ТЕЛЕПОРТАЦИЯ В ЛЕС"
	card_title.add_theme_font_size_override("font_size", 22)
	card_title.add_theme_color_override("font_color", Color(1.0, 0.35, 0.2))
	header_hbox.add_child(card_title)
	
	card_host_badge = Label.new()
	card_host_badge.text = "👑 ВЫ ХОСТ (СТАРТ В ЛЮБОЙ МОМЕНТ)"
	card_host_badge.add_theme_font_size_override("font_size", 16)
	card_host_badge.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2))
	header_hbox.add_child(card_host_badge)
	
	card_capacity = Label.new()
	card_capacity.text = "👥 В очереди: 1 / 5"
	card_capacity.add_theme_font_size_override("font_size", 18)
	card_capacity.add_theme_color_override("font_color", Color(0.3, 1.0, 0.5))
	header_hbox.add_child(card_capacity)
	
	card_progress = ProgressBar.new()
	card_progress.max_value = 5.0
	card_progress.value = 1.0
	card_progress.custom_minimum_size = Vector2(360, 12)
	card_progress.show_percentage = false
	card_vbox.add_child(card_progress)
	
	card_desc = Label.new()
	card_desc.text = "Нажмите [E] или [ENTER] для старта экспедиции в лес!"
	card_desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	card_desc.add_theme_font_size_override("font_size", 13)
	card_desc.add_theme_color_override("font_color", Color(0.85, 0.85, 0.9))
	card_vbox.add_child(card_desc)
	
	var btn_hbox = HBoxContainer.new()
	btn_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_hbox.add_theme_constant_override("separation", 12)
	card_vbox.add_child(btn_hbox)
	
	btn_start_game = Button.new()
	btn_start_game.text = "🚀 НАЧАТЬ ИГРУ [E / ENTER]"
	btn_start_game.custom_minimum_size = Vector2(280, 44)
	btn_start_game.add_theme_font_size_override("font_size", 16)
	btn_start_game.pressed.connect(_on_start_game_pressed)
	btn_hbox.add_child(btn_start_game)
	
	btn_add_bot = Button.new()
	btn_add_bot.text = "+ Игрок"
	btn_add_bot.custom_minimum_size = Vector2(90, 40)
	btn_add_bot.pressed.connect(_on_add_bot_pressed)
	btn_hbox.add_child(btn_add_bot)
	
	btn_remove_bot = Button.new()
	btn_remove_bot.text = "- Игрок"
	btn_remove_bot.custom_minimum_size = Vector2(80, 40)
	btn_remove_bot.pressed.connect(_on_remove_bot_pressed)
	btn_hbox.add_child(btn_remove_bot)
	
	btn_fill_5 = Button.new()
	btn_fill_5.text = "Заполнить 5/5"
	btn_fill_5.custom_minimum_size = Vector2(110, 40)
	btn_fill_5.pressed.connect(_on_fill_5_pressed)
	btn_hbox.add_child(btn_fill_5)
	
	btn_leave_zone = Button.new()
	btn_leave_zone.text = "🚪 ВЫЙТИ [Q]"
	btn_leave_zone.custom_minimum_size = Vector2(120, 44)
	btn_leave_zone.add_theme_font_size_override("font_size", 15)
	
	var exit_style = StyleBoxFlat.new()
	exit_style.bg_color = Color(0.72, 0.12, 0.16, 0.95)
	exit_style.corner_radius_top_left = 8
	exit_style.corner_radius_top_right = 8
	exit_style.corner_radius_bottom_left = 8
	exit_style.corner_radius_bottom_right = 8
	btn_leave_zone.add_theme_stylebox_override("normal", exit_style)
	btn_leave_zone.add_theme_stylebox_override("hover", exit_style)
	btn_leave_zone.pressed.connect(_on_leave_zone_pressed)
	btn_hbox.add_child(btn_leave_zone)
	
	# Transition Overlay
	launch_overlay = ColorRect.new()
	launch_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	launch_overlay.color = Color(0, 0, 0, 0)
	launch_overlay.visible = false
	root.add_child(launch_overlay)
	
	var l_vbox = VBoxContainer.new()
	l_vbox.set_anchors_preset(Control.PRESET_CENTER)
	launch_overlay.add_child(l_vbox)
	
	launch_spinner = Label.new()
	launch_spinner.text = "🔥"
	launch_spinner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	launch_spinner.add_theme_font_size_override("font_size", 54)
	l_vbox.add_child(launch_spinner)
	
	launch_label = Label.new()
	launch_label.text = "ТЕЛЕПОРТАЦИЯ В НОЧНОЙ ЛЕС...\nВысадка отряда выживших!"
	launch_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	launch_label.add_theme_font_size_override("font_size", 24)
	launch_label.add_theme_color_override("font_color", Color(1.0, 0.9, 0.5))
	l_vbox.add_child(launch_label)

func _mark_input_handled() -> void:
	if is_inside_tree():
		var vp = get_viewport()
		if vp:
			vp.set_input_as_handled()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_E or event.keycode == KEY_ENTER:
			var mgr = _get_mgr()
			if mgr.current_zone_id > 0 and mgr.is_player_host(mgr.current_zone_id):
				_mark_input_handled()
				_on_start_game_pressed()
				return
		elif event.keycode == KEY_Q or event.keycode == KEY_BACKSPACE:
			var mgr = _get_mgr()
			if mgr.current_zone_id > 0:
				_mark_input_handled()
				_on_leave_zone_pressed()
				return

func _process(delta: float) -> void:
	if _is_counting_down:
		_countdown_time_left -= delta
		if btn_start_game:
			btn_start_game.text = "🚀 ОТПРАВЛЕНИЕ: %d..." % max(1, int(ceil(_countdown_time_left)))
		if _countdown_time_left <= 0.0:
			_is_counting_down = false
			var mgr = _get_mgr()
			var zid = mgr.current_zone_id
			if zid > 0 and mgr.is_player_host(zid):
				_play_sfx(523.25, 0.6, "fanfare")
				mgr.start_game(zid)

func _on_start_game_pressed() -> void:
	var mgr = _get_mgr()
	var zid = mgr.current_zone_id
	if zid <= 0:
		return
	if not mgr.is_player_host(zid):
		return
	if _is_counting_down:
		_is_counting_down = false
		_play_sfx(523.25, 0.6, "fanfare")
		mgr.start_game(zid)
		return
	_is_counting_down = true
	_countdown_time_left = COUNTDOWN_DURATION
	_play_sfx(660.0, 0.15)

func _on_add_bot_pressed() -> void:
	var mgr = _get_mgr()
	var zid = mgr.current_zone_id
	if zid > 0:
		var ok = mgr.add_simulated_bot(zid)
		if ok:
			_play_sfx(720.0, 0.06)

func _on_remove_bot_pressed() -> void:
	var mgr = _get_mgr()
	var zid = mgr.current_zone_id
	if zid > 0:
		var ok = mgr.remove_simulated_bot(zid)
		if ok:
			_play_sfx(350.0, 0.06)

func _on_fill_5_pressed() -> void:
	var mgr = _get_mgr()
	var zid = mgr.current_zone_id
	if zid > 0:
		mgr.fill_with_bots(zid)
		_play_sfx(880.0, 0.12)

func _on_leave_zone_pressed() -> void:
	if _is_counting_down:
		_is_counting_down = false
		_countdown_time_left = 0.0
	var mgr = _get_mgr()
	var zid = mgr.current_zone_id
	if zid > 0:
		var zone_node = find_child("Zone_%d" % zid, true, false)
		if zone_node and zone_node.has_method("exit_zone"):
			zone_node.exit_zone()
		else:
			mgr.leave_zone(zid, mgr.current_player_name)
	_play_sfx(320.0, 0.08)
	_update_hud_state()

func _on_zone_updated(_zid: int) -> void:
	_update_hud_state()

func _on_game_launching(_zid: int, _party: Array) -> void:
	if launch_overlay:
		launch_overlay.visible = true
		launch_overlay.color = Color(0, 0, 0, 0.95)

func _update_hud_state() -> void:
	var mgr = _get_mgr()
	var zid = mgr.current_zone_id
	if zid <= 0:
		if active_card:
			active_card.visible = false
		return
		
	if active_card:
		active_card.visible = true
		
	var z = mgr.get_zone(zid)
	if z.is_empty():
		return
		
	var is_host = mgr.is_player_host(zid)
	var count = z.players.size()
	
	card_title.text = z.name.to_upper()
	card_title.add_theme_color_override("font_color", z.color)
	card_capacity.text = "👥 В очереди: %d / %d" % [count, z.max_players]
	card_progress.max_value = z.max_players
	card_progress.value = count
	
	if is_host:
		card_host_badge.text = "👑 ВЫ ХОСТ (СТАРТ В ЛЮБОЙ МОМЕНТ)"
		btn_start_game.disabled = false
		btn_start_game.text = "🚀 НАЧАТЬ ИГРУ [E / ENTER]"
	else:
		card_host_badge.text = "⏳ ОЖИДАНИЕ ХОСТА: %s" % z.host
		btn_start_game.disabled = true
		btn_start_game.text = "ОЖИДАНИЕ ХОСТА..."
		
	btn_add_bot.disabled = (count >= z.max_players)
	btn_fill_5.disabled = (count >= z.max_players)
