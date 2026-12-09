@tool
extends SceneTree

func _init() -> void:
	print("=== Adding ForestPartySpawner to res://scenes/forest_map.tscn ===")
	var scene = load("res://scenes/forest_map.tscn")
	if not scene:
		printerr("FAIL: Could not load res://scenes/forest_map.tscn")
		quit(1)
		
	var map_root = scene.instantiate()
	if not map_root:
		printerr("FAIL: Could not instantiate forest_map.tscn")
		quit(1)
		
	var spawner = map_root.get_node_or_null("PartySpawner")
	if not spawner:
		spawner = Node.new()
		spawner.name = "PartySpawner"
		spawner.set_script(load("res://scripts/forest_party_spawner.gd"))
		map_root.add_child(spawner)
		spawner.owner = map_root
		print("Added PartySpawner node to ForestMap")
	else:
		print("PartySpawner node already exists in ForestMap")
		
	var packed = PackedScene.new()
	var pack_res = packed.pack(map_root)
	if pack_res != OK:
		printerr("FAIL: Could not pack scene: %d" % pack_res)
		quit(1)
		
	var err = ResourceSaver.save(packed, "res://scenes/forest_map.tscn")
	if err != OK:
		printerr("FAIL: Could not save forest_map.tscn: %d" % err)
		quit(1)
		
	print("SUCCESS: Successfully updated forest_map.tscn with PartySpawner!")
	quit(0)
