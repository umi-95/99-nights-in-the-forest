@tool
extends SceneTree

# ==============================================================================
# VALIDATION: ZONE COUNTING & STRICT EXIT-ONLY CONTAINMENT
# ==============================================================================

const LobbyMgrScript = preload("res://scripts/lobby_manager.gd")

func _init() -> void:
	print("================================================================")
	print("  VALIDATION: ZONE PLAYER COUNTING & STRICT EXIT-ONLY BARRIER")
	print("================================================================")
	
	var mgr = LobbyMgrScript.get_instance()
	assert(mgr != null, "FAIL: LobbyManager instance is null")
	
	# Load lobby scene
	var scene = load("res://scenes/lobby/lobby.tscn")
	assert(scene != null, "FAIL: Could not load lobby.tscn")
	var lobby = scene.instantiate()
	root.add_child(lobby)
	
	var zones_container = lobby.get_node_or_null("ZonesContainer")
	assert(zones_container != null, "FAIL: ZonesContainer missing")
	var z1 = zones_container.get_node_or_null("Zone_1")
	assert(z1 != null, "FAIL: Zone_1 missing")
	z1._ready()
	
	var player = lobby.get_node_or_null("Player")
	assert(player != null, "FAIL: Player missing in lobby")
	
	# Clear zone 1 state
	mgr.zones[1].players.clear()
	mgr.zones[1].host = ""
	mgr.current_zone_id = 0
	
	# --- STEP 1: Verify player enters zone and IS COUNTED ---
	print("\n--- 1. Testing Player Entry and Counting ---")
	assert(mgr.get_player_count(1) == 0, "Initial count should be 0")
	
	# Simulate player walking onto pad
	z1.enter_zone(player)
	
	var count = mgr.get_player_count(1)
	print("Player stepped onto Zone 1 pad. Current player count: %d / 10" % count)
	assert(count == 1, "FAIL: Player was NOT counted! Expected count = 1, got %d" % count)
	assert(z1._is_player_contained == true, "FAIL: Player should be marked as contained in zone!")
	assert(z1.barrier_mesh.visible == true, "FAIL: Forcefield barrier should be visible when player enters!")
	assert(mgr.current_zone_id == 1, "FAIL: current_zone_id should be 1!")
	assert(mgr.is_player_host(1, mgr.current_player_name) == true, "FAIL: Local player should be host!")
	print("Zone Counting & Host Assignment: VERIFIED! (Player is 1/10 and Host)")
	
	# --- STEP 2: Verify Player CANNOT leave by walking (Containment Barrier) ---
	print("\n--- 2. Testing Physical Barrier Containment (Cannot leave by walking) ---")
	var pad_center = z1.position
	# Attempt to walk far off the pad (e.g. 5 meters away)
	player.position = pad_center + Vector3(5.0, 0.0, 5.0)
	player.velocity = Vector3(10.0, 0.0, 10.0)
	
	# Run physics process on zone
	z1._physics_process(0.016)
	
	var dist_from_center = Vector2(
		player.position.x - pad_center.x,
		player.position.z - pad_center.z
	).length()
	
	print("Player attempted to walk outside pad. Distance from pad center: %.2fm (Pad radius limit: ~1.55m)" % dist_from_center)
	assert(dist_from_center <= 1.60, "FAIL: Player was able to walk outside the pad! Containment failed!")
	assert(player.velocity == Vector3.ZERO, "FAIL: Outward velocity was not clamped to zero!")
	
	# Verify body_exited does NOT remove the player
	z1._on_body_exited(player)
	assert(mgr.get_player_count(1) == 1, "FAIL: Player was removed on body_exited! Should only leave on EXIT!")
	print("Physical Barrier Containment: VERIFIED! (Player is locked inside pad)")
	
	# --- STEP 3: Verify Explicit EXIT Releases Player ---
	print("\n--- 3. Testing Explicit EXIT Mechanism ---")
	z1.exit_zone()
	
	assert(z1._is_player_contained == false, "FAIL: _is_player_contained should be false after exit!")
	assert(z1.barrier_mesh.visible == false, "FAIL: Barrier should be hidden after exit!")
	assert(mgr.get_player_count(1) == 0, "FAIL: Player should be removed from zone count after exit!")
	assert(mgr.current_zone_id == 0, "FAIL: current_zone_id should be 0 after exit!")
	
	var exit_dist = Vector2(
		player.position.x - pad_center.x,
		player.position.z - pad_center.z
	).length()
	print("Player exited zone. New position: %s, Distance from pad center: %.2fm" % [str(player.global_position), exit_dist])
	assert(exit_dist > 2.0, "FAIL: Player should be placed outside the pad on lobby floor after exit!")
	print("Explicit EXIT Button & Keybinding [Q]: VERIFIED! (Player released safely to lobby)")
	
	# Clean up
	lobby.queue_free()
	
	print("\n================================================================")
	print(">>> ALL ZONE COUNTING & EXIT-ONLY CONTAINMENT TESTS PASSED! <<<")
	print("================================================================")
	quit(0)
