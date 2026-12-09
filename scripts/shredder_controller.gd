extends StaticBody3D
class_name ShredderController

# ==============================================================================
# INDUSTRIAL SHREDDER CONTROLLER («Переработчик лома и дерева»)
# Processes logs and scrap items:
# • 🪵 Бревно даёт 1 древесину
# • 🔩 Таблица болтов для лома:
#   - 1 болт (Лист металла) = 1 лом
#   - 2 болта (Радио / Вентилятор) = 3 лома
#   - 3 болта (Металлический стул) = 5 лома
#   - 4 болта (Блок двигателя) = 8 лома
#
# Deposits resources into the shared Workbench common budget.
# Guards against duplicate intake.
# ==============================================================================

signal log_shredded(total_wood_produced: int)
signal scrap_shredded(scrap_type: String, scrap_yield: int, total_scrap: int)

var _rotors: Node3D = null
var _is_shredding: bool = false
var _shred_timer: float = 0.0
var _machine_label: Label3D = null

func _ready() -> void:
	add_to_group("shredder")
	_rotors = find_child("ShredderRotors", true, false) as Node3D
	_machine_label = find_child("MachineLabel", true, false) as Label3D
	_setup_hopper_intake()
	_update_label()

func _update_label() -> void:
	if _machine_label:
		_machine_label.text = "⚙️ ИЗМЕЛЬЧИТЕЛЬ (SHREDDER)\n[E] Загрузить бревно или металлолом"

func _physics_process(delta: float) -> void:
	if _is_shredding:
		_shred_timer -= delta
		if _rotors:
			for gear in _rotors.get_children():
				gear.rotate_object_local(Vector3.UP, delta * (12.0 if gear.get_index() == 0 else -12.0))
		if _shred_timer <= 0.0:
			_is_shredding = false

func feed_log() -> bool:
	_is_shredding = true
	_shred_timer = 1.0
	
	var workbench = _find_workbench()
	if workbench and workbench.has_method("add_wood_material"):
		workbench.add_wood_material(1)
		emit_signal("log_shredded", workbench.get_wood_materials())
		print("Shredder: Successfully processed 1 log into 1 wood material!")
	_play_shred_fx()
	return true

func feed_scrap(scrap_key: String = "metal_sheet", custom_yield: int = -1) -> bool:
	_is_shredding = true
	_shred_timer = 1.0

	var yield_val = custom_yield
	if yield_val <= 0:
		var gb = load("res://scripts/game_balance.gd")
		if gb and "SCRAP_VALUES" in gb and gb.SCRAP_VALUES.has(scrap_key):
			yield_val = gb.SCRAP_VALUES[scrap_key].get("scrap_yield", 1)
		else:
			yield_val = 1

	var workbench = _find_workbench()
	if workbench and workbench.has_method("add_scrap_material"):
		workbench.add_scrap_material(yield_val)
		emit_signal("scrap_shredded", scrap_key, yield_val, workbench.get_scrap_materials())
		print("Shredder: Processed scrap '%s' into %d scrap materials!" % [scrap_key, yield_val])
	_play_shred_fx()
	return true

func _find_workbench() -> Node:
	if is_inside_tree() and get_tree():
		var wb = get_tree().get_first_node_in_group("workbench")
		if wb:
			return wb
		if get_tree().root:
			wb = get_tree().root.find_child("Workbench", true, false)
			if wb:
				return wb
	if get_parent():
		var wb = get_parent().get_node_or_null("Workbench")
		if wb:
			return wb
		for child in get_parent().get_children():
			if child.is_in_group("workbench") or child.name == "Workbench" or child.has_method("add_wood_material"):
				return child
	return null

func _play_shred_fx() -> void:
	if _machine_label:
		var tw = create_tween()
		_machine_label.modulate = Color(1.0, 0.45, 0.1)
		tw.tween_property(_machine_label, "modulate", Color(0.96, 0.85, 0.15), 0.7)

func _setup_hopper_intake() -> void:
	if find_child("HopperIntakeArea", false, false):
		return
	var area = Area3D.new()
	area.name = "HopperIntakeArea"
	var col = CollisionShape3D.new()
	var box = BoxShape3D.new()
	box.size = Vector3(0.78, 0.5, 0.78)
	col.shape = box
	col.position = Vector3(0, 1.18, 0)
	area.add_child(col)
	add_child(area)
	area.body_entered.connect(_on_body_entered_hopper)

func _on_body_entered_hopper(body: Node3D) -> void:
	if not body or not is_instance_valid(body):
		return
	if body.has_meta("is_shredding") and body.get_meta("is_shredding") == true:
		return

	var player = get_tree().get_first_node_in_group("player") if is_inside_tree() else null
	if player and "_dragged_item" in player and player._dragged_item == body:
		return

	# 1. Wood Log
	if body is LogItem or body.is_in_group("logs") or ("name" in body and body.name.begins_with("DroppedLog")):
		body.set_meta("is_shredding", true)
		body.queue_free()
		feed_log()
		return

	# 2. Scrap Items (Sheet metal, Radio, Fan, Chair, Engine block)
	if body is ScrapItem or body.is_in_group("scrap_items"):
		body.set_meta("is_shredding", true)
		var s_type = body.scrap_type if "scrap_type" in body else "metal_sheet"
		var s_yield = body.scrap_yield if "scrap_yield" in body else 1
		body.queue_free()
		feed_scrap(s_type, s_yield)
		return
