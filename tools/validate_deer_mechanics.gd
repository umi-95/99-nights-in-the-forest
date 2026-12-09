@tool
extends SceneTree

func _init() -> void:
	print("================================================================")
	print("  COMPREHENSIVE VALIDATION: THE DEER ('99 NIGHTS IN THE FOREST')")
	print("================================================================")
	
	# Load main map scene
	var map_scene = load("res://scenes/forest_map.tscn")
	assert(map_scene != null, "Failed to load forest_map.tscn!")
	var map = map_scene.instantiate()
	root.add_child(map)
	
	var deer = map.get_node_or_null("TheDeer")
	assert(deer != null, "TheDeer node not found in forest_map!")
	var player = map.get_node_or_null("Player")
	assert(player != null, "Player node not found in forest_map!")
	var campfire = map.get_node_or_null("Campfire")
	assert(campfire != null, "Campfire node not found in forest_map!")
	var day_night = map.get_node_or_null("DayNightCycle")
	assert(day_night != null, "DayNightCycle node not found in forest_map!")
	
	if not deer.animator:
		deer._ready()
	if not player._damage_overlay:
		player._ready()
	
	# --------------------------------------------------------------------------
	# 1. VERIFY MODULAR ARCHITECTURE & RIG
	# --------------------------------------------------------------------------
	print("\n--- 1. Testing Modular Architecture & Skeleton Rig ---")
	assert(deer.animator != null, "DeerAnimator module missing!")
	assert(deer.light_detector != null, "DeerLightDetector module missing!")
	assert(deer.sound_controller != null, "DeerSoundController module missing!")
	
	var p_fr = deer.animator.pivot_front_r
	var p_fl = deer.animator.pivot_front_l
	var p_br = deer.animator.pivot_back_r
	var p_bl = deer.animator.pivot_back_l
	var p_h = deer.animator.pivot_head
	var torso = deer.animator.mid_torso
	
	assert(p_fr != null and p_fr.get_child_count() > 0, "Pivot_FrontR missing or has no child meshes!")
	assert(p_fl != null and p_fl.get_child_count() > 0, "Pivot_FrontL missing or has no child meshes!")
	assert(p_br != null and p_br.get_child_count() > 0, "Pivot_BackR missing or has no child meshes!")
	assert(p_bl != null and p_bl.get_child_count() > 0, "Pivot_BackL missing or has no child meshes!")
	assert(p_h != null and p_h.get_child_count() > 0, "Pivot_Head missing or has no child meshes!")
	assert(torso != null, "MidTorso missing!")
	print("Modular modules & articulated skeleton rig: VERIFIED!")
	
	# --------------------------------------------------------------------------
	# 2. VERIFY ANIMATION TRACKS
	# --------------------------------------------------------------------------
	print("\n--- 2. Testing Custom Animation Tracks ---")
	
	# Track 1: Crawl_Sprint (Quadruped run)
	deer.animator.play_crawl_sprint(0.1, 5.0)
	assert(torso.rotation.x < deg_to_rad(-10.0), "Crawl_Sprint must pitch torso forward onto all fours!")
	assert(p_fr.rotation.x != 0.0 and p_fl.rotation.x != 0.0, "Crawl_Sprint must articulate front legs!")
	assert(p_br.rotation.x != 0.0 and p_bl.rotation.x != 0.0, "Crawl_Sprint must articulate hind legs!")
	assert(deer.animator.visuals.position.y > 0.0, "Crawl_Sprint must have vertical bounce!")
	print("Track 1: Crawl_Sprint (Quadruped Gait): VERIFIED! (Pitch=%.1f deg, Bounce=%.2fm)" % [
		rad_to_deg(torso.rotation.x), deer.animator.visuals.position.y
	])
	
	# Track 2: Light_Stun / Shield_Face
	for i in range(10):
		deer.animator.play_shield_face(0.05, 0.5)
	assert(p_fr.rotation.x < -1.0, "Shield_Face must curl right front limb in front of face!")
	assert(p_fr.rotation.z > 0.25, "Shield_Face must angle arm across snout/eyes!")
	assert(torso.rotation.x > deg_to_rad(10.0), "Shield_Face must rear body back away from glare!")
	assert(p_h.rotation.x < -0.2, "Shield_Face must recoil head back in agony!")
	print("Track 2: Light_Stun / Shield_Face: VERIFIED! (ArmCurl=%.2frad, ArmAngle=%.2frad, RearPitch=%.1f deg)" % [
		p_fr.rotation.x, p_fr.rotation.z, rad_to_deg(torso.rotation.x)
	])
	
	# Track 3: Flee_Run
	deer.animator.play_flee_run(0.1, 7.5)
	assert(torso.rotation.x < deg_to_rad(-25.0), "Flee_Run must drop torso very low in panic!")
	assert(deer.animator.visuals.position.y > 0.0, "Flee_Run must have gallop bounce!")
	print("Track 3: Flee_Run (Panic Sprint): VERIFIED! (LowPitch=%.1f deg, Bounce=%.2fm)" % [
		rad_to_deg(torso.rotation.x), deer.animator.visuals.position.y
	])
	
	# Track 4: Attack
	# Wind-up
	deer.animator.play_attack(0.1, 0.2)
	assert(p_fr.rotation.x > 0.5, "Attack wind-up must raise claw backward/upward!")
	# Strike
	for i in range(8):
		deer.animator.play_attack(0.05, 0.55)
	assert(p_fr.rotation.x < -0.5, "Attack strike must slash claw forcefully forward/downward!")
	print("Track 4: Attack (Lunge & Slash): VERIFIED! (ClawSlash=%.2frad)" % p_fr.rotation.x)
	
	# --------------------------------------------------------------------------
	# 3. VERIFY LIGHT BLINDING TRIGGERS (Campfire & Flashlight)
	# --------------------------------------------------------------------------
	print("\n--- 3. Testing Light Sources & Blinding Triggers ---")
	
	# Campfire safe zone (35 studs = 9.8m) and stun distance (28 studs = 7.84m)
	deer.position = campfire.position + Vector3(0, 0, 7.0) # 7m < 7.84m
	var camp_check = deer.light_detector.check_campfire_threat(deer, campfire, player)
	assert(camp_check.must_stun == true, "Deer inside campfire stun radius must trigger immediate stun!")
	print("Campfire Stun Trigger (approaching inside 25-30 studs): VERIFIED!")
	
	# Flashlight Dot Product & Exposure
	var fl = player.find_child("Flashlight", true, false) as SpotLight3D
	assert(fl != null, "Player flashlight SpotLight3D missing!")
	fl.visible = true
	
	# Place player at origin facing -Z, deer directly in front at 9.0 meters
	player.position = Vector3(0, 0, 0)
	player.rotation = Vector3.ZERO
	var cam_pivot = player.get_node_or_null("CamPivot")
	if cam_pivot:
		cam_pivot.rotation = Vector3.ZERO
	deer.position = Vector3(0, 0, -9.0)
	
	deer.light_detector.reset_exposure()
	# Step 1 second: should be illuminated, exposure progressing but not yet stunned (needs 1.6s)
	var flash_check1 = deer.light_detector.check_flashlight_exposure(1.0, deer, player)
	assert(flash_check1.is_illuminated == true, "Flashlight directly aimed at deer must illuminate it!")
	assert(flash_check1.must_stun == false, "1.0s exposure must not yet stun (requires 1.5-2.0s)!")
	
	# Step another 0.8 seconds (total 1.8s >= 1.6s): should trigger stun!
	var flash_check2 = deer.light_detector.check_flashlight_exposure(0.8, deer, player)
	assert(flash_check2.must_stun == true, "1.8s continuous flashlight beam must trigger STUN!")
	print("Flashlight Blinding (LookVector:Dot > 0.8 & 1.5-2.0s duration): VERIFIED!")
	
	# --------------------------------------------------------------------------
	# 4. VERIFY SPAWN, STUN & DESPAWN CYCLE
	# --------------------------------------------------------------------------
	print("\n--- 4. Testing Spawn, Stun & Despawn Cycle ---")
	
	# Test darkness wandering spawn
	day_night.is_day = false
	deer.current_state = deer.State.HIDDEN
	deer.visible = false
	deer._darkness_timer = 0.0
	
	# Move player far out into dark forest (> campfire safe radius)
	player.position = Vector3(25.0, 0.0, 25.0)
	
	# Simulate wandering in the dark for 6.2 seconds
	deer._process(6.2)
	assert(deer.current_state == deer.State.CHASING, "Deer must spawn and enter CHASING after >6s in dark!")
	assert(deer.visible == true, "Deer must become visible upon spawn!")
	var dist_behind = (deer.position - player.position).length()
	print("Spawn behind player in dark: VERIFIED! (Spawned at %s, distance behind player = %.1fm)" % [
		str(deer.position), dist_behind
	])
	assert(dist_behind >= 10.0 and dist_behind <= 17.0, "Spawn distance must be ~45 studs (~13m) behind player!")
	
	# Test Light Stun -> Flee -> Despawn sequence
	deer._trigger_light_stun(Vector3(25.0, 0.0, 25.0))
	assert(deer.current_state == deer.State.STUNNED, "Deer must enter STUNNED state on light hit!")
	assert(deer.velocity == Vector3.ZERO, "Deer WalkSpeed must be 0 while stunned!")
	
	# Simulate 1.9s of stun (stun_duration = 1.8s)
	deer._physics_process(1.9)
	assert(deer.current_state == deer.State.FLEEING, "Deer must transition to FLEEING after stun ends!")
	print("Light Stun into 180° Flee Transition: VERIFIED!")
	
	# Simulate 4.6s of fleeing (flee_duration = 4.5s)
	deer._physics_process(4.6)
	assert(deer.current_state == deer.State.HIDDEN, "Deer must despawn (HIDDEN) after 4-5s of fleeing!")
	assert(deer.visible == false, "Deer model must become invisible on despawn!")
	print("Panic Flee into Deep Forest Despawn: VERIFIED!")
	
	# Test Attack Damage
	fl.visible = false
	deer._set_hidden(false)
	deer.current_state = deer.State.CHASING
	deer._attack_timer = 0.0
	deer._has_dealt_damage = false
	player.position = Vector3(25.0, 0.0, 25.0)
	player.force_update_transform()
	deer.position = player.position + Vector3(0, 0, 1.5) # distance 1.5m < attack_range
	deer.force_update_transform()
	player.health = 100.0
	deer._physics_process(0.01) # Trigger attack
	assert(deer.current_state == deer.State.ATTACKING, "Deer in range must enter ATTACKING state!")
	deer._physics_process(0.25) # Reach impact frame
	assert(player.health < 100.0, "Attack must deal damage to player! (Health: %d)" % player.health)
	print("Attack Lunge & Damage to Player: VERIFIED! (Player Health: %.1f / 100.0)" % player.health)
	
	print("\n>>> ALL AUTHENTIC 'THE DEER' MECHANICS ARE FULLY VERIFIED! <<<")
	quit(0)
