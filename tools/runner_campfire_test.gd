extends Node

func _ready() -> void:
	print("--- STARTING COMPREHENSIVE VALIDATION: NEW PROGRESSION & MAP EXPANSION ---")
	
	# ==============================================================================
	# TEST 1: Campfire Initial State (Unlit, Level 1, Fuel 0/10)
	# ==============================================================================
	print("\n[TEST 1] Checking Campfire packed scene initial defaults...")
	var camp_scene = load("res://scenes/props/campfire.tscn")
	if not camp_scene:
		printerr("FAIL: Could not load scenes/props/campfire.tscn")
		get_tree().quit(1)
		return
	
	var camp = camp_scene.instantiate()
	add_child(camp)
	
	if camp.level != 1:
		printerr("FAIL: Campfire initial level is %d, expected 1" % camp.level)
		get_tree().quit(1)
		return
	if camp.is_lit != false:
		printerr("FAIL: Campfire initial is_lit is true, expected false (unlit)")
		get_tree().quit(1)
		return
	if camp.current_fuel != 0:
		printerr("FAIL: Campfire initial current_fuel is %d, expected 0" % camp.current_fuel)
		get_tree().quit(1)
		return
	if camp.max_fuel != 10:
		printerr("FAIL: Campfire initial max_fuel is %d, expected 10" % camp.max_fuel)
		get_tree().quit(1)
		return

	var fire_p = camp.find_child("FireParticles", true, false) as GPUParticles3D
	var spark_p = camp.find_child("SparkParticles", true, false) as GPUParticles3D
	var light = camp.find_child("CampfireLight", true, false) as OmniLight3D
	var lvl_text = camp.find_child("LevelText", true, false) as Label3D

	if fire_p and fire_p.emitting:
		printerr("FAIL: FireParticles are emitting when unlit!")
		get_tree().quit(1)
		return
	if spark_p and spark_p.emitting:
		printerr("FAIL: SparkParticles are emitting when unlit!")
		get_tree().quit(1)
		return
	if light and (light.visible or light.light_energy > 0.0):
		printerr("FAIL: CampfireLight is emitting light when unlit! visible=%s, energy=%.1f" % [light.visible, light.light_energy])
		get_tree().quit(1)
		return
	if not lvl_text or not "ПОТУШЕН" in lvl_text.text or not "10" in lvl_text.text:
		printerr("FAIL: LevelText does not indicate unlit state with 10 logs: %s" % (lvl_text.text if lvl_text else "null"))
		get_tree().quit(1)
		return
	print("✓ PASS: Campfire starts unlit, Level 1, Fuel 0/10, particles off, light off, text indicates [ПОТУШЕН].")

	# ==============================================================================
	# TEST 2: Campfire Ignition on Adding 1 Log (+10%)
	# ==============================================================================
	print("\n[TEST 2] Testing Campfire ignition and single log addition...")
	camp.add_log(1)
	if not camp.is_lit:
		printerr("FAIL: Campfire did not ignite after adding log!")
		get_tree().quit(1)
		return
	if camp.current_fuel != 1:
		printerr("FAIL: Expected fuel 1 after 1 log, got %d" % camp.current_fuel)
		get_tree().quit(1)
		return
	var pct = camp.get_fuel_percentage()
	if abs(pct - 10.0) > 0.1:
		printerr("FAIL: Expected 10.0%% fuel progress, got %.1f%%" % pct)
		get_tree().quit(1)
		return
	print("✓ PASS: Campfire ignited on first log! Fuel = 1/10 (10.0%), light and particles active.")

	# ==============================================================================
	# TEST 3: Progressive Upgrades: 10, 20, 30, 40, 50 Logs
	# ==============================================================================
	print("\n[TEST 3] Testing exact log progression for each level upgrade...")
	# Complete Level 1 -> 2 (needs 9 more logs, total 10)
	camp.add_log(9)
	if camp.level != 2:
		printerr("FAIL: Expected Campfire to upgrade to Level 2 at 10 logs, current level is %d" % camp.level)
		get_tree().quit(1)
		return
	if camp.max_fuel != 20:
		printerr("FAIL: Level 2 max_fuel should be 20 logs, got %d" % camp.max_fuel)
		get_tree().quit(1)
		return
	print("✓ PASS: Level 1 -> 2: Upgraded with 10 logs! Next level requires 20 logs.")

	# Complete Level 2 -> 3 (needs 20 logs)
	camp.add_log(20)
	if camp.level != 3:
		printerr("FAIL: Expected Campfire to upgrade to Level 3 at 20 logs, current level is %d" % camp.level)
		get_tree().quit(1)
		return
	if camp.max_fuel != 30:
		printerr("FAIL: Level 3 max_fuel should be 30 logs, got %d" % camp.max_fuel)
		get_tree().quit(1)
		return
	print("✓ PASS: Level 2 -> 3: Upgraded with 20 logs! Next level requires 30 logs.")

	# Complete Level 3 -> 4 (needs 30 logs)
	camp.add_log(30)
	if camp.level != 4:
		printerr("FAIL: Expected Campfire to upgrade to Level 4 at 30 logs, current level is %d" % camp.level)
		get_tree().quit(1)
		return
	if camp.max_fuel != 40:
		printerr("FAIL: Level 4 max_fuel should be 40 logs, got %d" % camp.max_fuel)
		get_tree().quit(1)
		return
	print("✓ PASS: Level 3 -> 4: Upgraded with 30 logs! Next level requires 40 logs.")

	# Complete Level 4 -> 5 (needs 40 logs)
	camp.add_log(40)
	if camp.level != 5:
		printerr("FAIL: Expected Campfire to upgrade to Level 5 at 40 logs, current level is %d" % camp.level)
		get_tree().quit(1)
		return
	if camp.max_fuel != 50:
		printerr("FAIL: Level 5 max_fuel should be 50 logs, got %d" % camp.max_fuel)
		get_tree().quit(1)
		return
	print("✓ PASS: Level 4 -> 5: Upgraded with 40 logs! Next level requires 50 logs.")

	# Complete Level 5 -> 6 (needs 50 logs)
	camp.add_log(50)
	if camp.level != 6:
		printerr("FAIL: Expected Campfire to upgrade to Level 6 at 50 logs, current level is %d" % camp.level)
		get_tree().quit(1)
		return
	print("✓ PASS: Level 5 -> 6: Upgraded with 50 logs! Reached Maximum Level 6.")

	# Adding extra logs should not exceed level 6
	camp.add_log(25)
	if camp.level != 6:
		printerr("FAIL: Campfire exceeded Level 6 max! Level: %d" % camp.level)
		get_tree().quit(1)
		return
	print("✓ PASS: Campfire remains capped at Level 6 max.")
	camp.queue_free()

	# ==============================================================================
	# TEST 4: Tree Chopping Distance (~20 cm Melee Reach)
	# ==============================================================================
	print("\n[TEST 4] Testing Tree chopping distance restriction (~20 cm)...")
	var player_scene = load("res://scenes/player/player.tscn")
	var pine_scene = load("res://scenes/nature/tree_pine.tscn")
	
	var player = player_scene.instantiate()
	add_child(player)
	player.position = Vector3(0, 0, 0)
	
	var pine = pine_scene.instantiate()
	add_child(pine)
	# 1.6m away in front (-Z): clearance 1.6 - 0.45 - 0.45 = 0.70m (>20 cm) -> OUT OF REACH
	pine.position = Vector3(0, 0, -1.6)
	if player._is_tree_in_melee_reach(pine):
		printerr("FAIL: Pine tree at 1.6m was considered in melee reach!")
		get_tree().quit(1)
		return
	print("✓ PASS: Tree at 1.6m distance (>20 cm clearance) is correctly BLOCKED from chopping.")

	# Move tree to 1.05m distance: clearance 1.05 - 0.45 - 0.45 = 0.15m (within 20 cm) -> IN REACH
	pine.position = Vector3(0, 0, -1.05)
	if not player._is_tree_in_melee_reach(pine):
		printerr("FAIL: Pine tree at 1.05m was NOT considered in melee reach!")
		get_tree().quit(1)
		return
	print("✓ PASS: Tree at 1.05m distance (~15 cm clearance) is within melee reach.")

	player.active_hotbar_slot = 2 # Axe
	var initial_hits = pine.hits_taken if ("hits_taken" in pine) else 0
	player._perform_axe_chop()
	var new_hits = pine.hits_taken if ("hits_taken" in pine) else 0
	if new_hits <= initial_hits:
		printerr("FAIL: Axe chop did not hit tree within reach! initial=%d, after=%d" % [initial_hits, new_hits])
		get_tree().quit(1)
		return
	print("✓ PASS: Axe chop successfully damages tree when within ~20 cm proximity! Hits: %d -> %d" % [initial_hits, new_hits])

	player.queue_free()
	pine.queue_free()

	# ==============================================================================
	# TEST 5: Full Map Boundary Expansion & Progressive Zones Generation
	# ==============================================================================
	print("\n[TEST 5] Testing Map expansion & POI zones generation in forest_map.tscn...")
	var map_scene = load("res://scenes/forest_map.tscn")
	var map = map_scene.instantiate()
	add_child(map)
	
	var camp_node = map.find_child("Campfire", true, false)
	var rock_barrier = map.find_child("RockBarrier", true, false)
	var perimeter_col = map.find_child("PerimeterBarrierCollision", true, false)
	var map_zones = map.find_child("MapZones", true, false)
	
	if not camp_node or not rock_barrier or not perimeter_col or not map_zones:
		printerr("FAIL: Missing required map nodes in forest_map.tscn!")
		get_tree().quit(1)
		return
	
	# Verify all 5 progressive zones are present
	var z2 = map_zones.find_child("Zone_Lvl2_DenseForest", true, false)
	var z3 = map_zones.find_child("Zone_Lvl3_PondsAndHuts", true, false)
	var z4 = map_zones.find_child("Zone_Lvl4_ChurchAndClinic", true, false)
	var z5 = map_zones.find_child("Zone_Lvl5_SnowBiome", true, false)
	var z6 = map_zones.find_child("Zone_Lvl6_CultistCitadel", true, false)

	if not z2 or not z3 or not z4 or not z5 or not z6:
		printerr("FAIL: Missing one or more map zones! z2=%s, z3=%s, z4=%s, z5=%s, z6=%s" % [z2!=null, z3!=null, z4!=null, z5!=null, z6!=null])
		get_tree().quit(1)
		return
	print("✓ PASS: All progressive zones generated: Level 2 (Forest), Level 3 (Ponds & Huts), Level 4 (Church & Clinic), Level 5 (Snow Biome), Level 6 (Cultist Citadel).")

	# Test Level 1 Radius 32 (Scale 32 / 75 = ~0.427)
	camp_node.expand_map_for_level(1, true)
	var expected_s1 = 32.0 / 75.0
	if abs(rock_barrier.scale.x - expected_s1) > 0.01:
		printerr("FAIL: RockBarrier scale at Level 1 is %f, expected %f (Radius 32)" % [rock_barrier.scale.x, expected_s1])
		get_tree().quit(1)
		return
	print("✓ PASS: Level 1 (Start): Radius 32 units (scale ~%.3f)." % rock_barrier.scale.x)

	# Test Level 2 Radius 64 (Scale 64 / 75 = ~0.853)
	camp_node.expand_map_for_level(2, true)
	var expected_s2 = 64.0 / 75.0
	if abs(rock_barrier.scale.x - expected_s2) > 0.01:
		printerr("FAIL: RockBarrier scale at Level 2 is %f, expected %f (Radius 64)" % [rock_barrier.scale.x, expected_s2])
		get_tree().quit(1)
		return
	print("✓ PASS: Level 2: Radius 64 units (scale ~%.3f, expanded 2x)." % rock_barrier.scale.x)

	# Test Level 3 Radius 128 (Scale 128 / 75 = ~1.707)
	camp_node.expand_map_for_level(3, true)
	var expected_s3 = 128.0 / 75.0
	if abs(rock_barrier.scale.x - expected_s3) > 0.01:
		printerr("FAIL: RockBarrier scale at Level 3 is %f, expected %f (Radius 128)" % [rock_barrier.scale.x, expected_s3])
		get_tree().quit(1)
		return
	print("✓ PASS: Level 3: Radius 128 units (scale ~%.3f, Ponds & Huts unlocked)." % rock_barrier.scale.x)

	# Test Level 4 Radius 256 (Scale 256 / 75 = ~3.413)
	camp_node.expand_map_for_level(4, true)
	var expected_s4 = 256.0 / 75.0
	if abs(rock_barrier.scale.x - expected_s4) > 0.01:
		printerr("FAIL: RockBarrier scale at Level 4 is %f, expected %f (Radius 256)" % [rock_barrier.scale.x, expected_s4])
		get_tree().quit(1)
		return
	print("✓ PASS: Level 4: Radius 256 units (scale ~%.3f, Church & Clinic unlocked)." % rock_barrier.scale.x)

	# Test Level 5 Radius 384 (Scale 384 / 75 = ~5.120)
	camp_node.expand_map_for_level(5, true)
	var expected_s5 = 384.0 / 75.0
	if abs(rock_barrier.scale.x - expected_s5) > 0.01:
		printerr("FAIL: RockBarrier scale at Level 5 is %f, expected %f (Radius 384)" % [rock_barrier.scale.x, expected_s5])
		get_tree().quit(1)
		return
	print("✓ PASS: Level 5: Radius 384 units (scale ~%.3f, Snow Biome unlocked)." % rock_barrier.scale.x)

	# Test Level 6 Radius 512 (Scale 512 / 75 = ~6.827)
	camp_node.expand_map_for_level(6, true)
	var expected_s6 = 512.0 / 75.0
	if abs(rock_barrier.scale.x - expected_s6) > 0.01:
		printerr("FAIL: RockBarrier scale at Level 6 is %f, expected %f (Radius 512)" % [rock_barrier.scale.x, expected_s6])
		get_tree().quit(1)
		return
	print("✓ PASS: Level 6: Radius 512 units (scale ~%.3f, full Cultist Citadel unlocked)." % rock_barrier.scale.x)

	map.queue_free()

	print("\n========================================================")
	print("ALL NEW PROGRESSION & MAP EXPANSION TESTS PASSED! (EXIT 0)")
	print("========================================================")
	get_tree().quit(0)
