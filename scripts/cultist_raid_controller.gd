extends Node3D
class_name CultistRaidController

# ==============================================================================
# CULTIST RAID CONTROLLER («Набег культистов на лагерь»)
# Rules from Russian Wiki:
# • 1-я осада: на 4-ю физическую ночь (независимо от экранного дня!)
# • Ритм осад: каждые 4 физических цикла (ночи 4, 8, 12...)
# • Днём перед осадой: предупреждение всей команде.
# • Ночью: спавн культистов ближнего боя и арбалетчиков за пределами лагеря.
# • Защита костра от Оленя ПРОПУСКАЕТ культистов (огонь их не останавливает).
# • Если на рассвете остались враги: костёр расходует топливо быстрее.
# • После гибели последнего врага: выпадает «Камень культистов» (Cultist Stone)!
# ==============================================================================

signal raid_started(raid_id: int, enemy_count: int)
signal raid_defeated(raid_id: int)

@export var raid_interval_cycles: int = 4
var current_raid_id: int = 0
var is_raid_active: bool = false
var active_cultists: Array = []
var _warned_for_upcoming_raid: bool = false

func _ready() -> void:
	add_to_group("raid_controllers")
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

func _on_day_started(_day_num: int) -> void:
	var dn = get_tree().get_first_node_in_group("day_night") as DayNightCycle if is_inside_tree() else null
	var cycle = dn.physical_cycle_count if dn else 1

	# Warn during daytime before raid night
	if cycle % raid_interval_cycles == 0 and not _warned_for_upcoming_raid:
		_warned_for_upcoming_raid = true
		_notify_group("⚠️ ВНИМАНИЕ! Ночью ожидается набег культистов на лагерь! Готовьте оружие и стены.", 5.0)

	# If raid enemies survived into dawn, accelerate campfire fuel burn until cleared!
	if is_raid_active and active_cultists.size() > 0:
		_accelerate_campfire_fuel_burn(true)

func _on_night_started(_day_num: int) -> void:
	var dn = get_tree().get_first_node_in_group("day_night") as DayNightCycle if is_inside_tree() else null
	var cycle = dn.physical_cycle_count if dn else 1

	if cycle % raid_interval_cycles == 0:
		start_raid(cycle)
		_warned_for_upcoming_raid = false

func start_raid(cycle: int) -> void:
	is_raid_active = true
	current_raid_id += 1
	active_cultists.clear()

	var wave_size = 3 + (cycle / 4) # Base 3 enemies + scaling
	_notify_group("⚔️ КУЛЬТИСТЫ АТАКУЮТ ЛАГЕРЬ! Защищайте костёр!", 5.0)

	var parent_map = get_parent() if get_parent() else get_tree().current_scene
	var spawn_center = global_position

	for i in range(wave_size):
		var angle = randf_range(0, TAU)
		var dist = randf_range(25.0, 35.0)
		var spawn_pos = spawn_center + Vector3(cos(angle), 0, sin(angle)) * dist
		spawn_pos.y = 0.0

		var cultist = _spawn_cultist(i % 2 == 1, spawn_pos)
		if cultist:
			parent_map.add_child(cultist)
			active_cultists.append(cultist)

	emit_signal("raid_started", current_raid_id, active_cultists.size())
	print("CultistRaidController: Raid %d launched with %d enemies at cycle %d!" % [current_raid_id, wave_size, cycle])

func _spawn_cultist(is_crossbow: bool, pos: Vector3) -> CharacterBody3D:
	var enemy = CharacterBody3D.new()
	enemy.name = "Cultist_Crossbow_%d" % randi() if is_crossbow else "Cultist_Melee_%d" % randi()
	enemy.position = pos
	enemy.add_to_group("cultists")
	enemy.add_to_group("monsters")

	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(0.18, 0.15, 0.22) if is_crossbow else Color(0.42, 0.12, 0.14) # Crimson robes

	var mesh_inst = MeshInstance3D.new()
	var cyl = CylinderMesh.new()
	cyl.top_radius = 0.28
	cyl.bottom_radius = 0.32
	cyl.height = 1.4
	mesh_inst.mesh = cyl
	mesh_inst.material_override = mat
	mesh_inst.position = Vector3(0, 0.7, 0)
	enemy.add_child(mesh_inst)

	var col = CollisionShape3D.new()
	var col_cyl = CylinderShape3D.new()
	col_cyl.radius = 0.35
	col_cyl.height = 1.5
	col.shape = col_cyl
	col.position = mesh_inst.position
	enemy.add_child(col)

	# Cultist properties
	enemy.set_meta("hp", 40.0 if not is_crossbow else 30.0)
	enemy.set_meta("is_crossbow", is_crossbow)
	enemy.set_meta("raid_id", current_raid_id)

	return enemy

func on_cultist_killed(cultist_node: Node) -> void:
	if cultist_node in active_cultists:
		active_cultists.erase(cultist_node)

	if active_cultists.size() == 0 and is_raid_active:
		end_raid()

func end_raid() -> void:
	is_raid_active = false
	_accelerate_campfire_fuel_burn(false)

	# Drop Cultist Stone at center of camp
	var StoneClass = load("res://scripts/cultist_stone_item.gd")
	var parent_map = get_parent() if get_parent() else get_tree().current_scene
	if StoneClass:
		var stone = StoneClass.new()
		stone.position = global_position + Vector3(0, 0.3, 1.2)
		parent_map.add_child(stone)

	_notify_group("🏆 Набег культистов отбит! Получен Камень культистов для верстака.", 5.0)
	emit_signal("raid_defeated", current_raid_id)
	print("CultistRaidController: Raid %d defeated! Cultist Stone dropped." % current_raid_id)

func _accelerate_campfire_fuel_burn(accelerate: bool) -> void:
	var tree = get_tree() if is_inside_tree() else null
	if tree:
		var camp = tree.get_first_node_in_group("campfire") as CampfireController
		if camp:
			camp.burn_rate = 2.5 if accelerate else 1.0

func _notify_group(msg: String, duration: float = 4.0) -> void:
	var tree = get_tree() if is_inside_tree() else null
	if tree:
		var p = tree.get_first_node_in_group("player")
		if p and p.has_method("show_hud_warning"):
			p.show_hud_warning(msg, duration)
