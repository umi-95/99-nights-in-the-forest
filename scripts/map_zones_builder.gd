extends Node3D
class_name MapZonesBuilder

# ==============================================================================
# MAP ZONES BUILDER
# Generates the expanded world for levels 2 through 6 of 99 Nights in the Forest:
# • Level 2 (R=64): Dense expanded forest with choppable trees, rocks, bushes.
# • Level 3 (R=128): Ponds (West & East with docks) and Cabins / Huts.
# • Level 4 (R=256): Ancient Gothic Stone Church and Abandoned Field Clinic.
# • Level 5 (R=384): Frozen Snow Biome with frosted pines, ice spires, expedition camp.
# • Level 6 (R=512): Massive Cultist Citadel with obsidian fortress walls, towers, and Blood Altar.
# ==============================================================================

var pine_scene: PackedScene = null
var oak_scene: PackedScene = null

func _ready() -> void:
	pine_scene = load("res://scenes/nature/tree_pine.tscn")
	oak_scene = load("res://scenes/nature/tree_oak.tscn")
	var campfire = get_parent().get_node_or_null("Campfire")
	if campfire and campfire.has_signal("level_upgraded"):
		campfire.level_upgraded.connect(_build_through_level)
		_build_through_level(campfire.level)
	else:
		_build_through_level(6)

func _build_through_level(level: int) -> void:
	var names := ["Zone_Lvl2_DenseForest", "Zone_Lvl3_PondsAndHuts", "Zone_Lvl4_ChurchAndClinic", "Zone_Lvl5_SnowBiome", "Zone_Lvl6_CultistCitadel"]
	for tier in range(2, mini(level, 6) + 1):
		var title: String = names[tier - 2]
		if has_node(title):
			continue
		var zone := Node3D.new()
		zone.name = title
		add_child(zone)
		match tier:
			2: _build_level_2_forest(zone)
			3: _build_level_3_ponds_and_huts(zone)
			4: _build_level_4_church_and_clinic(zone)
			5: _build_level_5_snow_biome(zone)
			6: _build_level_6_cultist_citadel(zone)

# ==============================================================================
# HELPER: Primitive Box StaticBody
# ==============================================================================
func _create_box_body(parent: Node, pos: Vector3, size: Vector3, color: Color, rot_y: float = 0.0, mat_override: Material = null) -> StaticBody3D:
	var sb = StaticBody3D.new()
	sb.position = pos
	if rot_y != 0.0:
		sb.rotation.y = rot_y
	
	var col = CollisionShape3D.new()
	var b_shape = BoxShape3D.new()
	b_shape.size = size
	col.shape = b_shape
	sb.add_child(col)

	var mi = MeshInstance3D.new()
	var b_mesh = BoxMesh.new()
	b_mesh.size = size
	mi.mesh = b_mesh

	if mat_override:
		mi.material_override = mat_override
	else:
		var mat = StandardMaterial3D.new()
		mat.albedo_color = color
		mat.roughness = 0.8
		mi.material_override = mat

	sb.add_child(mi)
	parent.add_child(sb)
	return sb

# ==============================================================================
# HELPER: Cylinder StaticBody (e.g. Columns, Trees, Ponds)
# ==============================================================================
func _create_cylinder_body(parent: Node, pos: Vector3, radius: float, height: float, color: Color, mat_override: Material = null) -> StaticBody3D:
	var sb = StaticBody3D.new()
	sb.position = pos
	
	var col = CollisionShape3D.new()
	var c_shape = CylinderShape3D.new()
	c_shape.radius = radius
	c_shape.height = height
	col.shape = c_shape
	sb.add_child(col)

	var mi = MeshInstance3D.new()
	var c_mesh = CylinderMesh.new()
	c_mesh.top_radius = radius
	c_mesh.bottom_radius = radius
	c_mesh.height = height
	mi.mesh = c_mesh

	if mat_override:
		mi.material_override = mat_override
	else:
		var mat = StandardMaterial3D.new()
		mat.albedo_color = color
		mat.roughness = 0.85
		mi.material_override = mat

	sb.add_child(mi)
	parent.add_child(sb)
	return sb

