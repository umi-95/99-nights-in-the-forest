extends Node
class_name DeerLightDetector

# ==============================================================================
# DEER LIGHT DETECTOR MODULE (Flashlight Raycast / Dot Product & Campfire Safe Zone)
# Implements authentic blinding mechanics from "99 Nights in the Forest"
# ==============================================================================

@export_group("Campfire Light Safe Zone")
## Safe light radius in Roblox studs (35 studs ≈ 9.8 meters)
@export var campfire_safe_radius_studs: float = 35.0
## Distance from campfire in studs triggering immediate light stun (25-30 studs ≈ 7.0-8.4 meters)
@export var campfire_stun_distance_studs: float = 28.0

@export_group("Player Flashlight Blinding")
## Maximum flashlight blinding distance in studs (30-40 studs ≈ 8.4-11.2 meters)
@export var flashlight_max_distance_studs: float = 38.0
## Required beam angle threshold: LookVector:Dot((DeerPos - PlayerPos).Unit) > 0.8
@export var flashlight_dot_threshold: float = 0.80
## Continuous light exposure duration in eyes required to trigger stun (1.5-2.0 seconds)
@export var flashlight_stun_duration: float = 1.6
## Decay rate of exposure when beam is diverted
@export var flashlight_decay_rate: float = 0.85

# State Tracking
var flashlight_exposure_timer: float = 0.0
var is_currently_illuminated: bool = false
var last_light_source_pos: Vector3 = Vector3.ZERO

# Units Conversion: 1 Roblox stud ≈ 0.28 meters
const METERS_PER_STUD: float = 0.28

func get_safe_radius_meters() -> float:
	return campfire_safe_radius_studs * METERS_PER_STUD

func get_campfire_stun_dist_meters() -> float:
	return campfire_stun_distance_studs * METERS_PER_STUD

func get_flashlight_max_dist_meters() -> float:
	return flashlight_max_distance_studs * METERS_PER_STUD

# ==============================================================================
# CAMPFIRE SAFE ZONE CHECK
# ==============================================================================
static func get_pos(node: Node3D) -> Vector3:
	if not node:
		return Vector3.ZERO
	if not node.is_inside_tree():
		return node.position
	return node.global_position

func check_campfire_threat(deer: CharacterBody3D, campfire: Node3D, player: CharacterBody3D) -> Dictionary:
	var result = {
		"must_stun": false,
		"is_blocked_by_light": false,
		"light_source_pos": Vector3.ZERO,
		"boundary_pos": Vector3.ZERO
	}
	
	if not deer or not campfire:
		return result
	if "is_lit" in campfire and not campfire.is_lit:
		return result
		
	var d_pos = get_pos(deer)
	var camp_pos = get_pos(campfire)
	camp_pos.y = d_pos.y
	var deer_dist_to_fire = d_pos.distance_to(camp_pos)
	
	var safe_radius_m = get_safe_radius_meters()
	var stun_radius_m = get_campfire_stun_dist_meters()
	
	# Check 1: If deer approaches campfire inside blinding perimeter (25-30 studs)
	if deer_dist_to_fire <= stun_radius_m:
		result.must_stun = true
		result.is_blocked_by_light = true
		result.light_source_pos = camp_pos
		last_light_source_pos = camp_pos
		return result
		
	# Check 2: If pursued player is safely inside campfire safe zone (< 35 studs)
	if player:
		var p_pos = get_pos(player)
		var p_camp_pos = camp_pos
		p_camp_pos.y = p_pos.y
		var player_dist_to_fire = p_pos.distance_to(p_camp_pos)
		
		if player_dist_to_fire < safe_radius_m:
			# Player is protected by campfire light. Deer cannot cross into light radius!
			if deer_dist_to_fire <= safe_radius_m + 0.5:
				result.must_stun = true
				result.is_blocked_by_light = true
				result.light_source_pos = camp_pos
				last_light_source_pos = camp_pos
				return result
			else:
				result.is_blocked_by_light = true
				
	return result

