@tool
extends SceneTree

func _init():
	var scene = load("res://scenes/characters/the_deer.tscn")
	var deer = scene.instantiate()
	root.add_child(deer)
	print("--- Deer Scene Tree Hierarchy ---")
	print_children(deer, 0)
	quit()

func print_children(node: Node, depth: int):
	var indent = ""
	for i in range(depth):
		indent += "  "
	print("%s%s (%s)" % [indent, node.name, node.get_class()])
	for child in node.get_children():
		print_children(child, depth + 1)
