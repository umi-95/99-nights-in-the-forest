extends Node

# ==============================================================================
# LOBBY MANAGER (Autoload Singleton)
# Manages 3 game zones (max 10 players per zone), room creator/host privileges,
# party composition, and synchronized launch into the forest game (forest_map.tscn).
# ==============================================================================

signal zone_updated(zone_id: int)
signal player_joined_zone(zone_id: int, player_name: String)
signal player_left_zone(zone_id: int, player_name: String)
signal game_launching(zone_id: int, party: Array)

const MAX_PLAYERS_PER_ZONE: int = 5

static var instance: Node = null

static func get_instance() -> Node:
	if not instance:
		instance = preload("res://scripts/lobby_manager.gd").new()
	return instance

func _init() -> void:
	instance = self

var current_player_name: String = "Выживший (Хост)"
var current_zone_id: int = 0 # 0 = not in any zone

# 3 Interactive Game Zones for match launch
var zones: Dictionary = {
	1: {
		"id": 1,
		"name": "Зона 1: Одиночка / Дуо",
		"desc": "Быстрый старт. Подходит для одиночек и небольших групп.",
		"color": Color(0.0, 0.9, 1.0), # Cyan
		"host": "",
		"players": [],
		"max_players": 5,
		"is_launching": false
	},
	2: {
		"id": 2,
		"name": "Зона 2: Отряд выживших",
		"desc": "Сбалансированная группа для командного исследования леса.",
		"color": Color(1.0, 0.75, 0.15), # Amber Gold
		"host": "",
		"players": [],
		"max_players": 5,
		"is_launching": false
	},
	3: {
		"id": 3,
		"name": "Зона 3: Ночная чаща",
		"desc": "Сложный рейд на выживание. Рекомендуется полный отряд.",
		"color": Color(1.0, 0.22, 0.25), # Crimson Red
		"host": "",
		"players": [],
		"max_players": 5,
		"is_launching": false
	}
}

# The party currently playing in the active forest game
var active_party: Array = []
var active_game_zone_id: int = 0

const BOT_NAMES = [
	"Лесник_Алекс", "Дровосек_Иван", "Ночной_Охотник", 
	"Следопыт_Артем", "Рейнджер_Макс", "Охотник_Влад",
	"Егерь_Сергей", "Странник_Денис", "Бэкон_Боец"
]

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func get_zone(zone_id: int) -> Dictionary:
	if zones.has(zone_id):
		return zones[zone_id]
	return {}

func get_player_count(zone_id: int) -> int:
	var z = get_zone(zone_id)
	if z.is_empty():
		return 0
	return z.players.size()

func can_join_zone(zone_id: int) -> bool:
	var z = get_zone(zone_id)
	if z.is_empty():
		return false
	if z.is_launching:
		return false
	return z.players.size() < MAX_PLAYERS_PER_ZONE

func is_player_host(zone_id: int, player_name: String = "") -> bool:
	if player_name == "":
		player_name = current_player_name
	var z = get_zone(zone_id)
	if z.is_empty():
		return false
	return z.host == player_name

func join_zone(zone_id: int, player_name: String = "") -> bool:
	if player_name == "":
		player_name = current_player_name
		
	var z = get_zone(zone_id)
	if z.is_empty():
		return false
		
	if z.players.size() >= MAX_PLAYERS_PER_ZONE:
		return false # Maximum 10 players reached!
		
	# Check if already in zone
	for p in z.players:
		if p.name == player_name:
			return true
			
	# If zone had no host, first player to step in becomes HOST / Room Creator!
	var is_host = (z.host == "" or z.players.is_empty())
	if is_host:
		z.host = player_name
		
	var player_entry = {
		"name": player_name,
		"is_host": is_host,
		"is_bot": false,
		"joined_at": Time.get_ticks_msec()
	}
	z.players.append(player_entry)
	
	if player_name == current_player_name:
		current_zone_id = zone_id
		
	emit_signal("player_joined_zone", zone_id, player_name)
	emit_signal("zone_updated", zone_id)
	return true

