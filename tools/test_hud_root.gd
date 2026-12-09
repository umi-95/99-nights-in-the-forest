
extends SceneTree
func _init():
    var sc = load("res://scenes/forest_map.tscn")
    var inst = sc.instantiate()
    root.add_child(inst)
    var p = inst.get_node("Player")
    var hud = p.get_node("HUD")
    print("HUD child count:", hud.get_child_count())
    for c in hud.get_children():
        print("HUD child:", c.name)
    print("find_child Root:", hud.find_child("Root", true, false))
    quit()
