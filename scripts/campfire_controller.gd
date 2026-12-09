extends Node3D
class_name CampfireController

# ==============================================================================
# CAMPFIRE CONTROLLER («Костёр: одна видимая шкала, шесть уровней, четыре топлива»)
# Reference from Russian Wiki:
# • 4 вида топлива:
#   - Сухое бревно (~16.67% на ур. 1, 45с)
#   - Уголь (100% на ур. 1, 180с)
#   - Канистра бензина (50% на ур. 1, 120с)
#   - Нефтяная бочка (100% на ур. 1, 240с)
# • Повышение уровня происходит, когда шкала топлива достигает 100%.
# • Если игрок надолго ушёл, шкала опускается — закладка восполняет потерянное.
# • Первое топливо в потухшем костре зажигает огонь.
# • На уровне 2 вокруг огня появляются три бревна-скамьи.
# • На уровне 6 расход продолжается, заправка возможна, без надписи «уровень 7».
# • Если огонь погас, карта и защита отключаются, уровень и открытые локации сохраняются.
# ==============================================================================

signal fuel_changed(current_fuel: int, max_fuel: int, percentage: float, level: int)
signal log_added(amount: int, new_percent: float)
signal level_upgraded(new_level: int)
signal campfire_ignited()
signal campfire_extinguished()

@export var is_lit: bool = true
@export var level: int = 1
@export var burn_fuel: float = 90.0        # Current fuel time in seconds
@export var max_burn_fuel: float = 180.0    # Maximum fuel time in seconds (3 mins)
@export var burn_rate: float = 1.0         # 1.0 second of fuel per real second
@export var fuel_per_log: float = 45.0     # Each log gives 45 seconds of burning
@export var fuel_percentage: float = 50.0  # 0 to 100% single visible fuel gauge

# Upgrade Progress (Backwards-compatibility aliases for tests/code)
var upgrade_logs: int = 0
var current_fuel: int = 0
var max_fuel: int = 10

var _level_text: Label3D = null
var _bar_fill: MeshInstance3D = null
var _bar_bg: MeshInstance3D = null
var _total_bar_width: float = 1.80
var _bar_height: float = 0.22

const LOGS_REQUIRED = {
	1: 6,
	2: 10,
	3: 15,
	4: 20,
	5: 25,
	6: 0 # Maximum level
}

const LEVEL_RADIUS = {
	1: 32.0,
	2: 64.0,
	3: 128.0,
	4: 256.0,
	5: 384.0,
	6: 512.0
}

const BASE_BARRIER_RADIUS = 75.0

const BARRIER_SCALES = {
	1: 32.0 / 75.0,
	2: 64.0 / 75.0,
	3: 128.0 / 75.0,
	4: 256.0 / 75.0,
	5: 384.0 / 75.0,
	6: 512.0 / 75.0
}

const RING_SCALES = {
	1: 0.8,
	2: 1.4,
	3: 2.2,
	4: 3.5,
	5: 5.0,
	6: 7.0
}

const LIGHT_RANGES = {
	1: 22.0,
	2: 38.0,
	3: 65.0,
	4: 110.0,
	5: 165.0,
	6: 240.0
}

const DEER_SAFE_STUDS = {
	1: 25.0,
	2: 50.0,
	3: 95.0,
	4: 160.0,
	5: 230.0,
	6: 320.0
}

const LEVEL_UPGRADE_MESSAGES = {
	2: "🎉 КОСТЁР УРОВЕНЬ 2! КАРТА РАСШИРЕНА В 2 РАЗА (Появились 3 бревна-скамьи)!",
	3: "🎉 КОСТЁР УРОВЕНЬ 3! ОТКРЫТЫ ПРУДЫ И ХИЖИНЫ (Радиус 128)!",
	4: "🎉 КОСТЁР УРОВЕНЬ 4! ОТКРЫТЫ ЦЕРКОВЬ И КЛИНИКА (Радиус 256)!",
	5: "🎉 КОСТЁР УРОВЕНЬ 5! ДОБАВЛЕН СНЕЖНЫЙ БИОМ (Радиус 384)!",
	6: "🎉 КОСТЁР УРОВЕНЬ 6! ЦИТАДЕЛЬ КУЛЬТИСТОВ ОТКРЫТА (Радиус 512)!"
}

