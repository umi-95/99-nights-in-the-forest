@tool
extends SceneTree

func _init():
	print("--- Creating Clean Player Scene with 3D Tools, FP Viewmodel & Complete HUD ---")
	
	var player = CharacterBody3D.new()
	player.name = "Player"
	var p_script = load("res://scripts/player.gd")
	player.set_script(p_script)
	
	# Collision capsule for player
	var col = CollisionShape3D.new()
	col.name = "CollisionShape3D"
	var cap = CapsuleShape3D.new()
	cap.radius = 0.45
	cap.height = 1.85
	col.shape = cap
	col.position = Vector3(0, 0.92, 0)
	player.add_child(col)
	col.owner = player
	
	# Instantiate Roblox Bacon Character model
	var bacon_scene = load("res://scenes/player/bacon_character.tscn")
	if bacon_scene:
		var bacon_inst: Node3D = bacon_scene.instantiate()
		player.add_child(bacon_inst)
		bacon_inst.owner = player
	else:
		print("Warning: Could not load bacon_character.tscn")
		
	# Camera Orbit Pivot & SpringArm3D (Roblox camera boom)
	var cam_pivot = Node3D.new()
	cam_pivot.name = "CamPivot"
	cam_pivot.position = Vector3(0, 1.5, 0)
	player.add_child(cam_pivot)
	cam_pivot.owner = player
	
	var spring_arm = SpringArm3D.new()
	spring_arm.name = "SpringArm3D"
	spring_arm.spring_length = 4.5
	spring_arm.margin = 0.25
	spring_arm.rotation_degrees = Vector3(-10.0, 0, 0)
	cam_pivot.add_child(spring_arm)
	spring_arm.owner = player
	
	var cam = Camera3D.new()
	cam.name = "Camera3D"
	cam.current = true
	cam.fov = 75.0
	spring_arm.add_child(cam)
	cam.owner = player
	
	# --- FIRST PERSON VIEWMODEL FOR TOOLS (Visible when zoomed in to First Person) ---
	var fp_viewmodel = Node3D.new()
	fp_viewmodel.name = "FP_ViewModel"
	fp_viewmodel.visible = false
	cam.add_child(fp_viewmodel)
	fp_viewmodel.owner = player

	# FP Axe
	var fp_axe_cls = load("res://scripts/item_visual_axe.gd")
	if fp_axe_cls:
		var fp_axe = fp_axe_cls.new()
		fp_axe._build_axe_mesh()
		fp_axe.name = "FP_Axe"
		fp_axe.position = Vector3(0.28, -0.22, -0.45)
		fp_axe.rotation_degrees = Vector3(-15.0, 75.0, -25.0)
		fp_axe.scale = Vector3(0.85, 0.85, 0.85)
		fp_viewmodel.add_child(fp_axe)
		set_owner_recursive(fp_axe, player)

	# FP Bag
	var fp_bag_cls = load("res://scripts/item_visual_bag.gd")
	if fp_bag_cls:
		var fp_bag = fp_bag_cls.new()
		fp_bag._build_bag_mesh()
		fp_bag.name = "FP_Bag"
		fp_bag.position = Vector3(0.25, -0.25, -0.42)
		fp_bag.rotation_degrees = Vector3(10.0, -15.0, 15.0)
		fp_bag.scale = Vector3(0.75, 0.75, 0.75)
		fp_bag.visible = false
		fp_viewmodel.add_child(fp_bag)
		set_owner_recursive(fp_bag, player)

	# Instantiate Clean HUD
	var hud_scene = load("res://scenes/ui/hud.tscn")
	if hud_scene:
		var hud_inst = hud_scene.instantiate()
		player.add_child(hud_inst)
		hud_inst.owner = player
		
	var pscene = PackedScene.new()
	var pack_res = pscene.pack(player)
	if pack_res == OK:
		ResourceSaver.save(pscene, "res://scenes/player/player.tscn")
		print("Clean player.tscn saved successfully with 3D tools and HUD!")
	else:
		print("Failed to pack player scene")
		
	quit()

func set_owner_recursive(node: Node, new_owner: Node):
	if node != new_owner:
		node.owner = new_owner
	for child in node.get_children():
		set_owner_recursive(child, new_owner)
