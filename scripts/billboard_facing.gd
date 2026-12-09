extends Node3D

# Clean billboard facing script:
# Keeps CampfireLevelStatus, text and progress bar perfectly aligned and facing the player camera without detachment.
func _process(_delta: float) -> void:
	if not is_inside_tree():
		return
	var vp = get_viewport()
	if not vp:
		return
	var cam = vp.get_camera_3d()
	if cam:
		var cam_pos = cam.global_position
		var my_pos = global_position
		# Y-billboard rotation so UI stays level and readable from any angle
		var dir = cam_pos - my_pos
		dir.y = 0.0
		if dir.length_squared() > 0.01:
			var target_look = my_pos - dir
			look_at(target_look, Vector3.UP)