# ==============================================================================
# FLASHLIGHT RAYCAST & DOT PRODUCT DETECTION
# Checks if player is pointing flashlight directly at deer head/chest for 1.5-2.0s
# ==============================================================================
func check_flashlight_exposure(delta: float, deer: CharacterBody3D, player: CharacterBody3D) -> Dictionary:
	var result = {
		"is_illuminated": false,
		"must_stun": false,
		"exposure_progress": 0.0,
		"light_source_pos": Vector3.ZERO
	}
	
	if not deer or not player:
		_decay_exposure(delta)
		return result
		
	# 1. Check if player has flashlight node and if it is turned ON and has battery
	var fl = player.find_child("Flashlight", true, false) as SpotLight3D
	if not fl or not fl.visible:
		_decay_exposure(delta)
		return result
	if "flashlight_battery" in player and player.flashlight_battery <= 0.0:
		_decay_exposure(delta)
		return result
		
	# 2. Get Camera forward vector and position
	var cam = player.find_child("Camera3D", true, false) as Camera3D
	var cam_pos = get_pos(cam) if cam else get_pos(player) + Vector3(0, 1.4, 0)
	var cam_forward: Vector3
	if cam and cam.is_inside_tree() and cam.global_transform.basis.z != Vector3.ZERO:
		cam_forward = -cam.global_transform.basis.z.normalized()
	else:
		cam_forward = -player.transform.basis.z.normalized()
	
	# 3. Deer target point (center of upper chest / head)
	var deer_target_pos = get_pos(deer) + Vector3(0, 1.8, 0)
	var to_deer_vec = (deer_target_pos - cam_pos)
	var dist = to_deer_vec.length()
	var max_dist = get_flashlight_max_dist_meters()
	
	if dist > max_dist or dist < 0.1:
		_decay_exposure(delta)
		return result
		
	var to_deer_dir = to_deer_vec.normalized()
	
	# 4. Dot Product Check: LookVector:Dot((DeerPos - PlayerPos).Unit) > 0.8
	var dot = cam_forward.dot(to_deer_dir)
	if dot <= flashlight_dot_threshold:
		_decay_exposure(delta)
		return result
		
	# 5. Physics Raycast Occlusion Check (ensure no trees/rocks block flashlight beam)
	var space_state = deer.get_world_3d().direct_space_state if (deer.is_inside_tree() and deer.get_world_3d()) else null
	if space_state:
		var ray_query = PhysicsRayQueryParameters3D.create(cam_pos, deer_target_pos)
		# Exclude player from blocking ray
		var exclude_rids: Array[RID] = []
		if player is CollisionObject3D:
			exclude_rids.append(player.get_rid())
		ray_query.exclude = exclude_rids
		ray_query.collide_with_areas = false
		ray_query.collide_with_bodies = true
		
		var ray_hit = space_state.intersect_ray(ray_query)
		if ray_hit and ray_hit.collider != deer:
			# Ray was obstructed by a tree, boulder, or terrain!
			_decay_exposure(delta)
			return result
			
	# Flashlight beam is directly hitting deer in the eyes/torso!
	is_currently_illuminated = true
	flashlight_exposure_timer += delta
	result.is_illuminated = true
	result.light_source_pos = cam_pos
	last_light_source_pos = cam_pos
	result.exposure_progress = clamp(flashlight_exposure_timer / flashlight_stun_duration, 0.0, 1.0)
	
	if flashlight_exposure_timer >= flashlight_stun_duration:
		result.must_stun = true
		flashlight_exposure_timer = 0.0
		
	return result

func _decay_exposure(delta: float) -> void:
	is_currently_illuminated = false
	flashlight_exposure_timer = max(0.0, flashlight_exposure_timer - delta * flashlight_decay_rate)

func reset_exposure() -> void:
	flashlight_exposure_timer = 0.0
	is_currently_illuminated = false
