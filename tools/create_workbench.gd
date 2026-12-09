@tool
extends "res://tools/station_model_builder.gd"

func _init() -> void:
	body.name = "Workbench"
	var timber := surface(Color("#946641"), 0, "res://textures/clean_log_bark.png")
	var frame := surface(Color("#69452e"), 0, "res://textures/clean_log_bark.png")
	var steel := surface(Color("#8e9697"), 0.38, "res://textures/forged_iron.png")
	var bronze := surface(Color("#af652e"), 0.22)
	var slate := surface(Color("#4c5259"), 0.32)
	var blue := surface(Color("#294d91"))
	var ink := surface(Color("#a7bfd7"))
	for i in 5:
		block(body, "TopBoard%d" % i, Vector3(0, 1.06, (i - 2) * 0.208), Vector3(2.4, 0.12, 0.204), timber)
	for x in [-1.02, 1.02]:
		for z in [-0.36, 0.36]:
			block(body, "Post", Vector3(x, 0.52, z), Vector3(0.18, 1.04, 0.18), frame)
			block(body, "Foot", Vector3(x, 0.085, z), Vector3(0.21, 0.17, 0.21), steel)
	for i in 3:
		block(body, "RearBoard", Vector3(0, 0.58 + i * 0.16, -0.36), Vector3(2.05, 0.155, 0.12), frame)
	for x in [-1.02, 1.02]:
		block(body, "SideApron", Vector3(x, 0.76, 0), Vector3(0.15, 0.46, 0.72), frame)
	for i in 2:
		var x := -0.46 + i * 0.92
		block(body, "CounterPlate", Vector3(x, 0.77, 0.39), Vector3(0.87, 0.38, 0.1), bronze if i == 0 else slate)
		var icon := round_part(body, "WoodToken" if i == 0 else "BoltHead", Vector3(x - 0.18, 0.78, 0.47), 0.095, 0.14, timber if i == 0 else steel, 16 if i == 0 else 6)
		icon.rotation_degrees = Vector3(55, 0, -28)
		if i == 1:
			block(body, "BoltStem", Vector3(x - 0.22, 0.72, 0.47), Vector3(0.064, 0.15, 0.06), steel).rotation.z = -0.55
		var counter := Label3D.new()
		counter.position = Vector3(x + 0.13, 0.77, 0.449)
		counter.font_size = 58
		counter.pixel_size = 0.0036
		counter.outline_size = 1
		counter.double_sided = false
		counter.text = "0"
		attach(body, counter, "WoodCount" if i == 0 else "ScrapCount")
	var stamp := Label3D.new()
	stamp.rotation.y = PI
	stamp.position = Vector3(0, 0.76, -0.425)
	stamp.font_size = 42
	stamp.pixel_size = 0.0024
	stamp.outline_size = 2
	stamp.double_sided = false
	attach(body, stamp, "BenchStatus")
	var paper := block(body, "Drawing", Vector3(0.56, 1.125, -0.08), Vector3(0.71, 0.01, 0.46), blue)
	for i in 3:
		block(paper, "PlanLine", Vector3(-0.11 + i * 0.11, 0.007, 0), Vector3(0.005, 0.003, 0.25), ink)
	for z in [-0.12, 0.0, 0.12]:
		block(paper, "PlanLine", Vector3(0, 0.007, z), Vector3(0.36, 0.003, 0.005), ink)
	round_part(body, "RolledPlan", Vector3(0.55, 1.19, -0.25), 0.069, 0.75, blue).rotation.z = PI / 2
	solid_box(Vector3(0, 0.56, 0), Vector3(2.4, 1.12, 1.04))
	finish("workbench", preload("res://scripts/workbench_controller.gd"))
