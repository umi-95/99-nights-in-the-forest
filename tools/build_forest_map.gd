@tool
extends SceneTree

func _init():
	print("--- Building Expanded Forest Map with Horizontal Workbench, Flat Rocks & Grounded Deer ---")
	
	var map_root = Node3D.new()
	map_root.name = "ForestMap"
	
	# 1. Day / Night Cycle Controller & Lighting
	var day_night = Node3D.new()
	day_night.name = "DayNightCycle"
	var dn_script = load("res://scripts/day_night_cycle.gd")
	day_night.set_script(dn_script)
	day_night.set("day_duration", 180.0)      # 3 minutes = 180s
	day_night.set("night_duration", 90.0)     # 1 minute 30s = 90s
	day_night.set("start_time_offset", 30.0)  # Start during daytime
	day_night.add_to_group("day_night")
	map_root.add_child(day_night)
	
	# World Environment
	var env_node = WorldEnvironment.new()
	env_node.name = "WorldEnvironment"
	var env = Environment.new()
	env.background_mode = Environment.BG_SKY
	
	var sky = Sky.new()
	var sky_mat = ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.24, 0.52, 0.88)
	sky_mat.sky_horizon_color = Color(0.68, 0.78, 0.92)
	sky_mat.ground_bottom_color = Color(0.18, 0.24, 0.16)
	sky_mat.ground_horizon_color = Color(0.4, 0.5, 0.4)
	sky_mat.sun_angle_max = 16.0
	sky.sky_material = sky_mat
	env.sky = sky
	
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.45, 0.55, 0.65)
	env.ambient_light_energy = 0.85
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	
	# Atmospheric Fog
	env.fog_enabled = true
	env.fog_light_color = Color(0.60, 0.70, 0.82)
	env.fog_density = 0.0045
	env.fog_sky_affect = 0.6
	
	# Glow / Bloom for campfire and fire embers
	env.glow_enabled = true
	env.glow_intensity = 0.85
	env.glow_bloom = 0.25
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.05
	
	env_node.environment = env
	day_night.add_child(env_node)
	
	# Sun Light (Daytime)
	var sun_light = DirectionalLight3D.new()
	sun_light.name = "SunLight"
	sun_light.light_color = Color(1.0, 0.96, 0.88)
	sun_light.light_energy = 1.3
	sun_light.shadow_enabled = true
	sun_light.shadow_bias = 0.03
	sun_light.rotation_degrees = Vector3(-62.0, 115.0, 0.0)
	day_night.add_child(sun_light)
	
	# Moon Light (Nighttime)
	var moon_light = DirectionalLight3D.new()
	moon_light.name = "MoonLight"
	moon_light.light_color = Color(0.68, 0.80, 0.98)
	moon_light.light_energy = 0.35
	moon_light.shadow_enabled = true
	moon_light.shadow_bias = 0.04
	moon_light.visible = false
	moon_light.rotation_degrees = Vector3(-50.0, 70.0, 0.0)
	day_night.add_child(moon_light)
	
	# 2. Expanded Round Ground (Radius 75.0m = 150m diameter)
	var ground_body = StaticBody3D.new()
	ground_body.name = "Ground"
	map_root.add_child(ground_body)
	
	var ground_radius = 580.0
	var ground_mesh_inst = MeshInstance3D.new()
	ground_mesh_inst.name = "GroundMesh"
	var cyl_mesh = CylinderMesh.new()
	cyl_mesh.top_radius = ground_radius
	cyl_mesh.bottom_radius = ground_radius
	cyl_mesh.height = 1.0
	cyl_mesh.radial_segments = 64
	ground_mesh_inst.mesh = cyl_mesh
	ground_mesh_inst.position = Vector3(0, -0.5, 0)
	
	var ground_mat = load("res://materials/forest_ground.tres")
	if ground_mat:
		ground_mesh_inst.material_override = ground_mat
	ground_body.add_child(ground_mesh_inst)
	
	var ground_col = CollisionShape3D.new()
	ground_col.name = "GroundCollision"
	var cyl_shape = CylinderShape3D.new()
	cyl_shape.radius = ground_radius
	cyl_shape.height = 1.0
	ground_col.shape = cyl_shape
	ground_col.position = Vector3(0, -0.5, 0)
	ground_body.add_child(ground_col)
	
	# 3. Big Black-Gray Rocks Perimeter Barrier (Expanded to R=74m)
	var barrier_rocks_root = Node3D.new()
	barrier_rocks_root.name = "RockBarrier"
	map_root.add_child(barrier_rocks_root)
	
	var sc_bar_tall = load("res://scenes/nature/rock_barrier_tall.tscn")
	var sc_bar_med = load("res://scenes/nature/rock_barrier_medium.tscn")
	var sc_bar_crag = load("res://scenes/nature/rock_barrier_crag.tscn")
	
	var rng = RandomNumberGenerator.new()
	rng.seed = 428192
	
	# Outer Ring: 110 massive cliff rocks around R=74.0 - 76.5m
	var num_outer_rocks = 110
	for i in range(num_outer_rocks):
		var base_angle = (float(i) / float(num_outer_rocks)) * TAU
		var angle = base_angle + rng.randf_range(-0.02, 0.02)
		var r = rng.randf_range(74.2, 76.5)
		var pos = Vector3(cos(angle) * r, 0.0, sin(angle) * r)
		
		if sc_bar_tall:
			var rk: Node3D = sc_bar_tall.instantiate()
			rk.name = "BarrierRockTall_%d" % i
			rk.position = pos
			rk.rotation.y = rng.randf() * TAU
			rk.rotation.x = rng.randf_range(-0.06, 0.06)
			rk.rotation.z = rng.randf_range(-0.06, 0.06)
			var s = rng.randf_range(1.1, 1.5)
			var h_mult = rng.randf_range(0.9, 1.4)
			rk.scale = Vector3(s, s * h_mult, s)
			barrier_rocks_root.add_child(rk)

	# Inner Buttress Ring: 80 jagged boulders around R=71.2 - 73.8m
	var num_inner_rocks = 80
	for i in range(num_inner_rocks):
		var base_angle = (float(i) / float(num_inner_rocks)) * TAU + (PI / float(num_inner_rocks))
		var angle = base_angle + rng.randf_range(-0.03, 0.03)
		var r = rng.randf_range(71.2, 73.6)
		var pos = Vector3(cos(angle) * r, 0.0, sin(angle) * r)
		
		var sc_to_use = sc_bar_med if (i % 2 == 0) else sc_bar_crag
		if sc_to_use:
			var rk: Node3D = sc_to_use.instantiate()
			rk.name = "BarrierRockInner_%d" % i
			rk.position = pos
			rk.rotation.y = rng.randf() * TAU
			rk.rotation.x = rng.randf_range(-0.08, 0.08)
			rk.rotation.z = rng.randf_range(-0.08, 0.08)
			var s = rng.randf_range(1.0, 1.4)
			rk.scale = Vector3(s, s * rng.randf_range(0.85, 1.2), s)
			barrier_rocks_root.add_child(rk)

	# Physical Collision Barrier Wall (14m tall, R=74.0m)
	var barrier_body = StaticBody3D.new()
	barrier_body.name = "PerimeterBarrierCollision"
	map_root.add_child(barrier_body)
	
	var num_barrier_segs = 64
	var barrier_r = 74.0
	var seg_length = 2.0 * barrier_r * sin(PI / float(num_barrier_segs)) + 0.6
	for i in range(num_barrier_segs):
		var b_angle = (float(i) / float(num_barrier_segs)) * TAU
		var b_col = CollisionShape3D.new()
		b_col.name = "BarrierSegment_%d" % i
		var box_s = BoxShape3D.new()
		box_s.size = Vector3(seg_length, 14.0, 2.0)
		b_col.shape = box_s
		b_col.position = Vector3(cos(b_angle) * barrier_r, 7.0, sin(b_angle) * barrier_r)
		b_col.rotation.y = -b_angle + PI/2
		barrier_body.add_child(b_col)

	# 4. Center Campfire (Authentic Teepee Fire with Normal Textures & ROUND Boundary)
	var campfire_scene = load("res://scenes/props/campfire.tscn")
	if campfire_scene:
		var campfire_inst = campfire_scene.instantiate()
		campfire_inst.name = "Campfire"
		campfire_inst.position = Vector3(0, 0, 0)
		campfire_inst.add_to_group("campfire")
		map_root.add_child(campfire_inst)

	# 5. Workbench: "и верстак поверни теперь ровно на 90 градусов"
	var workbench_scene = load("res://scenes/props/workbench.tscn")
	if workbench_scene:
		var wb_inst = workbench_scene.instantiate()
		wb_inst.name = "Workbench"
		wb_inst.position = Vector3(-3.8, 0.0, 0.0)
		wb_inst.rotation_degrees = Vector3(0.0, 90.0, 0.0) # Rotated exactly 90 degrees!
		map_root.add_child(wb_inst)
		
	# 6. Industrial Shredder: "добавь рядом к нему впритык шреддер" (полка убрана)
	var shredder_scene = load("res://scenes/props/shredder.tscn")
	if shredder_scene:
		var shred_inst = shredder_scene.instantiate()
		shred_inst.name = "Shredder"
		# Placed flush right against the 90-degree workbench edge
		shred_inst.position = Vector3(-3.8, 0.0, 1.70)
		shred_inst.rotation_degrees = Vector3(0.0, 90.0, 0.0)
		map_root.add_child(shred_inst)

	# 7. Forest Container with Uniform Trees and FLAT-ONLY Rocks
	var forest_node = Node3D.new()
	forest_node.name = "Forest"
	map_root.add_child(forest_node)
	
	var sc_pine = load("res://scenes/nature/tree_pine.tscn")
	var sc_bush_l = load("res://scenes/nature/bush_large.tscn")
	var sc_bush_s = load("res://scenes/nature/bush_small.tscn")
	var sc_rock_flat_l = load("res://scenes/nature/rock_flat_large.tscn")
	var sc_rock_flat_s = load("res://scenes/nature/rock_flat_small.tscn")
	var sc_stump_seat = load("res://scenes/nature/stump_seat.tscn")
	var sc_stump_tall = load("res://scenes/nature/stump_tall.tscn")
	var sc_log_sm = load("res://scenes/nature/log_small.tscn")

	# --- ALL TREES IDENTICAL UNIFORM SIZE: scale = Vector3(1.0, 1.0, 1.0) ---
	var uniform_tree_scale = Vector3(1.0, 1.0, 1.0)
	var num_trees = 160
	var tree_positions: Array[Vector3] = []
	var attempts = 0
	var tree_idx = 0
	while tree_positions.size() < num_trees and attempts < 1500:
		attempts += 1
		var angle = rng.randf() * TAU
		var dist = rng.randf_range(14.2, 68.0) # Outside safe camp circle
		var test_pos = Vector3(cos(angle) * dist, 0.0, sin(angle) * dist)
		
		var too_close = false
		for tp in tree_positions:
			if test_pos.distance_to(tp) < 3.2:
				too_close = true
				break
		if not too_close:
			tree_positions.append(test_pos)
			tree_idx += 1
			if sc_pine:
				var tree_inst: Node3D = sc_pine.instantiate()
				tree_inst.name = "Tree_%d" % tree_idx
				tree_inst.position = test_pos
				tree_inst.rotation.y = rng.randf() * TAU
				tree_inst.scale = uniform_tree_scale
				forest_node.add_child(tree_inst)

	# --- ONLY FLAT ROCKS ("и сделай камни только плоскими") ---
	var num_flat_rocks = 50
	for i in range(num_flat_rocks):
		var angle = rng.randf() * TAU
		var dist = rng.randf_range(14.0, 67.0)
		var pos = Vector3(cos(angle) * dist, 0.0, sin(angle) * dist)
		
		# ONLY FLAT ROCKS
		var rock_scene = sc_rock_flat_l if (rng.randf() < 0.5) else sc_rock_flat_s
		if rock_scene:
			var rk: Node3D = rock_scene.instantiate()
			rk.set_script(preload("res://scripts/collectible_item.gd"))
			rk.set("item_id", "stone")
			rk.set("item_name", "Камень")
			rk.name = "FlatRock_%d" % i
			rk.position = pos
			rk.rotation.y = rng.randf() * TAU
			var s = rng.randf_range(0.85, 1.25)
			rk.scale = Vector3(s, s, s)
			forest_node.add_child(rk)

	# Bushes (WITHOUT COLLISION)
	var num_bushes = 90
	for i in range(num_bushes):
		var angle = rng.randf() * TAU
		var dist = rng.randf_range(14.0, 68.0)
		var pos = Vector3(cos(angle) * dist, 0.0, sin(angle) * dist)
		
		var b_scene = sc_bush_l if (rng.randf() < 0.45) else sc_bush_s
		if b_scene:
			var b_inst: Node3D = b_scene.instantiate()
			b_inst.name = "Bush_%d" % i
			b_inst.position = pos
			b_inst.rotation.y = rng.randf() * TAU
			var s = rng.randf_range(0.75, 1.25)
			b_inst.scale = Vector3(s, s, s)
			forest_node.add_child(b_inst)

	# Logs and Stumps in forest
	var num_logs = 28
	for i in range(num_logs):
		var angle = rng.randf() * TAU
		var dist = rng.randf_range(9.5, 66.0)
		var pos = Vector3(cos(angle) * dist, 0.0, sin(angle) * dist)
		
		var log_sc = sc_log_sm if (rng.randf() < 0.5) else (sc_stump_tall if rng.randf() < 0.5 else sc_stump_seat)
		if log_sc:
			var l_inst: Node3D = log_sc.instantiate()
			if log_sc == sc_log_sm:
				l_inst.set_script(preload("res://scripts/collectible_item.gd"))
			l_inst.name = "Log_%d" % i
			l_inst.position = pos
			l_inst.rotation.y = rng.randf() * TAU
			var s = rng.randf_range(0.8, 1.1)
			l_inst.scale = Vector3(s, s, s)
			forest_node.add_child(l_inst)

	# 8. Roblox Bacon Player Spawn (Scale 0.8)
	var player_sc = load("res://scenes/player/player.tscn")
	if player_sc:
		var player_inst: CharacterBody3D = player_sc.instantiate()
		player_inst.name = "Player"
		player_inst.position = Vector3(-1.8, 0.2, 1.8)
		player_inst.rotation_degrees = Vector3(0, 130.0, 0)
		player_inst.scale = Vector3(0.8, 0.8, 0.8)
		player_inst.add_to_group("player")
		map_root.add_child(player_inst)

	# 9. The Deer (3x Scale, Planted on Ground, Quadruped Run, Standing Breathe, Pupils)
	var deer_sc = load("res://scenes/characters/the_deer.tscn")
	if deer_sc:
		var deer_inst: CharacterBody3D = deer_sc.instantiate()
		deer_inst.name = "TheDeer"
		deer_inst.position = Vector3(2.2, 0.0, -16.0) # Grounded on terrain (Y=0.0)
		deer_inst.rotation_degrees = Vector3(0, 0, 0)
		map_root.add_child(deer_inst)

	var zones := Node3D.new()
	zones.name = "MapZones"
	zones.set_script(preload("res://scripts/map_zones_builder.gd"))
	map_root.add_child(zones)
	var berry := preload("res://scripts/berry_bush.gd").new()
	berry.name = "BerryBush"
	berry.position = Vector3(4.2, 0, 4.2)
	map_root.add_child(berry)
	var light_pickup := preload("res://scripts/flashlight_pickup.gd").new()
	light_pickup.name = "FlashlightPickup"
	light_pickup.position = Vector3(-3.8, 1.12, 0.55)
	map_root.add_child(light_pickup)

	# Save full scene
	set_owner_recursive(map_root, map_root)
	var pscene = PackedScene.new()
	var pack_res = pscene.pack(map_root)
	if pack_res == OK:
		var err = ResourceSaver.save(pscene, "res://scenes/forest_map.tscn")
		print("Expanded Forest Map saved successfully! (err=", err, ")")
	else:
		print("Failed to pack forest map scene! (res=", pack_res, ")")
		
	map_root.free()
	quit()

func set_owner_recursive(node: Node, new_owner: Node):
	if node != new_owner:
		node.owner = new_owner
		if not node.scene_file_path.is_empty():
			return
	for child in node.get_children():
		set_owner_recursive(child, new_owner)
