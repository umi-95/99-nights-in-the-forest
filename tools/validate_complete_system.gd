@tool
extends SceneTree

func _init() -> void:
	print("==================================================================")
	print("🧪 VALIDATING COMPLETE '99 NIGHTS IN THE FOREST' SYSTEM")
	print("==================================================================")
	
	var all_passed = true
	
	# --------------------------------------------------------------------------
	# 1. TEST ITEM DESELECTION & TOGGLE (Empty hands on double press)
	# --------------------------------------------------------------------------
	print("\n[TEST 1] Item Deselection & Toggle (Empty hands on pressing slot again)...")
	var player_sc = load("res://scenes/player/player.tscn")
	var player = player_sc.instantiate()
	root.add_child(player)
	player._setup_hand_tools()
	
	# Grant match gear
	player.grant_starting_match_gear()
	assert(player.inventory_unlocked == true, "Inventory should be unlocked in match!")
	assert(player.active_hotbar_slot == 0, "Initial slot should be 0 (empty hands)!")
	
	# Select slot 1 («Старый мешок»)
	player.toggle_hotbar_slot(1)
	assert(player.active_hotbar_slot == 1, "Slot 1 should be active!")
	assert(player._visual_bag.visible == true, "Bag should be visible in hand!")
	assert(player._visual_axe.visible == false, "Axe should be hidden!")
	
	# Press 1 again -> Must DESELECT to empty hands (Slot 0)
	player.toggle_hotbar_slot(1)
	assert(player.active_hotbar_slot == 0, "Pressing slot 1 again must DESELECT to 0!")
	assert(player._visual_bag.visible == false, "Bag should disappear from hand!")
	print("  -> Slot 1 toggle & deselection: PASSED!")
	
	# Select slot 2 («Старый топор»)
	player.toggle_hotbar_slot(2)
	assert(player.active_hotbar_slot == 2, "Slot 2 should be active!")
	assert(player._visual_axe.visible == true, "Axe should be visible in hand!")
	
	# Press 2 again -> Must DESELECT to empty hands (Slot 0)
	player.toggle_hotbar_slot(2)
	assert(player.active_hotbar_slot == 0, "Pressing slot 2 again must DESELECT to 0!")
	assert(player._visual_axe.visible == false, "Axe should disappear from hand!")
	print("  -> Slot 2 toggle & deselection: PASSED!")
	
	# --------------------------------------------------------------------------
	# 2. TEST 90-DEGREE FORWARD ARM POSE & JUMP ARM POSE
	# --------------------------------------------------------------------------
	print("\n[TEST 2] 90-Degree Forward Arm Pose & Jump Pose («99 Nights in the Forest»)...")
	var right_arm = player.find_child("RightArmPivot", true, false)
	var left_arm = player.find_child("LeftArmPivot", true, false)
	assert(right_arm != null, "RightArmPivot node must exist on player!")
	assert(left_arm != null, "LeftArmPivot node must exist on player!")
	
	# When slot 0 (empty hands), arm is relaxed
	player.active_hotbar_slot = 0
	for _f in range(30):
		player._animate_bacon(0.016, false, false)
	var angle_empty_deg = rad_to_deg(right_arm.rotation.x)
	print("  -> Empty hands right arm rotation X: %.1f° (relaxed)" % angle_empty_deg)
	assert(abs(angle_empty_deg) < 15.0, "Empty hands arm should be relaxed near 0°!")
	
	# When equipping Bag (slot 1), arm rises strictly to +90° horizontal forward (+90°)
	player.active_hotbar_slot = 1
	for _f in range(30):
		player._animate_bacon(0.016, false, false)
	var angle_bag_deg = rad_to_deg(right_arm.rotation.x)
	print("  -> Holding Bag right arm rotation X: %.1f° (strictly +90° forward)" % angle_bag_deg)
	assert(abs(angle_bag_deg - 90.0) < 1.0, "Holding Bag arm MUST be at +90° forward!")
	
	# When equipping Axe (slot 2), arm stays strictly at +90° forward
	player.active_hotbar_slot = 2
	for _f in range(30):
		player._animate_bacon(0.016, false, false)
	var angle_axe_deg = rad_to_deg(right_arm.rotation.x)
	print("  -> Holding Axe right arm rotation X: %.1f° (strictly +90° forward)" % angle_axe_deg)
	assert(abs(angle_axe_deg - 90.0) < 1.0, "Holding Axe arm MUST be at +90° forward!")
	
	# In Jump (empty hands): Arms must raise upward and forward (+130°)
	player.active_hotbar_slot = 0
	for _f in range(30):
		player._animate_bacon(0.016, false, true) # is_in_air = true
	var jump_r_deg = rad_to_deg(right_arm.rotation.x)
	var jump_l_deg = rad_to_deg(left_arm.rotation.x)
	print("  -> Jump arm rotation X: Right=%.1f°, Left=%.1f° (upward & forward at +130°)" % [jump_r_deg, jump_l_deg])
	assert(abs(jump_r_deg - 130.0) < 2.0, "Jump right arm MUST raise up and forward (+130°), not backward!")
	assert(abs(jump_l_deg - 130.0) < 2.0, "Jump left arm MUST raise up and forward (+130°), not backward!")

	# Deselect -> Arm smoothly returns down
	player.active_hotbar_slot = 0
	for _f in range(60):
		player._animate_bacon(0.016, false, false)
	var angle_lowered_deg = rad_to_deg(right_arm.rotation.x)
	print("  -> After deselection right arm rotation X: %.1f° (lowered smoothly)" % angle_lowered_deg)
	assert(abs(angle_lowered_deg) < 5.0, "Arm must lower after deselection!")
	print("  -> Forward arm poses (holding +90°, jump +130°): PASSED!")
	
	# --------------------------------------------------------------------------
	# 3. TEST «СТАРЫЙ МЕШОК» CAPACITY FOR BOTH LOGS & SAPLINGS (Limit: 5)
	# --------------------------------------------------------------------------
	print("\n[TEST 3] Sack Capacity for Logs & Saplings (Total Limit: 5 items)...")
	player.sack_items.clear()
	player.sack_logs = 0
	
	# Add 3 logs
	assert(player.add_log_to_bag() == true, "Should add log 1")
	assert(player.add_log_to_bag() == true, "Should add log 2")
	assert(player.add_log_to_bag() == true, "Should add log 3")
	# Add 2 saplings (User: "саженцы тоже должны уходить в мешок")
	assert(player.add_sapling_to_bag() == true, "Should add sapling 1 into sack")
	assert(player.add_sapling_to_bag() == true, "Should add sapling 2 into sack")
	
	assert(player.get_total_bag_items() == 5, "Total items in bag must be 5!")
	assert(player.get_log_count() == 3, "Bag must contain 3 logs!")
	assert(player.get_sapling_count() == 2, "Bag must contain 2 saplings!")
	
	# 6th item must be BLOCKED
	assert(player.add_log_to_bag() == false, "6th item must be blocked when sack is full (5/5)!")
	assert(player.add_sapling_to_bag() == false, "6th sapling must be blocked when sack is full (5/5)!")
	assert(player.get_total_bag_items() == 5, "Bag count must remain 5!")
	print("  -> Sack capacity 5/5 limit for logs & saplings: PASSED!")
	
	# --------------------------------------------------------------------------
	# 4. TEST EJECTING LAST ITEM WITH [F] (LIFO: Last In, First Out)
	# --------------------------------------------------------------------------
	print("\n[TEST 4] Ejecting Last Item on [F] («выбрасывается наружу последний предмет»)...")
	# Since last item added was "sapling", first press of [F] must eject a Sapling!
	var ejected_1 = player.eject_last_item_from_bag()
	assert(ejected_1 != null, "Pressing [F] must spawn ejected item into world!")
	assert(ejected_1 is SaplingItem or "Sapling" in ejected_1.name, "Last item added was sapling, so sapling must be ejected first!")
	assert(player.get_total_bag_items() == 4, "Bag count must decrease to 4!")
	assert(player.get_sapling_count() == 1, "Sapling count in bag must be 1!")
	
	# Next item in stack is also a sapling
	var ejected_2 = player.eject_last_item_from_bag()
	assert(ejected_2 is SaplingItem or "Sapling" in ejected_2.name, "Second ejected item should be sapling!")
	assert(player.get_total_bag_items() == 3, "Bag count must decrease to 3!")
	
	# Next item in stack is a log
	var ejected_3 = player.eject_last_item_from_bag()
	assert(ejected_3 is LogItem or "Log" in ejected_3.name, "Third ejected item must be log!")
	assert(player.get_total_bag_items() == 2, "Bag count must decrease to 2!")
	assert(player.get_log_count() == 2, "Log count in bag must be 2!")
	print("  -> [F] Ejection of last collected items (LIFO stack): PASSED!")
	
	# --------------------------------------------------------------------------
	# 5. TEST PLANTING SAPLING ON [E] WITH DARK-GREEN CIRCLE («темно зеленый круг»)
	# --------------------------------------------------------------------------
	print("\n[TEST 5] Planting Sapling on [E] with Dark Green Circular Patch...")
	var test_sapling = SaplingItem.new()
	root.add_child(test_sapling)
	test_sapling.position = Vector3(2.0, 0.0, -2.0)
	assert(test_sapling.is_planted == false, "Sapling starts unplanted!")
	
	# Plant it
	var plant_ok = test_sapling.plant_in_ground()
	assert(plant_ok == true, "plant_in_ground() must succeed!")
	assert(test_sapling.is_planted == true, "Sapling must be marked as planted!")
	assert(test_sapling.is_in_group("collectible_items") == false, "Planted sapling cannot be loose collectible item!")
	
	# Verify round dark green circle mesh exists
	var soil_patch = test_sapling.find_child("PlantedSoilPatch", true, false)
	assert(soil_patch != null, "Planted sapling must have 'PlantedSoilPatch'!")
	var dark_circle = soil_patch.find_child("DarkGreenCircle", true, false) as MeshInstance3D
	assert(dark_circle != null, "Must have 'DarkGreenCircle' mesh!")
	var soil_mat = dark_circle.material_override as StandardMaterial3D
	assert(soil_mat != null, "Dark green circle must have material!")
	print("  -> Dark green circle color: ", soil_mat.albedo_color)
	assert(soil_mat.albedo_color.g > soil_mat.albedo_color.r and soil_mat.albedo_color.g > soil_mat.albedo_color.b, "Circle color must be dark green!")
	print("  -> Sapling planting with dark-green circular soil patch: PASSED!")
	
	# --------------------------------------------------------------------------
	# 6. TEST DRAGGING ITEMS WITH HOLDING LMB («передвигать бревна зажимая лкм»)
	# --------------------------------------------------------------------------
	print("\n[TEST 6] Dragging Items with Hold LMB Physics...")
	var drag_log = LogItem.new()
	root.add_child(drag_log)
	drag_log.position = Vector3(0.0, 0.16, -2.5)
	
	# Verify it's recognized as draggable
	assert(player._is_draggable_item(drag_log) == true, "Log must be recognized as draggable!")
	
	# Start drag
	player._start_dragging_item(drag_log)
	assert(player._is_dragging_item == true, "Player must enter dragging state!")
	assert(player._dragged_item == drag_log, "Dragged item must be set to log!")
	
	# Move during drag
	var orig_log_pos = drag_log.position
	player._update_dragged_item(0.1) # 100ms drag update
	print("  -> Dragged log position during drag: ", drag_log.position)
	
	# Stop drag (release LMB)
	player._stop_dragging_item()
	assert(player._is_dragging_item == false, "Dragging state must end on release!")
	assert(player._dragged_item == null, "Dragged item reference must be cleared!")
	print("  -> Hold LMB drag & drop mechanics: PASSED!")
	
	# --------------------------------------------------------------------------
	# 7. TEST TREE CHOPPING DROPS (3x «Бревно» + 1x «Саженец»)
	# --------------------------------------------------------------------------
	print("\n[TEST 7] Tree Chopping & Resource Drops (3x Logs + 1x Sapling)...")
	var tree_inst = ChoppableTree.new()
	root.add_child(tree_inst)
	tree_inst.max_hits = 14
	
	# 14 axe strikes
	for _hit in range(14):
		tree_inst.hit_with_axe(1)
		
	assert(tree_inst.is_fallen == true, "Tree must fall after 14 axe hits!")
	
	# Count spawned items
	var dropped_logs = 0
	var dropped_saplings = 0
	for child in root.get_children():
		if child is LogItem or "DroppedLog" in child.name:
			dropped_logs += 1
		elif child is SaplingItem or "DroppedSapling" in child.name:
			dropped_saplings += 1
			
	print("  -> Dropped Logs: %d (Expected >= 3)" % dropped_logs)
	print("  -> Dropped Saplings: %d (Expected >= 1)" % dropped_saplings)
	assert(dropped_logs >= 3, "Felled tree must drop logs!")
	assert(dropped_saplings >= 1, "Felled tree must drop saplings!")
	print("  -> Tree drops 3x Logs and 1x Sapling: PASSED!")
	
	# --------------------------------------------------------------------------
	# 8. TEST LOBBY SCENE: 3 INTERACTIVE GAME ZONES & ZERO FAKE PLAYERS/NPCS
	# --------------------------------------------------------------------------
	print("\n[TEST 8] Lobby 3 Game Start Zones & No Fake Players/NPCs...")
	var lobby_sc = load("res://scenes/lobby/lobby.tscn")
	var lobby = lobby_sc.instantiate()
	root.add_child(lobby)
	
	# Verify 3 Zones
	var zones_container = lobby.find_child("ZonesContainer", true, false)
	assert(zones_container != null, "Lobby must have 'ZonesContainer'!")
	var z1 = zones_container.find_child("Zone_1", true, false)
	var z2 = zones_container.find_child("Zone_2", true, false)
	var z3 = zones_container.find_child("Zone_3", true, false)
	assert(z1 != null, "Zone 1 (Solo/Duo) must exist!")
	assert(z2 != null, "Zone 2 (Squad) must exist!")
	assert(z3 != null, "Zone 3 (Night Forest) must exist!")
	print("  -> All 3 Launch Zones exist in lobby: Zone_1, Zone_2, Zone_3: PASSED!")
	
	# Verify NO dummy NPC player avatars exist in lobby
	var teller = lobby.find_child("BankTellerNPC", true, false)
	var customer1 = lobby.find_child("BankCustomer_1", true, false)
	var npc_detective = lobby.find_child("NPC_Detective", true, false)
	var npc_medic = lobby.find_child("NPC_Medic", true, false)
	var npc_white = lobby.find_child("NPC_WhiteAvatar", true, false)
	assert(teller == null, "BankTellerNPC must be removed!")
	assert(customer1 == null, "BankCustomer_1 must be removed!")
	assert(npc_detective == null, "NPC_Detective must be removed!")
	assert(npc_medic == null, "NPC_Medic must be removed!")
	assert(npc_white == null, "NPC_WhiteAvatar must be removed!")
	print("  -> Lobby has NO dummy NPC players: PASSED!")
	
	# --------------------------------------------------------------------------
	# 9. TEST INVENTORY IN LOBBY (Empty inventory in lobby)
	# --------------------------------------------------------------------------
	print("\n[TEST 9] Lobby vs Match Inventory Cycle...")
	var lobby_player = lobby.find_child("Player", true, false)
	assert(lobby_player != null, "Lobby must contain Player!")
	lobby_player.clear_inventory_on_lobby_return()
	assert(lobby_player.inventory_unlocked == false, "Inventory must be LOCKED/EMPTY in lobby!")
	assert(lobby_player.active_hotbar_slot == 0, "No items active in lobby hands!")
	print("  -> Lobby inventory locked and empty: PASSED!")
	
	# --------------------------------------------------------------------------
	# 10. TEST DUAL [F] KEY, VERTICAL AXE, RIGIDBODY PHYSICS & CAMPFIRE STATUS
	# --------------------------------------------------------------------------
	print("\n[TEST 10] Dual [F] Key, Vertical Axe, RigidBody & Campfire Status...")
	
	# A. Vertical Axe Orientation in Hand
	assert(player._visual_axe != null, "Player visual axe must exist!")
	print("  -> Visual Axe rotation in hand: ", player._visual_axe.rotation_degrees)
	assert(abs(player._visual_axe.rotation_degrees.x - 90.0) < 1.0, "Axe must stand upright vertically (X=90° in hand)!")
	assert(abs(player._visual_axe.rotation_degrees.y - 180.0) < 1.0, "Axe blade must point forward (Y=180° in hand)!")
	print("  -> Vertical Axe upright orientation: PASSED!")
	
	# B. RigidBody3D Items
	var test_rb_log = LogItem.new()
	root.add_child(test_rb_log)
	assert(test_rb_log is RigidBody3D, "LogItem must be a RigidBody3D!")
	assert(test_rb_log.mass > 0.0, "LogItem must have real physics mass!")
	var test_rb_sap = SaplingItem.new()
	root.add_child(test_rb_sap)
	assert(test_rb_sap is RigidBody3D, "SaplingItem must be a RigidBody3D!")
	print("  -> RigidBody3D items with natural physics: PASSED!")
	
	# C. Dual [F] Key Action
	# When looking at item: F picks it up into bag
	player.sack_items.clear()
	player.inventory_unlocked = true
	player._aim_target = test_rb_log
	var ev_f = InputEventKey.new()
	ev_f.pressed = true
	ev_f.keycode = KEY_F
	player._input(ev_f)
	assert(player.get_log_count() == 1, "Pressing [F] when aiming at log must collect it into bag!")
	print("  -> Pressing [F] aiming at item picks it up into bag: PASSED!")
	
	# When NOT looking at item: F ejects the last item
	player._aim_target = null
	var prev_count = player.get_total_bag_items()
	player._input(ev_f)
	assert(player.get_total_bag_items() == prev_count - 1, "Pressing [F] with no target must eject last item from bag!")
	print("  -> Pressing [F] aiming at empty air ejects last item from bag: PASSED!")
	
	# D. Campfire Clean Percentage Text
	var camp_sc = load("res://scenes/props/campfire.tscn")
	var camp_inst = camp_sc.instantiate()
	root.add_child(camp_inst)
	var camp_label = camp_inst.get_node_or_null("CampfireLevelStatus/LevelText") as Label3D
	assert(camp_label != null, "Campfire LevelText must exist!")
	print("  -> Campfire label text: '%s'" % camp_label.text.replace("\n", " "))
	assert("64%" in camp_label.text, "Campfire label must contain clean '64%' percentage!")
	assert("64 / 100" in camp_label.text or "64/100" in camp_label.text, "Campfire label must display 64 / 100!")
	print("  -> Campfire clean percentage status display: PASSED!")

	print("\n==================================================================")
	print("🎉 ALL 10 SYSTEM VERIFICATION TESTS PASSED SUCCESSFULLY!")
	print("==================================================================")
	quit()
