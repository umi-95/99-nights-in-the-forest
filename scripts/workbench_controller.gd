extends StaticBody3D
class_name WorkbenchController

# ==============================================================================
# WORKBENCH CONTROLLER («Верстак и общие запасы»)
# Manages team resources:
# • 🪵 Wood materials (Древесина)
# • 🔩 Scrap materials (Металлолом)
# • 🔮 Cultist stones (Камни культистов)
#
# Levels 1 to 4 & Upgrade Costs:
# • Lvl 1 -> 2: 5 wood, 1 scrap
# • Lvl 2 -> 3: 15 wood, 10 scrap
# • Lvl 3 -> 4: 30 wood, 20 scrap, 2 cultist stones
# ==============================================================================

signal wood_materials_changed(new_amount: int)
signal scrap_materials_changed(new_amount: int)
signal cultist_stones_changed(new_amount: int)
signal workbench_upgraded(new_level: int)

@export var workbench_level: int = 1
@export var wood_materials: int = 0
@export var scrap_materials: int = 0
@export var cultist_stones: int = 0

@onready var wood_count := get_node_or_null("WoodCount") as Label3D
@onready var scrap_count := get_node_or_null("ScrapCount") as Label3D

@onready var bench_status := get_node_or_null("BenchStatus") as Label3D

func _ready() -> void:
	add_to_group("workbench")
	_update_display()

func add_wood_material(amount: int = 1) -> void:
	wood_materials += amount
	_update_display()
	emit_signal("wood_materials_changed", wood_materials)
	print("Workbench: Added %d wood! Total: %d" % [amount, wood_materials])

func add_scrap_material(amount: int = 1) -> void:
	scrap_materials += amount
	_update_display()
	emit_signal("scrap_materials_changed", scrap_materials)
	print("Workbench: Added %d scrap! Total: %d" % [amount, scrap_materials])

func add_cultist_stone(amount: int = 1) -> void:
	cultist_stones += amount
	_update_display()
	emit_signal("cultist_stones_changed", cultist_stones)
	print("Workbench: Added %d cultist stone! Total: %d" % [amount, cultist_stones])

func get_wood_materials() -> int:
	return wood_materials

func get_scrap_materials() -> int:
	return scrap_materials

func get_cultist_stones() -> int:
	return cultist_stones

func can_upgrade() -> bool:
	if workbench_level >= 4:
		return false
	match workbench_level:
		1: return wood_materials >= 5 and scrap_materials >= 1
		2: return wood_materials >= 15 and scrap_materials >= 10
		3: return wood_materials >= 30 and scrap_materials >= 20 and cultist_stones >= 2
	return false

func upgrade_workbench() -> bool:
	if not can_upgrade():
		return false
	match workbench_level:
		1:
			wood_materials -= 5
			scrap_materials -= 1
		2:
			wood_materials -= 15
			scrap_materials -= 10
		3:
			wood_materials -= 30
			scrap_materials -= 20
			cultist_stones -= 2
	
	workbench_level += 1
	_update_display()
	emit_signal("wood_materials_changed", wood_materials)
	emit_signal("scrap_materials_changed", scrap_materials)
	emit_signal("cultist_stones_changed", cultist_stones)
	emit_signal("workbench_upgraded", workbench_level)
	print("Workbench upgraded to Level %d!" % workbench_level)
	return true

func can_craft(recipe_key: String) -> bool:
	var gb = load("res://scripts/game_balance.gd")
	if not gb or not "CRAFTING_RECIPES" in gb:
		return false
	var recipes = gb.CRAFTING_RECIPES
	if not recipes.has(recipe_key):
		return false
	var r = recipes[recipe_key]
	if workbench_level < r.get("level", 1):
		return false
	if wood_materials < r.get("wood", 0):
		return false
	if scrap_materials < r.get("scrap", 0):
		return false
	if cultist_stones < r.get("cultist_stones", 0):
		return false
	return true

func craft_recipe(recipe_key: String) -> bool:
	if not can_craft(recipe_key):
		return false
	var gb = load("res://scripts/game_balance.gd")
	var r = gb.CRAFTING_RECIPES[recipe_key]
	wood_materials -= r.get("wood", 0)
	scrap_materials -= r.get("scrap", 0)
	cultist_stones -= r.get("cultist_stones", 0)
	_update_display()
	emit_signal("wood_materials_changed", wood_materials)
	emit_signal("scrap_materials_changed", scrap_materials)
	emit_signal("cultist_stones_changed", cultist_stones)
	print("Workbench: Crafted %s!" % r.get("name", recipe_key))
	return true

func _update_display() -> void:
	if wood_count:
		wood_count.text = str(wood_materials)
	if scrap_count:
		scrap_count.text = str(scrap_materials)
	if bench_status:
		bench_status.text = "Ур. %d  •  Камни: %d" % [workbench_level, cultist_stones]
