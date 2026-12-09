@tool
extends SceneTree

func _init() -> void:
	var pack = load("res://99_nights_in_the_forest_pack.glb")
	var inst = pack.instantiate()
	for mi in inst.find_children("", "MeshInstance3D", true, false):
		var mat = mi.mesh.surface_get_material(0) if mi.mesh else null
		var tex_name = "none"
		if mat is BaseMaterial3D and mat.albedo_texture:
			tex_name = mat.albedo_texture.resource_path
		print(mi.name, " -> mesh:", mi.mesh.resource_name, " mat:", mat.resource_name if mat else "none", " tex:", tex_name)
	quit()
