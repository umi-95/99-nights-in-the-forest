extends Node
class_name DeerAnimator

# ==============================================================================
# DEER ANIMATOR MODULE (Custom Rigging & Procedural Animation Controller)
# Authentically implements creature gait & reactions from "99 Nights in the Forest"
# Tracks:
#   1. Crawl_Sprint: Fast, predatory, jerky quadruped gait on all fours
#   2. Light_Stun / Shield_Face: Abrupt halt, rears/settles back, shields eyes with arm, shivers
#   3. Flee_Run: Frantic high-speed sprint 180° away from light into deep woods
#   4. Attack: Ferocious forward lunge & claw slash / jaw bite
#   5. Idle_Breathing: Menacing standing breath with head twitch and eye tracking
# ==============================================================================

@export_group("Rig Settings")
@export var pivot_front_r_offset: Vector3 = Vector3(3.2, 1.5, -0.6)
@export var pivot_front_l_offset: Vector3 = Vector3(-3.2, 1.5, -0.6)
@export var pivot_back_r_offset: Vector3 = Vector3(1.6, -3.5, -0.5)
@export var pivot_back_l_offset: Vector3 = Vector3(-1.6, -3.5, -0.5)
@export var pivot_head_offset: Vector3 = Vector3(0.0, 3.2, -0.5)

# Rigged Pivot References
var deer_root: CharacterBody3D = null
var visuals: Node3D = null
var mid_torso: Node3D = null
var pivot_front_r: Node3D = null
var pivot_front_l: Node3D = null
var pivot_back_r: Node3D = null
var pivot_back_l: Node3D = null
var pivot_head: Node3D = null

# Animation Clocks & Cycles
var run_time: float = 0.0
var breath_time: float = 0.0
var twitch_timer: float = 0.0
var twitch_offset: Vector3 = Vector3.ZERO

# Footstep Callback
var on_footstep_callback: Callable = Callable()
var _prev_stride_phase: float = 0.0