func leave_zone(zone_id: int, player_name: String = "") -> void:
	if player_name == "":
		player_name = current_player_name
		
	var z = get_zone(zone_id)
	if z.is_empty():
		return
		
	var removed = false
	for i in range(z.players.size() - 1, -1, -1):
		if z.players[i].name == player_name:
			z.players.remove_at(i)
			removed = true
			break
			
	if not removed:
		return
		
	# If host left, pass host to next real player (or bot), or reset
	if z.host == player_name:
		if z.players.is_empty():
			z.host = ""
		else:
			# Find next non-bot, or first in line
			var new_host = z.players[0].name
			for p in z.players:
				if not p.is_bot:
					new_host = p.name
					break
			z.host = new_host
			for p in z.players:
				p.is_host = (p.name == new_host)
				
	if player_name == current_player_name and current_zone_id == zone_id:
		current_zone_id = 0
		
	emit_signal("player_left_zone", zone_id, player_name)
	emit_signal("zone_updated", zone_id)

func add_simulated_bot(zone_id: int) -> bool:
	var z = get_zone(zone_id)
	if z.is_empty():
		return false
	if z.players.size() >= MAX_PLAYERS_PER_ZONE:
		return false
		
	# Find an unused bot name
	var existing_names = []
	for p in z.players:
		existing_names.append(p.name)
		
	var chosen_name = ""
	for b_name in BOT_NAMES:
		if not b_name in existing_names:
			chosen_name = b_name
			break
	if chosen_name == "":
		chosen_name = "Выживший_%d" % (z.players.size() + 1)
		
	var is_first = z.players.is_empty() and z.host == ""
	if is_first:
		z.host = chosen_name
		
	z.players.append({
		"name": chosen_name,
		"is_host": is_first,
		"is_bot": true,
		"joined_at": Time.get_ticks_msec()
	})
	
	emit_signal("player_joined_zone", zone_id, chosen_name)
	emit_signal("zone_updated", zone_id)
	return true

func remove_simulated_bot(zone_id: int) -> bool:
	var z = get_zone(zone_id)
	if z.is_empty():
		return false
		
	for i in range(z.players.size() - 1, -1, -1):
		if z.players[i].is_bot:
			var bot_name = z.players[i].name
			z.players.remove_at(i)
			if z.host == bot_name:
				z.host = z.players[0].name if not z.players.is_empty() else ""
			emit_signal("player_left_zone", zone_id, bot_name)
			emit_signal("zone_updated", zone_id)
			return true
	return false

func fill_with_bots(zone_id: int) -> void:
	while can_join_zone(zone_id):
		add_simulated_bot(zone_id)

func clear_bots(zone_id: int) -> void:
	var z = get_zone(zone_id)
	if z.is_empty():
		return
	for i in range(z.players.size() - 1, -1, -1):
		if z.players[i].is_bot:
			z.players.remove_at(i)
	emit_signal("zone_updated", zone_id)

func start_game(zone_id: int) -> bool:
	var z = get_zone(zone_id)
	if z.is_empty():
		return false
	if z.players.is_empty():
		return false
		
	# Host can start at any minute!
	z.is_launching = true
	active_game_zone_id = zone_id
	active_party = z.players.duplicate(true)
	
	emit_signal("game_launching", zone_id, active_party)
	
	var tree = get_tree()
	if tree and tree.root and tree.root.has_node("GameMatchManager"):
		tree.root.get_node("GameMatchManager").start_match(zone_id)
	
	# Load into forest game
	get_tree().change_scene_to_file("res://scenes/forest_map.tscn")
	return true

func return_to_lobby() -> void:
	if active_game_zone_id != 0 and zones.has(active_game_zone_id):
		zones[active_game_zone_id].is_launching = false
		zones[active_game_zone_id].players.clear()
		zones[active_game_zone_id].host = ""
	active_party.clear()
	active_game_zone_id = 0
	current_zone_id = 0
	
	var tree = get_tree()
	if tree and tree.root and tree.root.has_node("GameMatchManager"):
		tree.root.get_node("GameMatchManager").is_in_match = false
		
	var session = get_node_or_null("/root/ForestSession")
	var destination = session.MENU if session and session.hosting else "res://scenes/lobby/lobby.tscn"
	get_tree().change_scene_to_file(destination)
