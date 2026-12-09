extends StaticBody3D
class_name CollectibleItem

# ==============================================================================
# COLLECTIBLE ITEM SCRIPT
# Attached to pickable items in the forest world (logs, rocks, scrap, etc.)
# Allows player to pick up into their bag [Мешок] when aiming and pressing [F].
# ==============================================================================

@export var item_id: String = "wood_log"
@export var item_name: String = "Бревно"
@export var prompt_message: String = "Забрать в мешок [F]"

var is_collected: bool = false

func _ready() -> void:
	add_to_group("collectible_items")
	if not has_meta("item_id"):
		set_meta("item_id", item_id)
	if not has_meta("item_name"):
		set_meta("item_name", item_name)

func collect_by(player_node: Node) -> bool:
	if is_collected:
		return false
	if not player_node:
		return false
	if player_node.has_method("add_to_bag"):
		var success = player_node.add_to_bag(item_id, item_name, scene_file_path)
		if success:
			is_collected = true
			# Disable collision immediately so it cannot be targeted or collected a second time
			var col = find_child("CollisionShape3D", true, false) as CollisionShape3D
			if col:
				col.set_deferred("disabled", true)
			var tw = create_tween()
			tw.tween_property(self, "scale", Vector3.ZERO, 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
			tw.tween_callback(Callable(self, "queue_free"))
			return true
	return false