func setup_rig(target_deer: CharacterBody3D) -> void:
	deer_root = target_deer
	visuals = target_deer.get_node_or_null("Visuals")
	
	mid_torso = target_deer.find_child("MidTorso", true, false)
	if not mid_torso:
		push_warning("DeerAnimator: MidTorso node not found in target deer!")
		return
		
	# Check if pivots already exist
	pivot_front_r = mid_torso.get_node_or_null("Pivot_FrontR")
	pivot_front_l = mid_torso.get_node_or_null("Pivot_FrontL")
	pivot_back_r = mid_torso.get_node_or_null("Pivot_BackR")
	pivot_back_l = mid_torso.get_node_or_null("Pivot_BackL")
	pivot_head = mid_torso.get_node_or_null("Pivot_Head")
	
	var pivot_data = {
		"Pivot_FrontR": pivot_front_r_offset,
		"Pivot_FrontL": pivot_front_l_offset,
		"Pivot_BackR": pivot_back_r_offset,
		"Pivot_BackL": pivot_back_l_offset,
		"Pivot_Head": pivot_head_offset
	}
	
	if not pivot_front_r:
		pivot_front_r = Node3D.new()
		pivot_front_r.name = "Pivot_FrontR"
		pivot_front_r.position = pivot_data["Pivot_FrontR"]
		mid_torso.add_child(pivot_front_r)
		
	if not pivot_front_l:
		pivot_front_l = Node3D.new()
		pivot_front_l.name = "Pivot_FrontL"
		pivot_front_l.position = pivot_data["Pivot_FrontL"]
		mid_torso.add_child(pivot_front_l)
		
	if not pivot_back_r:
		pivot_back_r = Node3D.new()
		pivot_back_r.name = "Pivot_BackR"
		pivot_back_r.position = pivot_data["Pivot_BackR"]
		mid_torso.add_child(pivot_back_r)
		
	if not pivot_back_l:
		pivot_back_l = Node3D.new()
		pivot_back_l.name = "Pivot_BackL"
		pivot_back_l.position = pivot_data["Pivot_BackL"]
		mid_torso.add_child(pivot_back_l)
		
	if not pivot_head:
		pivot_head = Node3D.new()
		pivot_head.name = "Pivot_Head"
		pivot_head.position = pivot_data["Pivot_Head"]
		mid_torso.add_child(pivot_head)
		
	var front_r_patterns = ["upperarmr", "lowerarmr", "handr", "thumbr", "stagfinger1r", "stagfinger2r", "stagfinger3r"]
	var front_l_patterns = ["upperarml", "lowerarml", "handl", "thumbl", "stagfinger1l", "stagfinger2l", "stagfinger3l"]
	var back_r_patterns = ["upperlegr", "lowerlegr", "footr"]
	var back_l_patterns = ["upperlegl", "lowerlegl", "footl"]
	var head_patterns = ["deer1", "neck", "nose", "mouth", "earr", "earl", "righteye", "lefteye"]
	
	var children_copy = mid_torso.get_children().duplicate()
	for child in children_copy:
		if child is MeshInstance3D:
			var target_pivot: Node3D = null
			var p_pos = Vector3.ZERO
			var c_name = child.name.to_lower()
			
			for pat in front_r_patterns:
				if pat in c_name:
					target_pivot = pivot_front_r
					p_pos = pivot_data["Pivot_FrontR"]
					break
			if not target_pivot:
				for pat in front_l_patterns:
					if pat in c_name:
						target_pivot = pivot_front_l
						p_pos = pivot_data["Pivot_FrontL"]
						break
			if not target_pivot:
				for pat in back_r_patterns:
					if pat in c_name:
						target_pivot = pivot_back_r
						p_pos = pivot_data["Pivot_BackR"]
						break
			if not target_pivot:
				for pat in back_l_patterns:
					if pat in c_name:
						target_pivot = pivot_back_l
						p_pos = pivot_data["Pivot_BackL"]
						break
			if not target_pivot:
				for pat in head_patterns:
					if pat in c_name:
						target_pivot = pivot_head
						p_pos = pivot_data["Pivot_Head"]
						break
					
			if target_pivot and child.get_parent() == mid_torso:
				child.owner = null
				child.reparent(target_pivot, false)
				child.position = -p_pos

# ==============================================================================
# ANIMATION TRACK 1: Crawl_Sprint (Бег на четвереньках)
# Fast, predatory, jerky quadruped gait on all fours chasing the player
# ==============================================================================
func play_crawl_sprint(delta: float, current_speed: float) -> void:
	var gallop_freq = 14.5 * clamp(current_speed / 4.8, 0.75, 1.35)
	run_time += delta * gallop_freq
	
	# Twitch calculation (creepy unnatural wendigo spasms)
	twitch_timer += delta
	if twitch_timer > 0.45:
		twitch_timer = 0.0
		if randf() < 0.35:
			twitch_offset = Vector3(randf_range(-0.06, 0.06), randf_range(-0.08, 0.08), randf_range(-0.05, 0.05))
		else:
			twitch_offset = Vector3.ZERO
			
	# Quadruped galloping vertical bounce
	if visuals:
		visuals.position.y = abs(sin(run_time)) * 0.24
		
	if mid_torso:
		# Body drops forward onto all fours (pitch forward ~38 degrees)
		mid_torso.rotation.x = lerp_angle(mid_torso.rotation.x, deg_to_rad(-38.0), delta * 9.0)
		mid_torso.rotation.z = sin(run_time * 0.5) * deg_to_rad(4.2)
		mid_torso.rotation.y = sin(run_time) * deg_to_rad(2.5)
		
	if pivot_head:
		# Head stays raised, thrusting forward, menacingly scanning player
		var head_target_x = deg_to_rad(34.0) + sin(run_time * 2.0) * 0.08 + twitch_offset.x
		pivot_head.rotation.x = lerp_angle(pivot_head.rotation.x, head_target_x, delta * 9.0)
		pivot_head.rotation.z = sin(run_time) * 0.05 + twitch_offset.z
		pivot_head.rotation.y = twitch_offset.y
		
	# Quadruped galloping strides
	var front_stride = sin(run_time) * 0.96
	var back_stride = sin(run_time + 2.15) * 1.02
	
	if pivot_front_r:
		pivot_front_r.rotation.x = front_stride
		pivot_front_r.rotation.z = lerp_angle(pivot_front_r.rotation.z, 0.0, delta * 10.0)
		pivot_front_r.rotation.y = lerp_angle(pivot_front_r.rotation.y, 0.0, delta * 10.0)
	if pivot_front_l:
		pivot_front_l.rotation.x = -front_stride
		pivot_front_l.rotation.z = lerp_angle(pivot_front_l.rotation.z, 0.0, delta * 10.0)
		pivot_front_l.rotation.y = lerp_angle(pivot_front_l.rotation.y, 0.0, delta * 10.0)
	if pivot_back_r:
		pivot_back_r.rotation.x = back_stride
		pivot_back_r.rotation.z = 0.0
	if pivot_back_l:
		pivot_back_l.rotation.x = -back_stride
		pivot_back_l.rotation.z = 0.0
		
	# Footstep trigger callback
	var current_phase = sin(run_time)
	if _prev_stride_phase < 0.0 and current_phase >= 0.0:
		if on_footstep_callback.is_valid():
			on_footstep_callback.call()
	_prev_stride_phase = current_phase

