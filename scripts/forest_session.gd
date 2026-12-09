extends Node

# One host simulates the forest, both players and all inventory transactions.
# The guest receives its own camera and HUD from a viewport in the same World3D.
const PORT := 7089
const MENU := "res://scenes/lobby/network_menu.tscn"
const FOREST := "res://scenes/forest_map.tscn"
const FRAME_SIZE := Vector2i(960, 540)
const KEYS := [KEY_W, KEY_A, KEY_S, KEY_D, KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT,
	KEY_SPACE, KEY_SHIFT, KEY_F, KEY_E, KEY_T, KEY_BACKSPACE, KEY_1, KEY_2,
	KEY_3, KEY_4, KEY_5, KEY_6, KEY_7]
var notice := ""
var view: SubViewport
var guest: CharacterBody3D
var guest_id := 0
var screen: TextureRect
var display_texture: ImageTexture
var frame_time := 0.0
var mouse_delta := Vector2.ZERO
var hosting := false
var watching := false

func _ready() -> void:
	multiplayer.peer_connected.connect(_peer_connected)
	multiplayer.peer_disconnected.connect(_peer_disconnected)
	multiplayer.connected_to_server.connect(_connected)
	multiplayer.connection_failed.connect(_leave.bind("Не удалось подключиться. Проверьте IP хоста."))
	multiplayer.server_disconnected.connect(_leave.bind("Хост закрыл игру."))
	get_tree().scene_changed.connect(_scene_changed)

func host_game() -> Error:
	var peer := ENetMultiplayerPeer.new()
	var error := peer.create_server(PORT, 1)
	if error != OK:
		return error
	multiplayer.multiplayer_peer = peer
	hosting = true
	GameMatchManager.start_match()
	return get_tree().change_scene_to_file(FOREST)

func join_game(address: String) -> Error:
	var peer := ENetMultiplayerPeer.new()
	var error := peer.create_client(address.strip_edges(), PORT)
	if error == OK:
		multiplayer.multiplayer_peer = peer
	return error

func _scene_changed() -> void:
	if hosting:
		if get_tree().current_scene.scene_file_path != FOREST:
			_close()
		elif guest_id:
			_spawn_guest()

func _peer_connected(id: int) -> void:
	if hosting:
		guest_id = id
		if get_tree().current_scene and get_tree().current_scene.scene_file_path == FOREST:
			_spawn_guest()

func _spawn_guest() -> void:
	if is_instance_valid(view):
		return
	var world := get_tree().current_scene
	view = SubViewport.new()
	view.size = FRAME_SIZE
	view.world_3d = get_viewport().world_3d
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	world.add_child(view)
	guest = load("res://scenes/player/player.tscn").instantiate()
	guest.set_meta("remote_control", true)
	guest.name = "Guest"
	guest.position = world.get_node("Player").position + Vector3(2, 0.5, 0)
	view.add_child(guest)

func _peer_disconnected(id: int) -> void:
	if id == guest_id:
		if is_instance_valid(guest) and guest._is_dragging_item:
			guest._stop_dragging_item()
		guest_id = 0
		if is_instance_valid(view):
			view.queue_free()
		view = null
		guest = null

func _connected() -> void:
	watching = true
	screen = TextureRect.new()
	screen.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	screen.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen.modulate = Color.BLACK
	var layer := CanvasLayer.new()
	layer.name = "GuestDisplay"
	layer.layer = 100
	add_child(layer)
	layer.add_child(screen)
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _close() -> void:
	hosting = false
	watching = false
	guest_id = 0
	if multiplayer.multiplayer_peer:
		multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	if is_instance_valid(view):
		view.queue_free()
	view = null
	guest = null
	if has_node("GuestDisplay"):
		$GuestDisplay.queue_free()
	screen = null
	display_texture = null
	mouse_delta = Vector2.ZERO

func _leave(message: String) -> void:
	_close()
	notice = message
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().change_scene_to_file(MENU)

func _input(event: InputEvent) -> void:
	if not watching:
		return
	get_viewport().set_input_as_handled()
	if event is InputEventKey and not event.echo:
		if event.keycode == KEY_L and event.pressed:
			_leave("")
		elif event.keycode in KEYS:
			key_input.rpc_id(1, event.keycode, event.pressed)
	elif event is InputEventMouseMotion:
		mouse_delta += event.relative
	elif event is InputEventMouseButton:
		mouse_input.rpc_id(1, event.button_index, event.pressed)

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and watching:
		for key in KEYS:
			key_input.rpc_id(1, key, false)
		mouse_input.rpc_id(1, MOUSE_BUTTON_LEFT, false)
		mouse_input.rpc_id(1, MOUSE_BUTTON_RIGHT, false)

func _process(delta: float) -> void:
	if watching and mouse_delta != Vector2.ZERO:
		look.rpc_id(1, mouse_delta)
		mouse_delta = Vector2.ZERO
	if not hosting or not is_instance_valid(view) or not guest_id:
		return
	frame_time += delta
	if frame_time < 1.0 / 20.0 or DisplayServer.get_name() == "headless":
		return
	frame_time = 0.0
	var frame := view.get_texture().get_image()
	if frame and not frame.is_empty():
		show_frame.rpc_id(guest_id, frame.save_jpg_to_buffer(0.60))

@rpc("authority", "call_remote", "unreliable_ordered", 1)
func show_frame(bytes: PackedByteArray) -> void:
	if not watching or not is_instance_valid(screen):
		return
	var img := Image.new()
	if img.load_jpg_from_buffer(bytes) == OK:
		if display_texture == null:
			display_texture = ImageTexture.create_from_image(img)
			screen.texture = display_texture
			screen.modulate = Color.WHITE
		else:
			display_texture.update(img)

func _from_guest() -> bool:
	return hosting and is_instance_valid(guest) and multiplayer.get_remote_sender_id() == guest_id

@rpc("any_peer", "reliable")
func key_input(key: int, pressed: bool) -> void:
	if not _from_guest() or key not in KEYS:
		return
	guest.remote_keys[key] = pressed
	var event := InputEventKey.new()
	event.keycode = key
	event.pressed = pressed
	view.push_input(event, true)

@rpc("any_peer", "reliable")
func mouse_input(button: int, pressed: bool) -> void:
	if not _from_guest() or button not in [1, 2, 4, 5]:
		return
	var event := InputEventMouseButton.new()
	event.button_index = button
	event.pressed = pressed
	event.position = Vector2(FRAME_SIZE) * 0.5
	view.push_input(event, true)

@rpc("any_peer", "call_remote", "unreliable_ordered", 2)
func look(motion: Vector2) -> void:
	if _from_guest() and motion.is_finite():
		var event := InputEventMouseMotion.new()
		event.relative = motion.limit_length(2000)
		view.push_input(event, true)
