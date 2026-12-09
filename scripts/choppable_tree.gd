extends StaticBody3D
class_name ChoppableTree

# ==============================================================================
# CHOPPABLE TREE SYSTEM
# Supports 3 tree types (normal_tree, dry_tree, giant_tree) and 3 axe tiers:
# • Старый топор: обычное дерево за 13 ударов, сухое за 9, гигантское не рубит
# • Хороший топор: обычное за 5 ударов, сухое за 3
# • Сильный топор: обычное за 1 удар, гигантское за 35 ударов
# ==============================================================================

signal tree_chopped(tree_node)
signal tree_damaged(current_hits, max_hits)

@export var tree_type: String = "normal_tree" # "normal_tree", "dry_tree", "giant_tree"
@export var max_hits: int = 13
var hits_taken: int = 0
var is_fallen: bool = false

var _shake_tween: Tween = null
var _orig_rot: Vector3 = Vector3.ZERO
var _visuals_node: Node3D = null

func _ready() -> void:
	add_to_group("trees")
	add_to_group("choppable")
	_visuals_node = get_node_or_null("Visuals")
	if _visuals_node:
		_orig_rot = _visuals_node.rotation
	
	if tree_type == "dry_tree":
		max_hits = 9
	elif tree_type == "giant_tree":
		max_hits = 35
	else:
		max_hits = 13

func get_required_hits_for_axe(axe_tier: String) -> int:
	if tree_type == "normal_tree":
		if axe_tier == "strong_axe": return 1
		if axe_tier == "good_axe": return 5
		return 13
	elif tree_type == "dry_tree":
		if axe_tier == "strong_axe": return 1
		if axe_tier == "good_axe": return 3
		return 9
	elif tree_type == "giant_tree":
		if axe_tier == "strong_axe": return 35
		return 0 # Невозможно срубить
	return 13

func hit_with_axe(damage_or_axe = 1) -> int:
	if is_fallen:
		return 0
		
	var axe_tier = "old_axe"
	var hit_amount = 1
	if damage_or_axe is String:
		axe_tier = damage_or_axe
	elif damage_or_axe is int:
		hit_amount = damage_or_axe

	# Check tree and axe compatibility
	if tree_type == "giant_tree" and axe_tier != "strong_axe":
		_shake_tree()
		var p = get_tree().get_first_node_in_group("player") if is_inside_tree() else null
		if p and p.has_method("show_hud_warning"):
			p.show_hud_warning("⚠️ Для рубки гигантского дерева нужен Сильный Топор!", 2.5)
		return hits_taken

	# Calculate damage progress based on axe tier
	var target_max = get_required_hits_for_axe(axe_tier)
	if target_max <= 0:
		target_max = max_hits
		
	# Hits scaling:
	if axe_tier == "strong_axe":
		if tree_type == "normal_tree" or tree_type == "dry_tree":
			hits_taken = max_hits # 1-hit fell
		else:
			hits_taken += hit_amount
	elif axe_tier == "good_axe":
		if tree_type == "normal_tree":
			hits_taken += int(ceil(float(max_hits) / 5.0)) # 5 hits to fell
		elif tree_type == "dry_tree":
			hits_taken += int(ceil(float(max_hits) / 3.0))
		else:
			hits_taken += hit_amount
	else:
		# Old axe
		hits_taken += hit_amount

	emit_signal("tree_damaged", min(hits_taken, max_hits), max_hits)
	_shake_tree()

	if hits_taken >= max_hits:
		chop_down()
		return max_hits
		
	return hits_taken

func _shake_tree() -> void:
	if not _visuals_node:
		return
	if _shake_tween and _shake_tween.is_valid():
		_shake_tween.kill()
		
	_shake_tween = create_tween()
	var shake_angle = deg_to_rad(randf_range(2.0, 3.8))
	var rand_axis = Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)).normalized()
	if rand_axis.is_zero_approx():
		rand_axis = Vector3.RIGHT
		
	var tilt_rot = _orig_rot + Vector3(rand_axis.x * shake_angle, 0, rand_axis.z * shake_angle)
	_shake_tween.tween_property(_visuals_node, "rotation", tilt_rot, 0.05).set_trans(Tween.TRANS_SINE)
	_shake_tween.tween_property(_visuals_node, "rotation", _orig_rot, 0.18).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)

func chop_down() -> void:
	if is_fallen:
		return
	# 1. Close off further hits immediately
	is_fallen = true
	emit_signal("tree_chopped", self)
	
	var col = get_node_or_null("CollisionShape3D")
	if col:
		col.set_deferred("disabled", true)
		
	var parent_map = get_parent()
	if not parent_map:
		parent_map = get_tree().current_scene
		
	var tree_global_pos = global_position if is_inside_tree() else position
	
	# 2. Spawn wood logs (3 logs for normal, 2 for dry, 8 for giant)
	var num_logs = 3
	if tree_type == "dry_tree":
		num_logs = 2
	elif tree_type == "giant_tree":
		num_logs = 8
		
	var LogScript = preload("res://scripts/log_item.gd")
	if parent_map:
		for i in range(num_logs):
			var log_inst = LogScript.new()
			var angle = (float(i) / float(num_logs)) * TAU + randf_range(-0.25, 0.25)
			var dist = randf_range(1.0, 1.7)
			var offset = Vector3(cos(angle) * dist, 0.45, sin(angle) * dist)
			log_inst.position = tree_global_pos + offset
			log_inst.rotation.y = randf() * TAU
			log_inst.name = "DroppedLog_%d" % randi()
			parent_map.add_child(log_inst)
			if log_inst is RigidBody3D:
				log_inst.freeze = false
				log_inst.sleeping = false
				log_inst.apply_central_impulse(Vector3(cos(angle) * 1.5, 1.8, sin(angle) * 1.5))
			
	# 3. Probabilistic sapling drop: up to 1 for normal, up to 4 for giant
	var SaplingScript = preload("res://scripts/sapling_item.gd")
	var saplings_to_spawn = 0
	if tree_type == "normal_tree":
		if randf() <= 0.6: # Probabilistic up to 1
			saplings_to_spawn = 1
	elif tree_type == "giant_tree":
		saplings_to_spawn = randi_range(1, 4) # up to 4
		
	if parent_map and saplings_to_spawn > 0:
		for j in range(saplings_to_spawn):
			var sapling_inst = SaplingScript.new()
			var s_offset = Vector3(randf_range(-0.8, 0.8), 0.45, randf_range(-0.8, 0.8))
			sapling_inst.position = tree_global_pos + s_offset
			sapling_inst.name = "DroppedSapling_%d" % randi()
			parent_map.add_child(sapling_inst)
			if sapling_inst is RigidBody3D:
				sapling_inst.freeze = false
				sapling_inst.sleeping = false
				sapling_inst.apply_central_impulse(Vector3(randf_range(-0.6, 0.6), 1.6, randf_range(-0.6, 0.6)))
			
	# 4. Animate tree falling over and disappearing
	if _visuals_node:
		var fall_tween = create_tween()
		var fall_dir = Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)).normalized()
		var fall_rot = _visuals_node.rotation + Vector3(fall_dir.z * 1.5, 0, -fall_dir.x * 1.5)
		fall_tween.tween_property(_visuals_node, "rotation", fall_rot, 1.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		fall_tween.parallel().tween_property(_visuals_node, "scale", Vector3.ZERO, 0.3).set_delay(0.9)
		fall_tween.tween_callback(Callable(self, "queue_free"))
	else:
		queue_free()