# ==============================================================================
# ANIMATION TRACK 2: Light_Stun / Shield_Face (Реакция на свет)
# Creature abruptly halts, rears/settles back, raises front paw/arm to cover eyes,
# and trembles in agonized pain from bright light.
# ==============================================================================
func play_shield_face(delta: float, stun_time_elapsed: float) -> void:
	# High-frequency shiver of intense light agony
	var shiver = sin(stun_time_elapsed * 48.0) * 0.045
	var micro_tremble = cos(stun_time_elapsed * 32.0) * 0.03
	
	if visuals:
		# Settles back on haunches
		visuals.position.y = lerp(visuals.position.y, -0.12 + shiver * 0.3, delta * 8.0)
		
	if mid_torso:
		# Rears upward / back away from light glare (~24 degrees pitch back)
		mid_torso.rotation.x = lerp_angle(mid_torso.rotation.x, deg_to_rad(24.0) + micro_tremble, delta * 11.0)
		mid_torso.rotation.z = lerp_angle(mid_torso.rotation.z, deg_to_rad(5.0) + shiver, delta * 8.0)
		mid_torso.rotation.y = lerp_angle(mid_torso.rotation.y, 0.0, delta * 8.0)
		
	if pivot_head:
		# Head pulls back in agony, recoiling from blinding light
		pivot_head.rotation.x = lerp_angle(pivot_head.rotation.x, -0.48 + shiver, delta * 12.0)
		pivot_head.rotation.y = lerp_angle(pivot_head.rotation.y, -0.28 + micro_tremble, delta * 10.0)
		pivot_head.rotation.z = lerp_angle(pivot_head.rotation.z, 0.15 + shiver * 0.5, delta * 10.0)
		
	if pivot_front_r:
		# RIGHT FRONT LIMB: Raised directly in front of snout & eyes to shield from glare!
		# X rotation curls arm tightly up to face (-1.65 rad)
		# Z rotation angles forearm inward over the bridge of the snout (+0.58 rad)
		# Y rotation positions paw directly in front of eye sockets (-0.32 rad)
		pivot_front_r.rotation.x = lerp_angle(pivot_front_r.rotation.x, -1.65 + shiver, delta * 14.0)
		pivot_front_r.rotation.z = lerp_angle(pivot_front_r.rotation.z, 0.58 + micro_tremble, delta * 14.0)
		pivot_front_r.rotation.y = lerp_angle(pivot_front_r.rotation.y, -0.32, delta * 12.0)
		
	if pivot_front_l:
		# LEFT FRONT LIMB: Braced down and back against ground for balance
		pivot_front_l.rotation.x = lerp_angle(pivot_front_l.rotation.x, 0.52 + shiver * 0.4, delta * 10.0)
		pivot_front_l.rotation.z = lerp_angle(pivot_front_l.rotation.z, -0.30, delta * 10.0)
		pivot_front_l.rotation.y = lerp_angle(pivot_front_l.rotation.y, 0.15, delta * 10.0)
		
	if pivot_back_r:
		# HIND LEGS: Crouched / flexed back under the pelvis
		pivot_back_r.rotation.x = lerp_angle(pivot_back_r.rotation.x, -0.35 + shiver * 0.3, delta * 9.0)
		pivot_back_r.rotation.z = 0.0
	if pivot_back_l:
		pivot_back_l.rotation.x = lerp_angle(pivot_back_l.rotation.x, -0.35 - shiver * 0.3, delta * 9.0)
		pivot_back_l.rotation.z = 0.0

