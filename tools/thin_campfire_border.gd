@tool
extends SceneTree

func _init():
	print("--- Thinning Out Trees & Bushes Around Campfire Boundary ---")
	var sc = load("res://scenes/forest_map.tscn")
	if not sc:
		print("Error loading forest_map.tscn")
		quit(1)
		return
		
	var map = sc.instantiate()
	var forest = map.get_node_or_null("Forest")
	if not forest:
		print("Error: Forest node not found")
		quit(1)
		return
		
	var rng = RandomNumberGenerator.new()
	rng.seed = 998877
	
	var trees_thinned = 0
	var bushes_thinned = 0
	var kept_border_trees = 0
	var kept_border_bushes = 0
	
	for child in forest.get_children():
		var pos = child.position
		var d = Vector2(pos.x, pos.z).length()
		
		# Boundary ribbon is at radius 9.0m. Dense congestion zone is 8.5m to 14.5m.
		if d >= 8.5 and d <= 14.5:
			if "Tree" in child.name:
				# Keep at most 3 sparse trees in this zone, push the others out into the forest (18m - 65m)
				if kept_border_trees < 3 and d >= 13.0:
					kept_border_trees += 1
					print("Keeping sparse border tree: ", child.name, " at dist=", d)
				else:
					# Reposition out into the open forest ring
					var new_angle = rng.randf() * TAU
					var new_dist = rng.randf_range(16.5, 62.0)
					child.position = Vector3(cos(new_angle) * new_dist, 0.0, sin(new_angle) * new_dist)
					trees_thinned += 1
			elif "Bush" in child.name:
				# Keep at most 4 sparse bushes around the border
				if kept_border_bushes < 4 and d >= 12.5:
					kept_border_bushes += 1
					print("Keeping sparse border bush: ", child.name, " at dist=", d)
				else:
					var new_angle = rng.randf() * TAU
					var new_dist = rng.randf_range(16.0, 64.0)
					child.position = Vector3(cos(new_angle) * new_dist, 0.0, sin(new_angle) * new_dist)
					bushes_thinned += 1
					
	print("Thinning complete: %d trees and %d bushes moved back from campfire border into outer forest!" % [trees_thinned, bushes_thinned])
	print("Remaining sparse border decorations: %d trees, %d bushes." % [kept_border_trees, kept_border_bushes])
	
	# Pack and save scene
	var pscene = PackedScene.new()
	var res = pscene.pack(map)
	if res == OK:
		ResourceSaver.save(pscene, "res://scenes/forest_map.tscn")
		print("Saved updated forest_map.tscn with spacious campfire clearing!")
	else:
		print("Failed to pack scene")
		
	quit()
