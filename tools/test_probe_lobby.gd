
extends SceneTree
func _init():
    var sc = load("res://scenes/lobby/lobby.tscn")
    var inst = sc.instantiate()
    var probe = Node.new()
    var p_script = GDScript.new()
    p_script.source_code = """
extends Node
var f = 0
func _process(d):
    f += 1
    if f == 2:
        var p = get_parent().get_node("Player")
        print("Lobby Player:", p)
        print("Lobby P._visual_axe:", p._visual_axe)
        print("Lobby P._visual_bag:", p._visual_bag)
        print("Lobby P._held_tool_root:", p._held_tool_root)
        var hud = p.get_node("HUD")
        print("Lobby HUD slot_panel_1:", hud.slot_panel_1)
        print("Lobby HUD visible:", hud.visible)
        get_tree().quit()
"""
    p_script.reload()
    probe.set_script(p_script)
    inst.add_child(probe)
    root.add_child(inst)
