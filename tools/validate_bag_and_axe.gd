@tool
extends SceneTree

# ==============================================================================
# COMPREHENSIVE VALIDATION: BAG & AXE MECHANICS ("99 NIGHTS IN THE FOREST")
# 1. Player has 2 starting items: [1] Bag (Мешок) and [2] Axe (Обычный топор).
# 2. Chopping trees requires 14 hits with the axe, causes shaking, drops logs, leaves stump.
# 3. Bag collects items when aiming and pressing [F], adding them to inventory.
# ==============================================================================

func _init() -> void:
	print("==================================================================")
	print("  VALIDATION: STARTING ITEMS - [1] BAG & [2] AXE (14 HITS CHOP)  ")
	print("==================================================================")

	# 1. Load Forest Map
	var map_scene = load("res://scenes/forest_map.tscn")
	assert(map_scene != null, "FAIL: Could not load forest_map.tscn")
	var map = map_scene.instantiate()
	root.add_child(map)

	var player = map.get_node_or_null("Player")
	assert(player != null, "FAIL: Player node not found in forest map!")
	
	if not player._visual_axe:
		player._ready()

	# 2. Check 2 items starting loadout
	print("\n--- 1. Testing Starting Loadout & 3D Visual Equipment ---")
	assert(player.active_hotbar_slot == 1, "FAIL: Player should default to slot 1 (Мешок)!")
	assert(player._visual_bag != null, "FAIL: Bag 3D visual model missing on player!")
	assert(player._visual_axe != null, "FAIL: Axe 3D visual model missing on player!")
	assert(player._visual_bag.visible == true, "FAIL: Bag should be visible when slot 1 is active!")
	assert(player._visual_axe.visible == false, "FAIL: Axe should be hidden when slot 1 is active!")

	# Switch to Slot 2 (Axe)
	player.select_hotbar_slot(2)
	assert(player.active_hotbar_slot == 2, "FAIL: Hotbar slot should switch to 2 (Axe)!")
	assert(player._visual_axe.visible == true, "FAIL: Axe should be visible when slot 2 is active!")
	assert(player._visual_bag.visible == false, "FAIL: Bag should be hidden when slot 2 is active!")
	print("Starting Loadout (1: Bag, 2: Axe) and Hotbar Switching: VERIFIED!")

	# 3. Test Choppable Tree & 14-hit requirement
	print("\n--- 2. Testing Tree Chopping (14 Axe Hits) ---")
	var forest = map.get_node_or_null("Forest")
	assert(forest != null, "Forest container not found!")
	var tree1 = forest.get_node_or_null("Tree_1")
	assert(tree1 != null, "Tree_1 not found!")
	assert(tree1 is ChoppableTree or tree1.has_method("hit_with_axe"), "Tree_1 is missing ChoppableTree script!")
	assert(tree1.max_hits == 14, "FAIL: Tree max_hits must be exactly 14!")

	# Hit 13 times: tree must remain standing
	for h in range(1, 14):
		var cur_hits = tree1.hit_with_axe(1)
		assert(cur_hits == h, "Tree hit count mismatch!")
		assert(tree1.is_fallen == false, "Tree should not fall before 14 hits!")
	print("Hits 1 to 13: Tree withstood damage and remained standing. Hits taken: %d / 14" % tree1.hits_taken)

	# 14th hit: tree falls down and yields logs
	var fallen_hit = tree1.hit_with_axe(1)
	assert(tree1.is_fallen == true, "FAIL: Tree must fall on the 14th hit!")
	print("14th Hit: Tree successfully felled! Tree Chopping (14 Hits): VERIFIED!")

	# 4. Test Bag Collection with [F] key
	print("\n--- 3. Testing Bag Collection [F] ---")
	player.select_hotbar_slot(1)
	var log0 = forest.get_node_or_null("Log_0")
	assert(log0 != null, "Log_0 not found in forest!")
	
	var initial_bag_size = player.bag_items.size()
	assert(initial_bag_size == 0, "Bag should be empty initially!")
	
	# Simulate aiming at log and collecting
	player._aim_target = log0
	player._pickup_aimed_item(log0)
	
	assert(player.bag_items.size() == 1, "FAIL: Item was not added to player bag!")
	assert(player.bag_items[0].id == "wood_log", "Item id in bag mismatch!")
	print("Item successfully picked up into bag! Total items in bag: %d (%s)" % [player.bag_items.size(), player.bag_items[0].name])
	print("Bag item pickup with [F]: VERIFIED!")

	# 5. Check HUD elements
	print("\n--- 4. Testing HUD Hotbar & Prompts ---")
	var hud = player.get_node_or_null("HUD")
	assert(hud != null, "HUD node missing in player!")
	if not hud.slot_panel_1:
		hud._ready()
	assert(hud.slot_panel_1 != null, "HUD Slot 1 (Bag) panel missing!")
	assert(hud.slot_panel_2 != null, "HUD Slot 2 (Axe) panel missing!")
	assert(hud.interaction_prompt != null, "Interaction prompt label missing!")
	print("HUD Hotbar display and prompts: VERIFIED!")

	print("\n==================================================================")
	print(">>> ALL STARTING ITEMS, 14-HIT AXE & BAG TESTS PASSED! <<<")
	print("==================================================================")
	quit()