func _ready() -> void:
	add_to_group("campfire")
	max_fuel = LOGS_REQUIRED.get(level, 10)
	current_fuel = upgrade_logs
	fuel_percentage = clamp((burn_fuel / max_burn_fuel) * 100.0, 0.0, 100.0)
	_find_ui_nodes()
	_apply_lit_state(is_lit)
	_update_display()
	_setup_log_intake_area()
	call_deferred("expand_map_for_level", level, true)

func _process(delta: float) -> void:
	if is_lit:
		burn_fuel = max(0.0, burn_fuel - burn_rate * delta)
		fuel_percentage = clamp((burn_fuel / max_burn_fuel) * 100.0, 0.0, 100.0)
		if burn_fuel <= 0.0:
			extinguish()
		_update_display()

func extinguish() -> void:
	if not is_lit:
		return
	is_lit = false
	burn_fuel = 0.0
	fuel_percentage = 0.0
	_apply_lit_state(false)
	_update_deer_safe_zone(0.0)
	emit_signal("campfire_extinguished")
	_update_display()
	_notify_hud("💨 Костёр потух! Защита от Оленя и карта отключены!", 3.5)
	print("Campfire: Fire extinguished! Fuel empty.")

func ignite() -> void:
	if is_lit:
		return
	is_lit = true
	if burn_fuel <= 0.0:
		burn_fuel = fuel_per_log
		fuel_percentage = clamp((burn_fuel / max_burn_fuel) * 100.0, 10.0, 100.0)
	_apply_lit_state(true)
	var safe_studs = DEER_SAFE_STUDS.get(level, 35.0)
	_update_deer_safe_zone(safe_studs)
	emit_signal("campfire_ignited")
	_update_display()
	_notify_hud("🔥 Костёр зажжён! Защита и карта восстановлены.", 2.5)
	print("Campfire: Re-ignited!")

func _update_deer_safe_zone(radius_studs: float) -> void:
	var deer = get_tree().get_first_node_in_group("the_deer") if is_inside_tree() else null
	if not deer and get_parent():
		deer = get_parent().find_child("TheDeer", true, false)
	if deer:
		var ld = deer.get_node_or_null("DeerLightDetector")
		if ld:
			ld.campfire_safe_radius_studs = radius_studs

func _find_ui_nodes() -> void:
	_level_text = find_child("LevelText", true, false) as Label3D
	_bar_fill = find_child("ProgressBarFill", true, false) as MeshInstance3D
	_bar_bg = find_child("ProgressBarBG", true, false) as MeshInstance3D

func _apply_lit_state(lit: bool) -> void:
	is_lit = lit
	var fire_particles = find_child("FireParticles", true, false) as GPUParticles3D
	var spark_particles = find_child("SparkParticles", true, false) as GPUParticles3D
	var light = find_child("CampfireLight", true, false) as OmniLight3D

	if fire_particles:
		fire_particles.emitting = lit
	if spark_particles:
		spark_particles.emitting = lit
	if light:
		light.visible = lit
		if "base_energy" in light:
			light.base_energy = 2.2 if lit else 0.0
		light.light_energy = 2.6 if lit else 0.0

	var ember = find_child("EmberMound", true, false) as MeshInstance3D
	if ember and ember.material_override is StandardMaterial3D:
		var mat = ember.material_override.duplicate() as StandardMaterial3D
		mat.emission_enabled = lit
		ember.material_override = mat

	var boundary = find_child("CampfireBoundary", true, false)
	if boundary:
		var ribbon = boundary.find_child("CircleBoundaryRibbon", true, false) as MeshInstance3D
		if ribbon and ribbon.material_override is StandardMaterial3D:
			var rmat = ribbon.material_override.duplicate() as StandardMaterial3D
			rmat.albedo_color = Color(1.0, 0.9, 0.7, 0.9) if lit else Color(0.6, 0.6, 0.6, 0.3)
			ribbon.material_override = rmat

