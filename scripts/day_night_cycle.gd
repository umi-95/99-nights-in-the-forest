extends Node3D
class_name DayNightCycle

# ==============================================================================
# DAY / NIGHT CYCLE (Единое время суток и два счётчика)
# Reference from Russian Wiki:
# • Два счётчика:
#   1. physical_cycle_count (реальный физический цикл: ночь 1, 2, 4-й набег)
#   2. displayed_day_number / day_number (отображаемый день, растущий от кроватей и детей)
# • Day duration: 180s (3 minutes) — clock 06:00 to 20:00
# • Night duration: 90s (1.5 minutes) — clock 20:00 to 06:00
# • Unified single night boundary: is_night() == not is_day
# • Dusk warning displayed shortly before darkness.
# • Day number updated exactly ONCE at dawn.
# • Key [N] enabled strictly for debug mode.
# ==============================================================================

signal time_updated(current_time: float, total_time: float, is_day: bool, time_left: float, clock_str: String, day_num: int)
signal day_started(day_number: int)
signal night_started(day_number: int)

@export var day_duration: float = 180.0       # 3 minutes = 180 seconds
@export var night_duration: float = 90.0      # 1 minute 30 seconds = 90 seconds
@export var start_time_offset: float = 30.0   # Start 30 seconds into Day 1

var current_time: float = 0.0
var day_number: int = 1
var displayed_day_number: int = 1
var physical_cycle_count: int = 1
var is_day: bool = true
var _dusk_warned: bool = false
var _victory_triggered: bool = false

@onready var sun_light: DirectionalLight3D = $SunLight
@onready var moon_light: DirectionalLight3D = $MoonLight
@onready var world_env: WorldEnvironment = $WorldEnvironment

var _sky_mat: ProceduralSkyMaterial

func _enter_tree() -> void:
	add_to_group("day_night")

func _ready() -> void:
	add_to_group("day_night")
	current_time = start_time_offset
	is_day = (current_time < day_duration)
	displayed_day_number = day_number
	if world_env and world_env.environment and world_env.environment.sky:
		_sky_mat = world_env.environment.sky.sky_material as ProceduralSkyMaterial
	_update_lighting(0.0)

func _process(delta: float) -> void:
	var total_cycle = day_duration + night_duration
	current_time += delta

	# Dawn transition: cycle completes, next day begins
	if current_time >= total_cycle:
		current_time = fmod(current_time, total_cycle)
		physical_cycle_count += 1
		
		var bonus = _calculate_dawn_bonus()
		displayed_day_number += bonus
		day_number = displayed_day_number
		
		is_day = true
		_dusk_warned = false
		day_started.emit(day_number)
		if bonus > 1:
			_notify_hud("🌅 Наступил Рассвет! День %d (+%d к дню)!" % [day_number, bonus], 4.0)
		else:
			_notify_hud("🌅 Наступил Рассвет! День %d" % day_number, 3.5)
		_update_lighting(0.0)

		# Day 99 Victory trigger
		if displayed_day_number >= 99 and not _victory_triggered:
			_victory_triggered = true
			var tree = get_tree() if is_inside_tree() else null
			if tree:
				var hud = tree.get_first_node_in_group("hud")
				if not hud and tree.current_scene:
					hud = tree.current_scene.find_child("HUD", true, false)
				if hud and hud.has_method("show_victory_screen"):
					var kids_cnt = tree.get_nodes_in_group("rescued_kids").size()
					hud.show_victory_screen(displayed_day_number, kids_cnt)

	# Night transition: daylight ends
	elif is_day and current_time >= day_duration:
		is_day = false
		night_started.emit(day_number)
		_notify_hud("🌑 Наступила ночь! Остерегайтесь Оленя в темноте.", 4.0)
		_update_lighting(0.0)

	# Dusk warning shortly before darkness (25 seconds remaining in daytime)
	if is_day and not _dusk_warned and (day_duration - current_time) <= 25.0:
		_dusk_warned = true
		_notify_hud("⚠️ Приближаются сумерки! Скоро наступит ночь.", 3.5)

	_update_lighting(delta)
	_emit_hud_update()

