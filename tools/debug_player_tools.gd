
@tool
extends SceneTree
func _init():
    var sc = load("res://scenes/forest_map.tscn")
    var inst = sc.instantiate()
    root.add_child(inst)
    var p = inst.get_node("Player")
    print("Player:", p)
    print("HeldToolRoot:", p.find_child("HeldToolRoot", true, false))
    print("EquippedAxe:", p.find_child("EquippedAxe", true, false))
    print("EquippedBag:", p.find_child("EquippedBag", true, false))
    var hud = p.find_child("HUD", true, false)
    print("HUD:", hud)
    print("HotbarContainer in HUD:", hud.find_child("HotbarContainer", true, false) if hud else null)
    quit()
