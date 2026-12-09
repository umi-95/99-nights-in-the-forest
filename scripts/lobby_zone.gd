extends Node3D
class_name LobbyZone

# ==============================================================================
# LOBBY ZONE CONTROLLER
# Physical 3D staging pad for up to 10 players.
# Enforces:
#  1. Counting local player and syncing with 3D hologram & HUD.
#  2. Barrier & physical containment: player CANNOT leave pad by walking
#     until they explicitly press EXIT / [Q]!
# ==============================================================================

@export var zone_id: int = 1
@export var zone_name: String = "Зона 1: Одиночка / Дуо"
@export var zone_color: Color = Color(0.0, 0.9, 1.0)
@export var pad_radius: float = 3.6

# Node references
var area: Area3D = null
var pad_mesh: MeshInstance3D = null
var ring_mesh: MeshInstance3D = null
var beam_mesh: MeshInstance3D = null
var barrier_mesh: MeshInstance3D = null
var spot_light: SpotLight3D = null
var omni_light: OmniLight3D = null

# 3D Billboard Labels
var title_label: Label3D = null
var count_label: Label3D = null
var host_label: Label3D = null
var status_label: Label3D = null
var start_hint_label: Label3D = null
var barrier_status_3d: Label3D = null

# Avatars Container
var avatars_root: Node3D = null
var bacon_scene: PackedScene = preload("res://scenes/player/bacon_character.tscn")

# Containment & Barrier State
var _is_player_contained: bool = false
var _contained_player: CharacterBody3D = null

var _ring_material: StandardMaterial3D = null
var _pad_material: StandardMaterial3D = null
var _barrier_material: StandardMaterial3D = null

const LobbyMgrScript = preload("res://scripts/lobby_manager.gd")

func _get_mgr() -> Node:
	var tree = get_tree() if is_inside_tree() else null
	if tree and tree.root and tree.root.has_node("LobbyManager"):
		return tree.root.get_node("LobbyManager")
	return LobbyMgrScript.get_instance()

func _ready() -> void:
	if not area:
		_setup_visuals_and_area()
		_setup_3d_billboard()
		_setup_avatars_root()
	
	var mgr = _get_mgr()
	if mgr:
		if not mgr.zone_updated.is_connected(_on_zone_updated):
			mgr.zone_updated.connect(_on_zone_updated)
		if not mgr.game_launching.is_connected(_on_game_launching):
			mgr.game_launching.connect(_on_game_launching)
		_update_display()

