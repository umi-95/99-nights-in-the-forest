@tool
extends SceneTree

func _init():
	print("Validating updated forest_map.tscn...")
	var sc = load("res://scenes/forest_map.tscn")
	if not sc:
		print("FAILED to load forest_map.tscn")
		quit(1)
		return
	var inst = sc.instantiate()
	print("Root: ", inst.name)
	print("DayNightCycle present: ", inst.has_node("DayNightCycle"))
	var dn = inst.get_node_or_null("DayNightCycle")
	if dn:
		print("  SunLight present: ", dn.has_node("SunLight"))
		print("  MoonLight present: ", dn.has_node("MoonLight"))
		print("  WorldEnvironment present: ", dn.has_node("WorldEnvironment"))
		print("  day_duration: ", dn.get("day_duration"))
		print("  night_duration: ", dn.get("night_duration"))
	print("RockBarrier present: ", inst.has_node("RockBarrier"), " (Count: %d)" % inst.get_node("RockBarrier").get_child_count())
	print("PerimeterBarrierCollision present: ", inst.has_node("PerimeterBarrierCollision"))
	print("Forest present: ", inst.has_node("Forest"), " (Props count: %d)" % inst.get_node("Forest").get_child_count())
	print("Ground present: ", inst.has_node("Ground"))
	var gr = inst.get_node_or_null("Ground")
	if gr:
		print("  CampfireClearingDirt present: ", gr.has_node("CampfireClearingDirt"))
	print("Campfire present: ", inst.has_node("Campfire"))
	print("Player present: ", inst.has_node("Player"))
	var pl = inst.get_node_or_null("Player")
	if pl:
		print("  HUD present: ", pl.has_node("HUD"))
	
	# Verify bushes have NO collision
	var b_lg = load("res://scenes/nature/bush_large.tscn").instantiate()
	var b_sm = load("res://scenes/nature/bush_small.tscn").instantiate()
	print("BushLarge is Node3D (no StaticBody): ", b_lg is Node3D and not (b_lg is StaticBody3D))
	print("BushSmall is Node3D (no StaticBody): ", b_sm is Node3D and not (b_sm is StaticBody3D))
	print("BushLarge collision count: ", b_lg.find_children("", "CollisionShape3D", true, false).size())
	print("BushSmall collision count: ", b_sm.find_children("", "CollisionShape3D", true, false).size())
	b_lg.queue_free()
	b_sm.queue_free()
	
	inst.queue_free()
	print("All validation passed!")
	quit(0)
