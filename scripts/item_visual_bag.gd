extends Node3D
class_name ItemVisualBag

# ==============================================================================
# SACK VISUAL MODEL (Старый, Хороший и Гигантский мешок)
# References from Wiki:
# • Старый мешок (Old Bag): brown burlap fabric, flared bottom, tied neck
# • Хороший мешок (Good Bag): dark blue fabric, 15 items capacity
# • Гигантский мешок (Giant Bag): bright pink fabric, 25 items capacity
# ==============================================================================

@export var sack_tier: String = "old_sack" # "old_sack", "good_sack", "giant_sack"

var _burlap_mat: StandardMaterial3D = null
var _rope_mat: StandardMaterial3D = null

func _init() -> void:
	name = "BagModel"

func _ready() -> void:
	if get_child_count() == 0:
		_build_bag_mesh()
	set_sack_tier(sack_tier)

func set_sack_tier(tier: String) -> void:
	sack_tier = tier
	if not _burlap_mat:
		_build_bag_mesh()
		
	match sack_tier:
		"good_sack":
			# Dark blue fabric for Good Sack
			_burlap_mat.albedo_color = Color(0.12, 0.22, 0.52)
			_burlap_mat.roughness = 0.82
			if _rope_mat:
				_rope_mat.albedo_color = Color(0.85, 0.85, 0.90) # Silver/white cord
		"giant_sack":
			# Bright pink fabric for Giant Sack
			_burlap_mat.albedo_color = Color(0.88, 0.32, 0.62)
			_burlap_mat.roughness = 0.80
			if _rope_mat:
				_rope_mat.albedo_color = Color(0.95, 0.75, 0.25) # Golden cord
		_: # "old_sack"
			# Brown coarse burlap fabric for Old Sack
			_burlap_mat.albedo_color = Color(0.55, 0.38, 0.24)
			_burlap_mat.roughness = 0.92
			if _rope_mat:
				_rope_mat.albedo_color = Color(0.35, 0.22, 0.12) # Dark hemp cord

func _build_bag_mesh() -> void:
	# Materials
	_burlap_mat = StandardMaterial3D.new()
	_burlap_mat.albedo_color = Color(0.55, 0.38, 0.24)
	var sack_tex = load("res://textures/clean_burlap.png")
	if sack_tex:
		_burlap_mat.albedo_texture = sack_tex
		_burlap_mat.uv1_scale = Vector3(2.5, 2.5, 2.5)
	_burlap_mat.roughness = 0.92
	
	_rope_mat = StandardMaterial3D.new()
	_rope_mat.albedo_color = Color(0.35, 0.22, 0.12)
	var rope_tex = load("res://textures/clean_log_bark.png")
	if rope_tex:
		_rope_mat.albedo_texture = rope_tex
		_rope_mat.uv1_scale = Vector3(1.0, 4.0, 1.0)
	_rope_mat.roughness = 0.85

	# 1. Main Sack Bulge (Rounded body with wider base)
	var pouch = MeshInstance3D.new()
	pouch.name = "Pouch"
	var p_mesh = SphereMesh.new()
	p_mesh.radius = 0.25
	p_mesh.height = 0.46
	p_mesh.radial_segments = 16
	p_mesh.rings = 10
	pouch.mesh = p_mesh
	pouch.material_override = _burlap_mat
	pouch.position = Vector3(0, -0.16, 0)
	pouch.scale = Vector3(1.18, 1.05, 0.98)
	add_child(pouch)

	# 2. Tied Neck (Gathered constriction at top of bag)
	var neck = MeshInstance3D.new()
	neck.name = "Neck"
	var n_cyl = CylinderMesh.new()
	n_cyl.top_radius = 0.12
	n_cyl.bottom_radius = 0.16
	n_cyl.height = 0.08
	neck.mesh = n_cyl
	neck.material_override = _burlap_mat
	neck.position = Vector3(0, 0.08, 0)
	add_child(neck)

	# 3. Flared Ruffled Top Opening
	var top_rim = MeshInstance3D.new()
	top_rim.name = "TopRim"
	var r_cyl = CylinderMesh.new()
	r_cyl.top_radius = 0.17
	r_cyl.bottom_radius = 0.11
	r_cyl.height = 0.09
	top_rim.mesh = r_cyl
	top_rim.material_override = _burlap_mat
	top_rim.position = Vector3(0, 0.14, 0)
	add_child(top_rim)

	# 4. Twisted Hemp Tie Ring
	var tie_ring = MeshInstance3D.new()
	tie_ring.name = "TieRing"
	var t_torus = TorusMesh.new()
	t_torus.inner_radius = 0.12
	t_torus.outer_radius = 0.16
	t_torus.rings = 12
	t_torus.ring_segments = 8
	tie_ring.mesh = t_torus
	tie_ring.material_override = _rope_mat
	tie_ring.position = Vector3(0, 0.08, 0)
	add_child(tie_ring)

	# Dangling rope ends / tassels
	var tassel1 = MeshInstance3D.new()
	var tas_box = BoxMesh.new()
	tas_box.size = Vector3(0.03, 0.14, 0.03)
	tassel1.mesh = tas_box
	tassel1.material_override = _rope_mat
	tassel1.position = Vector3(0.12, 0.02, 0.08)
	tassel1.rotation_degrees = Vector3(18.0, 25.0, -12.0)
	add_child(tassel1)

	var tassel2 = MeshInstance3D.new()
	tassel2.mesh = tas_box
	tassel2.material_override = _rope_mat
	tassel2.position = Vector3(0.14, 0.01, 0.06)
	tassel2.rotation_degrees = Vector3(25.0, 35.0, -5.0)
	add_child(tassel2)
