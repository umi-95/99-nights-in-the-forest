@tool
extends SceneTree

func _init():
	print("--- Creating Roblox Bacon Hair Character (No Backpack, Tools in Hand) ---")
	
	var character = Node3D.new()
	character.name = "BaconCharacter"
	
	# Materials
	var skin_mat = StandardMaterial3D.new()
	skin_mat.resource_name = "RobloxSkinYellow"
	skin_mat.albedo_color = Color(0.98, 0.82, 0.22)
	skin_mat.roughness = 0.5
	
	var shirt_mat = StandardMaterial3D.new()
	shirt_mat.resource_name = "BaconBlueJacket"
	shirt_mat.albedo_color = Color(0.12, 0.35, 0.75) # Classic Roblox Blue
	shirt_mat.roughness = 0.6
	
	var pants_mat = StandardMaterial3D.new()
	pants_mat.resource_name = "BaconJeans"
	pants_mat.albedo_color = Color(0.18, 0.20, 0.26) # Dark denim jeans
	pants_mat.roughness = 0.7
	
	var hair_mat = StandardMaterial3D.new()
	hair_mat.resource_name = "PalHairBacon"
	hair_mat.albedo_color = Color(0.35, 0.18, 0.10) # Classic Bacon Hair Brown
	hair_mat.roughness = 0.65
	
	var hair_mat_light = StandardMaterial3D.new()
	hair_mat_light.resource_name = "PalHairHighlight"
	hair_mat_light.albedo_color = Color(0.44, 0.24, 0.14)
	hair_mat_light.roughness = 0.65
	
	var face_mat = StandardMaterial3D.new()
	face_mat.resource_name = "RobloxFace"
	face_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	face_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var face_tex = load("res://textures/roblox_face.png")
	if face_tex:
		face_mat.albedo_texture = face_tex
	face_mat.roughness = 0.5
	
	# Root container for animation
	var root_node = Node3D.new()
	root_node.name = "ModelRoot"
	character.add_child(root_node)
	
	# 1. Torso (NO BACKPACK AT ALL - Clean Roblox Torso!)
	var torso_mesh = MeshInstance3D.new()
	torso_mesh.name = "Torso"
	var t_box = BoxMesh.new()
	t_box.size = Vector3(0.8, 0.8, 0.4)
	torso_mesh.mesh = t_box
	torso_mesh.material_override = shirt_mat
	torso_mesh.position = Vector3(0, 1.05, 0)
	root_node.add_child(torso_mesh)
	
	# White T-shirt collar insert on torso
	var collar_mesh = MeshInstance3D.new()
	collar_mesh.name = "Collar"
	var col_box = BoxMesh.new()
	col_box.size = Vector3(0.32, 0.35, 0.02)
	collar_mesh.mesh = col_box
	var white_mat = StandardMaterial3D.new()
	white_mat.albedo_color = Color(0.92, 0.92, 0.92)
	collar_mesh.material_override = white_mat
	collar_mesh.position = Vector3(0, 0.22, -0.201)
	torso_mesh.add_child(collar_mesh)
	
	# 2. Head
	var head_node = Node3D.new()
	head_node.name = "Head"
	head_node.position = Vector3(0, 1.70, 0)
	root_node.add_child(head_node)
	
	var head_mesh = MeshInstance3D.new()
	head_mesh.name = "HeadMesh"
	var h_box = BoxMesh.new()
	h_box.size = Vector3(0.5, 0.5, 0.5)
	head_mesh.mesh = h_box
	head_mesh.material_override = skin_mat
	head_node.add_child(head_mesh)
	
	# Roblox Face Quad (Front face)
	var face_mesh = MeshInstance3D.new()
	face_mesh.name = "Face"
	var f_quad = QuadMesh.new()
	f_quad.size = Vector2(0.44, 0.44)
	face_mesh.mesh = f_quad
	face_mesh.material_override = face_mat
	face_mesh.position = Vector3(0, 0.02, -0.251)
	face_mesh.rotation_degrees = Vector3(0, 180, 0)
	head_node.add_child(face_mesh)
	
	# 3. Bacon Hair
	var hair_root = Node3D.new()
	hair_root.name = "BaconHair"
	head_node.add_child(hair_root)
	
	# Hair Cap
	var cap = MeshInstance3D.new()
	cap.name = "HairCap"
	var cap_box = BoxMesh.new()
	cap_box.size = Vector3(0.54, 0.16, 0.54)
	cap.mesh = cap_box
	cap.material_override = hair_mat
	cap.position = Vector3(0, 0.23, 0)
	hair_root.add_child(cap)
	
	# Front fringe
	var fringe = MeshInstance3D.new()
	fringe.name = "Fringe"
	var fr_box = BoxMesh.new()
	fr_box.size = Vector3(0.50, 0.14, 0.22)
	fringe.mesh = fr_box
	fringe.material_override = hair_mat_light
	fringe.position = Vector3(0, 0.22, -0.20)
	fringe.rotation_degrees = Vector3(12.0, 5.0, 3.0)
	hair_root.add_child(fringe)
	
	# Left Strand
	var strand_l = MeshInstance3D.new()
	strand_l.name = "BaconStrandLeft"
	var sl_box = BoxMesh.new()
	sl_box.size = Vector3(0.14, 0.38, 0.35)
	strand_l.mesh = sl_box
	strand_l.material_override = hair_mat
	strand_l.position = Vector3(-0.25, 0.08, -0.04)
	strand_l.rotation_degrees = Vector3(-8.0, 5.0, -8.0)
	hair_root.add_child(strand_l)
	
	# Right Strand
	var strand_r = MeshInstance3D.new()
	strand_r.name = "BaconStrandRight"
	var sr_box = BoxMesh.new()
	sr_box.size = Vector3(0.14, 0.32, 0.34)
	strand_r.mesh = sr_box
	strand_r.material_override = hair_mat
	strand_r.position = Vector3(0.25, 0.10, -0.02)
	strand_r.rotation_degrees = Vector3(-6.0, -6.0, 8.0)
	hair_root.add_child(strand_r)
	
	# Back Hair
	var hair_back = MeshInstance3D.new()
	hair_back.name = "HairBack"
	var hb_box = BoxMesh.new()
	hb_box.size = Vector3(0.52, 0.26, 0.15)
	hair_back.mesh = hb_box
	hair_back.material_override = hair_mat
	hair_back.position = Vector3(0, 0.10, 0.24)
	hair_back.rotation_degrees = Vector3(-8.0, 0, 0)
	hair_root.add_child(hair_back)
	
	# 4. Left Arm
	var left_arm_pivot = Node3D.new()
	left_arm_pivot.name = "LeftArmPivot"
	left_arm_pivot.position = Vector3(-0.58, 1.40, 0)
	root_node.add_child(left_arm_pivot)
	
	var left_arm = MeshInstance3D.new()
	left_arm.name = "LeftArm"
	var la_box = BoxMesh.new()
	la_box.size = Vector3(0.34, 0.75, 0.34)
	left_arm.mesh = la_box
	left_arm.material_override = shirt_mat
	left_arm.position = Vector3(0, -0.375, 0)
	left_arm_pivot.add_child(left_arm)
	
	var left_hand = MeshInstance3D.new()
	left_hand.name = "LeftHand"
	var lh_box = BoxMesh.new()
	lh_box.size = Vector3(0.33, 0.22, 0.33)
	left_hand.mesh = lh_box
	left_hand.material_override = skin_mat
	left_hand.position = Vector3(0, -0.28, 0)
	left_arm.add_child(left_hand)
	
	# 5. Right Arm
	var right_arm_pivot = Node3D.new()
	right_arm_pivot.name = "RightArmPivot"
	right_arm_pivot.position = Vector3(0.58, 1.40, 0)
	root_node.add_child(right_arm_pivot)
	
	var right_arm = MeshInstance3D.new()
	right_arm.name = "RightArm"
	var ra_box = BoxMesh.new()
	ra_box.size = Vector3(0.34, 0.75, 0.34)
	right_arm.mesh = ra_box
	right_arm.material_override = shirt_mat
	right_arm.position = Vector3(0, -0.375, 0)
	right_arm_pivot.add_child(right_arm)
	
	var right_hand = MeshInstance3D.new()
	right_hand.name = "RightHand"
	var rh_box = BoxMesh.new()
	rh_box.size = Vector3(0.33, 0.22, 0.33)
	right_hand.mesh = rh_box
	right_hand.material_override = skin_mat
	right_hand.position = Vector3(0, -0.28, 0)
	right_arm.add_child(right_hand)
	
	# --- ATTACH TOOLS ROOT IN RIGHT HAND ---
	var hand_tools = Node3D.new()
	hand_tools.name = "HandTools"
	right_hand.add_child(hand_tools)

	# A. «Старый топор»
	var AxeScript = load("res://scripts/item_visual_axe.gd")
	var axe_node = AxeScript.new()
	axe_node._build_axe_mesh()
	axe_node.name = "EquippedAxe"
	axe_node.position = Vector3(0.04, -0.06, 0.14)
	axe_node.rotation_degrees = Vector3(90.0, 180.0, 0.0)
	axe_node.visible = false
	hand_tools.add_child(axe_node)

	# B. «Старый мешок»
	var BagScript = load("res://scripts/item_visual_bag.gd")
	var bag_node = BagScript.new()
	bag_node._build_bag_mesh()
	bag_node.name = "HeldBag"
	bag_node.position = Vector3(0.0, -0.05, 0.22)
	bag_node.rotation_degrees = Vector3(-90.0, 0, 0)
	bag_node.visible = false
	hand_tools.add_child(bag_node)

	# C. «Саженец» (в руке)
	var SaplingScript = load("res://scripts/sapling_item.gd")
	var sapling_node = SaplingScript.new()
	sapling_node.name = "HeldSapling"
	sapling_node.position = Vector3(0.0, -0.05, 0.18)
	sapling_node.rotation_degrees = Vector3(-90.0, 0, 0)
	sapling_node.scale = Vector3(0.65, 0.65, 0.65)
	sapling_node.visible = false
	hand_tools.add_child(sapling_node)

	# 6. Left Leg
	var left_leg_pivot = Node3D.new()
	left_leg_pivot.name = "LeftLegPivot"
	left_leg_pivot.position = Vector3(-0.20, 0.65, 0)
	root_node.add_child(left_leg_pivot)
	
	var left_leg = MeshInstance3D.new()
	left_leg.name = "LeftLeg"
	var ll_box = BoxMesh.new()
	ll_box.size = Vector3(0.36, 0.75, 0.36)
	left_leg.mesh = ll_box
	left_leg.material_override = pants_mat
	left_leg.position = Vector3(0, -0.375, 0)
	left_leg_pivot.add_child(left_leg)
	
	# 7. Right Leg
	var right_leg_pivot = Node3D.new()
	right_leg_pivot.name = "RightLegPivot"
	right_leg_pivot.position = Vector3(0.20, 0.65, 0)
	root_node.add_child(right_leg_pivot)
	
	var right_leg = MeshInstance3D.new()
	right_leg.name = "RightLeg"
	var rl_box = BoxMesh.new()
	rl_box.size = Vector3(0.36, 0.75, 0.36)
	right_leg.mesh = rl_box
	right_leg.material_override = pants_mat
	right_leg.position = Vector3(0, -0.375, 0)
	right_leg_pivot.add_child(right_leg)
	
	# Save scene
	set_owner_recursive(character, character)
	var packed = PackedScene.new()
	var res = packed.pack(character)
	if res == OK:
		var err = ResourceSaver.save(packed, "res://scenes/player/bacon_character.tscn")
		print("bacon_character.tscn saved! err=", err)
	else:
		print("Failed to pack bacon character!")
	quit()

func set_owner_recursive(node: Node, target_owner: Node) -> void:
	if node != target_owner:
		node.owner = target_owner
	for child in node.get_children():
		set_owner_recursive(child, target_owner)
