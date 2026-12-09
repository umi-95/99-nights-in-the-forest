@tool
extends SceneTree

func _init():
	print("\n==================================================================")
	print("🔬 TESTING NEW USER FEATURES: COOLDOWN 0.8s, E PLANT, CROSSHAIR AIM, LOGS UNPUSHABLE, CAMPFIRE & SHREDDER")
	print("==================================================================")
	
	var root = Node3D.new()
	root.name = "TestRoot"
	
	var PlayerScript = load("res://scripts/player.gd")
	var LogScript = load("res://scripts/log_item.gd")
	var SaplingScript = load("res://scripts/sapling_item.gd")
	var TreeScript = load("res://scripts/choppable_tree.gd")
	var CampfireScript = load("res://scripts/campfire_controller.gd")
	var WorkbenchScript = load("res://scripts/workbench_controller.gd")
	var ShredderScript = load("res://scripts/shredder_controller.gd")
	
	var player = PlayerScript.new()
	player.name = "Player"
	root.add_child(player)
	player.inventory_unlocked = true
	
	# -------------------------------------------------------------------------
	# 1. AXE CHOP COOLDOWN 0.8 SECONDS
	# -------------------------------------------------------------------------
	print("\n[TEST 1] Axe Chop Cooldown (0.8s):")
	var tree = TreeScript.new()
	tree.name = "TestTree"
	root.add_child(tree)
	
	player.active_hotbar_slot = 2 # Axe equipped
	player._aim_target = tree
	
	# First chop: should succeed and hit tree
	assert(player.chop_cooldown_duration == 0.8, "Axe chop cooldown must be configured to 0.8 seconds!")
	player._perform_axe_chop()
	assert(tree.hits_taken == 1, "First chop must deal 1 hit to tree!")
	assert(is_equal_approx(player._chop_cooldown_timer, 0.8), "Chop cooldown timer must be 0.8s immediately after click!")
	print("  -> First chop struck tree (1/14 hits), cooldown set to 0.8s: PASSED!")
	
	# Second chop immediately (spam click): must be blocked by 0.8s cooldown!
	player._perform_axe_chop()
	assert(tree.hits_taken == 1, "Immediate subsequent clicks must NOT strike tree within 0.8s!")
	print("  -> Rapid spam click during cooldown blocked: PASSED!")
	
	# Simulate 0.5s passing (still 0.3s cooldown remaining)
	player._process(0.5)
	assert(player._chop_cooldown_timer > 0.0, "Cooldown timer should still be active at 0.5s!")
	player._perform_axe_chop()
	assert(tree.hits_taken == 1, "Click at 0.5s must still be blocked by 0.8s cooldown!")
	print("  -> Strike at 0.5s elapsed blocked: PASSED!")
	
	# Simulate remaining 0.31s passing (cooldown elapsed)
	player._process(0.31)
	assert(player._chop_cooldown_timer <= 0.0, "Cooldown timer must have expired after > 0.8s total!")
	player._perform_axe_chop()
	assert(tree.hits_taken == 2, "Chop after 0.8s cooldown must succeed and hit tree (2/14)!")
	print("  -> Chop after full 0.8s elapsed succeeded: PASSED!")

	# -------------------------------------------------------------------------
	# 2. UNPUSHABLE LOGS
	# -------------------------------------------------------------------------
	print("\n[TEST 2] Unpushable Logs (cannot be pushed when walking into them):")
	var log_test = LogScript.new()
	root.add_child(log_test)
	assert(log_test.axis_lock_linear_x == true, "Log linear X axis must be locked to prevent horizontal pushing!")
	assert(log_test.axis_lock_linear_z == true, "Log linear Z axis must be locked to prevent horizontal pushing!")
	print("  -> LogItem has horizontal linear axes locked against physics pushing: PASSED!")

	# -------------------------------------------------------------------------
	# 3. BUTTON [E] PLANTS SAPLING (DOES NOT PICK UP ITEMS)
	# -------------------------------------------------------------------------
	print("\n[TEST 3] Button [E] Plants Sapling (Never picks up items):")
	var sapling_test = SaplingScript.new()
	sapling_test.name = "TestSapling"
	root.add_child(sapling_test)
	
	player.sack_items.clear()
	player._aim_target = sapling_test
	
	var ev_e = InputEventKey.new()
	ev_e.pressed = true
	ev_e.keycode = KEY_E
	
	player._input(ev_e)
	assert(sapling_test.is_planted == true, "Pressing [E] looking at sapling must plant it in the ground!")
	assert(player.get_total_bag_items() == 0, "Pressing [E] must NOT collect sapling into bag!")
	print("  -> Pressing [E] on sapling plants it and does NOT pick it up into bag: PASSED!")
	
	# Pressing [E] on a log must NOT collect the log
	var log_e_test = LogScript.new()
	log_e_test.name = "TestLogE"
	root.add_child(log_e_test)
	player._aim_target = log_e_test
	player._input(ev_e)
	assert(player.get_total_bag_items() == 0, "Pressing [E] on log must NEVER collect it into bag!")
	print("  -> Pressing [E] on log does NOT collect it into bag: PASSED!")
	
	# Pressing [F] on log DOES collect it
	var ev_f = InputEventKey.new()
	ev_f.pressed = true
	ev_f.keycode = KEY_F
	player._input(ev_f)
	assert(player.get_log_count() == 1, "Pressing [F] on log must collect it into bag!")
	print("  -> Pressing [F] on log collects it into bag: PASSED!")

	# -------------------------------------------------------------------------
	# 4. CROSSHAIR-ONLY PICKUP (NO PROXIMITY AUTO-PICKUP)
	# -------------------------------------------------------------------------
	print("\n[TEST 4] Crosshair Precision Aiming (No proximity auto-targeting):")
	player._aim_target = null
	# When looking away from item (null aim target), pressing [F] ejects or does nothing
	var initial_logs = player.get_log_count()
	player._input(ev_f)
	assert(player.get_log_count() == initial_logs - 1, "Pressing [F] without crosshair aiming at item must not collect nearby items!")
	print("  -> Crosshair precision aiming (no proximity fallback): PASSED!")

	# -------------------------------------------------------------------------
	# 5. CAMPFIRE LOG FEEDING & PERCENTAGE SCALING BY LEVEL
	# -------------------------------------------------------------------------
	print("\n[TEST 5] Campfire Log Feeding & Level Scaling:")
	var campfire = CampfireScript.new()
	campfire.name = "Campfire"
	root.add_child(campfire)
	campfire.level = 4
	campfire.current_fuel = 64
	campfire.max_fuel = 100
	campfire._update_display()
	
	assert(campfire.get_fuel_percentage() == 64.0, "Campfire level 4 initial percentage must be 64%!")
	
	# Give player 1 log
	player.sack_items.clear()
	player.add_log_to_bag()
	assert(player.get_log_count() == 1, "Player must have 1 log in bag!")
	
	player._aim_target = campfire
	player._input(ev_e) # Press [E] aiming at Campfire
	
	assert(player.get_log_count() == 0, "Log must be consumed from player's bag into campfire!")
	assert(campfire.current_fuel == 65, "Campfire fuel must increase to 65!")
	assert(campfire.get_fuel_percentage() == 65.0, "Campfire percentage must increase to 65% for Level 4!")
	print("  -> Adding log to campfire increases fuel to 65 / 100 (65%): PASSED!")
	
	# Level 1 test: Level 1 max fuel is 20, so each log gives 5.0%
	var camp_lvl1 = CampfireScript.new()
	camp_lvl1.level = 1
	camp_lvl1._update_level_stats()
	camp_lvl1.current_fuel = 10
	assert(camp_lvl1.get_percent_per_log() == 5.0, "Level 1 campfire gives 5.0% per log!")
	camp_lvl1.add_log(1)
	assert(is_equal_approx(camp_lvl1.get_fuel_percentage(), 55.0), "Adding log to Level 1 campfire (11/20) fills 55%: PASSED!")
	print("  -> Campfire percentage scaling by level: PASSED!")

	# -------------------------------------------------------------------------
	# 6. SHREDDER & WORKBENCH: FEEDING LOG CREATES 1 WOOD MATERIAL
	# -------------------------------------------------------------------------
	print("\n[TEST 6] Shredder & Workbench Wood Materials:")
	var workbench = WorkbenchScript.new()
	workbench.name = "Workbench"
	root.add_child(workbench)
	
	var shredder = ShredderScript.new()
	shredder.name = "Shredder"
	root.add_child(shredder)
	
	assert(workbench.get_wood_materials() == 0, "Workbench must start with 0 wood materials!")
	
	# Player has 1 log
	player.sack_items.clear()
	player.add_log_to_bag()
	assert(player.get_log_count() == 1, "Player has 1 log in bag!")
	
	player._aim_target = shredder
	player._input(ev_e) # Press [E] aiming at Shredder
	
	assert(player.get_log_count() == 0, "Log must be consumed from player's bag into shredder!")
	assert(workbench.get_wood_materials() == 1, "Workbench must receive exactly 1 wood material from shredded log!")
	print("  -> Feeding log into shredder adds 1 wood material to workbench: PASSED!")
	
	# Feed second log
	player.add_log_to_bag()
	player._input(ev_e)
	assert(workbench.get_wood_materials() == 2, "Workbench must receive second wood material (total 2): PASSED!")
	print("  -> Feeding second log adds second wood material (total 2): PASSED!")

	print("\n==================================================================")
	print("🎉 ALL NEW USER FEATURE VERIFICATION TESTS PASSED SUCCESSFULLY!")
	print("==================================================================")
	quit()
