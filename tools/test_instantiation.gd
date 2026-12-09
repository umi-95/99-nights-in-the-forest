@tool
extends SceneTree

func _init() -> void:
	var sc = load("res://scenes/forest_map.tscn")
	var inst = sc.instantiate()
	var tree1 = inst.get_node_or_null("Forest/Tree_1")
	print("Tree_1 script: ", tree1.get_script() if tree1 else null)
	var log0 = inst.get_node_or_null("Forest/Log_0")
	print("Log_0 script: ", log0.get_script() if log0 else null)
	quit()