# ==============================================================================
# LEVEL 2: DENSE EXPANDED FOREST (R: 32m .. 64m)
# ==============================================================================
func _build_level_2_forest(parent: Node) -> void:
	var rng = RandomNumberGenerator.new()
	rng.seed = 20261024
	
	# Spawn 60 trees between radius 34m and 62m (denser forest further out)
	for i in range(60):
		var angle = rng.randf_range(0, TAU)
		var dist = rng.randf_range(34.0, 62.0)
		var pos = Vector3(cos(angle) * dist, 0, sin(angle) * dist)
		
		var scene_to_use = pine_scene if (i % 2 == 0 or oak_scene == null) else oak_scene
		if scene_to_use:
			var tree = scene_to_use.instantiate()
			tree.position = pos
			tree.rotation.y = rng.randf_range(0, TAU)
			var s = rng.randf_range(0.85, 1.25)
			tree.scale = Vector3(s, s, s)
			parent.add_child(tree)

	# Boulders and stone clusters
	var rock_mat = StandardMaterial3D.new()
	rock_mat.albedo_color = Color(0.45, 0.44, 0.42, 1)
	rock_mat.roughness = 0.9
	for i in range(12):
		var angle = rng.randf_range(0, TAU)
		var dist = rng.randf_range(35.0, 60.0)
		var s = rng.randf_range(1.4, 2.8)
		_create_box_body(parent, Vector3(cos(angle) * dist, s * 0.4, sin(angle) * dist), Vector3(s, s * 0.8, s * 0.9), Color(0.45, 0.44, 0.42), rng.randf_range(0, TAU), rock_mat)

# ==============================================================================
# LEVEL 3: PONDS AND HUTS (R: 64m .. 128m)
# ==============================================================================
func _build_level_3_ponds_and_huts(parent: Node) -> void:
	var rng = RandomNumberGenerator.new()
	rng.seed = 993311

	# --- 1. WEST POND (x = -88, z = 24) ---
	var pond_west_pos = Vector3(-88, 0.05, 24)
	var water_mat = StandardMaterial3D.new()
	water_mat.albedo_color = Color(0.12, 0.55, 0.75, 0.85)
	water_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	water_mat.roughness = 0.15
	water_mat.metallic = 0.1
	_create_cylinder_body(parent, pond_west_pos, 18.0, 0.15, Color(0.15, 0.5, 0.7), water_mat)
	
	# Shoreline rocks
	var shore_mat = StandardMaterial3D.new()
	shore_mat.albedo_color = Color(0.38, 0.36, 0.34, 1)
	for i in range(14):
		var a = (float(i) / 14.0) * TAU
		var r_pos = pond_west_pos + Vector3(cos(a) * 18.2, 0.3, sin(a) * 18.2)
		_create_box_body(parent, r_pos, Vector3(2.2, 0.7, 1.8), Color(0.38, 0.36, 0.34), a, shore_mat)

	# Fishing Dock on West Pond
	var wood_mat = StandardMaterial3D.new()
	wood_mat.albedo_color = Color(0.48, 0.32, 0.18, 1)
	wood_mat.roughness = 0.75
	var dock_pos = pond_west_pos + Vector3(12.0, 0.35, 0)
	_create_box_body(parent, dock_pos, Vector3(8.0, 0.25, 2.2), Color(0.48, 0.32, 0.18), 0.0, wood_mat)
	_create_box_body(parent, dock_pos + Vector3(-3.5, 0.8, -1.0), Vector3(0.2, 1.2, 0.2), Color(0.35, 0.22, 0.12), 0.0, wood_mat)
	_create_box_body(parent, dock_pos + Vector3(-3.5, 0.8, 1.0), Vector3(0.2, 1.2, 0.2), Color(0.35, 0.22, 0.12), 0.0, wood_mat)

	# --- 2. EAST POND (x = 85, z = -65) ---
	var pond_east_pos = Vector3(85, 0.05, -65)
	_create_cylinder_body(parent, pond_east_pos, 14.0, 0.15, Color(0.12, 0.55, 0.75), water_mat)
	for i in range(10):
		var a = (float(i) / 10.0) * TAU
		var r_pos = pond_east_pos + Vector3(cos(a) * 14.2, 0.25, sin(a) * 14.2)
		_create_box_body(parent, r_pos, Vector3(1.8, 0.6, 1.5), Color(0.38, 0.36, 0.34), a, shore_mat)

	# --- 3. NORTH-WEST HUNTER'S CABIN (x = -75, z = -80) ---
	_build_cabin(parent, Vector3(-75, 0, -80), deg_to_rad(35.0), "Хижина охотника")

	# --- 4. SOUTH-EAST WOODCUTTER'S HUT (x = 82, z = 78) ---
	_build_cabin(parent, Vector3(82, 0, 78), deg_to_rad(-45.0), "Хижина лесоруба")

	# Surrounding trees around cabins and ponds (denser forest)
	for i in range(75):
		var a = rng.randf_range(0, TAU)
		var d = rng.randf_range(66.0, 122.0)
		var p = Vector3(cos(a) * d, 0, sin(a) * d)
		# Don't spawn inside ponds
		if p.distance_to(Vector3(-75, 0, -80)) < 8.0 or p.distance_to(Vector3(82, 0, 78)) < 8.0:
			continue
		if p.distance_to(pond_west_pos) < 22.0 or p.distance_to(pond_east_pos) < 18.0:
			continue
		if pine_scene:
			var tree = pine_scene.instantiate()
			tree.position = p
			tree.rotation.y = rng.randf_range(0, TAU)
			parent.add_child(tree)

