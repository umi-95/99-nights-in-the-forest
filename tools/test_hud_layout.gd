
extends SceneTree
func _init():
    var sc = load("res://scenes/forest_map.tscn")
    var inst = sc.instantiate()
    root.add_child(inst)
    var p = inst.get_node("Player")
    var hud = p.get_node("HUD")
    var root_ctrl = hud.get_node("Root")
    print("root_ctrl size:", root_ctrl.size)
    var hb = hud.find_child("HotbarContainer", true, false)
    print("hb position:", hb.position)
    print("hb size:", hb.size)
    print("hb visible:", hb.visible)
    print("hb is_visible_in_tree:", hb.is_visible_in_tree())
    quit()
