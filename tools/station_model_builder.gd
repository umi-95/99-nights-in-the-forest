extends SceneTree

var body := StaticBody3D.new()

func finish(asset: String, controller: Script) -> void:
	body.set_script(controller)
	var packed := PackedScene.new()
	var result := packed.pack(body)
	if result == OK:
		result = ResourceSaver.save(packed, "res://scenes/props/%s.tscn" % asset)
	body.free()
	quit(result)

func attach(parent: Node, node: Node, title: String) -> void:
	node.name = title
	parent.add_child(node, true)
	node.owner = body

func surface(tint: Color, metal := 0.0, texture_path := "") -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.metallic = metal
	mat.roughness = 0.78
	if texture_path != "":
		mat.albedo_texture = load(texture_path)
	return mat

func part(parent: Node, title: String, mesh: Mesh, mat: Material, pos: Vector3) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	item.mesh = mesh
	item.material_override = mat
	item.position = pos
	attach(parent, item, title)
	return item

func block(parent: Node, title: String, pos: Vector3, size: Vector3, mat: Material) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return part(parent, title, mesh, mat, pos)

func round_part(parent: Node, title: String, pos: Vector3, radius: float, length: float, mat: Material, sides := 16) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = length
	mesh.radial_segments = sides
	mesh.rings = 0
	return part(parent, title, mesh, mat, pos)

func solid_box(pos: Vector3, size: Vector3) -> void:
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	col.shape = shape
	col.position = pos
	attach(body, col, "Collision")