func _build_cabin(parent: Node, pos: Vector3, rot_y: float, title: String) -> void:
	var cabin_root = Node3D.new()
	cabin_root.position = pos
	cabin_root.rotation.y = rot_y
	parent.add_child(cabin_root)

	var log_mat = StandardMaterial3D.new()
	log_mat.albedo_color = Color(0.42, 0.26, 0.14, 1)
	log_mat.roughness = 0.85

	var roof_mat = StandardMaterial3D.new()
	roof_mat.albedo_color = Color(0.28, 0.18, 0.11, 1)
	roof_mat.roughness = 0.8

	# Main Cabin Walls (6m x 5m x 3.2m high)
	_create_box_body(cabin_root, Vector3(0, 1.6, 0), Vector3(6.0, 3.2, 5.0), Color(0.42, 0.26, 0.14), 0.0, log_mat)

	# Overhanging Pitched Roof
	_create_box_body(cabin_root, Vector3(0, 3.6, 0), Vector3(7.2, 0.6, 6.2), Color(0.28, 0.18, 0.11), 0.0, roof_mat)
	_create_box_body(cabin_root, Vector3(0, 4.1, 0), Vector3(6.4, 0.5, 5.4), Color(0.28, 0.18, 0.11), 0.0, roof_mat)

	# Front Porch
	_create_box_body(cabin_root, Vector3(0, 0.2, 3.4), Vector3(5.6, 0.4, 2.2), Color(0.38, 0.24, 0.13), 0.0, log_mat)
	# Porch Support Posts
	_create_box_body(cabin_root, Vector3(-2.4, 1.8, 4.2), Vector3(0.25, 3.2, 0.25), Color(0.38, 0.24, 0.13), 0.0, log_mat)
	_create_box_body(cabin_root, Vector3(2.4, 1.8, 4.2), Vector3(0.25, 3.2, 0.25), Color(0.38, 0.24, 0.13), 0.0, log_mat)
	# Porch Canopy
	_create_box_body(cabin_root, Vector3(0, 3.3, 3.4), Vector3(5.8, 0.3, 2.4), Color(0.28, 0.18, 0.11), 0.0, roof_mat)

	# Cabin Signboard
	var sign_lbl = Label3D.new()
	sign_lbl.text = "🪵 " + title
	sign_lbl.position = Vector3(0, 2.8, 4.4)
	sign_lbl.font_size = 24
	sign_lbl.outline_size = 5
	sign_lbl.outline_modulate = Color(0.1, 0.1, 0.1, 1)
	cabin_root.add_child(sign_lbl)

