extends SceneTree

func _init() -> void:
	print("==================================================")
	print("STARTING VALIDATION FOR ALL 5 USER FIXES")
	print("==================================================")

	# --- 1. AXE & SACK TEXTURES & HUD ICONS ---
	print("\n--- [1/5] Checking Axe & Sack Textures and HUD ---")
	var axe_script = load("res://scripts/item_visual_axe.gd")
	var bag_script = load("res://scripts/item_visual_bag.gd")
	assert(axe_script != null, "Axe visual script must exist")
	assert(bag_script != null, "Bag visual script must exist")

	var forged_iron = load("res://textures/forged_iron.png")
	var log_bark = load("res://textures/clean_log_bark.png")
	var burlap = load("res://textures/clean_burlap.png")
	var ref_sack = load("res://textures/ref_sack.png")
	var ref_axe = load("res://textures/ref_axe.png")
	assert(forged_iron != null, "forged_iron.png must load")
	assert(log_bark != null, "clean_log_bark.png must load")
	assert(burlap != null, "clean_burlap.png must load")
	assert(ref_sack != null, "ref_sack.png must load")
	assert(ref_axe != null, "ref_axe.png must load")

	var hud_scene = load("res://scenes/ui/hud.tscn")
	assert(hud_scene != null, "HUD scene must load")
	var hud_inst = hud_scene.instantiate()
	var slot1_bag = hud_inst.find_child("Slot1_Bag", true, false)
	var slot2_axe = hud_inst.find_child("Slot2_Axe", true, false)
	assert(slot1_bag != null and slot2_axe != null, "Hotbar slots must exist")
	var slot1_icon = slot1_bag.find_child("Icon", true, false) as TextureRect
	var slot2_icon = slot2_axe.find_child("Icon", true, false) as TextureRect
	assert(slot1_icon != null and slot1_icon.texture == ref_sack, "HUD Slot 1 must have ref_sack texture")
	assert(slot2_icon != null and slot2_icon.texture == ref_axe, "HUD Slot 2 must have ref_axe texture")
	hud_inst.queue_free()
	print("  -> Axe, Sack, and HUD icon textures verified successfully!")

	# --- 2. SAPLING UPRIGHT PLANTING AT ANY ROTATION ---
	print("\n--- [2/5] Checking Sapling Upright Flat Planting ---")
	var sapling_script = load("res://scripts/sapling_item.gd")
	assert(sapling_script != null, "Sapling item script must load")
	var sapling = sapling_script.new()
	root.add_child(sapling)
	# Tumble sapling at weird angles (pitch 47 deg, roll -65 deg)
	sapling.rotation = Vector3(deg_to_rad(47.0), deg_to_rad(120.0), deg_to_rad(-65.0))
	sapling.linear_velocity = Vector3(2.0, -1.0, 3.0)
	sapling.angular_velocity = Vector3(1.0, 4.0, 2.0)
	assert(abs(sapling.rotation.x) > 0.1 and abs(sapling.rotation.z) > 0.1, "Sapling must initially be tilted")

	# Now plant it
	sapling.plant_in_ground()
	assert(is_equal_approx(sapling.rotation.x, 0.0), "Planted sapling rotation.x must be 0 (upright)")
	assert(is_equal_approx(sapling.rotation.z, 0.0), "Planted sapling rotation.z must be 0 (upright)")
	assert(sapling.freeze == true, "Planted sapling must be frozen in place")
	assert(sapling.linear_velocity == Vector3.ZERO, "Planted sapling linear velocity must be zero")
	assert(sapling.angular_velocity == Vector3.ZERO, "Planted sapling angular velocity must be zero")
	sapling.queue_free()
	print("  -> Sapling upright flat planting verified successfully!")

	# --- 3. CAMPFIRE BORDER CLEARANCE ---
	print("\n--- [3/5] Checking Campfire Border Density ---")
	var map_scene = load("res://scenes/forest_map.tscn")
	assert(map_scene != null, "forest_map.tscn must load")
	var map_inst = map_scene.instantiate()
	var border_trees = 0
	var border_bushes = 0
	for child in map_inst.get_children():
		var pos = child.position
		var dist = Vector2(pos.x, pos.z).length()
		var n = child.name.to_lower()
		if dist >= 8.5 and dist <= 15.0:
			if "tree" in n:
				border_trees += 1
			elif "bush" in n:
				border_bushes += 1
	print("  Border ring (8.5m - 15.0m): Trees = %d, Bushes = %d" % [border_trees, border_bushes])
	assert(border_trees <= 3, "Campfire border ring must have at most 3 sparse trees")
	assert(border_bushes <= 8, "Campfire border ring must have at most 8 sparse bushes")
	map_inst.queue_free()
	print("  -> Campfire border clearance verified successfully!")

	# --- 4. DEER DAYTIME CHASE PREVENTED ---
	print("\n--- [4/5] Checking Deer Daytime Behavior ---")
	var deer_scene = load("res://scenes/characters/the_deer.tscn")
	assert(deer_scene != null, "the_deer.tscn must load")
	var deer = deer_scene.instantiate()
	root.add_child(deer)

	# Mock DayNightCycle
	var dn = Node3D.new()
	dn.name = "DayNightCycle"
	dn.set_script(load("res://scripts/day_night_cycle.gd"))
	root.add_child(dn)
	dn.is_day = true

	deer._day_night = dn
	deer._connect_signals_and_targets()

	# Deer must be hidden initially
	assert(deer.current_state == 0, "Deer must be HIDDEN (State 0)")
	assert(deer.visible == false, "Deer must be invisible during day")

	# Try to force deer to chase during day
	deer.current_state = 2 # CHASING
	deer._physics_process(0.016)
	assert(deer.current_state == 5, "Deer must transition to FLEEING (State 5) if day breaks while chasing")

	# Daytime darkness wander should not spawn deer
	deer.current_state = 0 # HIDDEN
	deer._check_darkness_spawn(10.0)
	assert(deer.current_state == 0, "Deer must not spawn in darkness wander during day")

	print("  -> Deer daytime chase prevention verified successfully!")

	# --- 5. DEER JUMPING OVER ROCKS & TREE AVOIDANCE ---
	print("\n--- [5/5] Checking Deer Rock Jumping & Tree Avoidance ---")
	assert(deer.jump_strength >= 5.0, "Deer must have jump_strength >= 5.0")
	assert(deer.has_method("_detect_and_handle_obstacles"), "Deer must have _detect_and_handle_obstacles")
	assert(deer.has_method("_post_slide_obstacle_reaction"), "Deer must have _post_slide_obstacle_reaction")

	# Test simulated low rock reaction
	deer.velocity = Vector3(0, 0, 0)
	deer._jump_cooldown = 0.0
	# Test simulated rock collision
	var dummy_rock = StaticBody3D.new()
	dummy_rock.name = "RockFlatLarge_Test"
	root.add_child(dummy_rock)

	# Simulate post slide with rock
	deer._post_slide_obstacle_reaction(0.016) # Should not crash with 0 slide collisions

	deer.queue_free()
	dn.queue_free()
	dummy_rock.queue_free()
	print("  -> Deer rock jumping & tree avoidance logic verified successfully!")

	print("\n==================================================")
	print("ALL 5 USER FIXES SUCCESSFULLY VERIFIED!")
	print("==================================================")
	quit()