func _calculate_dawn_bonus() -> int:
	var bonus = 1
	var tree = get_tree() if is_inside_tree() else null
	if tree:
		var beds = tree.get_nodes_in_group("placed_beds")
		var bed_types = {}
		for b in beds:
			if "bed_type" in b:
				bed_types[b.bed_type] = true
			elif b.name:
				bed_types[b.name] = true
		bonus += bed_types.size()

		var kids = tree.get_nodes_in_group("rescued_kids")
		bonus += kids.size()
	return bonus

func is_night() -> bool:
	return not is_day

func get_clock_time() -> float:
	if is_day:
		return 6.0 + (current_time / day_duration) * 14.0 # 06:00 to 20:00
	else:
		var night_frac = (current_time - day_duration) / night_duration
		var h = 20.0 + night_frac * 10.0 # 20:00 to 06:00 (30.0)
		return (h - 24.0) if h >= 24.0 else h

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_N:
			if OS.is_debug_build():
				toggle_day_night()

func toggle_day_night() -> void:
	if not OS.is_debug_build():
		return
	if is_day:
		# Switch to Night: jump to night start (clock 20:00)
		is_day = false
		current_time = day_duration
		night_started.emit(day_number)
		_notify_hud("🌑 [DEBUG] Переключено на ночь!", 2.5)
	else:
		# Switch to Day: advance day number and start at dawn (clock 06:00)
		is_day = true
		physical_cycle_count += 1
		displayed_day_number += 1
		day_number = displayed_day_number
		current_time = 0.0
		_dusk_warned = false
		day_started.emit(day_number)
		_notify_hud("🌅 [DEBUG] Переключено на день %d!" % day_number, 2.5)

	_update_lighting(0.0)
	_emit_hud_update()

func _update_lighting(_delta: float) -> void:
	var env = world_env.environment if world_env else null

	if is_day:
		if sun_light:
			sun_light.visible = true
			sun_light.rotation_degrees = Vector3(-62.0, 115.0, 0.0)
			sun_light.light_color = Color(1.0, 0.96, 0.88)
			sun_light.light_energy = 1.3

		if moon_light:
			moon_light.visible = false

		if env and _sky_mat:
			_sky_mat.sky_top_color = Color(0.24, 0.52, 0.88)
			_sky_mat.sky_horizon_color = Color(0.68, 0.78, 0.92)
			env.fog_light_color = Color(0.60, 0.70, 0.82)
			env.fog_density = 0.0045
			env.ambient_light_energy = 0.85
	else:
		if sun_light:
			sun_light.visible = false

		if moon_light:
			moon_light.visible = true
			moon_light.rotation_degrees = Vector3(-50.0, 70.0, 0.0)
			moon_light.light_color = Color(0.68, 0.80, 0.98)
			moon_light.light_energy = 0.35

		if env and _sky_mat:
			_sky_mat.sky_top_color = Color(0.015, 0.025, 0.07)
			_sky_mat.sky_horizon_color = Color(0.05, 0.08, 0.15)
			env.fog_light_color = Color(0.04, 0.06, 0.12)
			env.fog_density = 0.0085
			env.ambient_light_energy = 0.32

func _emit_hud_update() -> void:
	var total_time = day_duration if is_day else night_duration
	var elapsed = current_time if is_day else (current_time - day_duration)
	var time_left = max(0.0, total_time - elapsed)

	var hour: float = get_clock_time()
	var h_int = int(hour)
	var m_int = int(fmod(hour * 60.0, 60.0))
	var clock_str = "%02d:%02d" % [h_int, m_int]

	time_updated.emit(elapsed, total_time, is_day, time_left, clock_str, day_number)

func _notify_hud(msg: String, duration: float = 3.0) -> void:
	var tree = get_tree() if is_inside_tree() else null
	if not tree:
		return
	var player = tree.get_first_node_in_group("player")
	if not player and tree.current_scene:
		player = tree.current_scene.find_child("Player", true, false)
	if player and player.has_method("show_hud_warning"):
		player.show_hud_warning(msg, duration)
