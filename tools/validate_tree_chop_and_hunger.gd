extends SceneTree

func _init() -> void:
	# 1. Validate Hunger UI
	var hud_scene = load("res://scenes/ui/hud.tscn")
	assert(hud_scene != null, "Failed to load hud.tscn!")
	var hud = hud_scene.instantiate()
	assert(hud != null, "Failed to instantiate hud!")
	
	var hunger_container = hud.find_child("HungerContainer", true, false) as PanelContainer
	assert(hunger_container != null, "HungerContainer not found in HUD!")
	
	print("[1/2] Checking Hunger Container anchors and dimensions...")
	print("  anchor_top: ", hunger_container.anchor_top, " | anchor_bottom: ", hunger_container.anchor_bottom)
	print("  offset_top: ", hunger_container.offset_top, " | offset_bottom: ", hunger_container.offset_bottom)
	print("  offset_left: ", hunger_container.offset_left, " | offset_right: ", hunger_container.offset_right)
	
	assert(is_equal_approx(hunger_container.anchor_top, 0.5), "anchor_top must be 0.5 (centered vertically)!")
	assert(is_equal_approx(hunger_container.anchor_bottom, 0.5), "anchor_bottom must be 0.5 (not stretched across screen)!")
	var height = hunger_container.offset_bottom - hunger_container.offset_top
	var width = hunger_container.offset_right - hunger_container.offset_left
	print("  Calculated dimensions: %dx%d" % [width, height])
	assert(height <= 25 and height >= 18, "Height must be sleek and compact (~22px)!")
	assert(width <= 180 and width >= 140, "Width must be ~160px!")
	
	var hunger_bar = hunger_container.find_child("HungerBar", true, false) as ProgressBar
	assert(hunger_bar != null, "HungerBar not found inside HungerContainer!")
	var fork_icon = hunger_container.find_child("ForkIcon", true, false) as Label
	assert(fork_icon != null, "ForkIcon not found inside HungerContainer!")
	print("  -> Hunger UI verified: Middle-left, compact 160x22px, with fork icon 🍴!")
	hud.queue_free()

	# 2. Attach test runner to execute in active SceneTree
	var runner = Node.new()
	var runner_script = GDScript.new()
	runner_script.source_code = """
extends Node

func _ready() -> void:
	print("\\n[2/2] Checking Melee Tree Chopping in active scene...")
	var player_scene = load("res://scenes/player/player.tscn")
	var player = player_scene.instantiate()
	add_child(player)

	var tree_scene = load("res://scenes/nature/tree_pine.tscn")
	var tree = tree_scene.instantiate()
	tree.position = Vector3(1.5, 0, 1.5) # ~2.12m from player
	add_child(tree)

	player.active_hotbar_slot = 2
	player._aim_target = null # NO cursor aim!

	var found = player._find_closest_tree_target()
	print("  Tree detected at 2.12m with NO cursor aim: ", found != null)
	assert(found == tree, "Must detect tree in close proximity without cursor aim!")

	var hits_before = tree.hits_taken
	player._perform_axe_chop()
	print("  Tree hits: %d -> %d" % [hits_before, tree.hits_taken])
	assert(tree.hits_taken == hits_before + 1, "Must damage tree without cursor aim!")

	# Move tree slightly further in front (3.2m)
	tree.position = Vector3(0, 0, -3.2)
	player._chop_cooldown_timer = 0.0
	var found_front = player._find_closest_tree_target()
	print("  Tree detected in front at 3.2m: ", found_front != null)
	assert(found_front == tree, "Must detect tree in front within melee reach!")

	player._perform_axe_chop()
	print("  Tree hits after second swing: %d" % tree.hits_taken)
	assert(tree.hits_taken == hits_before + 2, "Second swing must damage tree!")

	print("\\n==================================================")
	print("ALL FIXES (TREE CHOPPING & HUNGER UI) 100% VERIFIED!")
	print("==================================================")
	get_tree().quit(0)
"""
	runner_script.reload()
	runner.set_script(runner_script)
	root.add_child(runner)
