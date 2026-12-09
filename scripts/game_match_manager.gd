extends Node

# ==============================================================================
# GAME MATCH MANAGER (Серверный скрипт игрового цикла)
# Управляет полным игровым циклом выживания:
#  1. В ЛОББИ: инвентарь игрока заблокирован и полностью пуст (стартовые предметы не выдаются).
#  2. СТАРТ МАТЧА (Телепортация на карту леса):
#     - Игроку выдаются два стартовых Tool: «Старый топор» и «Старый мешок».
#     - Стартовое состояние: руки свободны (слот 0), пока игрок не выберет предмет на [1] или [2].
#     - Мешок пуст (0/5 брёвен).
#  3. ОКОНЧАНИЕ МАТЧА / ВОЗВРАТ В ЛОББИ:
#     - Инвентарь очищается, предметы убираются из рук, хотбар скрывается.
# ==============================================================================

signal match_started(zone_id: int)
signal match_ended()
signal gear_granted(player: CharacterBody3D)
signal gear_cleared(player: CharacterBody3D)

static var instance: GameMatchManager = null

var is_in_match: bool = false
var current_match_zone_id: int = 0

static func get_instance() -> GameMatchManager:
	return instance

func _init() -> void:
	instance = self

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_check_current_scene()

func _check_current_scene() -> void:
	var tree = get_tree()
	if not tree or not tree.current_scene:
		return
		
	var scene_name = tree.current_scene.name
	if scene_name == "ForestMap" or tree.current_scene.find_child("Campfire", true, false) != null:
		is_in_match = true
		_apply_match_gear_to_scene_players()
	else:
		is_in_match = false
		_clear_gear_from_scene_players()

## Вызывается при запуске раунда / телепортации из лобби в лес
func start_match(zone_id: int = 1) -> void:
	is_in_match = true
	current_match_zone_id = zone_id
	print("[GameMatchManager] Стартовал матч выживания! Зона: %d" % zone_id)
	emit_signal("match_started", zone_id)
	
	# Выдаем стартовое снаряжение локальному игроку
	_apply_match_gear_to_scene_players()

## Вызывается при возврате в лобби или завершении игры
func end_match_and_return_to_lobby() -> void:
	is_in_match = false
	current_match_zone_id = 0
	print("[GameMatchManager] Матч завершен. Возврат в лобби, очистка инвентаря...")
	emit_signal("match_ended")
	
	_clear_gear_from_scene_players()
	
	var tree = get_tree()
	if tree:
		tree.change_scene_to_file("res://scenes/lobby/lobby.tscn")

## Выдача «Старый топор» и «Старый мешок» всем игрокам матча
func _apply_match_gear_to_scene_players() -> void:
	var tree = get_tree()
	if not tree or not tree.root:
		return
		
	var players = tree.get_nodes_in_group("player")
	for p in players:
		if p is CharacterBody3D and p.has_method("grant_starting_match_gear"):
			p.grant_starting_match_gear()
			emit_signal("gear_granted", p)
			print("[GameMatchManager] Игроку %s выданы стартовые Tool: «Старый топор» и «Старый мешок»" % p.name)

## Полная очистка инвентаря при выходе в лобби
func _clear_gear_from_scene_players() -> void:
	var tree = get_tree()
	if not tree or not tree.root:
		return
		
	var players = tree.get_nodes_in_group("player")
	for p in players:
		if p is CharacterBody3D and p.has_method("clear_inventory_on_lobby_return"):
			p.clear_inventory_on_lobby_return()
			emit_signal("gear_cleared", p)
			print("[GameMatchManager] Очищен инвентарь игрока %s (комната ожидания)" % p.name)