func _setup_visuals_and_area() -> void:
	# 1. Main Base Pad (Cylinder)
	pad_mesh = MeshInstance3D.new()
	pad_mesh.name = "PadBase"
	var cyl = CylinderMesh.new()
	cyl.top_radius = pad_radius * 0.5
	cyl.bottom_radius = pad_radius * 0.5 + 0.1
	cyl.height = 0.15
	pad_mesh.mesh = cyl
	pad_mesh.position.y = 0.075
	
	_pad_material = StandardMaterial3D.new()
	_pad_material.albedo_color = Color(0.12, 0.14, 0.18)
	_pad_material.roughness = 0.4
	_pad_material.metallic = 0.5
	_pad_material.emission_enabled = true
	_pad_material.emission = zone_color * 0.25
	pad_mesh.material_override = _pad_material
	add_child(pad_mesh)
	
	# 2. Outer Glowing Ring
	ring_mesh = MeshInstance3D.new()
	ring_mesh.name = "GlowRing"
	var ring_cyl = CylinderMesh.new()
	ring_cyl.top_radius = pad_radius * 0.5 + 0.08
	ring_cyl.bottom_radius = pad_radius * 0.5 + 0.08
	ring_cyl.height = 0.18
	ring_mesh.mesh = ring_cyl
	ring_mesh.position.y = 0.09
	
	_ring_material = StandardMaterial3D.new()
	_ring_material.albedo_color = zone_color
	_ring_material.emission_enabled = true
	_ring_material.emission = zone_color
	_ring_material.emission_energy_multiplier = 2.8
	ring_mesh.material_override = _ring_material
	add_child(ring_mesh)
	
	# 3. Transparent Light Pillar / Beam
	beam_mesh = MeshInstance3D.new()
	beam_mesh.name = "LightBeam"
	var beam_cyl = CylinderMesh.new()
	beam_cyl.top_radius = pad_radius * 0.48
	beam_cyl.bottom_radius = pad_radius * 0.48
	beam_cyl.height = 3.6
	beam_mesh.mesh = beam_cyl
	beam_mesh.position.y = 1.8
	
	var beam_mat = StandardMaterial3D.new()
	beam_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	beam_mat.albedo_color = Color(zone_color.r, zone_color.g, zone_color.b, 0.08)
	beam_mat.emission_enabled = true
	beam_mat.emission = zone_color
	beam_mat.emission_energy_multiplier = 0.8
	beam_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	beam_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	beam_mesh.material_override = beam_mat
	add_child(beam_mesh)
	
	# 4. Physical Holographic Forcefield Barrier (Active when player is in zone)
	barrier_mesh = MeshInstance3D.new()
	barrier_mesh.name = "ForcefieldBarrier"
	var b_cyl = CylinderMesh.new()
	b_cyl.top_radius = pad_radius * 0.49
	b_cyl.bottom_radius = pad_radius * 0.49
	b_cyl.height = 2.6
	barrier_mesh.mesh = b_cyl
	barrier_mesh.position.y = 1.3
	
	_barrier_material = StandardMaterial3D.new()
	_barrier_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_barrier_material.albedo_color = Color(zone_color.r, zone_color.g, zone_color.b, 0.28)
	_barrier_material.emission_enabled = true
	_barrier_material.emission = zone_color
	_barrier_material.emission_energy_multiplier = 2.2
	_barrier_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	barrier_mesh.material_override = _barrier_material
	barrier_mesh.visible = false
	add_child(barrier_mesh)
	
	# 5. Light Sources
	spot_light = SpotLight3D.new()
	spot_light.name = "CeilingSpot"
	spot_light.position = Vector3(0, 5.5, 0)
	spot_light.rotation_degrees = Vector3(-90, 0, 0)
	spot_light.spot_range = 8.0
	spot_light.spot_angle = 38.0
	spot_light.light_color = zone_color
	spot_light.light_energy = 2.5
	add_child(spot_light)
	
	omni_light = OmniLight3D.new()
	omni_light.name = "FloorGlow"
	omni_light.position = Vector3(0, 0.5, 0)
	omni_light.omni_range = 3.8
	omni_light.light_color = zone_color
	omni_light.light_energy = 1.6
	add_child(omni_light)
	
	# 6. Area3D Detection
	area = Area3D.new()
	area.name = "ZoneArea"
	var col = CollisionShape3D.new()
	var col_shape = CylinderShape3D.new()
	col_shape.radius = pad_radius * 0.5
	col_shape.height = 3.2
	col.shape = col_shape
	col.position.y = 1.6
	area.add_child(col)
	add_child(area)
	
	area.body_entered.connect(_on_body_entered)
	area.body_exited.connect(_on_body_exited)

func _setup_3d_billboard() -> void:
	var board_root = Node3D.new()
	board_root.name = "HoloBillboard"
	board_root.position = Vector3(0, 4.0, 0)
	add_child(board_root)
	
	# Background plate
	var plate = MeshInstance3D.new()
	var p_mesh = QuadMesh.new()
	p_mesh.size = Vector2(3.8, 2.2)
	plate.mesh = p_mesh
	var p_mat = StandardMaterial3D.new()
	p_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	p_mat.albedo_color = Color(0.04, 0.06, 0.1, 0.88)
	p_mat.emission_enabled = true
	p_mat.emission = zone_color * 0.15
	p_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	plate.material_override = p_mat
	board_root.add_child(plate)
	
	# 3D Text Labels
	title_label = Label3D.new()
	title_label.position = Vector3(0, 0.72, 0.02)
	title_label.text = zone_name.to_upper()
	title_label.font_size = 38
	title_label.modulate = zone_color
	title_label.outline_render_priority = 1
	title_label.outline_modulate = Color.BLACK
	title_label.outline_size = 4
	board_root.add_child(title_label)
	
	count_label = Label3D.new()
	count_label.position = Vector3(0, 0.32, 0.02)
	count_label.text = "👥 0 / 5 ИГРОКОВ"
	count_label.font_size = 36
	count_label.modulate = Color(1.0, 1.0, 1.0)
	board_root.add_child(count_label)
	
	host_label = Label3D.new()
	host_label.position = Vector3(0, -0.06, 0.02)
	host_label.text = "👑 Хост: Свободно (Встаньте, чтобы создать)"
	host_label.font_size = 24
	host_label.modulate = Color(1.0, 0.85, 0.3)
	board_root.add_child(host_label)
	
	status_label = Label3D.new()
	status_label.position = Vector3(0, -0.40, 0.02)
	status_label.text = "🟢 СВОБОДНО ДЛЯ ВХОДА"
	status_label.font_size = 22
	status_label.modulate = Color(0.3, 1.0, 0.4)
	board_root.add_child(status_label)
	
	start_hint_label = Label3D.new()
	start_hint_label.position = Vector3(0, -0.70, 0.02)
	start_hint_label.text = "ХОСТ МОЖЕТ НАЧАТЬ В ЛЮБУЮ МИНУТУ [E]"
	start_hint_label.font_size = 20
	start_hint_label.modulate = Color(0.9, 0.9, 0.9)
	board_root.add_child(start_hint_label)
	
	barrier_status_3d = Label3D.new()
	barrier_status_3d.position = Vector3(0, -0.95, 0.02)
	barrier_status_3d.text = "🔒 БАРЬЕР АКТИВЕН • ВЫХОД ЧЕРЕЗ КНОПКУ EXIT"
	barrier_status_3d.font_size = 18
	barrier_status_3d.modulate = Color(1.0, 0.35, 0.35)
	barrier_status_3d.visible = false
	board_root.add_child(barrier_status_3d)