# ==============================================================================
# LEVEL 4: CHURCH AND CLINIC (R: 128m .. 256m)
# ==============================================================================
func _build_level_4_church_and_clinic(parent: Node) -> void:
	var rng = RandomNumberGenerator.new()
	rng.seed = 448822

	# --- 1. ANCIENT GOTHIC STONE CHURCH (x = 165, z = -135) ---
	var church_pos = Vector3(165, 0, -135)
	_build_church(parent, church_pos)

	# --- 2. ABANDONED FIELD CLINIC / HOSPITAL (x = -175, z = 140) ---
	var clinic_pos = Vector3(-175, 0, 140)
	_build_clinic(parent, clinic_pos)

	# Trees along the Level 4 zone (dense deep woods)
	for i in range(100):
		var a = rng.randf_range(0, TAU)
		var d = rng.randf_range(132.0, 248.0)
		var p = Vector3(cos(a) * d, 0, sin(a) * d)
		if p.distance_to(church_pos) < 30.0 or p.distance_to(clinic_pos) < 30.0:
			continue
		if pine_scene:
			var tree = pine_scene.instantiate()
			tree.position = p
			tree.rotation.y = rng.randf_range(0, TAU)
			var s = rng.randf_range(1.0, 1.4)
			tree.scale = Vector3(s, s, s)
			parent.add_child(tree)

func _build_church(parent: Node, pos: Vector3) -> void:
	var c_root = Node3D.new()
	c_root.position = pos
	c_root.rotation.y = deg_to_rad(-25.0)
	parent.add_child(c_root)

	var stone_mat = StandardMaterial3D.new()
	stone_mat.albedo_color = Color(0.52, 0.51, 0.49, 1)
	stone_mat.roughness = 0.9

	var slate_mat = StandardMaterial3D.new()
	slate_mat.albedo_color = Color(0.22, 0.22, 0.26, 1)
	slate_mat.roughness = 0.75

	# Main Church Nave (16m long, 10m wide, 8m high)
	_create_box_body(c_root, Vector3(0, 4.0, 0), Vector3(10.0, 8.0, 16.0), Color(0.52, 0.51, 0.49), 0.0, stone_mat)
	# Pitched Slate Roof
	_create_box_body(c_root, Vector3(0, 9.0, 0), Vector3(11.2, 2.2, 17.0), Color(0.22, 0.22, 0.26), 0.0, slate_mat)

	# Bell Tower (Front entrance, 6m x 6m, 22m high!)
	_create_box_body(c_root, Vector3(0, 10.0, 10.0), Vector3(6.0, 20.0, 6.0), Color(0.48, 0.47, 0.45), 0.0, stone_mat)
	# Tower Spire Roof
	_create_box_body(c_root, Vector3(0, 21.5, 10.0), Vector3(4.5, 3.5, 4.5), Color(0.2, 0.2, 0.24), 0.0, slate_mat)

	# Holy Cross at Tower Peak
	var gold_mat = StandardMaterial3D.new()
	gold_mat.albedo_color = Color(0.95, 0.82, 0.25, 1)
	gold_mat.metallic = 0.7
	gold_mat.roughness = 0.3
	_create_box_body(c_root, Vector3(0, 24.5, 10.0), Vector3(0.3, 2.8, 0.3), Color(0.95, 0.82, 0.25), 0.0, gold_mat)
	_create_box_body(c_root, Vector3(0, 24.8, 10.0), Vector3(1.6, 0.3, 0.3), Color(0.95, 0.82, 0.25), 0.0, gold_mat)

	# Front Steps & Arched Entrance
	_create_box_body(c_root, Vector3(0, 0.3, 14.0), Vector3(5.0, 0.6, 2.5), Color(0.4, 0.4, 0.4), 0.0, stone_mat)
	
	# Church Label
	var lbl = Label3D.new()
	lbl.text = "⛪ ДРЕВНЯЯ ЦЕРКОВЬ"
	lbl.position = Vector3(0, 7.5, 13.5)
	lbl.font_size = 28
	lbl.outline_size = 6
	lbl.outline_modulate = Color(0.1, 0.1, 0.1, 1)
	c_root.add_child(lbl)

	# Graveyard (8 Gravestones)
	var grave_mat = StandardMaterial3D.new()
	grave_mat.albedo_color = Color(0.35, 0.36, 0.38, 1)
	for i in range(8):
		var gx = -12.0 - (i % 3) * 3.5
		var gz = -4.0 + (i / 3) * 4.5
		_create_box_body(c_root, Vector3(gx, 0.7, gz), Vector3(0.7, 1.4, 0.35), Color(0.35, 0.36, 0.38), 0.0, grave_mat)

