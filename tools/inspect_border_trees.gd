@tool
extends SceneTree

func _init():
	var s = load("res://scenes/forest_map.tscn")
	var map = s.instantiate()
	var forest = map.get_node_or_null("Forest")
	if forest:
		var count_near_border = 0
		var count_bushes_near = 0
		var count_trees_near = 0
		print("Forest children total: ", forest.get_child_count())
		for c in forest.get_children():
			var d = Vector2(c.position.x, c.position.z).length()
			if d >= 8.5 and d <= 15.0:
				count_near_border += 1
				if "Tree" in c.name:
					count_trees_near += 1
					print("  Near Tree: ", c.name, " dist=", d)
				elif "Bush" in c.name:
					count_bushes_near += 1
					print("  Near Bush: ", c.name, " dist=", d)
		print("Between 8.5m and 15.0m:")
		print("  Trees: ", count_trees_near, " Bushes: ", count_bushes_near)
	quit()
