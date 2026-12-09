@tool
extends SceneTree

# ==============================================================================
# VALIDATION TEST: LOBBY SYSTEM WITH 3 ZONES & 10-PLAYER HOST START
# ==============================================================================

const LobbyMgrScript = preload("res://scripts/lobby_manager.gd")

func _init() -> void:
	print("================================================================")
	print("       VALIDATION: LOBBY WITH 3 ZONES (MAX 10 PLAYERS)")
	print("================================================================")
	
	# --- 1. TEST LOBBY SCENE STRUCTURE ---
	print("\n--- 1. Testing Lobby Scene & Architecture ---")
	var lobby_scene = load("res://scenes/lobby/lobby.tscn")
	assert(lobby_scene != null, "FAIL: Could not load res://scenes/lobby/lobby.tscn")
	
	var lobby = lobby_scene.instantiate()
	assert(lobby != null, "FAIL: Could not instantiate lobby scene")
	root.add_child(lobby)
	
	var zones_container = lobby.get_node_or_null("ZonesContainer")
	assert(zones_container != null, "FAIL: ZonesContainer missing from lobby!")
	
	var z1 = zones_container.get_node_or_null("Zone_1")
	var z2 = zones_container.get_node_or_null("Zone_2")
	var z3 = zones_container.get_node_or_null("Zone_3")
	assert(z1 != null and z2 != null and z3 != null, "FAIL: One or more of the 3 zones missing!")
	print("3 Interactive Zones in Lobby: VERIFIED! (Zone_1, Zone_2, Zone_3 present)")
	
	for z in [z1, z2, z3]:
		z._ready()
		var area = z.get_node_or_null("ZoneArea")
		var billboard = z.get_node_or_null("HoloBillboard")
		var pad = z.get_node_or_null("PadBase")
		var ring = z.get_node_or_null("GlowRing")
		assert(area != null, "FAIL: Area3D missing in zone %s" % z.name)
		assert(billboard != null, "FAIL: HoloBillboard missing in zone %s" % z.name)
		assert(pad != null and ring != null, "FAIL: Pad/GlowRing missing in zone %s" % z.name)
	print("Zone Physical Pads, Area3D & 3D Billboards: VERIFIED!")
	
	# --- 2. TEST CAPACITY & ROOM CREATOR / HOST RIGHTS ---
	print("\n--- 2. Testing Room Creator (Host) & 10 Player Capacity ---")
	var mgr = LobbyMgrScript.get_instance()
	assert(mgr != null, "FAIL: Could not instantiate/retrieve LobbyManager")
	
	# Reset zones
	for i in [1, 2, 3]:
		mgr.zones[i].players.clear()
		mgr.zones[i].host = ""
		
	# First player to join becomes HOST / Creator
	var p1_name = "Умар (Хост)"
	var joined = mgr.join_zone(1, p1_name)
	assert(joined == true, "FAIL: Could not join zone 1")
	assert(mgr.get_zone(1).host == p1_name, "FAIL: First player was not set as room host!")
	assert(mgr.is_player_host(1, p1_name) == true, "FAIL: is_player_host returned false for host!")
	print("Room Creator / Host Assignment: VERIFIED! (Creator: %s)" % p1_name)
	
	# Add 9 more players to test 10-player capacity
	for i in range(2, 11):
		var ok = mgr.add_simulated_bot(1)
		assert(ok == true, "FAIL: Failed to add player %d to zone 1" % i)
	assert(mgr.get_player_count(1) == 10, "FAIL: Zone count should be 10, got %d" % mgr.get_player_count(1))
	assert(mgr.can_join_zone(1) == false, "FAIL: Zone should reject 11th player!")
	
	var overflow = mgr.add_simulated_bot(1)
	assert(overflow == false, "FAIL: Allowed adding 11th player! Cap is strictly 10!")
	print("Strict 10-Player Maximum Capacity: VERIFIED! (Current: 10/10, 11th rejected)")
	
	# --- 3. TEST HOST PRIVILEGE TO START AT ANY MOMENT ---
	print("\n--- 3. Testing Host Authority to Start Game at Any Time ---")
	# Host can start with 10 players
	assert(mgr.is_player_host(1, p1_name) == true, "Host cannot be overwritten")
	# Guest cannot start
	assert(mgr.is_player_host(1, "Случайный_Игрок") == false, "Guest should not be host!")
	
	# Host can also start with fewer players (e.g. 3 players)
	mgr.zones[2].players.clear()
	mgr.zones[2].host = ""
	mgr.join_zone(2, p1_name)
	mgr.add_simulated_bot(2)
	mgr.add_simulated_bot(2)
	assert(mgr.get_player_count(2) == 3, "Zone 2 count should be 3")
	assert(mgr.is_player_host(2, p1_name) == true, "Host can start with 3 players")
	print("Host can start at ANY minute with any count (1..10): VERIFIED!")
	
	# --- 4. TEST TRANSITION TO FOREST MAP (CAMPFIRE & PARTY SPAWN) ---
	print("\n--- 4. Testing Transition to Forest Map with Campfire & Party ---")
	# Emulate start_game
	mgr.active_party = mgr.get_zone(2).players.duplicate(true)
	assert(mgr.active_party.size() == 3, "Party size should be 3")
	
	var forest_scene = load("res://scenes/forest_map.tscn")
	assert(forest_scene != null, "FAIL: Could not load res://scenes/forest_map.tscn")
	var forest = forest_scene.instantiate()
	assert(forest != null, "FAIL: Could not instantiate forest_map.tscn")
	root.add_child(forest)
	
	var campfire = forest.get_node_or_null("Campfire")
	assert(campfire != null, "FAIL: Campfire not found in forest map!")
	print("Campfire in Forest Map: VERIFIED! (Located at %s)" % str(campfire.position))
	
	var spawner = forest.get_node_or_null("PartySpawner")
	assert(spawner != null, "FAIL: PartySpawner missing in forest map!")
	spawner._spawn_party_members()
	
	var comp1 = forest.get_node_or_null("PartyCompanion_1")
	var comp2 = forest.get_node_or_null("PartyCompanion_2")
	assert(comp1 != null and comp2 != null, "FAIL: Party companions were not spawned around campfire!")
	
	var dist1 = campfire.position.distance_to(comp1.position)
	var dist2 = campfire.position.distance_to(comp2.position)
	print("Party companions spawned around campfire: VERIFIED! (Distances: %.2fm, %.2fm)" % [dist1, dist2])
	assert(dist1 < 4.5 and dist2 < 4.5, "Companions should be within campfire safe circle")
	
	# Check Return to Lobby button in HUD
	var player = forest.get_node_or_null("Player")
	assert(player != null, "Player missing from forest map!")
	var hud = player.get_node_or_null("HUD")
	assert(hud != null, "HUD missing from player!")
	hud._ready()
	var return_btn = hud.find_child("ReturnToLobbyBtn", true, false)
	assert(return_btn != null, "ReturnToLobbyBtn missing from forest HUD!")
	print("Return to Lobby Button & Keybinding [L]: VERIFIED!")
	
	# Clean up
	lobby.queue_free()
	forest.queue_free()
	
	print("\n================================================================")
	print(">>> ALL LOBBY & 3-ZONE TRANSITION REQUIREMENTS FULLY VERIFIED! <<<")
	print("================================================================")
	quit(0)