func _build_clinic(parent: Node, pos: Vector3) -> void:
	var c_root = Node3D.new()
	c_root.position = pos
	c_root.rotation.y = deg_to_rad(40.0)
	parent.add_child(c_root)

	var clinic_wall_mat = StandardMaterial3D.new()
	clinic_wall_mat.albedo_color = Color(0.92, 0.90, 0.85, 1)
	clinic_wall_mat.roughness = 0.7

	var roof_mat = StandardMaterial3D.new()
	roof_mat.albedo_color = Color(0.35, 0.42, 0.38, 1) # Military field hospital green
	roof_mat.roughness = 0.8

	# Clinic Main Building (14m x 10m x 4.2m)
	_create_box_body(c_root, Vector3(0, 2.1, 0), Vector3(14.0, 4.2, 10.0), Color(0.92, 0.90, 0.85), 0.0, clinic_wall_mat)
	# Roof
	_create_box_body(c_root, Vector3(0, 4.5, 0), Vector3(15.2, 0.7, 11.2), Color(0.35, 0.42, 0.38), 0.0, roof_mat)

	# Red Cross Symbol on facade
	var red_mat = StandardMaterial3D.new()
	red_mat.albedo_color = Color(0.95, 0.12, 0.12, 1)
	red_mat.roughness = 0.3
	_create_box_body(c_root, Vector3(0, 3.2, 5.05), Vector3(0.5, 1.8, 0.1), Color(0.95, 0.12, 0.12), 0.0, red_mat)
	_create_box_body(c_root, Vector3(0, 3.2, 5.05), Vector3(1.8, 0.5, 0.1), Color(0.95, 0.12, 0.12), 0.0, red_mat)

	# Red Cross on Roof (visible from high angles)
	_create_box_body(c_root, Vector3(0, 4.9, 0), Vector3(1.2, 0.1, 4.2), Color(0.95, 0.12, 0.12), 0.0, red_mat)
	_create_box_body(c_root, Vector3(0, 4.9, 0), Vector3(4.2, 0.1, 1.2), Color(0.95, 0.12, 0.12), 0.0, red_mat)

	# Clinic Label
	var lbl = Label3D.new()
	lbl.text = "🏥 ПОЛЕВАЯ КЛИНИКА"
	lbl.position = Vector3(0, 4.8, 5.5)
	lbl.font_size = 28
	lbl.outline_size = 6
	lbl.outline_modulate = Color(0.1, 0.1, 0.1, 1)
	c_root.add_child(lbl)

	# Outdoor Triage Tents & Stretchers
	var tent_mat = StandardMaterial3D.new()
	tent_mat.albedo_color = Color(0.78, 0.75, 0.68, 1)
	_create_box_body(c_root, Vector3(10.0, 1.6, 2.0), Vector3(5.0, 3.2, 6.0), Color(0.78, 0.75, 0.68), 0.0, tent_mat)