func get_fuel_percentage() -> float:
	return clamp(fuel_percentage, 0.0, 100.0)

func get_burn_time_left() -> float:
	return burn_fuel

func get_percent_per_log() -> float:
	return clamp((fuel_per_log / max_burn_fuel) * 100.0, 5.0, 50.0)

func add_fuel(fuel_type: String = "wood_log", amount: int = 1) -> bool:
	var was_unlit = not is_lit
	if was_unlit:
		ignite()

	var gain_seconds = 45.0 * float(amount)
	var gain_percent = 16.67 * float(amount)

	match fuel_type:
		"coal":
			gain_seconds = 180.0 * float(amount)
			gain_percent = 100.0 * float(amount)
		"fuel_canister":
			gain_seconds = 120.0 * float(amount)
			gain_percent = 50.0 * float(amount)
		"oil_barrel":
			gain_seconds = 240.0 * float(amount)
			gain_percent = 100.0 * float(amount)
		_: # "wood_log"
			var base_pct = 16.67
			match level:
				1: base_pct = 16.67
				2: base_pct = 10.0
				3: base_pct = 6.67
				4: base_pct = 5.0
				5: base_pct = 4.0
				_: base_pct = 3.33
			gain_seconds = fuel_per_log * float(amount)
			gain_percent = base_pct * float(amount)

	if not was_unlit or amount > 1 or fuel_type != "wood_log":
		burn_fuel = min(max_burn_fuel, burn_fuel + gain_seconds)
	fuel_percentage += gain_percent

	# Upgrade trigger: Fuel gauge reaching 100% levels up campfire!
	if fuel_percentage >= 100.0:
		if level < 6:
			fuel_percentage = 25.0 # Starting fuel percentage on new level
			burn_fuel = (fuel_percentage / 100.0) * max_burn_fuel
			upgrade_level()
		else:
			# Max level 6: clamp to 100% without displaying level 7
			fuel_percentage = 100.0
			burn_fuel = max_burn_fuel

	upgrade_logs = int(fuel_percentage)
	current_fuel = upgrade_logs
	max_fuel = 100

	_update_display()
	_trigger_log_burn_effect()
	emit_signal("fuel_changed", int(burn_fuel), int(max_burn_fuel), fuel_percentage, level)
	emit_signal("log_added", amount, fuel_percentage)
	print("Campfire: Added %s x%d! Fuel: %.1f%% (Level %d)" % [fuel_type, amount, fuel_percentage, level])
	return true

func add_log(amount: int = 1, custom_fuel: int = -1) -> bool:
	if custom_fuel > 0:
		var was_unlit = not is_lit
		if was_unlit:
			ignite()
		burn_fuel = min(max_burn_fuel, burn_fuel + float(custom_fuel))
		fuel_percentage = clamp((burn_fuel / max_burn_fuel) * 100.0, 0.0, 100.0)
		if fuel_percentage >= 100.0 and level < 6:
			upgrade_level()
		_update_display()
		emit_signal("fuel_changed", int(burn_fuel), int(max_burn_fuel), fuel_percentage, level)
		emit_signal("log_added", amount, fuel_percentage)
		return true
	return add_fuel("wood_log", amount)

