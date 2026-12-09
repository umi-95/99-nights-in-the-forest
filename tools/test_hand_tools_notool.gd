
extends SceneTree
func _init():
    var sc = load("res://scenes/forest_map.tscn")
    var inst = sc.instantiate()
    root.add_child(inst)
    var p = inst.get_node("Player")
    print("is_inside_tree:", p.is_inside_tree())
    print("p._visual_axe:", p._visual_axe)
    print("p._visual_bag:", p._visual_bag)
    print("p._held_tool_root:", p._held_tool_root)
    if p._held_tool_root:
        print("Parent of _held_tool_root:", p._held_tool_root.get_parent().name)
    quit()