# ==============================================================================
# LEVEL 5: SNOW BIOME (R: 256m .. 384m, Northern Sector)
# ==============================================================================
func _build_level_5_snow_biome(parent: Node) -> void:
	var rng = RandomNumberGenerator.new()
	rng.seed = 551177

	var snow_root = Node3D.new()
	snow_root.name = "SnowSector"
	parent.add_child(snow_root)

	var snow_mat = StandardMaterial3D.new()
	snow_mat.albedo_color = Color(0.94, 0.97, 1.0, 1)
	snow_mat.roughness = 0.75

	var ice_mat = StandardMaterial3D.new()
	ice_mat.albedo_color = Color(0.45, 0.85, 0.95, 0.88)
	ice_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ice_mat.metallic = 0.2
	ice_mat.roughness = 0.15

	# Huge Snow Ground Layer covering northern arc (z from -240 to -380)
	var snow_center = Vector3(0, 0.08, -315)
	_create_cylinder_body(snow_root, snow_center, 90.0, 0.25, Color(0.94, 0.97, 1.0), snow_mat)
	_create_cylinder_body(snow_root, Vector3(-80, 0.08, -290), 65.0, 0.22, Color(0.94, 0.97, 1.0), snow_mat)
	_create_cylinder_body(snow_root, Vector3(80, 0.08, -290), 65.0, 0.22, Color(0.94, 0.97, 1.0), snow_mat)

	# Snow Biome Label Banner
	var lbl = Label3D.new()
	lbl.text = "❄️ СНЕЖНЫЙ БИОМ • ЛЕДЯНАЯ ПУСТОШЬ"
	lbl.position = snow_center + Vector3(0, 6.0, 60.0)
	lbl.font_size = 32
	lbl.outline_size = 6
	lbl.outline_modulate = Color(0.05, 0.15, 0.3, 1)
	snow_root.add_child(lbl)

	# Glacial Ice Spires
	for i in range(16):
		var ix = rng.randf_range(-90, 90)
		var iz = rng.randf_range(-370, -255)
		var h = rng.randf_range(6.0, 14.0)
		var r = rng.randf_range(1.5, 3.2)
		_create_cylinder_body(snow_root, Vector3(ix, h * 0.5, iz), r, h, Color(0.45, 0.85, 0.95), ice_mat)

	# Frosted Pine Trees with Snow Caps (dense tundra woods)
	for i in range(65):
		var tx = rng.randf_range(-110, 110)
		var tz = rng.randf_range(-380, -250)
		if pine_scene:
			var tree = pine_scene.instantiate()
			tree.position = Vector3(tx, 0, tz)
			tree.rotation.y = rng.randf_range(0, TAU)
			var s = rng.randf_range(1.1, 1.5)
			tree.scale = Vector3(s, s, s)
			snow_root.add_child(tree)
			
			# Add snow cap mesh on top of the tree foliage
			var snow_cap = MeshInstance3D.new()
			var sc_mesh = CylinderMesh.new()
			sc_mesh.top_radius = 0.4
			sc_mesh.bottom_radius = 2.4
			sc_mesh.height = 1.2
			snow_cap.mesh = sc_mesh
			snow_cap.material_override = snow_mat
			snow_cap.position = Vector3(0, 7.5, 0)
			tree.add_child(snow_cap)

