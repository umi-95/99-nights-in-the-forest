extends SceneTree

func _init() -> void:
	var runner = Node.new()
	runner.set_script(load("res://tools/runner_campfire_test.gd"))
	root.add_child(runner)