func _setup_avatars_root() -> void:
	avatars_root = Node3D.new()
	avatars_root.name = "PartyAvatars"
	add_child(avatars_root)

func _process(delta: float) -> void:
	var t = Time.get_ticks_msec() * 0.001
	if beam_mesh:
		beam_mesh.material_override.emission_energy_multiplier = 0.7 + sin(t * 2.5 + zone_id) * 0.25
	if ring_mesh:
		_ring_material.emission_energy_multiplier = 2.4 + sin(t * 3.0 + zone_id * 1.5) * 0.8
	if barrier_mesh and barrier_mesh.visible:
		_barrier_material.emission_energy_multiplier = 1.9 + sin(t * 4.0) * 0.5

# ==============================================================================
# PHYSICAL CONTAINMENT
# Restricts player strictly inside pad boundary until explicit Exit!
# ==============================================================================
func _physics_process(_delta: float) -> void:
	if _is_player_contained and _contained_player and is_instance_valid(_contained_player):
		var pad_pos = global_position if is_inside_tree() else position
		var p_pos = _contained_player.global_position if _contained_player.is_inside_tree() else _contained_player.position
		var offset = Vector2(p_pos.x - pad_pos.x, p_pos.z - pad_pos.z)
		var max_r = (pad_radius * 0.5) - 0.25 # ~1.55m inside pad circle
		
		if offset.length() > max_r:
			var clamped = offset.normalized() * max_r
			if _contained_player.is_inside_tree():
				_contained_player.global_position.x = pad_pos.x + clamped.x
				_contained_player.global_position.z = pad_pos.z + clamped.y
			else:
				_contained_player.position.x = pad_pos.x + clamped.x
				_contained_player.position.z = pad_pos.z + clamped.y
			_contained_player.velocity = Vector3.ZERO

func _is_player_node(body: Node) -> bool:
	if not body:
		return false
	if body.is_in_group("player"):
		return true
	if body.name == "Player" or body.name.begins_with("Player"):
		return true
	if body is CharacterBody3D and (body.has_method("capture_mouse") or body.has_method("take_damage")):
		return true
	return false

func _on_body_entered(body: Node3D) -> void:
	if not _is_player_node(body):
		return
	if _is_player_contained:
		return
		
	var mgr = _get_mgr()
	if not mgr.can_join_zone(zone_id):
		_show_full_rejection()
		var push = (body.global_position - global_position).normalized()
		push.y = 0.0
		body.global_position += push * 1.5
		return
		
	_contained_player = body as CharacterBody3D
	_is_player_contained = true
	
	if barrier_mesh:
		barrier_mesh.visible = true
	if barrier_status_3d:
		barrier_status_3d.visible = true
		
	# Join local player!
	var ok = mgr.join_zone(zone_id, mgr.current_player_name)
	if ok:
		_update_display()

func enter_zone(body: CharacterBody3D) -> void:
	_on_body_entered(body)

func _on_body_exited(_body: Node3D) -> void:
	# DO NOT remove player on body_exited!
	# The player stays contained inside the zone until they press EXIT!
	pass

# ==============================================================================
# EXPLICIT EXIT MECHANISM
# Only called when player clicks EXIT button in HUD or presses [Q] / [Backspace]
# ==============================================================================
func exit_zone() -> void:
	if not _is_player_contained:
		return
		
	var mgr = _get_mgr()
	mgr.leave_zone(zone_id, mgr.current_player_name)
	
	_is_player_contained = false
	if barrier_mesh:
		barrier_mesh.visible = false
	if barrier_status_3d:
		barrier_status_3d.visible = false
		
	if _contained_player and is_instance_valid(_contained_player):
		# Place player 2.6m in front of the pad onto the lobby floor
		var exit_pos = (global_position if is_inside_tree() else position) + Vector3(0, 0.1, 2.6)
		if _contained_player.is_inside_tree():
			_contained_player.global_position = exit_pos
		else:
			_contained_player.position = exit_pos
		_contained_player = null
		
	_update_display()

