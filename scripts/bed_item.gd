extends StaticBody3D
class_name BedItem

# ==============================================================================
# BED ITEM («Четыре уникальные кровати»)
# Types & Upgrade formula:
# • old_bed: Старая кровать (Верстак 1, 20 древесины)
# • normal_bed: Обычная кровать (Верстак 2, 5 лома)
# • good_bed: Хорошая кровать (Верстак 3, 10 древесины, 10 лома)
# • giant_bed: Гигантская кровать (Верстак 4, 20 древесины, 30 лома, 1 камень культистов)
#
# Dawn Formula:
# Каждая впервые установленная кровать даёт +1 к номеру дня за пережитую ночь:
# bonus = 1 + unique_beds + rescued_kids.
# ==============================================================================

@export var bed_type: String = "old_bed" # "old_bed", "normal_bed", "good_bed", "giant_bed"
var bed_name: String = "Старая кровать"

func _ready() -> void:
	add_to_group("placed_beds")
	_calibrate()
	_build_visuals()

func _calibrate() -> void:
	match bed_type:
		"normal_bed":
			bed_name = "Обычная кровать"
		"good_bed":
			bed_name = "Хорошая кровать"
		"giant_bed":
			bed_name = "Гигантская кровать"
		_:
			bed_type = "old_bed"
			bed_name = "Старая кровать"

	set_meta("bed_type", bed_type)
	set_meta("item_name", bed_name)

func _build_visuals() -> void:
	if find_child("BedModel", false, false):
		return

	var root = Node3D.new()
	root.name = "BedModel"
	add_child(root)

	var frame_mat = StandardMaterial3D.new()
	var mattress_mat = StandardMaterial3D.new()

	match bed_type:
		"normal_bed":
			frame_mat.albedo_color = Color(0.55, 0.40, 0.25)
			mattress_mat.albedo_color = Color(0.35, 0.55, 0.75)
		"good_bed":
			frame_mat.albedo_color = Color(0.25, 0.18, 0.12)
			mattress_mat.albedo_color = Color(0.75, 0.25, 0.35)
		"giant_bed":
			frame_mat.albedo_color = Color(0.85, 0.70, 0.20) # Gilded frame
			mattress_mat.albedo_color = Color(0.55, 0.15, 0.65) # Royal purple
		_: # old_bed
			frame_mat.albedo_color = Color(0.40, 0.28, 0.16)
			mattress_mat.albedo_color = Color(0.80, 0.78, 0.72)

	# Bed frame
	var frame = MeshInstance3D.new()
	var f_box = BoxMesh.new()
	f_box.size = Vector3(1.2, 0.25, 2.0)
	frame.mesh = f_box
	frame.material_override = frame_mat
	frame.position = Vector3(0, 0.125, 0)
	root.add_child(frame)

	# Mattress
	var mat_mesh = MeshInstance3D.new()
	var m_box = BoxMesh.new()
	m_box.size = Vector3(1.1, 0.18, 1.9)
	mat_mesh.mesh = m_box
	mat_mesh.material_override = mattress_mat
	mat_mesh.position = Vector3(0, 0.28, 0)
	root.add_child(mat_mesh)

	var col = CollisionShape3D.new()
	var col_box = BoxShape3D.new()
	col_box.size = Vector3(1.25, 0.40, 2.05)
	col.shape = col_box
	col.position = Vector3(0, 0.20, 0)
	add_child(col)
