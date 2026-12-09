@tool
extends SceneTree

func _init() -> void:
	print("=== Building Clean Plaza Lobby with 3 Game Zones & No NPCs ===")
	
	var dir = DirAccess.open("res://")
	if not dir.dir_exists("scenes/lobby"):
		dir.make_dir_recursive("scenes/lobby")
		
	var lobby_root = Node3D.new()
	lobby_root.name = "Lobby"
	lobby_root.set_script(load("res://scripts/lobby_controller.gd"))
	
	# Helper for setting owner cleanly without recursing into instanced scene internals
	var set_owner_clean = func(node: Node, target_owner: Node):
		var stack = [node]
		while stack.size() > 0:
			var curr = stack.pop_back()
			if curr != target_owner:
				curr.owner = target_owner
			if curr != target_owner and curr.scene_file_path != "":
				continue
			for c in curr.get_children():
				stack.append(c)
	
	# 1. WorldEnvironment & Atmospheric Twilight Lighting
	var env_node = WorldEnvironment.new()
	env_node.name = "LobbyEnvironment"
	var env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.04, 0.05, 0.09)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.18, 0.20, 0.28)
	env.ambient_light_energy = 0.85
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.glow_enabled = true
	env.glow_intensity = 0.7
	env.glow_bloom = 0.3
	env.fog_enabled = true
	env.fog_light_color = Color(0.06, 0.08, 0.15)
	env.fog_density = 0.012
	env_node.environment = env
	lobby_root.add_child(env_node)
	
	var moon_light = DirectionalLight3D.new()
	moon_light.name = "MoonLight"
	moon_light.rotation_degrees = Vector3(-45, -25, 0)
	moon_light.light_color = Color(0.55, 0.68, 0.92)
	moon_light.light_energy = 0.75
	moon_light.shadow_enabled = true
	lobby_root.add_child(moon_light)
	
	# Materials
	var asphalt_mat = StandardMaterial3D.new()
	asphalt_mat.albedo_color = Color(0.18, 0.19, 0.22)
	asphalt_mat.roughness = 0.85
	
	var wood_wall_mat = StandardMaterial3D.new()
	wood_wall_mat.albedo_color = Color(0.35, 0.25, 0.18)
	wood_wall_mat.roughness = 0.8
	
	var dark_beam_mat = StandardMaterial3D.new()
	dark_beam_mat.albedo_color = Color(0.18, 0.13, 0.09)
	dark_beam_mat.roughness = 0.9
	
	var stone_mat = StandardMaterial3D.new()
	stone_mat.albedo_color = Color(0.28, 0.30, 0.33)
	stone_mat.roughness = 0.95
	
	var steel_mat = StandardMaterial3D.new()
	steel_mat.albedo_color = Color(0.45, 0.48, 0.52)
	steel_mat.metallic = 0.85
	steel_mat.roughness = 0.35
	
	var blue_window_mat = StandardMaterial3D.new()
	blue_window_mat.albedo_color = Color(0.2, 0.55, 0.95)
	blue_window_mat.emission_enabled = true
	blue_window_mat.emission = Color(0.25, 0.60, 1.0)
	blue_window_mat.emission_energy_multiplier = 2.4
	
	var gold_mat = StandardMaterial3D.new()
	gold_mat.albedo_color = Color(1.0, 0.82, 0.15)
	gold_mat.metallic = 0.95
	gold_mat.roughness = 0.15
	
	var cyan_gem_mat = StandardMaterial3D.new()
	cyan_gem_mat.albedo_color = Color(0.1, 0.85, 1.0)
	cyan_gem_mat.emission_enabled = true
	cyan_gem_mat.emission = Color(0.0, 0.9, 1.0)
	cyan_gem_mat.emission_energy_multiplier = 2.0
	
	var red_wire_mat = StandardMaterial3D.new()
	red_wire_mat.albedo_color = Color(0.85, 0.15, 0.12)
	red_wire_mat.roughness = 0.4
	
	var green_wire_mat = StandardMaterial3D.new()
	green_wire_mat.albedo_color = Color(0.15, 0.78, 0.25)
	green_wire_mat.roughness = 0.4
	
	# 2. Main Plaza Floor (44m x 36m)
	var floor_body = StaticBody3D.new()
	floor_body.name = "PlazaFloor"
	floor_body.position.y = -0.2
	lobby_root.add_child(floor_body)
	
	var f_mesh = MeshInstance3D.new()
	var f_box = BoxMesh.new()
	f_box.size = Vector3(44.0, 0.4, 36.0)
	f_mesh.mesh = f_box
	f_mesh.material_override = asphalt_mat
	floor_body.add_child(f_mesh)
	
	var f_col = CollisionShape3D.new()
	var f_cshape = BoxShape3D.new()
	f_cshape.size = Vector3(44.0, 0.4, 36.0)
	f_col.shape = f_cshape
	floor_body.add_child(f_col)
	
	# Perimeter boundary walls
	var bounds = [
		{"pos": Vector3(0, 3.0, 16.0), "size": Vector3(44.0, 6.0, 0.6)},
		{"pos": Vector3(-21.0, 3.0, 0), "size": Vector3(0.6, 6.0, 36.0)},
		{"pos": Vector3(21.0, 3.0, 0), "size": Vector3(0.6, 6.0, 36.0)},
		{"pos": Vector3(0, 3.0, -16.0), "size": Vector3(44.0, 6.0, 0.6)}
	]
	for b in bounds:
		var b_body = StaticBody3D.new()
		b_body.position = b.pos
		var b_c = CollisionShape3D.new()
		var b_s = BoxShape3D.new()
		b_s.size = b.size
		b_c.shape = b_s
		b_body.add_child(b_c)
		lobby_root.add_child(b_body)
		
	# 3. LEFT SECTION: "ДЕНЬГИ" (Bank Vault & Teller Desk - NO NPC PLAYERS)
	var bank_group = Node3D.new()
	bank_group.name = "BankVaultArea"
	bank_group.position = Vector3(-13.5, 0.0, -9.0)
	lobby_root.add_child(bank_group)
	
	# Concrete Vault Structure
	var vault_housing = StaticBody3D.new()
	vault_housing.name = "VaultHousing"
	vault_housing.position = Vector3(0, 4.0, 0)
	bank_group.add_child(vault_housing)
	
	var vh_mesh = MeshInstance3D.new()
	var vh_box = BoxMesh.new()
	vh_box.size = Vector3(8.5, 8.0, 4.5)
	vh_mesh.mesh = vh_box
	vh_mesh.material_override = stone_mat
	vault_housing.add_child(vh_mesh)
	
	var vh_col = CollisionShape3D.new()
	var vh_cshape = BoxShape3D.new()
	vh_cshape.size = Vector3(8.5, 8.0, 4.5)
	vh_col.shape = vh_cshape
	vault_housing.add_child(vh_col)
	
	# Giant Circular Vault Door
	var door_center = Vector3(0.5, 3.2, 2.3)
	
	var rim_mesh = MeshInstance3D.new()
	rim_mesh.name = "VaultDoorRim"
	var rim_cyl = CylinderMesh.new()
	rim_cyl.top_radius = 2.25
	rim_cyl.bottom_radius = 2.25
	rim_cyl.height = 0.45
	rim_cyl.radial_segments = 24
	rim_mesh.mesh = rim_cyl
	rim_mesh.material_override = steel_mat
	rim_mesh.position = door_center
	rim_mesh.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	bank_group.add_child(rim_mesh)
	
	var inner_face = MeshInstance3D.new()
	var if_cyl = CylinderMesh.new()
	if_cyl.top_radius = 1.95
	if_cyl.bottom_radius = 1.95
	if_cyl.height = 0.52
	inner_face.mesh = if_cyl
	var dark_steel = StandardMaterial3D.new()
	dark_steel.albedo_color = Color(0.28, 0.31, 0.35)
	dark_steel.metallic = 0.9
	dark_steel.roughness = 0.4
	inner_face.material_override = dark_steel
	inner_face.position = door_center
	inner_face.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	bank_group.add_child(inner_face)
	
	# Spoke Wheel Lock Mechanism
	var hub_mesh = MeshInstance3D.new()
	hub_mesh.name = "VaultWheelHub"
	var hub_cyl = CylinderMesh.new()
	hub_cyl.top_radius = 0.45
	hub_cyl.bottom_radius = 0.45
	hub_cyl.height = 0.65
	hub_mesh.mesh = hub_cyl
	hub_mesh.material_override = steel_mat
	hub_mesh.position = door_center + Vector3(0, 0, 0.1)
	hub_mesh.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	bank_group.add_child(hub_mesh)
	
	for s_idx in range(6):
		var spoke = MeshInstance3D.new()
		var sp_cyl = CylinderMesh.new()
		sp_cyl.top_radius = 0.07
		sp_cyl.bottom_radius = 0.07
		sp_cyl.height = 3.6
		spoke.mesh = sp_cyl
		spoke.material_override = steel_mat
		spoke.position = door_center + Vector3(0, 0, 0.15)
		spoke.rotation_degrees = Vector3(0.0, 0.0, float(s_idx) * 30.0)
		bank_group.add_child(spoke)
		
	# Overhead Sign: "ДЕНЬГИ"
	var sign_board = MeshInstance3D.new()
	sign_board.name = "DengiSignBoard"
	var sb_box = BoxMesh.new()
	sb_box.size = Vector3(4.2, 1.2, 0.22)
	sign_board.mesh = sb_box
	sign_board.material_override = dark_beam_mat
	sign_board.position = Vector3(0.5, 6.8, 2.4)
	bank_group.add_child(sign_board)
	
	var dengi_label = Label3D.new()
	dengi_label.name = "DengiLabel"
	dengi_label.position = Vector3(0.5, 6.8, 2.55)
	dengi_label.text = "ДЕНЬГИ"
	dengi_label.font_size = 56
	dengi_label.outline_size = 8
	dengi_label.outline_modulate = Color.BLACK
	dengi_label.modulate = Color(1.0, 1.0, 1.0)
	bank_group.add_child(dengi_label)
	
	# Conduit Wires
	var red_wire = MeshInstance3D.new()
	var rw_cyl = CylinderMesh.new()
	rw_cyl.top_radius = 0.06
	rw_cyl.bottom_radius = 0.06
	rw_cyl.height = 7.0
	red_wire.mesh = rw_cyl
	red_wire.material_override = red_wire_mat
	red_wire.position = Vector3(-1.2, 5.0, 2.3)
	red_wire.rotation_degrees = Vector3(0, 0, -35.0)
	bank_group.add_child(red_wire)
	
	var green_wire = MeshInstance3D.new()
	green_wire.mesh = rw_cyl
	green_wire.material_override = green_wire_mat
	green_wire.position = Vector3(-0.6, 5.4, 2.35)
	green_wire.rotation_degrees = Vector3(0, 0, -42.0)
	bank_group.add_child(green_wire)
	
	# Bank Counter Desk
	var table = StaticBody3D.new()
	table.name = "BankTellerTable"
	table.position = Vector3(0.2, 0.45, 5.2)
	bank_group.add_child(table)
	
	var tbl_mesh = MeshInstance3D.new()
	var tbl_box = BoxMesh.new()
	tbl_box.size = Vector3(4.6, 0.9, 1.2)
	tbl_mesh.mesh = tbl_box
	tbl_mesh.material_override = dark_beam_mat
	table.add_child(tbl_mesh)
	
	var tbl_col = CollisionShape3D.new()
	var tbl_cshape = BoxShape3D.new()
	tbl_cshape.size = Vector3(4.6, 0.9, 1.2)
	tbl_col.shape = tbl_cshape
	table.add_child(tbl_col)
	
	# Glowing Cyan Crystals on Table
	var gem_cluster = Node3D.new()
	gem_cluster.name = "GemCluster"
	gem_cluster.position = Vector3(-1.2, 0.55, 5.2)
	bank_group.add_child(gem_cluster)
	for g_i in range(5):
		var gem = MeshInstance3D.new()
		var g_mesh = SphereMesh.new()
		g_mesh.radius = 0.16
		g_mesh.height = 0.32
		gem.mesh = g_mesh
		gem.material_override = cyan_gem_mat
		gem.position = Vector3(randf_range(-0.35, 0.35), randf_range(0.0, 0.15), randf_range(-0.25, 0.25))
		gem_cluster.add_child(gem)
		
	# Gold Bullion Stacks on Table
	for gold_i in range(3):
		var gold_bar = MeshInstance3D.new()
		var gb_box = BoxMesh.new()
		gb_box.size = Vector3(0.65, 0.14, 0.32)
		gold_bar.mesh = gb_box
		gold_bar.material_override = gold_mat
		gold_bar.position = Vector3(1.1, 0.52 + float(gold_i) * 0.13, 5.2)
		bank_group.add_child(gold_bar)
		
	# 4. CENTER SECTION: "КЛАССЫ" (2-Story Wooden Building - NO NPC PLAYERS)
	var building_group = Node3D.new()
	building_group.name = "ClassesBuildingArea"
	building_group.position = Vector3(1.5, 0.0, -10.0)
	lobby_root.add_child(building_group)
	
	# Main Building Body
	var main_bldg = StaticBody3D.new()
	main_bldg.name = "MainBuildingBody"
	main_bldg.position = Vector3(0, 4.75, 0)
	building_group.add_child(main_bldg)
	
	var mb_mesh = MeshInstance3D.new()
	var mb_box = BoxMesh.new()
	mb_box.size = Vector3(13.0, 9.5, 6.0)
	mb_mesh.mesh = mb_box
	mb_mesh.material_override = wood_wall_mat
	main_bldg.add_child(mb_mesh)
	
	var mb_col = CollisionShape3D.new()
	var mb_cshape = BoxShape3D.new()
	mb_cshape.size = Vector3(13.0, 9.5, 6.0)
	mb_col.shape = mb_cshape
	main_bldg.add_child(mb_col)
	
	# Heavy Timber Corner Beams
	for cx in [-6.4, 6.4]:
		var col_beam = MeshInstance3D.new()
		var cb_box = BoxMesh.new()
		cb_box.size = Vector3(0.65, 9.8, 0.65)
		col_beam.mesh = cb_box
		col_beam.material_override = dark_beam_mat
		col_beam.position = Vector3(cx, 0, 3.0)
		main_bldg.add_child(col_beam)
		
	# Second Story Porch / Deck at Height 3.8m
	var porch_deck = StaticBody3D.new()
	porch_deck.name = "PorchDeck"
	porch_deck.position = Vector3(0, 3.8, 4.3)
	building_group.add_child(porch_deck)
	
	var pd_mesh = MeshInstance3D.new()
	var pd_box = BoxMesh.new()
	pd_box.size = Vector3(13.0, 0.35, 2.6)
	pd_mesh.mesh = pd_box
	pd_mesh.material_override = dark_beam_mat
	porch_deck.add_child(pd_mesh)
	
	var pd_col = CollisionShape3D.new()
	var pd_cshape = BoxShape3D.new()
	pd_cshape.size = Vector3(13.0, 0.35, 2.6)
	pd_col.shape = pd_cshape
	porch_deck.add_child(pd_col)
	
	# Porch Support Posts Underneath
	for px in [-5.8, -2.0, 2.0, 5.8]:
		var post = MeshInstance3D.new()
		var p_box = BoxMesh.new()
		p_box.size = Vector3(0.35, 3.8, 0.35)
		post.mesh = p_box
		post.material_override = dark_beam_mat
		post.position = Vector3(px, 1.9, 5.4)
		building_group.add_child(post)
		
	# Porch Railing on Upper Deck
	var railing = MeshInstance3D.new()
	var r_box = BoxMesh.new()
	r_box.size = Vector3(13.0, 0.9, 0.12)
	railing.mesh = r_box
	railing.material_override = dark_beam_mat
	railing.position = Vector3(0, 4.4, 5.5)
	building_group.add_child(railing)
	
	# Stairs to Upper Deck on Right Side
	for step_i in range(8):
		var step = MeshInstance3D.new()
		var st_box = BoxMesh.new()
		st_box.size = Vector3(1.6, 0.45, 0.45)
		step.mesh = st_box
		step.material_override = dark_beam_mat
		step.position = Vector3(7.2, float(step_i) * 0.45, 5.0 - float(step_i) * 0.45)
		building_group.add_child(step)
		
	# Double Door on Upper Deck
	var door_mesh = MeshInstance3D.new()
	door_mesh.name = "UpperDoubleDoor"
	var d_box = BoxMesh.new()
	d_box.size = Vector3(1.8, 2.5, 0.1)
	door_mesh.mesh = d_box
	door_mesh.material_override = dark_beam_mat
	door_mesh.position = Vector3(0, 5.15, 3.06)
	building_group.add_child(door_mesh)
	
	# 4 Blue Glowing Grid Windows
	var win_positions = [
		Vector3(-4.4, 5.8, 3.05),
		Vector3(-2.4, 5.8, 3.05),
		Vector3(2.4, 5.8, 3.05),
		Vector3(4.4, 5.8, 3.05)
	]
	for w_idx in range(win_positions.size()):
		var win = MeshInstance3D.new()
		win.name = "BlueWindow_%d" % w_idx
		var w_box = BoxMesh.new()
		w_box.size = Vector3(1.3, 2.4, 0.08)
		win.mesh = w_box
		win.material_override = blue_window_mat
		win.position = win_positions[w_idx]
		building_group.add_child(win)
		
	# Roof Pediment Sign: "КЛАССЫ"
	var sign_board2 = MeshInstance3D.new()
	sign_board2.name = "ClassSignBoard"
	var sb2_box = BoxMesh.new()
	sb2_box.size = Vector3(4.8, 1.3, 0.25)
	sign_board2.mesh = sb2_box
	sign_board2.material_override = dark_beam_mat
	sign_board2.position = Vector3(0, 8.8, 3.1)
	building_group.add_child(sign_board2)
	
	var class_label = Label3D.new()
	class_label.name = "ClassLabel"
	class_label.position = Vector3(0, 8.8, 3.25)
	class_label.text = "КЛАССЫ"
	class_label.font_size = 64
	class_label.outline_size = 8
	class_label.outline_modulate = Color.BLACK
	class_label.modulate = Color(1.0, 1.0, 1.0)
	building_group.add_child(class_label)
	
	# Ground Level Merchant Stall: "МАГАЗИН КЛАССОВ ДЛЯ ДЕНЬ"
	var stall = StaticBody3D.new()
	stall.name = "ClassShopStall"
	stall.position = Vector3(0, 0.55, 4.6)
	building_group.add_child(stall)
	
	var stl_mesh = MeshInstance3D.new()
	var stl_box = BoxMesh.new()
	stl_box.size = Vector3(3.6, 1.1, 1.4)
	stl_mesh.mesh = stl_box
	stl_mesh.material_override = dark_beam_mat
	stall.add_child(stl_mesh)
	
	var stl_col = CollisionShape3D.new()
	var stl_cshape = BoxShape3D.new()
	stl_cshape.size = Vector3(3.6, 1.1, 1.4)
	stl_col.shape = stl_cshape
	stall.add_child(stl_col)
	
	# Overhead Stall Sign & Fairy Lights
	var stall_sign = Label3D.new()
	stall_sign.name = "StallSignLabel"
	stall_sign.position = Vector3(0, 2.2, 5.3)
	stall_sign.text = "МАГАЗИН КЛАССОВ ДЛЯ ДЕНЬ"
	stall_sign.font_size = 28
	stall_sign.outline_size = 5
	stall_sign.outline_modulate = Color.BLACK
	stall_sign.modulate = Color(1.0, 0.9, 0.6)
	building_group.add_child(stall_sign)
	
	# Fairy Lights Garland
	var garland_mat = StandardMaterial3D.new()
	garland_mat.albedo_color = Color(1.0, 0.72, 0.2)
	garland_mat.emission_enabled = true
	garland_mat.emission = Color(1.0, 0.68, 0.15)
	garland_mat.emission_energy_multiplier = 3.0
	
	for bulb_i in range(7):
		var bulb = MeshInstance3D.new()
		var b_mesh = SphereMesh.new()
		b_mesh.radius = 0.08
		b_mesh.height = 0.16
		bulb.mesh = b_mesh
		bulb.material_override = garland_mat
		var b_x = -1.6 + float(bulb_i) * 0.53
		var b_y = 1.95 - sin(float(bulb_i) / 6.0 * PI) * 0.25
		bulb.position = Vector3(b_x, b_y, 5.3)
		building_group.add_child(bulb)
		
	# Notice Board on Column: "CLASSES MKII"
	var notice_board = Label3D.new()
	notice_board.name = "NoticeBoard"
	notice_board.position = Vector3(-3.2, 2.3, 4.4)
	notice_board.text = "CLASSES MKII\nAugust 10\nIntroducing some more\ninteresting classes and\na new talent system!\n[СМОТРЕТЬ ГУГЛ]"
	notice_board.font_size = 13
	notice_board.outline_size = 3
	notice_board.outline_modulate = Color.BLACK
	notice_board.modulate = Color(0.85, 0.95, 0.8)
	building_group.add_child(notice_board)
	
	# 5. RIGHT SECTION: Stacked Wooden Crates
	var crate_mat = StandardMaterial3D.new()
	crate_mat.albedo_color = Color(0.42, 0.30, 0.18)
	crate_mat.roughness = 0.85
	
	var crates_group = Node3D.new()
	crates_group.name = "StackedCratesArea"
	crates_group.position = Vector3(15.5, 0.0, -8.0)
	lobby_root.add_child(crates_group)
	
	var crate_configs = [
		Vector3(-1.0, 0.6, 0.0),
		Vector3(0.4, 0.6, 0.0),
		Vector3(-0.3, 1.8, 0.0),
		Vector3(1.8, 0.6, 0.3)
	]
	for cc in crate_configs:
		var crate = MeshInstance3D.new()
		var cr_box = BoxMesh.new()
		cr_box.size = Vector3(1.2, 1.2, 1.2)
		crate.mesh = cr_box
		crate.material_override = crate_mat
		crate.position = cc
		crates_group.add_child(crate)
		
	# --------------------------------------------------------------------------
	# 6. THE 3 INTERACTIVE GAME ZONES FOR STARTING MATCH
	# --------------------------------------------------------------------------
	var zones_container = Node3D.new()
	zones_container.name = "ZonesContainer"
	lobby_root.add_child(zones_container)
	
	var zone_configs = [
		{
			"id": 1,
			"name": "Зона 1: Одиночка / Дуо",
			"pos": Vector3(-9.5, 0.0, 2.5),
			"color": Color(0.0, 0.9, 1.0) # Cyan
		},
		{
			"id": 2,
			"name": "Зона 2: Отряд выживших",
			"pos": Vector3(0.0, 0.0, -1.0),
			"color": Color(1.0, 0.75, 0.15) # Amber Gold
		},
		{
			"id": 3,
			"name": "Зона 3: Ночная чаща",
			"pos": Vector3(9.5, 0.0, 2.5),
			"color": Color(1.0, 0.22, 0.25) # Crimson Red
		}
	]
	
	for z_cfg in zone_configs:
		var z_node = Node3D.new()
		z_node.name = "Zone_%d" % z_cfg.id
		z_node.set_script(load("res://scripts/lobby_zone.gd"))
		z_node.set("zone_id", z_cfg.id)
		z_node.set("zone_name", z_cfg.name)
		z_node.set("zone_color", z_cfg.color)
		z_node.set("pad_radius", 4.2)
		z_node.position = z_cfg.pos
		zones_container.add_child(z_node)
		
	# 7. INSTANCE PLAYER IN CENTER OF PLAZA (NO NPC PLAYERS!)
	var player_sc = load("res://scenes/player/player.tscn")
	var player_inst = player_sc.instantiate()
	player_inst.name = "Player"
	player_inst.position = Vector3(0.0, 0.4, 6.0)
	lobby_root.add_child(player_inst)
	player_inst.owner = lobby_root
	
	# Set owner for all created nodes cleanly
	set_owner_clean.call(lobby_root, lobby_root)
	
	# Save packed scene
	var packed_scene = PackedScene.new()
	var pack_err = packed_scene.pack(lobby_root)
	if pack_err == OK:
		var save_err = ResourceSaver.save(packed_scene, "res://scenes/lobby/lobby.tscn")
		if save_err == OK:
			print("SUCCESS: Packed clean lobby with 3 zones saved to res://scenes/lobby/lobby.tscn!")
		else:
			printerr("ERROR: Could not save lobby scene: ", save_err)
	else:
		printerr("ERROR: Could not pack lobby scene: ", pack_err)
		
	quit()