# ==============================================================================
# ANIMATION TRACK 3: Flee_Run (Панический спринт в чащу)
# Frantic, panicked maximum sprint 180° away from light into deep woods
# ==============================================================================
func play_flee_run(delta: float, current_speed: float) -> void:
	var panic_freq = 18.0 * clamp(current_speed / 6.0, 0.85, 1.45)
	run_time += delta * panic_freq
	
	if visuals:
		# Higher, more violent galloping bounce
		visuals.position.y = abs(sin(run_time)) * 0.28
		
	if mid_torso:
		# Body pressed low to ground in panic sprint (-42 degrees)
		mid_torso.rotation.x = lerp_angle(mid_torso.rotation.x, deg_to_rad(-42.0), delta * 10.0)
		mid_torso.rotation.z = sin(run_time * 0.5) * deg_to_rad(5.5)
		mid_torso.rotation.y = sin(run_time) * deg_to_rad(3.0)
		
	if pivot_head:
		# Head held low and forward, fleeing blindly into the darkness
		pivot_head.rotation.x = lerp_angle(pivot_head.rotation.x, deg_to_rad(38.0) + sin(run_time * 2.0) * 0.10, delta * 10.0)
		pivot_head.rotation.z = sin(run_time) * 0.08
		pivot_head.rotation.y = 0.0
		
	# Extended frantic strides
	var front_stride = sin(run_time) * 1.15
	var back_stride = sin(run_time + 2.1) * 1.20
	
	if pivot_front_r:
		pivot_front_r.rotation.x = front_stride
		pivot_front_r.rotation.z = lerp_angle(pivot_front_r.rotation.z, 0.0, delta * 10.0)
		pivot_front_r.rotation.y = lerp_angle(pivot_front_r.rotation.y, 0.0, delta * 10.0)
	if pivot_front_l:
		pivot_front_l.rotation.x = -front_stride
		pivot_front_l.rotation.z = lerp_angle(pivot_front_l.rotation.z, 0.0, delta * 10.0)
		pivot_front_l.rotation.y = lerp_angle(pivot_front_l.rotation.y, 0.0, delta * 10.0)
	if pivot_back_r:
		pivot_back_r.rotation.x = back_stride
		pivot_back_r.rotation.z = 0.0
	if pivot_back_l:
		pivot_back_l.rotation.x = -back_stride
		pivot_back_l.rotation.z = 0.0
		
	var current_phase = sin(run_time)
	if _prev_stride_phase < 0.0 and current_phase >= 0.0:
		if on_footstep_callback.is_valid():
			on_footstep_callback.call()
	_prev_stride_phase = current_phase

