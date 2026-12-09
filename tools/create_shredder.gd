@tool
extends "res://tools/station_model_builder.gd"

# Four sloped steel panels form an open throat around the cutter shafts.
func shell(title: String, lower: float, upper: float, bottom: float, top: float, mat: Material) -> void:
	var height := top - bottom
	var delta := upper - lower
	for i in 4:
		var pivot := Node3D.new()
		pivot.rotation.y = i * PI / 2
		attach(body, pivot, title + str(i))
		# A trapezoid extruded from a four-corner face keeps the rim open.
		var face := CSGPolygon3D.new()
		face.polygon = PackedVector2Array([Vector2(-lower, 0), Vector2(lower, 0), Vector2(upper, sqrt(height * height + delta * delta)), Vector2(-upper, sqrt(height * height + delta * delta))])
		face.depth = 0.035
		face.material = mat
		face.rotation.x = atan2(delta, height)
		face.position = Vector3(0, bottom, lower)
		attach(pivot, face, "Panel")

func _init() -> void:
	body.name = "Shredder"
	var red := surface(Color("#a1442b"), 0.25, "res://textures/forged_iron.png")
	var iron := surface(Color("#83868a"), 0.42, "res://textures/forged_iron.png")
	var dark := surface(Color("#34383b"), 0.45)
	shell("Housing", 0.44, 0.30, 0.06, 0.89, red)
	shell("Hopper", 0.30, 0.47, 0.89, 1.25, iron)
	block(body, "CutterBed", Vector3(0, 0.87, 0), Vector3(0.60, 0.06, 0.60), dark)
	for x in [-0.32, 0.32]:
		block(body, "Skid", Vector3(x, 0.035, 0), Vector3(0.15, 0.07, 0.85), dark)
	for z in [-0.14, 0.14]:
		var shaft := round_part(body, "CutterShaft", Vector3(0, 0.94, z), 0.055, 0.62, dark)
		shaft.rotation.z = PI / 2
		for i in 7:
			round_part(shaft, "Cutter", Vector3(0, (i - 3) * 0.082, 0), 0.106, 0.047, iron, 8)
	var gears := Node3D.new()
	attach(body, gears, "ShredderRotors")
	for i in 2:
		var gear := round_part(gears, "Gear%d" % i, Vector3(-0.13 + 0.25 * i, 0.65 - 0.15 * i, 0.41), 0.138, 0.069, iron)
		gear.rotation.x = PI / 2
		for j in 9:
			var angle := TAU * j / 9
			block(gear, "Tooth", Vector3(sin(angle), 0, cos(angle)) * 0.145, Vector3(0.055, 0.064, 0.056), iron).rotation.y = angle
		round_part(gear, "Hub", Vector3(0, 0.042, 0), 0.044, 0.038, dark, 6)
	block(body, "DriveCoupling", Vector3(0.46, 0.66, 0), Vector3(0.36, 0.18, 0.25), dark)
	solid_box(Vector3(0, 0.46, 0), Vector3(0.81, 0.92, 0.81))
	finish("shredder", preload("res://scripts/shredder_controller.gd"))
