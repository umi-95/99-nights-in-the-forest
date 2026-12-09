@tool
extends SceneTree

func _init():
	print("--- Creating Campfire Scene ---")
	
	var campfire_root = Node3D.new()
	campfire_root.name = "Campfire"
	
	# Ash / Charcoal bed
	var ash_mesh_inst = MeshInstance3D.new()
	ash_mesh_inst.name = "AshBed"
	var cyl = CylinderMesh.new()
	cyl.top_radius = 0.85
	cyl.bottom_radius = 0.95
	cyl.height = 0.06
	ash_mesh_inst.mesh = cyl
	ash_mesh_inst.position = Vector3(0, 0.03, 0)
	
	var ash_mat = StandardMaterial3D.new()
	ash_mat.albedo_color = Color(0.12, 0.1, 0.08)
	ash_mat.roughness = 0.95
	ash_mat.emission_enabled = true
	ash_mat.emission = Color(0.3, 0.08, 0.01)
	ash_mesh_inst.material_override = ash_mat
	campfire_root.add_child(ash_mesh_inst)
	
	# Ring of rocks
	var rocks_root = Node3D.new()
	rocks_root.name = "RockRing"
	campfire_root.add_child(rocks_root)
	
	var rock_scene = load("res://scenes/nature/rock_small.tscn")
	var rock_med_scene = load("res://scenes/nature/rock_medium.tscn")
	var num_rocks = 10
	var ring_radius = 0.95
	for i in range(num_rocks):
		var angle = (float(i) / float(num_rocks)) * TAU
		var rock_inst: Node3D
		if i % 3 == 0 and rock_med_scene:
			rock_inst = rock_med_scene.instantiate()
			rock_inst.scale = Vector3(0.25, 0.22, 0.25)
		else:
			rock_inst = rock_scene.instantiate()
			rock_inst.scale = Vector3(0.35, 0.32, 0.35)
		
		var r_pos = Vector3(cos(angle) * ring_radius, 0.0, sin(angle) * ring_radius)
		# Add slight random jitter
		var jitter_angle = angle + randf_range(-0.1, 0.1)
		var jitter_r = ring_radius + randf_range(-0.06, 0.06)
		rock_inst.position = Vector3(cos(jitter_angle) * jitter_r, 0.0, sin(jitter_angle) * jitter_r)
		rock_inst.rotation.y = randf() * TAU
		rock_inst.rotation.x = randf_range(-0.1, 0.1)
		rock_inst.rotation.z = randf_range(-0.1, 0.1)
		rocks_root.add_child(rock_inst)
	
	# Firewood logs (criss-crossed inside ring)
	var logs_root = Node3D.new()
	logs_root.name = "FireLogs"
	campfire_root.add_child(logs_root)
	
	var log_mat = StandardMaterial3D.new()
	var bark_tex = load("res://99_nights_in_the_forest_pack_3.png")
	if bark_tex:
		log_mat.albedo_texture = bark_tex
	else:
		log_mat.albedo_color = Color(0.35, 0.22, 0.12)
	log_mat.roughness = 0.9
	
	var num_logs = 6
	for i in range(num_logs):
		var log_mesh = MeshInstance3D.new()
		var l_cyl = CylinderMesh.new()
		l_cyl.top_radius = 0.07
		l_cyl.bottom_radius = 0.08
		l_cyl.height = 0.95
		log_mesh.mesh = l_cyl
		log_mesh.material_override = log_mat
		
		var log_angle = (float(i) / float(num_logs)) * TAU
		var tilt = 0.55 # angle leaning inward
		log_mesh.position = Vector3(cos(log_angle) * 0.35, 0.22, sin(log_angle) * 0.35)
		log_mesh.rotation = Vector3(cos(log_angle) * tilt, -log_angle + PI/2, sin(log_angle) * tilt)
		logs_root.add_child(log_mesh)
	
	# Fire particle material
	var fire_mat = StandardMaterial3D.new()
	fire_mat.shading_mode = StandardMaterial3D.SHADING_MODE_UNSHADED
	fire_mat.blend_mode = StandardMaterial3D.BLEND_MODE_ADD
	fire_mat.billboard_mode = StandardMaterial3D.BILLBOARD_PARTICLES
	fire_mat.vertex_color_use_as_albedo = true
	var fire_tex = load("res://textures/fire_particle.png")
	if fire_tex:
		fire_mat.albedo_texture = fire_tex
	
	# Fire Particles (Flames)
	var fire_particles = CPUParticles3D.new()
	fire_particles.name = "FireParticles"
	fire_particles.amount = 45
	fire_particles.lifetime = 0.65
	fire_particles.speed_scale = 1.1
	fire_particles.explosiveness = 0.05
	fire_particles.randomness = 0.2
	fire_particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	fire_particles.emission_sphere_radius = 0.22
	fire_particles.direction = Vector3.UP
	fire_particles.spread = 12.0
	fire_particles.gravity = Vector3(0, 3.8, 0)
	fire_particles.initial_velocity_min = 1.0
	fire_particles.initial_velocity_max = 1.8
	fire_particles.scale_amount_min = 0.25
	fire_particles.scale_amount_max = 0.45
	
	# Flame scale curve: starts full, tapers to point
	var scale_curve = Curve.new()
	scale_curve.add_point(Vector2(0.0, 0.4))
	scale_curve.add_point(Vector2(0.2, 1.0))
	scale_curve.add_point(Vector2(1.0, 0.05))
	fire_particles.scale_amount_curve = scale_curve
	
	# Flame color gradient: Bright yellow-white -> golden orange -> fiery red
	var fire_grad = Gradient.new()
	fire_grad.set_color(0, Color(1.0, 0.95, 0.6, 1.0))
	fire_grad.add_point(0.25, Color(1.0, 0.65, 0.1, 0.9))
	fire_grad.add_point(0.7, Color(0.95, 0.25, 0.05, 0.6))
	fire_grad.set_color(fire_grad.get_point_count() - 1, Color(0.4, 0.05, 0.0, 0.0))
	fire_particles.color_ramp = fire_grad
	
	var fire_quad = QuadMesh.new()
	fire_quad.size = Vector2(0.5, 0.5)
	fire_quad.material = fire_mat
	fire_particles.mesh = fire_quad
	fire_particles.position = Vector3(0, 0.15, 0)
	campfire_root.add_child(fire_particles)
	
	# Smoke Particles
	var smoke_mat = StandardMaterial3D.new()
	smoke_mat.shading_mode = StandardMaterial3D.SHADING_MODE_UNSHADED
	smoke_mat.blend_mode = StandardMaterial3D.BLEND_MODE_MIX
	smoke_mat.billboard_mode = StandardMaterial3D.BILLBOARD_PARTICLES
	smoke_mat.vertex_color_use_as_albedo = true
	var smoke_tex = load("res://textures/smoke_particle.png")
	if smoke_tex:
		smoke_mat.albedo_texture = smoke_tex
	
	var smoke_particles = CPUParticles3D.new()
	smoke_particles.name = "SmokeParticles"
	smoke_particles.amount = 28
	smoke_particles.lifetime = 2.4
	smoke_particles.speed_scale = 0.9
	smoke_particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	smoke_particles.emission_sphere_radius = 0.15
	smoke_particles.direction = Vector3.UP
	smoke_particles.spread = 15.0
	smoke_particles.gravity = Vector3(0.08, 1.4, 0.04)
	smoke_particles.initial_velocity_min = 0.6
	smoke_particles.initial_velocity_max = 1.2
	smoke_particles.scale_amount_min = 0.2
	smoke_particles.scale_amount_max = 0.35
	
	var smoke_curve = Curve.new()
	smoke_curve.add_point(Vector2(0.0, 0.3))
	smoke_curve.add_point(Vector2(0.4, 0.8))
	smoke_curve.add_point(Vector2(1.0, 1.8))
	smoke_particles.scale_amount_curve = smoke_curve
	
	var smoke_grad = Gradient.new()
	smoke_grad.set_color(0, Color(0.3, 0.28, 0.25, 0.0))
	smoke_grad.add_point(0.2, Color(0.25, 0.24, 0.22, 0.35))
	smoke_grad.add_point(0.6, Color(0.2, 0.2, 0.2, 0.2))
	smoke_grad.set_color(smoke_grad.get_point_count() - 1, Color(0.15, 0.15, 0.15, 0.0))
	smoke_particles.color_ramp = smoke_grad
	
	var smoke_quad = QuadMesh.new()
	smoke_quad.size = Vector2(0.6, 0.6)
	smoke_quad.material = smoke_mat
	smoke_particles.mesh = smoke_quad
	smoke_particles.position = Vector3(0, 0.5, 0)
	campfire_root.add_child(smoke_particles)
	
	# Sparks / Embers Particles
	var spark_particles = CPUParticles3D.new()
	spark_particles.name = "SparkParticles"
	spark_particles.amount = 18
	spark_particles.lifetime = 1.4
	spark_particles.speed_scale = 1.0
	spark_particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	spark_particles.emission_sphere_radius = 0.2
	spark_particles.direction = Vector3.UP
	spark_particles.spread = 25.0
	spark_particles.gravity = Vector3(0.1, 2.2, 0.05)
	spark_particles.initial_velocity_min = 1.2
	spark_particles.initial_velocity_max = 2.4
	spark_particles.scale_amount_min = 0.03
	spark_particles.scale_amount_max = 0.07
	
	var spark_grad = Gradient.new()
	spark_grad.set_color(0, Color(1.0, 0.8, 0.2, 1.0))
	spark_grad.add_point(0.5, Color(1.0, 0.45, 0.05, 0.9))
	spark_grad.set_color(spark_grad.get_point_count() - 1, Color(0.8, 0.1, 0.0, 0.0))
	spark_particles.color_ramp = spark_grad
	
	var spark_quad = QuadMesh.new()
	spark_quad.size = Vector2(0.08, 0.08)
	spark_quad.material = fire_mat
	spark_particles.mesh = spark_quad
	spark_particles.position = Vector3(0, 0.3, 0)
	campfire_root.add_child(spark_particles)
	
	# Flickering Main Campfire Light
	var fire_light = OmniLight3D.new()
	fire_light.name = "CampfireLight"
	fire_light.light_color = Color(1.0, 0.58, 0.22)
	fire_light.light_energy = 2.4
	fire_light.omni_range = 18.0
	fire_light.omni_attenuation = 1.1
	fire_light.shadow_enabled = true
	fire_light.position = Vector3(0, 0.45, 0)
	var light_script = load("res://scripts/campfire_light.gd")
	if light_script:
		fire_light.set_script(light_script)
	campfire_root.add_child(fire_light)
	
	# Subtle ground ember glow
	var ember_light = OmniLight3D.new()
	ember_light.name = "EmberGlow"
	ember_light.light_color = Color(1.0, 0.35, 0.05)
	ember_light.light_energy = 1.2
	ember_light.omni_range = 2.5
	ember_light.position = Vector3(0, 0.08, 0)
	campfire_root.add_child(ember_light)
	
	# Surrounding Log Stump Seats
	var seats_root = Node3D.new()
	seats_root.name = "Seats"
	campfire_root.add_child(seats_root)
	
	var stump_scene = load("res://scenes/nature/stump_seat.tscn")
	if stump_scene:
		var seat_angles = [0.2, 2.1, 4.3]
		var seat_dist = 2.4
		for sa in seat_angles:
			var s_inst: Node3D = stump_scene.instantiate()
			s_inst.position = Vector3(cos(sa) * seat_dist, 0.0, sin(sa) * seat_dist)
			s_inst.rotation.y = randf() * TAU
			seats_root.add_child(s_inst)
	
	# Save scene
	set_owner_recursive(campfire_root, campfire_root)
	var pscene = PackedScene.new()
	var pack_res = pscene.pack(campfire_root)
	if pack_res == OK:
		var err = ResourceSaver.save(pscene, "res://scenes/props/campfire.tscn")
		print("Campfire scene created and saved successfully! (err=", err, ")")
	else:
		print("Failed to pack campfire scene! (res=", pack_res, ")")
		
	quit()

func set_owner_recursive(node: Node, new_owner: Node):
	if node != new_owner:
		node.owner = new_owner
	for child in node.get_children():
		set_owner_recursive(child, new_owner)
