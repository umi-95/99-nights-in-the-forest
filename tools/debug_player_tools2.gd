
@tool
extends SceneTree
func _init():
    var sc = load("res://scenes/forest_map.tscn")
    var inst = sc.instantiate()
    root.add_child(inst)
    var p = inst.get_node("Player")
    print("Player script:", p.get_script().resource_path)
    var hud = p.get_node("HUD")
    print("HUD script:", hud.get_script().resource_path)
    print("p.has_method(_setup_hand_tools):", p.has_method("_setup_hand_tools"))
    quit()
