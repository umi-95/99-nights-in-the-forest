@tool
extends SceneTree

func _init():
	print("--- Testing Player Materials & Tools ---")
	var map_scene = load("res://scenes/forest_map.tscn")
	if not map_scene:
		print("FAIL: could not load forest_map.tscn")
		quit()
		return
	var map = map_scene.instantiate()
	root.add_child(map)
	var player = map.find_child("Player", true, false)
	print("Player found: ", player != null)
	if player:
		var visual_axe = player.find_child("EquippedAxe", true, false)
		var visual_bag = player.find_child("HeldBag", true, false)
		print("EquippedAxe: ", visual_axe)
		if visual_axe:
			_inspect_materials(visual_axe)
		print("HeldBag: ", visual_bag)
		if visual_bag:
			_inspect_materials(visual_bag)
		
		var fp_axe = player.find_child("FP_Axe", true, false)
		var fp_bag = player.find_child("FP_Bag", true, false)
		print("FP_Axe: ", fp_axe)
		if fp_axe:
			_inspect_materials(fp_axe)
		print("FP_Bag: ", fp_bag)
		if fp_bag:
			_inspect_materials(fp_bag)
			
	quit()

func _inspect_materials(node: Node):
	for mi in node.find_children("", "MeshInstance3D", true, false):
		var mat = mi.material_override
		if not mat and mi.mesh:
			mat = mi.mesh.surface_get_material(0)
		var tex = "NONE"
		var col = "NONE"
		if mat is BaseMaterial3D:
			col = str(mat.albedo_color)
			if mat.albedo_texture:
				tex = mat.albedo_texture.resource_path
		print("  -> ", mi.name, " mesh:", mi.mesh.get_class() if mi.mesh else "null", " col:", col, " tex:", tex)
