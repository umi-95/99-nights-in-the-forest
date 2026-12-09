@tool
extends SceneTree

func _init():
	print("--- Creating Accurate Roblox 99 Nights Campfire with Reference Screenshot Visuals ---")
	
	var campfire_root = Node3D.new()
	campfire_root.name = "Campfire"
	campfire_root.add_to_group("campfire")
	
	# Load Textures
	var bark_tex = load("res://textures/campfire_log_bark.png")
	var end_tex = load("res://textures/campfire_log_end.png")
	var stone_tex = load("res://textures/campfire_stone_pink.png")
	var seat_tex = load("res://textures/sitting_log_carved_seat.png")
	var steak_tex = load("res://textures/roasted_steak.png")
	
	# Materials
	var wood_bark_mat = StandardMaterial3D.new()
	wood_bark_mat.resource_name = "FirewoodBark"
	wood_bark_mat.albedo_texture = bark_tex
	wood_bark_mat.albedo_color = Color(1.10, 0.96, 0.82)
	wood_bark_mat.emission_enabled = true
	wood_bark_mat.emission = Color(0.48, 0.18, 0.04)
	wood_bark_mat.emission_energy_multiplier = 0.45
	wood_bark_mat.uv1_scale = Vector3(1.0, 3.2, 1.0)
	wood_bark_mat.roughness = 0.80
	
	var wood_cut_mat = StandardMaterial3D.new()
	wood_cut_mat.resource_name = "FirewoodCutEnd"
	wood_cut_mat.albedo_texture = end_tex
	wood_cut_mat.albedo_color = Color(1.0, 1.0, 1.0)
	wood_cut_mat.roughness = 0.75
	
	var seat_wood_mat = StandardMaterial3D.new()
	seat_wood_mat.resource_name = "CarvedSeatWood"
	seat_wood_mat.albedo_texture = seat_tex
	seat_wood_mat.roughness = 0.70
	
	var stone_pink_mat = StandardMaterial3D.new()
	stone_pink_mat.resource_name = "CampfireStonePink"
	stone_pink_mat.albedo_texture = stone_tex
	stone_pink_mat.roughness = 0.90
	
	var stone_pink_dark = StandardMaterial3D.new()
	stone_pink_dark.resource_name = "CampfireStonePinkDark"
	stone_pink_dark.albedo_texture = stone_tex
	stone_pink_dark.albedo_color = Color(0.88, 0.85, 0.85)
	stone_pink_dark.roughness = 0.90
	
	var ash_mat = StandardMaterial3D.new()
	ash_mat.resource_name = "CampfireAsh"
	ash_mat.albedo_color = Color(0.14, 0.10, 0.08)
	ash_mat.roughness = 0.95
	ash_mat.emission_enabled = true
	ash_mat.emission = Color(0.65, 0.22, 0.04)
	ash_mat.emission_energy_multiplier = 1.4
	
	# 1. Ash & Glowing Ember Bed
	var ash_mesh = MeshInstance3D.new()
	ash_mesh.name = "AshBed"
	var cyl_ash = CylinderMesh.new()
	cyl_ash.top_radius = 1.05
	cyl_ash.bottom_radius = 1.20
	cyl_ash.height = 0.06
	ash_mesh.mesh = cyl_ash
	ash_mesh.material_override = ash_mat
	ash_mesh.position = Vector3(0, 0.03, 0)
	campfire_root.add_child(ash_mesh)
	
	# Central glowing mound
	var mound_mesh = MeshInstance3D.new()
	mound_mesh.name = "EmberMound"
	var mound_sph = SphereMesh.new()
	mound_sph.radius = 0.65
	mound_sph.height = 0.35
	mound_mesh.mesh = mound_sph
	mound_mesh.material_override = ash_mat
	mound_mesh.position = Vector3(0, 0.12, 0)
	campfire_root.add_child(mound_mesh)
	
	# 2. Pinkish-Grey Rock Ring (Matching screenshot stone positions and rose-granite tint)
	var rock_ring = Node3D.new()
	rock_ring.name = "RockRing"
	campfire_root.add_child(rock_ring)
	
	var rock_positions = [
		Vector3(-1.10, 0.14, 0.50),
		Vector3(-0.75, 0.15, 0.95),
		Vector3(-0.28, 0.16, 1.15),
		Vector3(0.25, 0.15, 1.12),
		Vector3(0.72, 0.14, 0.92),
		Vector3(1.08, 0.15, 0.45),
		Vector3(1.15, 0.16, -0.15),
		Vector3(0.85, 0.15, -0.80),
		Vector3(0.20, 0.14, -1.15),
		Vector3(-0.45, 0.15, -1.05),
		Vector3(-0.95, 0.14, -0.70),
		Vector3(-1.18, 0.15, -0.15)
	]
	
	for i in range(rock_positions.size()):
		var rk = MeshInstance3D.new()
		rk.name = "Rock_%d" % i
		var b_mesh = BoxMesh.new()
		var sx = randf_range(0.38, 0.52)
		var sy = randf_range(0.22, 0.34)
		var sz = randf_range(0.36, 0.48)
		b_mesh.size = Vector3(sx, sy, sz)
		rk.mesh = b_mesh
		rk.material_override = stone_pink_mat if (i % 2 == 0) else stone_pink_dark
		rk.position = rock_positions[i] + Vector3(randf_range(-0.04, 0.04), 0, randf_range(-0.04, 0.04))
		rk.rotation = Vector3(randf_range(-0.15, 0.15), randf() * TAU, randf_range(-0.15, 0.15))
		rock_ring.add_child(rk)
		
	# 3. Authentic Roblox Teepee Campfire Logs
	var logs_root = Node3D.new()
	logs_root.name = "TeepeeLogs"
	campfire_root.add_child(logs_root)
	
	# Explicit log configurations matching the screenshot:
	# Front-left log crossing over, front-right log, center log, back logs, and base log
	var log_specs = [
		# Two prominent front crossing logs:
		{"pos": Vector3(-0.35, 0.0, 0.45), "rot": Vector3(-0.55, 0.32, -0.42), "len": 1.60, "rad": 0.125},
		{"pos": Vector3(0.35, 0.0, 0.40), "rot": Vector3(-0.58, -0.35, 0.40), "len": 1.65, "rad": 0.125},
		# Center upright log:
		{"pos": Vector3(0.05, 0.0, 0.10), "rot": Vector3(-0.25, 0.10, -0.05), "len": 1.50, "rad": 0.13},
		# Rear support logs:
		{"pos": Vector3(-0.45, 0.0, -0.42), "rot": Vector3(0.52, 0.35, -0.32), "len": 1.55, "rad": 0.12},
		{"pos": Vector3(0.45, 0.0, -0.40), "rot": Vector3(0.55, -0.30, 0.34), "len": 1.55, "rad": 0.12},
		{"pos": Vector3(0.0, 0.0, -0.55), "rot": Vector3(0.58, 0.0, 0.0), "len": 1.50, "rad": 0.12},
		# Side logs:
		{"pos": Vector3(-0.58, 0.0, 0.05), "rot": Vector3(-0.10, 0.0, -0.52), "len": 1.45, "rad": 0.115},
		{"pos": Vector3(0.58, 0.0, 0.05), "rot": Vector3(-0.10, 0.0, 0.52), "len": 1.45, "rad": 0.115},
		# Small horizontal log at base in front:
		{"pos": Vector3(-0.05, 0.12, 0.62), "rot": Vector3(0.0, 0.15, PI/2), "len": 0.75, "rad": 0.105}
	]
	
	for idx in range(log_specs.size()):
		var spec = log_specs[idx]
		var l_node = Node3D.new()
		l_node.name = "Log_%d" % idx
		l_node.position = spec["pos"]
		l_node.rotation = spec["rot"]
		
		# Cylindrical body
		var l_inst = MeshInstance3D.new()
		var cyl = CylinderMesh.new()
		cyl.top_radius = spec["rad"] * 0.92
		cyl.bottom_radius = spec["rad"] * 1.08
		cyl.height = spec["len"]
		cyl.radial_segments = 24
		l_inst.mesh = cyl
		l_inst.material_override = wood_bark_mat
		l_inst.position = Vector3(0, spec["len"] * 0.5, 0)
		l_node.add_child(l_inst)
		
		# Cut end cap at top
		var cap_top = MeshInstance3D.new()
		var cyl_cap = CylinderMesh.new()
		cyl_cap.top_radius = spec["rad"] * 0.925
		cyl_cap.bottom_radius = spec["rad"] * 0.925
		cyl_cap.height = 0.02
		cyl_cap.radial_segments = 24
		cap_top.mesh = cyl_cap
		cap_top.material_override = wood_cut_mat
		cap_top.position = Vector3(0, spec["len"] - 0.005, 0)
		l_node.add_child(cap_top)
		
		logs_root.add_child(l_node)
		
	# 4. Roasted Items (Food roasting by the fire as seen in the screenshot!)
	var food_root = Node3D.new()
	food_root.name = "RoastingFood"
	campfire_root.add_child(food_root)
	
	# Roasted meat steak on the right
	var steak_mesh = MeshInstance3D.new()
	steak_mesh.name = "RoastedSteak"
	var cyl_steak = CylinderMesh.new()
	cyl_steak.top_radius = 0.22
	cyl_steak.bottom_radius = 0.22
	cyl_steak.height = 0.05
	steak_mesh.mesh = cyl_steak
	
	var steak_mat = StandardMaterial3D.new()
	steak_mat.resource_name = "SteakMaterial"
	steak_mat.albedo_texture = steak_tex
	steak_mat.roughness = 0.65
	steak_mesh.material_override = steak_mat
	steak_mesh.position = Vector3(1.10, 0.08, 0.55)
	steak_mesh.rotation = Vector3(0.08, 0.45, -0.05)
	steak_mesh.scale = Vector3(1.3, 1.0, 0.9)
	food_root.add_child(steak_mesh)
	
	# Roasted mushrooms nestled in front stones
	var shroom_cap_mat = StandardMaterial3D.new()
	shroom_cap_mat.albedo_color = Color(0.88, 0.78, 0.66)
	shroom_cap_mat.roughness = 0.8
	
	var shroom_stem_mat = StandardMaterial3D.new()
	shroom_stem_mat.albedo_color = Color(0.96, 0.94, 0.90)
	shroom_stem_mat.roughness = 0.7
	
	var shroom_positions = [
		{"pos": Vector3(-0.25, 0.08, 0.98), "rot": Vector3(0.2, 0.3, 0.2)},
		{"pos": Vector3(0.38, 0.08, 0.95), "rot": Vector3(0.3, -0.2, -0.15)}
	]
	for s_idx in range(shroom_positions.size()):
		var s_cfg = shroom_positions[s_idx]
		var shroom_node = Node3D.new()
		shroom_node.name = "Mushroom_%d" % s_idx
		shroom_node.position = s_cfg["pos"]
		shroom_node.rotation = s_cfg["rot"]
		
		# Stem
		var stem = MeshInstance3D.new()
		var stem_cyl = CylinderMesh.new()
		stem_cyl.top_radius = 0.03
		stem_cyl.bottom_radius = 0.035
		stem_cyl.height = 0.16
		stem.mesh = stem_cyl
		stem.material_override = shroom_stem_mat
		stem.position = Vector3(0, 0.08, 0)
		shroom_node.add_child(stem)
		
		# Cap
		var cap = MeshInstance3D.new()
		var cap_cyl = CylinderMesh.new()
		cap_cyl.top_radius = 0.075
		cap_cyl.bottom_radius = 0.065
		cap_cyl.height = 0.05
		cap.mesh = cap_cyl
		cap.material_override = shroom_cap_mat
		cap.position = Vector3(0, 0.17, 0)
		shroom_node.add_child(cap)
		
		food_root.add_child(shroom_node)
		
	# Skewer with toasted food on right side
	var skewer_node = Node3D.new()
	skewer_node.name = "Skewer"
	skewer_node.position = Vector3(0.92, 0.14, 0.15)
	skewer_node.rotation = Vector3(0.12, 0.65, 0.05)
	
	var stick = MeshInstance3D.new()
	var stick_cyl = CylinderMesh.new()
	stick_cyl.top_radius = 0.015
	stick_cyl.bottom_radius = 0.015
	stick_cyl.height = 0.42
	stick.mesh = stick_cyl
	stick.material_override = wood_cut_mat
	stick.rotation.z = PI / 2.0
	skewer_node.add_child(stick)
	
	var toast1 = MeshInstance3D.new()
	var toast_box = BoxMesh.new()
	toast_box.size = Vector3(0.08, 0.08, 0.08)
	toast1.mesh = toast_box
	var toast_mat = StandardMaterial3D.new()
	toast_mat.albedo_color = Color(0.85, 0.62, 0.45)
	toast1.material_override = toast_mat
	toast1.position = Vector3(-0.06, 0, 0)
	skewer_node.add_child(toast1)
	
	var toast2 = MeshInstance3D.new()
	toast2.mesh = toast_box
	var white_marsh = StandardMaterial3D.new()
	white_marsh.albedo_color = Color(0.96, 0.94, 0.90)
	toast2.material_override = white_marsh
	toast2.position = Vector3(0.06, 0, 0)
	skewer_node.add_child(toast2)
	
	food_root.add_child(skewer_node)
	
	# 5. Fire Particles, Sparks & Lighting
	var fire_particles = GPUParticles3D.new()
	fire_particles.name = "FireParticles"
	fire_particles.amount = 50
	fire_particles.lifetime = 0.90
	fire_particles.randomness = 0.35
	fire_particles.position = Vector3(0, 0.35, 0)
	
	var fire_pmat = ParticleProcessMaterial.new()
	fire_pmat.direction = Vector3(0, 1, 0)
	fire_pmat.spread = 15.0
	fire_pmat.initial_velocity_min = 1.8
	fire_pmat.initial_velocity_max = 3.2
	fire_pmat.gravity = Vector3(0, 1.4, 0)
	fire_pmat.scale_min = 0.55
	fire_pmat.scale_max = 1.05
	
	var color_ramp = Gradient.new()
	color_ramp.offsets = PackedFloat32Array([0.0, 0.22, 0.65, 1.0])
	color_ramp.colors = PackedColorArray([
		Color(1.0, 0.96, 0.55, 0.95), # Bright luminous yellow
		Color(1.0, 0.58, 0.12, 0.85), # Fiery orange
		Color(0.88, 0.24, 0.05, 0.55),# Ember crimson
		Color(0.2, 0.1, 0.1, 0.0)     # Smoke fade
	])
	var ramp_tex = GradientTexture1D.new()
	ramp_tex.gradient = color_ramp
	fire_pmat.color_ramp = ramp_tex
	fire_particles.process_material = fire_pmat
	
	var fire_draw_mat = StandardMaterial3D.new()
	fire_draw_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fire_draw_mat.vertex_color_use_as_albedo = true
	fire_draw_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	fire_draw_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	fire_draw_mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	var fire_tex = load("res://textures/fire_particle.png")
	if fire_tex:
		fire_draw_mat.albedo_texture = fire_tex
		
	var quad = QuadMesh.new()
	quad.size = Vector2(0.70, 0.70)
	quad.material = fire_draw_mat
	fire_particles.draw_pass_1 = quad
	campfire_root.add_child(fire_particles)
	
	# Flying Sparks
	var spark_particles = GPUParticles3D.new()
	spark_particles.name = "SparkParticles"
	spark_particles.amount = 30
	spark_particles.lifetime = 1.8
	spark_particles.randomness = 0.5
	spark_particles.position = Vector3(0, 0.45, 0)
	
	var spark_pmat = ParticleProcessMaterial.new()
	spark_pmat.direction = Vector3(0, 1, 0)
	spark_pmat.spread = 28.0
	spark_pmat.initial_velocity_min = 2.0
	spark_pmat.initial_velocity_max = 4.5
	spark_pmat.gravity = Vector3(0, -0.6, 0)
	spark_pmat.scale_min = 0.06
	spark_pmat.scale_max = 0.15
	
	var spark_ramp = Gradient.new()
	spark_ramp.offsets = PackedFloat32Array([0.0, 0.7, 1.0])
	spark_ramp.colors = PackedColorArray([
		Color(1.0, 0.88, 0.35, 1.0),
		Color(1.0, 0.45, 0.06, 0.9),
		Color(0.8, 0.1, 0.0, 0.0)
	])
	var spark_ramp_tex = GradientTexture1D.new()
	spark_ramp_tex.gradient = spark_ramp
	spark_pmat.color_ramp = spark_ramp_tex
	spark_particles.process_material = spark_pmat
	
	var spark_quad = QuadMesh.new()
	spark_quad.size = Vector2(0.12, 0.12)
	spark_quad.material = fire_draw_mat
	spark_particles.draw_pass_1 = spark_quad
	campfire_root.add_child(spark_particles)
	
	# Light
	var fire_light = OmniLight3D.new()
	fire_light.name = "CampfireLight"
	fire_light.light_color = Color(1.0, 0.65, 0.30)
	fire_light.light_energy = 2.6
	fire_light.omni_range = 16.0
	fire_light.omni_attenuation = 1.3
	fire_light.shadow_enabled = true
	fire_light.position = Vector3(0, 0.80, 0)
	var light_script = load("res://scripts/campfire_light.gd")
	if light_script:
		fire_light.set_script(light_script)
	campfire_root.add_child(fire_light)
	
	# 7. FLOATING STATUS: Clean Campfire Percentage & Progress Display
	var status_root = Node3D.new()
	status_root.name = "CampfireLevelStatus"
	status_root.position = Vector3(0, 2.75, 0)
	var bb_script = load("res://scripts/billboard_facing.gd")
	if bb_script:
		status_root.set_script(bb_script)
	campfire_root.add_child(status_root)
	
	var label = Label3D.new()
	label.name = "LevelText"
	label.text = "🔥 КОСТЁР • УРОВЕНЬ 4\n64% (64 / 100 дров)"
	label.font_size = 28
	label.outline_size = 6
	label.outline_modulate = Color(0.05, 0.05, 0.05, 0.95)
	label.modulate = Color(1.0, 0.95, 0.85, 1.0)
	label.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	label.position = Vector3(0, 0.32, 0)
	status_root.add_child(label)
	
	# Background Container Box (Black rect container)
	var pb_bg_mat = StandardMaterial3D.new()
	pb_bg_mat.resource_name = "ProgressBarBG"
	pb_bg_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pb_bg_mat.albedo_color = Color(0.04, 0.04, 0.04, 0.95) # Solid deep black
	pb_bg_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	
	var fill_mat = StandardMaterial3D.new()
	fill_mat.resource_name = "ProgressBarFill"
	fill_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fill_mat.albedo_color = Color(0.12, 0.98, 0.18, 1.0) # Vivid neon green
	fill_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	
	var total_bar_width = 1.80
	var bar_height = 0.22
	var progress_fraction = 0.64 # Exactly 64/100
	var fill_width = total_bar_width * progress_fraction # 1.152
	
	var bar_container = MeshInstance3D.new()
	bar_container.name = "ProgressBarBG"
	var bg_quad = QuadMesh.new()
	bg_quad.size = Vector2(total_bar_width, bar_height)
	bar_container.mesh = bg_quad
	bar_container.material_override = pb_bg_mat
	status_root.add_child(bar_container)
	
	var bar_fill = MeshInstance3D.new()
	bar_fill.name = "ProgressBarFill"
	var fill_quad = QuadMesh.new()
	fill_quad.size = Vector2(fill_width, bar_height - 0.02)
	bar_fill.mesh = fill_quad
	bar_fill.material_override = fill_mat
	# Left-aligned inside container: left edge is -total_bar_width * 0.5
	var fill_pos_x = (-total_bar_width * 0.5) + (fill_width * 0.5)
	bar_fill.position = Vector3(fill_pos_x, 0, 0.01)
	status_root.add_child(bar_fill)
	
	# 8. ROUND Campfire Boundary Ribbon Ring
	var boundary_root = Node3D.new()
	boundary_root.name = "CampfireBoundary"
	campfire_root.add_child(boundary_root)
	
	var dash_mat = StandardMaterial3D.new()
	dash_mat.resource_name = "BoundaryDash"
	dash_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	dash_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	dash_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dash_mat.albedo_color = Color(1.0, 1.0, 1.0, 0.9)
	var dash_tex = load("res://textures/dashed_line.png")
	if dash_tex:
		dash_mat.albedo_texture = dash_tex
		
	var circle_mesh = _create_circle_ribbon(9.0, 0.22, 64, 28.0)
	var boundary_mesh_inst = MeshInstance3D.new()
	boundary_mesh_inst.name = "CircleBoundaryRibbon"
	boundary_mesh_inst.mesh = circle_mesh
	boundary_mesh_inst.material_override = dash_mat
	boundary_mesh_inst.position = Vector3(0, 0.02, 0)
	boundary_root.add_child(boundary_mesh_inst)
	
	# Save scene
	set_owner_recursive(campfire_root, campfire_root)
	var pscene = PackedScene.new()
	var pack_res = pscene.pack(campfire_root)
	if pack_res == OK:
		ResourceSaver.save(pscene, "res://scenes/props/campfire.tscn")
		print("Accurate campfire scene with screenshot textures & 64/100 status saved successfully!")
	else:
		print("Failed to pack campfire scene")
		
	quit()