func upgrade_level() -> void:
	if level >= 6:
		return
	level += 1
	max_fuel = 100
	print("🔥 CAMPFIRE UPGRADED TO LEVEL %d! Map expanding to radius %.0fm..." % [level, LEVEL_RADIUS.get(level, 512.0)])
	emit_signal("level_upgraded", level)

	_trigger_upgrade_effect()
	expand_map_for_level(level, false)

	# Level 2 bonus: Spawn 3 log benches around the campfire!
	if level == 2:
		_spawn_log_benches()

	# Update deer safe zone for new level if lit
	if is_lit:
		var safe_studs = DEER_SAFE_STUDS.get(level, 35.0)
		_update_deer_safe_zone(safe_studs)

	var msg = LEVEL_UPGRADE_MESSAGES.get(level, "🎉 КОСТЁР УЛУЧШЕН ДО УРОВНЯ %d! КАРТА РАСШИРЕНА!" % level)
	_notify_hud(msg, 4.5)

func _spawn_log_benches() -> void:
	if find_child("LogBenches", false, false):
		return
	var benches_root = Node3D.new()
	benches_root.name = "LogBenches"
	add_child(benches_root)

	var bench_mat = StandardMaterial3D.new()
	bench_mat.albedo_color = Color(0.48, 0.32, 0.18)
	bench_mat.roughness = 0.85

	for i in range(3):
		var angle = deg_to_rad(i * 120.0)
		var bench = StaticBody3D.new()
		bench.name = "LogBench_%d" % (i + 1)

		var b_mesh = MeshInstance3D.new()
		var cyl = CylinderMesh.new()
		cyl.top_radius = 0.22
		cyl.bottom_radius = 0.22
		cyl.height = 1.6
		b_mesh.mesh = cyl
		b_mesh.material_override = bench_mat
		b_mesh.rotation_degrees = Vector3(0, rad_to_deg(angle) + 90.0, 90.0)
		bench.add_child(b_mesh)

		var col = CollisionShape3D.new()
		var b_col = BoxShape3D.new()
		b_col.size = Vector3(1.6, 0.44, 0.44)
		col.shape = b_col
		col.rotation = b_mesh.rotation
		bench.add_child(col)

		bench.position = Vector3(cos(angle) * 2.8, 0.22, sin(angle) * 2.8)
		benches_root.add_child(bench)

	print("Campfire: Level 2 reached — 3 log benches spawned around campfire!")

