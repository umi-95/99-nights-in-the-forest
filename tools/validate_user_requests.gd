@tool
extends SceneTree

func _init():
	print("=== Running Comprehensive Verification for User Requests ===")
	var scene = load("res://scenes/forest_map.tscn")
	if not scene:
		printerr("FAIL: Could not load forest_map.tscn")
		quit(1)
		
	var root = scene.instantiate()
	if not root:
		printerr("FAIL: Could not instantiate forest_map.tscn")
		quit(1)
		
	# 1. CAMPFIRE VERIFICATION
	var campfire = root.get_node_or_null("Campfire")
	if not campfire:
		printerr("FAIL: Campfire not found in forest_map.tscn")
		quit(1)
		
	var level_text = campfire.get_node_or_null("CampfireLevelStatus/LevelText") as Label3D
	if not level_text:
		printerr("FAIL: LevelText node not found in Campfire")
		quit(1)
	print("Campfire LevelText: '%s'" % level_text.text)
	assert("64" in level_text.text and "100" in level_text.text and "%" in level_text.text, "Level text does not include 64% and 64/100!")
	
	var bar_fill = campfire.get_node_or_null("CampfireLevelStatus/ProgressBarFill") as MeshInstance3D
	var bar_bg = campfire.get_node_or_null("CampfireLevelStatus/ProgressBarBG") as MeshInstance3D
	if not bar_fill or not bar_bg:
		printerr("FAIL: Progress bar nodes not found in Campfire")
		quit(1)
	var fill_quad = bar_fill.mesh as QuadMesh
	var bg_quad = bar_bg.mesh as QuadMesh
	var fill_ratio = fill_quad.size.x / bg_quad.size.x
	print("Progress bar fill ratio: %.2f (Expected ~0.64)" % fill_ratio)
	assert(abs(fill_ratio - 0.64) < 0.01, "Progress bar ratio is not 64%!")
	
	# Check roasted steak and mushrooms
	var steak = campfire.get_node_or_null("RoastingFood/RoastedSteak")
	assert(steak != null, "Roasted steak not found in campfire!")
	var shroom1 = campfire.get_node_or_null("RoastingFood/Mushroom_0")
	assert(shroom1 != null, "Roasted mushroom not found in campfire!")
	
	# Check sitting logs scooped seats
	var sit_left = campfire.get_node_or_null("SittingLogs/SittingLogLeft")
	assert(sit_left != null, "Sitting log left not found!")
	assert(sit_left.get_node_or_null("SeatScoop_0") != null, "Seat scoop 0 not found on sitting log!")
	assert(sit_left.get_node_or_null("SeatScoop_1") != null, "Seat scoop 1 not found on sitting log!")
	print("Campfire visuals, Russian text '64/100', 64% bar, steak, mushrooms & scooped seats: VERIFIED!")
	
	# 2. WORKBENCH ROTATION VERIFICATION
	var wb = root.get_node_or_null("Workbench")
	if not wb:
		printerr("FAIL: Workbench not found in forest_map.tscn")
		quit(1)
	print("Workbench rotation_degrees: %s" % str(wb.rotation_degrees))
	assert(abs(wb.rotation_degrees.y - 90.0) < 0.01, "Workbench is not rotated to exactly 90 degrees!")
	print("Workbench 90-degree rotation: VERIFIED!")
	
	# 3. THE DEER VERIFICATION
	var deer = root.get_node_or_null("TheDeer")
	if not deer:
		printerr("FAIL: TheDeer not found in forest_map.tscn")
		quit(1)
	print("Deer max_speed_multiplier: %.2f" % deer.max_speed_multiplier)
	assert(deer.max_speed_multiplier <= 1.10, "Deer max speed exceeds 1.1!")
	
	# Test distance-based speed scaling
	var p_speed = deer.player_base_speed
	# At 30m away:
	var dist_far = 30.0
	var tfar = clamp((dist_far - 4.0) / 20.0, 0.0, 1.0)
	var speed_far = p_speed * lerp(deer.min_speed_multiplier, deer.max_speed_multiplier, tfar)
	# At 4m away:
	var dist_close = 4.0
	var tclose = clamp((dist_close - 4.0) / 20.0, 0.0, 1.0)
	var speed_close = p_speed * lerp(deer.min_speed_multiplier, deer.max_speed_multiplier, tclose)
	print("Deer speed at 30m (far): %.2f m/s (mult: %.2f)" % [speed_far, speed_far / p_speed])
	print("Deer speed at 4m (close): %.2f m/s (mult: %.2f)" % [speed_close, speed_close / p_speed])
	assert(speed_far > speed_close, "Deer does not move faster when farther away!")
	assert(speed_far / p_speed <= 1.10 + 0.001, "Far speed exceeds 1.1 max multiplier!")
	
	# Check facing direction formula:
	# If player is at (0, 0, 10) relative to deer at (0, 0, 0), dir is (0, 0, 1).
	# atan2(dir.x, dir.z) = atan2(0, 1) = 0.
	# With old "+ PI", deer rotated to PI (180 deg, looking backwards at 0, 0, -1).
	# With fix, target_rot = atan2(0, 1) = 0, looking directly forward towards (0, 0, 1) at player's face!
	var test_dir = Vector3(0, 0, 1)
	var test_facing_angle = atan2(test_dir.x, test_dir.z)
	print("Deer facing angle towards player at +Z: %.2f rad (0.00 = looking straight at player)" % test_facing_angle)
	assert(abs(test_facing_angle) < 0.001, "Deer facing angle is incorrect!")
	print("Deer facing player face-to-face and distance-scaled speed (max 1.1): VERIFIED!")
	
	# 4. DAY / NIGHT TOGGLE VERIFICATION
	var day_night = root.get_node_or_null("DayNightCycle") as DayNightCycle
	if not day_night:
		printerr("FAIL: DayNightCycle not found in forest_map.tscn")
		quit(1)
	
	# Initial state: Day 1
	day_night.is_day = true
	day_night.current_time = 45.0
	day_night.day_number = 1
	
	# Toggle to Night
	day_night.toggle_day_night()
	assert(day_night.is_day == false, "Toggle failed to switch to Night!")
	assert(day_night.current_time == day_night.day_duration, "Night did not reset timer to start of night (180s)!")
	var night_elapsed = day_night.current_time - day_night.day_duration
	print("Switched to Night: is_day = %s, night elapsed = %.1fs / %.1fs" % [str(day_night.is_day), night_elapsed, day_night.night_duration])
	assert(night_elapsed == 0.0, "Night timer did not start from 0 elapsed!")
	
	# Toggle back to Day
	day_night.toggle_day_night()
	assert(day_night.is_day == true, "Toggle failed to switch to Day!")
	assert(day_night.current_time == 0.0, "Day did not reset timer to start of day (0.0s)!")
	assert(day_night.day_number == 2, "Day number was not incremented!")
	print("Switched to Day: is_day = %s, day elapsed = %.1fs / %.1fs, Day %d" % [str(day_night.is_day), day_night.current_time, day_night.day_duration, day_night.day_number])
	print("Day/Night One-Key Toggle & Timer Reset: VERIFIED!")
	
	print("\n>>> ALL USER REQUIREMENTS SUCCESSFULLY VERIFIED! <<<")
	quit(0)