func _create_circle_ribbon(radius: float, width: float, segments: int, uv_repeats: float) -> ArrayMesh:
	var r_inner = radius - width * 0.5
	var r_outer = radius + width * 0.5
	
	var vertices := PackedVector3Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	
	for i in range(segments + 1):
		var t = float(i) / float(segments)
		var angle = t * TAU
		var cos_a = cos(angle)
		var sin_a = sin(angle)
		
		# Inner vertex
		vertices.append(Vector3(cos_a * r_inner, 0.0, sin_a * r_inner))
		uvs.append(Vector2(t * uv_repeats, 0.0))
		
		# Outer vertex
		vertices.append(Vector3(cos_a * r_outer, 0.0, sin_a * r_outer))
		uvs.append(Vector2(t * uv_repeats, 1.0))
		
		if i < segments:
			var base = i * 2
			indices.append(base)
			indices.append(base + 1)
			indices.append(base + 2)
			
			indices.append(base + 1)
			indices.append(base + 3)
			indices.append(base + 2)
			
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = indices
	
	var arr_mesh = ArrayMesh.new()
	arr_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return arr_mesh

func set_owner_recursive(node: Node, new_owner: Node):
	if node != new_owner:
		node.owner = new_owner
	for child in node.get_children():
		set_owner_recursive(child, new_owner)