func _show_full_rejection() -> void:
	if status_label:
		status_label.text = "⛔ ЗОНА ЗАПОЛНЕНА (10/10)!"
		status_label.modulate = Color(1.0, 0.1, 0.1)

func _on_zone_updated(updated_zone_id: int) -> void:
	if updated_zone_id == zone_id:
		_update_display()
		_update_party_avatars()

func _on_game_launching(launch_zone_id: int, _party: Array) -> void:
	if launch_zone_id == zone_id:
		if status_label:
			status_label.text = "🚀 ЭКСПЕДИЦИЯ НАЧИНАЕТСЯ..."
			status_label.modulate = Color(1.0, 0.8, 0.1)

func _update_display() -> void:
	var z = _get_mgr().get_zone(zone_id)
	if z.is_empty():
		return
		
	var count = z.players.size()
	var max_cap = z.max_players
	var host_name = z.host
	
	if count_label:
		count_label.text = "👥 %d / %d ИГРОКОВ" % [count, max_cap]
		if count >= max_cap:
			count_label.modulate = Color(1.0, 0.2, 0.2)
		elif count > 0:
			count_label.modulate = zone_color
		else:
			count_label.modulate = Color(0.9, 0.9, 0.9)
			
	if host_label:
		if host_name != "":
			host_label.text = "👑 Создатель (Хост): %s" % host_name
			host_label.modulate = Color(1.0, 0.85, 0.25)
		else:
			host_label.text = "🟢 Свободно (Встаньте, чтобы создать комнату)"
			host_label.modulate = Color(0.6, 0.85, 0.6)
			
	if status_label:
		if count >= max_cap:
			status_label.text = "🔴 МАКСИМУМ ИГРОКОВ (%d/%d)" % [count, max_cap]
			status_label.modulate = Color(1.0, 0.2, 0.2)
		elif count > 0:
			status_label.text = "🟡 ОЖИДАНИЕ ХОСТА (СТАРТ В ЛЮБОЙ МОМЕНТ)"
			status_label.modulate = Color(1.0, 0.85, 0.2)
		else:
			status_label.text = "🟢 СВОБОДНАЯ ЗОНА"
			status_label.modulate = Color(0.3, 1.0, 0.5)
			
	if start_hint_label:
		if count > 0:
			start_hint_label.text = "ХОСТ МОЖЕТ НАЧАТЬ В ЛЮБУЮ МИНУТУ [E]"
			start_hint_label.modulate = Color(1.0, 1.0, 1.0)
		else:
			start_hint_label.text = "ВСТАНЬТЕ НА ПЛАТФОРМУ ДЛЯ СОЗДАНИЯ"
			start_hint_label.modulate = Color(0.7, 0.7, 0.7)

func _update_party_avatars() -> void:
	if not avatars_root:
		return
		
	# Clean existing bot avatars
	for child in avatars_root.get_children():
		child.queue_free()
		
	var z = _get_mgr().get_zone(zone_id)
	if z.is_empty():
		return
		
	var players = z.players
	var num = players.size()
	if num <= 0:
		return
		
	var ring_r = pad_radius * 0.32
	for i in range(num):
		var p_data = players[i]
		# Do not duplicate local player model if standing on pad
		if not p_data.is_bot and _is_player_contained:
			continue
			
		var angle = (float(i) / float(max(1, num))) * TAU
		var x = cos(angle) * ring_r
		var z_pos = sin(angle) * ring_r
		
		var char_node = bacon_scene.instantiate()
		char_node.position = Vector3(x, 0.15, z_pos)
		char_node.scale = Vector3(0.65, 0.65, 0.65)
		char_node.rotation.y = atan2(-x, -z_pos)
		
		var nametag = Label3D.new()
		nametag.position = Vector3(0, 1.8, 0)
		if p_data.is_host:
			nametag.text = "👑 %s\n[ХОСТ]" % p_data.name
			nametag.modulate = Color(1.0, 0.85, 0.2)
		else:
			nametag.text = p_data.name
			nametag.modulate = Color(0.9, 0.9, 0.9)
		nametag.font_size = 20
		nametag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		char_node.add_child(nametag)
		
		avatars_root.add_child(char_node)