# ==============================================================================
# ANIMATION TRACK 4: Attack (Резкий выпад лапой или укус)
# Sudden, ferocious forward claw swipe & snapping bite when reaching player
# ==============================================================================
func play_attack(delta: float, progress: float) -> void:
	# Progress is 0.0 to 1.0 (wind-up, strike, recovery)
	if progress < 0.35:
		# Wind up: rearing slightly, cocking right claw back
		var w = clamp(delta * 16.0, 0.0, 1.0)
		if mid_torso:
			mid_torso.rotation.x = lerp_angle(mid_torso.rotation.x, deg_to_rad(-15.0), w)
		if pivot_front_r:
			pivot_front_r.rotation.x = lerp_angle(pivot_front_r.rotation.x, 1.45, w)
			pivot_front_r.rotation.z = lerp_angle(pivot_front_r.rotation.z, 0.40, w)
		if pivot_head:
			pivot_head.rotation.x = lerp_angle(pivot_head.rotation.x, deg_to_rad(20.0), w)
	elif progress < 0.70:
		# Strike: explosive downward-forward slash & snapping jaw thrust
		var w = clamp(delta * 22.0, 0.0, 1.0)
		if mid_torso:
			mid_torso.rotation.x = lerp_angle(mid_torso.rotation.x, deg_to_rad(-45.0), w)
		if pivot_front_r:
			pivot_front_r.rotation.x = lerp_angle(pivot_front_r.rotation.x, -1.25, w)
			pivot_front_r.rotation.z = lerp_angle(pivot_front_r.rotation.z, -0.35, w)
		if pivot_head:
			pivot_head.rotation.x = lerp_angle(pivot_head.rotation.x, deg_to_rad(48.0), w)
	else:
		# Recovery: returning to crawl stance
		var w = clamp(delta * 12.0, 0.0, 1.0)
		if mid_torso:
			mid_torso.rotation.x = lerp_angle(mid_torso.rotation.x, deg_to_rad(-38.0), w)
		if pivot_front_r:
			pivot_front_r.rotation.x = lerp_angle(pivot_front_r.rotation.x, 0.0, w)
			pivot_front_r.rotation.z = lerp_angle(pivot_front_r.rotation.z, 0.0, w)
		if pivot_head:
			pivot_head.rotation.x = lerp_angle(pivot_head.rotation.x, deg_to_rad(34.0), w)

# ==============================================================================
# ANIMATION TRACK 5: Idle_Breathing (Дыхание и выслеживание)
# Upright menacing breathing at campfire perimeter watching player
# ==============================================================================
func play_idle_breath(delta: float) -> void:
	breath_time += delta
	
	if visuals:
		visuals.position.y = lerp(visuals.position.y, 0.0, delta * 6.0)
		
	if mid_torso:
		mid_torso.rotation.x = lerp_angle(mid_torso.rotation.x, 0.0, delta * 6.0)
		mid_torso.rotation.z = 0.0
		mid_torso.rotation.y = 0.0
		
	if pivot_head:
		var head_breath = sin(breath_time * 2.2) * 0.045
		var head_twitch = cos(breath_time * 1.5) * 0.02
		pivot_head.rotation.x = lerp_angle(pivot_head.rotation.x, head_breath, delta * 6.0)
		pivot_head.rotation.z = lerp_angle(pivot_head.rotation.z, head_twitch, delta * 6.0)
		
	if pivot_front_r:
		pivot_front_r.rotation.x = lerp_angle(pivot_front_r.rotation.x, 0.0, delta * 8.0)
		pivot_front_r.rotation.z = lerp_angle(pivot_front_r.rotation.z, 0.0, delta * 8.0)
		pivot_front_r.rotation.y = lerp_angle(pivot_front_r.rotation.y, 0.0, delta * 8.0)
	if pivot_front_l:
		pivot_front_l.rotation.x = lerp_angle(pivot_front_l.rotation.x, 0.0, delta * 8.0)
		pivot_front_l.rotation.z = lerp_angle(pivot_front_l.rotation.z, 0.0, delta * 8.0)
		pivot_front_l.rotation.y = lerp_angle(pivot_front_l.rotation.y, 0.0, delta * 8.0)
	if pivot_back_r:
		pivot_back_r.rotation.x = lerp_angle(pivot_back_r.rotation.x, 0.0, delta * 8.0)
		pivot_back_r.rotation.z = 0.0
	if pivot_back_l:
		pivot_back_l.rotation.x = lerp_angle(pivot_back_l.rotation.x, 0.0, delta * 8.0)
		pivot_back_l.rotation.z = 0.0
