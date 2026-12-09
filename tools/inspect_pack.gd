@tool
extends SceneTree

func _init() -> void:
	var pack = load("res://99_nights_in_the_forest_pack.glb")
	if pack:
		var inst = pack.instantiate()
		print("=== 99_nights_in_the_forest_pack.glb hierarchy ===")
		_print_children(inst, 0)
	else:
		print("Could not load glb pack")
	quit()

func _print_children(node: Node, depth: int) -> void:
	var ind = ""
	for i in range(depth):
		ind += "  "
	print("%s- %s (%s)" % [ind, node.name, node.get_class()])
	for child in node.get_children():
		_print_children(child, depth + 1)