func expand_map_for_level(target_lvl: int, instant: bool = false) -> void:
	var parent_map = get_parent()
	if not parent_map and is_inside_tree():
		parent_map = get_tree().current_scene
	if not parent_map:
		return

	var rock_barrier = parent_map.find_child("RockBarrier", true, false)
	var perimeter_col = parent_map.find_child("PerimeterBarrierCollision", true, false)
	var boundary = find_child("CampfireBoundary", true, false)
	var light = find_child("CampfireLight", true, false) as OmniLight3D

	var b_scale = BARRIER_SCALES.get(target_lvl, 1.0)
	var b_vec = Vector3(b_scale, 1.0, b_scale)
	var r_scale = RING_SCALES.get(target_lvl, 1.0)
	var r_vec = Vector3(r_scale, 1.0, r_scale)
	var l_range = LIGHT_RANGES.get(target_lvl, 25.0)
	var safe_studs = DEER_SAFE_STUDS.get(target_lvl, 35.0)

	if instant:
		if rock_barrier:
			rock_barrier.scale = b_vec
		if perimeter_col:
			perimeter_col.scale = b_vec
		if boundary:
			boundary.scale = r_vec
		if light:
			light.omni_range = l_range
	else:
		var tw = create_tween()
		tw.set_parallel(true)
		if rock_barrier:
			tw.tween_property(rock_barrier, "scale", b_vec, 2.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		if perimeter_col:
			tw.tween_property(perimeter_col, "scale", b_vec, 2.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		if boundary:
			tw.tween_property(boundary, "scale", r_vec, 1.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		if light:
			tw.tween_property(light, "omni_range", l_range, 2.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	if is_lit:
		_update_deer_safe_zone(safe_studs)

func _update_display() -> void:
	if not _level_text:
		_find_ui_nodes()

	var pct = get_fuel_percentage()
	var secs = int(burn_fuel)

	if _level_text:
		if not is_lit:
			_level_text.text = "КОСТЁР • УРОВЕНЬ %d [ПОТУШЕН]\n[E] Добавить топливо чтобы зажечь" % level
		elif level >= 6:
			_level_text.text = "🔥 КОСТЁР • УРОВЕНЬ 6 [МАКСИМУМ]\nТопливо: %d сек (%d%%)" % [secs, int(pct)]
		else:
			_level_text.text = "🔥 КОСТЁР • УРОВЕНЬ %d (До ур. %d: %d%%)\nТопливо: %d сек" % [
				level, level + 1, int(pct), secs
			]

	if _bar_fill and _bar_fill.mesh is QuadMesh:
		var quad = _bar_fill.mesh as QuadMesh
		var progress_fraction = clamp(pct / 100.0, 0.0, 1.0)
		var fill_width = _total_bar_width * progress_fraction
		quad.size = Vector2(fill_width, _bar_height - 0.02)
		var fill_pos_x = (-_total_bar_width * 0.5) + (fill_width * 0.5)
		_bar_fill.position = Vector3(fill_pos_x, 0, 0.01)

func _trigger_log_burn_effect() -> void:
	var light = find_child("CampfireLight", true, false) as OmniLight3D
	if light and is_lit:
		var orig_energy = 2.6
		var tw = create_tween()
		tw.tween_property(light, "light_energy", orig_energy + 1.5, 0.15)
		tw.tween_property(light, "light_energy", orig_energy, 0.4)

func _trigger_upgrade_effect() -> void:
	var light = find_child("CampfireLight", true, false) as OmniLight3D
	if light:
		var tw = create_tween()
		tw.tween_property(light, "light_energy", 6.0, 0.25).set_trans(Tween.TRANS_SINE)
		tw.tween_property(light, "light_energy", 2.6, 0.8).set_trans(Tween.TRANS_QUAD)

func _notify_hud(msg: String, duration: float = 3.0) -> void:
	var tree = get_tree() if is_inside_tree() else null
	if not tree:
		return
	var player = tree.get_first_node_in_group("player")
	if not player and tree.current_scene:
		player = tree.current_scene.find_child("Player", true, false)
	if player and player.has_method("show_hud_warning"):
		player.show_hud_warning(msg, duration)

func _setup_log_intake_area() -> void:
	if find_child("CampfireIntakeArea", false, false):
		return
	var area = Area3D.new()
	area.name = "CampfireIntakeArea"
	var col = CollisionShape3D.new()
	var cyl = CylinderShape3D.new()
	cyl.radius = 1.6
	cyl.height = 1.2
	col.shape = cyl
	col.position = Vector3(0, 0.6, 0)
	area.add_child(col)
	add_child(area)
	area.body_entered.connect(_on_body_entered_intake)

func _on_body_entered_intake(body: Node3D) -> void:
	if not body or not is_instance_valid(body):
		return
	var player = get_tree().get_first_node_in_group("player") if is_inside_tree() else null
	if player and "_dragged_item" in player and player._dragged_item == body:
		return

	# Food/meat items should NOT be consumed as fuel!
	if body is MeatItem or body.is_in_group("food_items") or body.is_in_group("meat_items"):
		return

	if body.has_meta("fuel_type"):
		var f_type = body.get_meta("fuel_type")
		body.queue_free()
		add_fuel(f_type, 1)
		return
	if body is LogItem or body.is_in_group("logs") or ("name" in body and body.name.begins_with("DroppedLog")):
		body.queue_free()
		add_fuel("wood_log", 1)
		return
	if body is CoalItem or body.is_in_group("coal_items"):
		body.queue_free()
		add_fuel("coal", 1)
		return
	if body is FuelCanisterItem or body.is_in_group("fuel_canister_items"):
		body.queue_free()
		add_fuel("fuel_canister", 1)
		return
	if body is OilBarrelItem or body.is_in_group("oil_barrel_items"):
		body.queue_free()
		add_fuel("oil_barrel", 1)
		return
