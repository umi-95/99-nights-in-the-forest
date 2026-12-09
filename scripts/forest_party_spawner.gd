extends Node
class_name ForestPartySpawner

# ==============================================================================
# FOREST PARTY SPAWNER
# When entering the forest game from a lobby zone, spawns all companion players
# (up to 10 party members) in an authentic camp circle around the campfire.
# ==============================================================================

const LobbyMgrScript = preload("res://scripts/lobby_manager.gd")
var bacon_scene: PackedScene = preload("res://scenes/player/bacon_character.tscn")

func _ready() -> void:
	call_deferred("_spawn_party_members")

func _spawn_party_members() -> void:
	var mgr = LobbyMgrScript.get_instance()
	if not mgr or mgr.active_party.is_empty():
		return
		
	var parent_map = get_parent()
	if not parent_map:
		return
		
	# Ensure local player receives starting match gear («Старый топор» и «Старый мешок»)
	var p = parent_map.find_child("Player", true, false)
	if p and p.has_method("grant_starting_match_gear"):
		p.grant_starting_match_gear()
		
	var campfire = parent_map.get_node_or_null("Campfire")
	var camp_pos = campfire.position if campfire else Vector3.ZERO
	camp_pos.y = 0.2
	
	var party = mgr.active_party
	var total_members = party.size()
	if total_members <= 1:
		return
		
	var companion_slot = 0
	var circle_radius = 3.2
	
	for i in range(total_members):
		var p_info = party[i]
		# Skip local player (already in scene as Player)
		if p_info.name == mgr.current_player_name and not p_info.is_bot:
			continue
			
		companion_slot += 1
		var angle = (float(companion_slot) / float(total_members)) * TAU + 0.6
		var spawn_pos = camp_pos + Vector3(cos(angle) * circle_radius, 0.0, sin(angle) * circle_radius)
		
		var char_inst = bacon_scene.instantiate()
		char_inst.name = "PartyCompanion_%d" % companion_slot
		char_inst.position = spawn_pos
		char_inst.scale = Vector3(0.8, 0.8, 0.8)
		
		# Face towards campfire
		var to_fire = (camp_pos - spawn_pos).normalized()
		char_inst.rotation.y = atan2(to_fire.x, to_fire.z)
		
		# 3D Nametag
		var nametag = Label3D.new()
		nametag.position = Vector3(0, 2.1, 0)
		if p_info.is_host:
			nametag.text = "👑 %s [Хост]" % p_info.name
			nametag.modulate = Color(1.0, 0.85, 0.2)
		else:
			nametag.text = "🏕️ %s" % p_info.name
			nametag.modulate = Color(0.88, 0.95, 1.0)
		nametag.font_size = 22
		nametag.outline_size = 4
		nametag.outline_modulate = Color.BLACK
		nametag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		char_inst.add_child(nametag)
		
		parent_map.add_child(char_inst)
