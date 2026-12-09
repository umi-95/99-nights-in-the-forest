
extends SceneTree
func _process(delta):
    pass
func _init():
    var main_sc = load("res://scenes/forest_map.tscn")
    var main = main_sc.instantiate()
    root.add_child(main)
    # wait 1 frame for ready
