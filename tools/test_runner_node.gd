
extends Node
var frames = 0
func _ready():
    print('Root test ready')
func _process(delta):
    frames += 1
    if frames == 3:
        var p = get_node_or_null("Player")
        print("Frame 3 Player:", p)
        if p:
            print("p._visual_axe:", p._visual_axe)
            print("p._visual_bag:", p._visual_bag)
            print("p._held_tool_root:", p._held_tool_root)
            var hud = p.get_node_or_null("HUD")
            print("hud:", hud)
            if hud:
                print("slot_panel_1:", hud.slot_panel_1)
                print("HotbarContainer:", hud.find_child("HotbarContainer", true, false))
        get_tree().quit()