# ==============================================================================
# LEVEL 6: CULTIST CITADEL (R: 384m .. 512m, Southern Sector)
# ==============================================================================
func _build_level_6_cultist_citadel(parent: Node) -> void:
	var citadel_root = Node3D.new()
	citadel_root.name = "CultistCitadel"
	citadel_root.position = Vector3(0, 0, 430) # Inside radius 512
	parent.add_child(citadel_root)

	var obsidian_mat = StandardMaterial3D.new()
	obsidian_mat.albedo_color = Color(0.12, 0.11, 0.13, 1) # Deep dark basalt
	obsidian_mat.roughness = 0.6
	obsidian_mat.metallic = 0.3

	var blood_mat = StandardMaterial3D.new()
	blood_mat.albedo_color = Color(0.65, 0.08, 0.08, 1) # Ritual Crimson
	blood_mat.emission_enabled = true
	blood_mat.emission = Color(0.7, 0.05, 0.05, 1)
	blood_mat.emission_energy_multiplier = 1.2

	var purple_flame_mat = StandardMaterial3D.new()
	purple_flame_mat.albedo_color = Color(0.8, 0.15, 0.9, 1)
	purple_flame_mat.emission_enabled = true
	purple_flame_mat.emission = Color(0.85, 0.1, 0.95, 1)
	purple_flame_mat.emission_energy_multiplier = 3.0

	# Citadel Outer Fortress Walls (80m wide, 12m high, 4m thick)
	_create_box_body(citadel_root, Vector3(-30, 6.0, 0), Vector3(45.0, 12.0, 4.0), Color(0.12, 0.11, 0.13), 0.0, obsidian_mat)
	_create_box_body(citadel_root, Vector3(30, 6.0, 0), Vector3(45.0, 12.0, 4.0), Color(0.12, 0.11, 0.13), 0.0, obsidian_mat)

	# Flanking Twin Gatehouse Towers (Height 20m, 8x8m base)
	_create_box_body(citadel_root, Vector3(-9.0, 10.0, 0), Vector3(8.0, 20.0, 8.0), Color(0.15, 0.14, 0.17), 0.0, obsidian_mat)
	_create_box_body(citadel_root, Vector3(9.0, 10.0, 0), Vector3(8.0, 20.0, 8.0), Color(0.15, 0.14, 0.17), 0.0, obsidian_mat)
	# Tower battlements
	_create_box_body(citadel_root, Vector3(-9.0, 20.5, 0), Vector3(9.2, 1.2, 9.2), Color(0.2, 0.18, 0.22), 0.0, obsidian_mat)
	_create_box_body(citadel_root, Vector3(9.0, 20.5, 0), Vector3(9.2, 1.2, 9.2), Color(0.2, 0.18, 0.22), 0.0, obsidian_mat)

	# Grand Gateway Arch Header
	_create_box_body(citadel_root, Vector3(0, 13.0, 0), Vector3(10.0, 4.0, 4.0), Color(0.14, 0.13, 0.15), 0.0, obsidian_mat)

	# Central Ritual Dais / Blood Altar (x = 0, z = 35)
	var altar_center = Vector3(0, 0, 35)
	# 3-Tier Steps
	_create_cylinder_body(citadel_root, altar_center + Vector3(0, 0.4, 0), 14.0, 0.8, Color(0.18, 0.17, 0.2), obsidian_mat)
	_create_cylinder_body(citadel_root, altar_center + Vector3(0, 1.0, 0), 10.0, 0.6, Color(0.14, 0.13, 0.15), obsidian_mat)
	_create_cylinder_body(citadel_root, altar_center + Vector3(0, 1.5, 0), 6.0, 0.5, Color(0.1, 0.1, 0.12), obsidian_mat)

	# Blood Sacrificial Stone Block
	_create_box_body(citadel_root, altar_center + Vector3(0, 2.3, 0), Vector3(3.6, 1.2, 2.4), Color(0.65, 0.08, 0.08), 0.0, blood_mat)

	# Ring of 8 Massive Eldritch Menhirs / Monoliths (Height 14m)
	for i in range(8):
		var a = (float(i) / 8.0) * TAU
		var mx = cos(a) * 18.0
		var mz = 35.0 + sin(a) * 18.0
		_create_box_body(citadel_root, Vector3(mx, 7.0, mz), Vector3(2.4, 14.0, 2.4), Color(0.16, 0.15, 0.18), a, obsidian_mat)

	# 4 Ritual Braziers with Violet Magical Fire
	for i in range(4):
		var a = (float(i) / 4.0) * TAU + (PI / 4.0)
		var bx = cos(a) * 8.5
		var bz = 35.0 + sin(a) * 8.5
		_create_cylinder_body(citadel_root, Vector3(bx, 1.2, bz), 1.0, 2.4, Color(0.2, 0.2, 0.22), obsidian_mat)
		# Magical Purple Flame Orb
		var flame = MeshInstance3D.new()
		var s_mesh = SphereMesh.new()
		s_mesh.radius = 0.6
		s_mesh.height = 1.0
		flame.mesh = s_mesh
		flame.material_override = purple_flame_mat
		flame.position = Vector3(bx, 2.8, bz)
		citadel_root.add_child(flame)
		# Light
		var b_light = OmniLight3D.new()
		b_light.position = Vector3(bx, 3.2, bz)
		b_light.light_color = Color(0.85, 0.2, 0.95)
		b_light.light_energy = 4.0
		b_light.omni_range = 14.0
		citadel_root.add_child(b_light)

	# Citadel Title
	var lbl = Label3D.new()
	lbl.text = "🏰 ЦИТАДЕЛЬ КУЛЬТИСТОВ [ФИНАЛЬНАЯ ЛОКАЦИЯ]"
	lbl.position = Vector3(0, 16.5, 2.0)
	lbl.font_size = 32
	lbl.outline_size = 7
	lbl.outline_modulate = Color(0.5, 0.05, 0.05, 1)
	citadel_root.add_child(lbl)
