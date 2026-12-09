extends CharacterBody3D

# ==============================================================================
# THE DEER (ОЛЕНЬ) — MASTER CONTROLLER & STATE MACHINE
# Authentic "99 Nights in the Forest" creature AI, quadruped animations,
# light reaction (Campfire & Flashlight Dot Product), darkness spawn, and despawn.
# ==============================================================================

enum State {
	HIDDEN,         # Despawned / lurking in darkness
	OBSERVING,      # Night 1: Watches face-to-face from outside campfire perimeter without attacking
	IDLE_STALKING,  # Prowling campfire perimeter, watching player face-to-face
	CHASING,        # Crawl_Sprint quadruped pursuit
	ATTACKING,      # Savage lunge & claw slash / bite
	STUNNED,        # Light_Stun: stops dead, shields eyes with paw from light, screeches
	FLEEING         # Flee_Run: panic sprint 180° away from light into deep forest
}

@export_group("Speed & Movement Settings")
@export var player_base_speed: float = 4.8         # Player base speed (1.0x)
@export var max_speed_multiplier: float = 1.10     # Max speed cap is strictly 1.1x player speed
@export var min_speed_multiplier: float = 0.45     # Slower stalking speed when closer to player
@export var flee_speed_multiplier: float = 1.35    # Panic sprint speed when fleeing light
@export var attack_range: float = 2.4              # Distance to trigger lunge attack
@export var attack_damage: float = 34.0            # Damage dealt on attack hit (~3 hits kill 100 HP)
@export var attack_cooldown: float = 1.35          # Seconds between attacks
var is_starved_form: bool = false                  # Starved quadruped red-eyed form when campfire extinguished

@export_group("Obstacle Navigation & Jumping")
@export var jump_strength: float = 6.4              # Leap velocity to jump cleanly over rocks
@export var whisker_distance: float = 2.8           # Forward raycast distance for obstacle sensing
@export var whisker_angle_deg: float = 50.0         # Whiskers spread angle for tree avoidance

@export_group("Spawn & Despawn Timers")
## Seconds player must wander in dark outside campfire to trigger deer spawn (~6s)
@export var darkness_wander_spawn_time: float = 6.0
## Spawn distance in studs behind player (45 studs ≈ 12.6-13.5 meters)
@export var spawn_distance_studs: float = 45.0
## Stun face-shield duration before fleeing (1.5 - 2.0s)
@export var stun_duration: float = 1.8
## Panic sprint fleeing duration before despawn (4 - 5s)
@export var flee_duration: float = 4.5
## Flee distance in studs into deep forest (60 - 80 studs ≈ 17 - 22 meters)
@export var flee_distance_studs: float = 70.0

# Node References & Sub-Modules
@onready var visuals: Node3D = $Visuals
@onready var eye_light: OmniLight3D = get_node_or_null("EyeGlow")
@onready var collision_shape: CollisionShape3D = get_node_or_null("CollisionShape3D")

const DeerAnimatorClass = preload("res://scripts/deer_animator.gd")
const DeerLightDetectorClass = preload("res://scripts/deer_light_detector.gd")
const DeerSoundControllerClass = preload("res://scripts/deer_sound_controller.gd")

var animator: Node = null
var light_detector: Node = null
var sound_controller: Node3D = null

# State Machine Variables
var current_state: State = State.HIDDEN
var _darkness_timer: float = 0.0
var _stun_timer: float = 0.0
var _flee_timer: float = 0.0
var _attack_timer: float = 0.0
var _attack_progress: float = 0.0
var _has_dealt_damage: bool = false

var _light_source_pos: Vector3 = Vector3.ZERO
var _flee_direction: Vector3 = Vector3.FORWARD
var _flee_start_pos: Vector3 = Vector3.ZERO

# Obstacle avoidance & jumping state
var _jump_cooldown: float = 0.0
var _obstacle_avoid_bias: float = 0.0
var _avoid_timer: float = 0.0

var _target_player: CharacterBody3D = null
var _campfire: Node3D = null
var _day_night: DayNightCycle = null

var _eye_sclera_materials: Array[StandardMaterial3D] = []
var _eye_pupil_materials: Array[StandardMaterial3D] = []

const METERS_PER_STUD: float = 0.28

static func get_pos(node: Node3D) -> Vector3:
	if not node:
		return Vector3.ZERO
	if not node.is_inside_tree():
		return node.position
	return node.global_position

func _get(property: StringName):
	if animator:
		match property:
			&"_pivot_front_r", &"pivot_front_r": return animator.pivot_front_r
			&"_pivot_front_l", &"pivot_front_l": return animator.pivot_front_l
			&"_pivot_back_r", &"pivot_back_r": return animator.pivot_back_r
			&"_pivot_back_l", &"pivot_back_l": return animator.pivot_back_l
			&"_pivot_head", &"pivot_head": return animator.pivot_head
	return null

func _enter_tree() -> void:
	if not animator:
		_setup_modules()

func _ready() -> void:
	add_to_group("monsters")
	add_to_group("the_deer")
	
	_set_hidden(true)
	
	if not animator:
		_setup_modules()
	_setup_eyes_with_pupils()
	
	_connect_signals_and_targets()
	call_deferred("_connect_signals_and_targets")

func _setup_modules() -> void:
	# 1. Animator Module
	animator = get_node_or_null("DeerAnimator")
	if not animator:
		animator = DeerAnimatorClass.new()
		animator.name = "DeerAnimator"
		add_child(animator)
	animator.setup_rig(self)
	
	# 2. Sound Controller Module
	sound_controller = get_node_or_null("DeerSoundController")
	if not sound_controller:
		sound_controller = DeerSoundControllerClass.new()
		sound_controller.name = "DeerSoundController"
		add_child(sound_controller)
		
	# Connect footstep audio to animator stride cycle
	animator.on_footstep_callback = Callable(sound_controller, "play_footstep")
	
	# 3. Light Detector Module
	light_detector = get_node_or_null("DeerLightDetector")
	if not light_detector:
		light_detector = DeerLightDetectorClass.new()
		light_detector.name = "DeerLightDetector"
		add_child(light_detector)

func _setup_eyes_with_pupils() -> void:
	var sclera_mat = StandardMaterial3D.new()
	sclera_mat.resource_name = "DeerEyeScleraWhite"
	sclera_mat.albedo_color = Color(1.0, 1.0, 1.0)
	sclera_mat.emission_enabled = true
	sclera_mat.emission = Color(1.0, 1.0, 1.0)
	sclera_mat.emission_energy_multiplier = 4.8
	sclera_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_eye_sclera_materials.append(sclera_mat)
	
	var pupil_mat = StandardMaterial3D.new()
	pupil_mat.resource_name = "DeerEyePupilBlack"
	pupil_mat.albedo_color = Color(0.01, 0.01, 0.01)
	pupil_mat.roughness = 0.95
	pupil_mat.emission_enabled = false
	pupil_mat.render_priority = 3
	_eye_pupil_materials.append(pupil_mat)
	
	_apply_materials_to_eyes(self, sclera_mat, pupil_mat)

func _apply_materials_to_eyes(node: Node, sclera: Material, pupil: Material) -> void:
	if node is MeshInstance3D:
		var n_lower = node.name.to_lower()
		if "eyeblackhighlight" in n_lower:
			node.material_override = pupil
		elif "eyewhitehighlight" in n_lower or "righteye" in n_lower or "lefteye" in n_lower:
			node.material_override = sclera
			
	for child in node.get_children():
		_apply_materials_to_eyes(child, sclera, pupil)

func _connect_signals_and_targets() -> void:
	var tree = get_tree() if is_inside_tree() else null
	if not _target_player:
		if tree:
			_target_player = tree.get_first_node_in_group("player") as CharacterBody3D
		if not _target_player and get_parent():
			_target_player = get_parent().get_node_or_null("Player") as CharacterBody3D
		
	if not _campfire:
		if tree:
			_campfire = tree.get_first_node_in_group("campfire")
		if not _campfire and get_parent():
			_campfire = get_parent().get_node_or_null("Campfire")
		
	if not _day_night:
		if tree:
			_day_night = tree.get_first_node_in_group("day_night") as DayNightCycle
		if not _day_night and get_parent():
			_day_night = get_parent().get_node_or_null("DayNightCycle") as DayNightCycle
		
	if _day_night:
		if not _day_night.day_started.is_connected(_on_day_started):
			_day_night.day_started.connect(_on_day_started)
		if not _day_night.night_started.is_connected(_on_night_started):
			_day_night.night_started.connect(_on_night_started)
		if _is_daytime():
			_set_hidden(true)
		else:
			_set_hidden(true) # Wait for darkness wandering trigger to spawn

func _is_daytime() -> bool:
	if not _day_night:
		_connect_signals_and_targets()
	if _day_night:
		if _day_night.has_method("is_night"):
			return not _day_night.is_night()
		return _day_night.is_day
	return false

func _on_day_started(_day_num: int) -> void:
	# Dawn has broken! Blinding morning light forces deer into panic retreat
	if current_state != State.HIDDEN:
		_light_source_pos = global_position + Vector3(0, 0.5, 0)
		_trigger_light_stun(_light_source_pos) # Stunned by sky dawn, then flees into woods
	else:
		_set_hidden(true)

func _on_night_started(_day_num: int) -> void:
	_darkness_timer = 0.0
	var phys_cycle = 1
	if _day_night and "physical_cycle_count" in _day_night:
		phys_cycle = _day_night.physical_cycle_count

	if phys_cycle == 1:
		_spawn_observing_night_1()
	else:
		_set_hidden(true) # Lurking until player wanders into the dark

func _spawn_observing_night_1() -> void:
	if not _campfire:
		_connect_signals_and_targets()
	var camp_pos = get_pos(_campfire)
	var safe_radius = light_detector.get_safe_radius_meters() if light_detector else 9.8

	var angle = randf_range(0.0, TAU)
	var spawn_pos = camp_pos + Vector3(cos(angle), 0, sin(angle)) * (safe_radius + 2.0)
	spawn_pos.y = 0.0
	position = spawn_pos
	if is_inside_tree():
		global_position = spawn_pos

	var to_camp = (camp_pos - spawn_pos)
	to_camp.y = 0.0
	if to_camp.length() > 0.1:
		rotation.y = atan2(to_camp.x, to_camp.z)

	_set_hidden(false)
	current_state = State.OBSERVING
	print("TheDeer: Night 1 — Observing from campfire perimeter (does not attack).")

func _set_hidden(hidden: bool) -> void:
	if hidden:
		current_state = State.HIDDEN
		visible = false
		if collision_shape:
			collision_shape.disabled = true
		if eye_light:
			eye_light.visible = false
		velocity = Vector3.ZERO
		if light_detector:
			light_detector.reset_exposure()
	else:
		visible = true
		if collision_shape:
			collision_shape.disabled = false
		if eye_light:
			eye_light.visible = true

# ==============================================================================
# MAIN PROCESS: SPAWN CYCLE, EYE GLOW, ANIMATION BLENDS
# ==============================================================================
func _process(delta: float) -> void:
	_check_darkness_spawn(delta)
	
	if current_state == State.HIDDEN and velocity.length() < 0.1:
		return
		
	# Attack timer cooldown
	if _attack_timer > 0.0:
		_attack_timer -= delta
		
	# Pulsing ominous eye glow
	if eye_light and eye_light.visible:
		var pulse_speed = 3.2 if current_state == State.CHASING else 1.8
		eye_light.light_energy = 1.9 + sin(Time.get_ticks_msec() * 0.001 * pulse_speed) * 0.6
		
	# Update animation track per state
	match current_state:
		State.CHASING:
			if animator:
				animator.play_crawl_sprint(delta, velocity.length())
		State.ATTACKING:
			if animator:
				animator.play_attack(delta, _attack_progress)
		State.STUNNED:
			if animator:
				animator.play_shield_face(delta, _stun_timer)
		State.FLEEING:
			if animator:
				animator.play_flee_run(delta, velocity.length())
		State.OBSERVING, State.IDLE_STALKING, State.HIDDEN:
			if velocity.length() > 0.2:
				if animator:
					animator.play_crawl_sprint(delta, velocity.length())
			else:
				if animator:
					animator.play_idle_breath(delta)

# ==============================================================================
# DARKNESS WANDERING SPAWN MECHANIC
# If player wanders in darkness outside campfire > 6 seconds, deer materializes
# ~45 studs behind player with breaking branches and glowing eyes!
# ==============================================================================
func _check_darkness_spawn(delta: float) -> void:
	if current_state != State.HIDDEN:
		return
		
	# Daytime check: Deer NEVER spawns in daylight
	if _is_daytime():
		_darkness_timer = 0.0
		return
			
	if not _target_player:
		_connect_signals_and_targets()
		
	if not _target_player:
		_darkness_timer = 0.0
		return
		
	# Check if player is outside safe campfire radius
	var safe_radius = light_detector.get_safe_radius_meters() if light_detector else 9.8
	var p_pos = get_pos(_target_player)
	var camp_pos = get_pos(_campfire)
	camp_pos.y = p_pos.y
	var player_dist_to_fire = p_pos.distance_to(camp_pos)
	
	var is_fire_lit = true
	if _campfire and "is_lit" in _campfire:
		is_fire_lit = _campfire.is_lit
		
	if player_dist_to_fire >= safe_radius or not is_fire_lit:
		# Player is wandering unprotected in the dark!
		_darkness_timer += delta
		if _darkness_timer >= darkness_wander_spawn_time:
			_spawn_behind_player()
	else:
		# Player retreated safely inside campfire light
		_darkness_timer = max(0.0, _darkness_timer - delta * 2.5)

func _spawn_behind_player() -> void:
	if not _target_player:
		_connect_signals_and_targets()
	if not _target_player:
		return
		
	_darkness_timer = 0.0
	
	# Spawn ~45 studs (~12.6 - 13.5m) behind the player's facing direction
	var p_pos = get_pos(_target_player)
	var p_basis = _target_player.global_transform.basis if _target_player.is_inside_tree() else _target_player.transform.basis
	var player_forward = -p_basis.z.normalized()
	var spawn_dist_m = spawn_distance_studs * METERS_PER_STUD
	
	# Calculate spawn point behind player + slight random lateral dispersion
	var spawn_pos = p_pos - player_forward * spawn_dist_m
	spawn_pos.x += randf_range(-2.0, 2.0)
	spawn_pos.z += randf_range(-2.0, 2.0)
	spawn_pos.y = 0.0
	
	position = spawn_pos
	if is_inside_tree():
		global_position = spawn_pos
	
	# Play snap of thick tree branches breaking in darkness
	if sound_controller:
		sound_controller.play_branch_snap()
		
	# Materialize creature
	_set_hidden(false)
	
	# Face directly at player
	var my_pos = get_pos(self)
	var to_player = (p_pos - my_pos)
	to_player.y = 0.0
	if to_player.length() > 0.1:
		rotation.y = atan2(to_player.x, to_player.z)
		
	# Enter aggressive quadruped chase!
	current_state = State.CHASING

# ==============================================================================
# PHYSICS & STATE MACHINE
# ==============================================================================
func _physics_process(delta: float) -> void:
	if current_state == State.HIDDEN:
		return
		
	# Daytime check: Deer must NEVER chase or prowl during the day!
	if _is_daytime():
		if current_state != State.HIDDEN and current_state != State.FLEEING:
			_transition_to_flee()
		elif current_state == State.HIDDEN:
			velocity = Vector3.ZERO
			return
			
	# Cooldowns
	if _jump_cooldown > 0.0:
		_jump_cooldown -= delta
	if _avoid_timer > 0.0:
		_avoid_timer -= delta
		
	# Apply gravity
	if not is_on_floor():
		velocity.y -= 9.8 * delta
	elif velocity.y < 0.0:
		velocity.y = 0.0
		
	# Starved form check when campfire burns out during Night 2+
	var phys_cycle = 1
	if _day_night and "physical_cycle_count" in _day_night:
		phys_cycle = _day_night.physical_cycle_count
	var is_fire_lit = _campfire.is_lit if (_campfire and "is_lit" in _campfire) else true
	if not _is_daytime() and phys_cycle >= 2 and not is_fire_lit:
		if not is_starved_form:
			set_starved_form(true)
	elif is_fire_lit and is_starved_form:
		set_starved_form(false)

	# Light Blinding Check (Flashlight & Campfire)
	_check_light_triggers(delta)
	
	match current_state:
		State.OBSERVING:
			_physics_observing(delta)
		State.CHASING:
			_physics_chasing(delta)
		State.ATTACKING:
			_physics_attacking(delta)
		State.STUNNED:
			_physics_stunned(delta)
		State.FLEEING:
			_physics_fleeing(delta)
		State.IDLE_STALKING:
			_physics_idle_stalking(delta)
			
	if is_inside_tree() and get_world_3d() != null:
		move_and_slide()
		_post_slide_obstacle_reaction(delta)
	else:
		position += velocity * delta

# ==============================================================================
# LIGHT BLINDING DETECTION & TRIGGER
# ==============================================================================
func _check_light_triggers(delta: float) -> void:
	# Do not trigger stun if already stunned or fleeing
	if current_state == State.STUNNED or current_state == State.FLEEING:
		return
		
	if not light_detector:
		return
		
	# 1. Check Campfire Threat
	var camp_res = light_detector.check_campfire_threat(self, _campfire, _target_player)
	if camp_res.must_stun:
		_trigger_light_stun(camp_res.light_source_pos)
		return
		
	# 2. Check Player Flashlight Dot Product & Raycast (1.5-2.0s exposure)
	var flash_res = light_detector.check_flashlight_exposure(delta, self, _target_player)
	if flash_res.must_stun:
		_trigger_light_stun(flash_res.light_source_pos)
		return

func _trigger_light_stun(source_pos: Vector3) -> void:
	current_state = State.STUNNED
	velocity = Vector3.ZERO
	_stun_timer = 0.0
	_light_source_pos = source_pos
	
	if sound_controller:
		sound_controller.play_screech()
		
	if light_detector:
		light_detector.reset_exposure()

# ==============================================================================
# STATE PHYSICS IMPLEMENTATIONS
# ==============================================================================
func _physics_chasing(delta: float) -> void:
	if _is_daytime():
		_transition_to_flee()
		return
		
	if not _target_player:
		current_state = State.IDLE_STALKING
		return
		
	var p_pos = _target_player.global_position if _target_player.is_inside_tree() else _target_player.position
	var my_pos = global_position if is_inside_tree() else position
	var to_player = (p_pos - my_pos)
	to_player.y = 0.0
	var dist = to_player.length()
	var dir = to_player.normalized()
	
	# Check Attack Trigger
	if dist <= attack_range and _attack_timer <= 0.0:
		current_state = State.ATTACKING
		_attack_progress = 0.0
		_has_dealt_damage = false
		if sound_controller:
			sound_controller.play_attack_slash()
		return
		
	# Quadruped Sprint Speed (Strictly capped at max 1.1x player speed)
	var dist_factor = clamp((dist - 3.5) / 20.0, 0.0, 1.0)
	var speed_mult = lerp(min_speed_multiplier, max_speed_multiplier, dist_factor)
	var actual_speed = player_base_speed * speed_mult
	
	# Obstacle handling: leap rocks, steer whiskers around trees
	var steer_dir = _detect_and_handle_obstacles(delta, dir, actual_speed)
	
	# Smoothly rotate head-on towards movement direction
	var target_rot = atan2(steer_dir.x, steer_dir.z)
	rotation.y = lerp_angle(rotation.y, target_rot, delta * 9.0)
	
	velocity.x = steer_dir.x * actual_speed
	velocity.z = steer_dir.z * actual_speed

func set_starved_form(starved: bool) -> void:
	if is_starved_form == starved:
		return
	is_starved_form = starved
	if is_starved_form:
		attack_damage = 48.0 # DEER_STARVED_DAMAGE
		max_speed_multiplier = 1.35 # DEER_STARVED_SPEED_MULT
		if eye_light:
			eye_light.light_color = Color(1.0, 0.05, 0.05) # Blood red eyes
		for mat in _eye_sclera_materials:
			mat.emission = Color(1.0, 0.05, 0.05)
		if sound_controller and sound_controller.has_method("play_growl"):
			sound_controller.play_growl()
		var tree = get_tree() if is_inside_tree() else null
		var p = tree.get_first_node_in_group("player") if tree else null
		if p and p.has_method("show_hud_warning"):
			p.show_hud_warning("🩸 Олень почуял тьму! Голодная форма пробудилась!", 4.0)
		print("TheDeer: Starved form activated! (Red eyes, 48 dmg, 1.35x speed)")
	else:
		attack_damage = 34.0
		max_speed_multiplier = 1.10
		if eye_light:
			eye_light.light_color = Color(1.0, 1.0, 1.0)
		for mat in _eye_sclera_materials:
			mat.emission = Color(1.0, 1.0, 1.0)
		print("TheDeer: Returned to normal form.")

func _physics_observing(delta: float) -> void:
	if _is_daytime():
		_transition_to_flee()
		return

	var target_pos = get_pos(_target_player) if _target_player else get_pos(_campfire)
	var my_pos = global_position if is_inside_tree() else position
	var to_target = (target_pos - my_pos)
	to_target.y = 0.0
	if to_target.length() > 0.5:
		rotation.y = lerp_angle(rotation.y, atan2(to_target.x, to_target.z), delta * 4.0)

	velocity.x = move_toward(velocity.x, 0.0, delta * 5.0)
	velocity.z = move_toward(velocity.z, 0.0, delta * 5.0)

func _physics_attacking(delta: float) -> void:
	# Check if target player moved into safe lit campfire radius!
	if _target_player and _campfire:
		var p_pos = _target_player.global_position if _target_player.is_inside_tree() else _target_player.position
		var c_pos = _campfire.global_position if _campfire.is_inside_tree() else _campfire.position
		c_pos.y = p_pos.y
		var safe_rad = light_detector.get_safe_radius_meters() if light_detector else 9.8
		var is_lit = _campfire.is_lit if "is_lit" in _campfire else false
		if is_lit and p_pos.distance_to(c_pos) < safe_rad:
			# Target reached safe zone! Abort lunge immediately before contact!
			_has_dealt_damage = false
			_attack_progress = 0.0
			current_state = State.IDLE_STALKING
			return

	# Slow forward momentum during lunge
	velocity.x = move_toward(velocity.x, 0.0, delta * 8.0)
	velocity.z = move_toward(velocity.z, 0.0, delta * 8.0)
	
	_attack_progress += delta * 2.2 # Attack animation duration ≈ 0.45s
	
	# Impact frame (claw slash connects)
	if _attack_progress >= 0.45 and not _has_dealt_damage:
		_has_dealt_damage = true
		if _target_player and _target_player.has_method("take_damage"):
			_target_player.take_damage(attack_damage, true, "Олень")
			
	if _attack_progress >= 1.0:
		_attack_timer = attack_cooldown
		current_state = State.CHASING

func _physics_stunned(delta: float) -> void:
	# WalkSpeed = 0 (instant halt)
	velocity.x = 0.0
	velocity.z = 0.0
	
	_stun_timer += delta
	
	# Turn slightly towards light source to shield eyes directly
	var my_pos = global_position if is_inside_tree() else position
	var to_light = (_light_source_pos - my_pos)
	to_light.y = 0.0
	if to_light.length() > 0.1:
		var target_rot = atan2(to_light.x, to_light.z)
		rotation.y = lerp_angle(rotation.y, target_rot, delta * 5.0)
		
	# After 1.5 - 2.0s of Shield_Face, turn 180° away and panic sprint into forest!
	if _stun_timer >= stun_duration:
		_transition_to_flee()

func _transition_to_flee() -> void:
	# Calculate 180° opposite direction away from light source or campfire/player
	var my_pos = global_position if is_inside_tree() else position
	var flee_from = _light_source_pos
	if flee_from == Vector3.ZERO:
		if _campfire:
			flee_from = get_pos(_campfire)
		elif _target_player:
			flee_from = get_pos(_target_player)
		else:
			flee_from = Vector3.ZERO
			
	var flee_dir = (my_pos - flee_from)
	flee_dir.y = 0.0
	if flee_dir.length_squared() < 0.1:
		flee_dir = -transform.basis.z
		flee_dir.y = 0.0
		if flee_dir.length_squared() < 0.1:
			flee_dir = Vector3(1, 0, 1)
		
	_flee_direction = flee_dir.normalized()
	_flee_start_pos = my_pos
	_flee_timer = 0.0
	current_state = State.FLEEING

func _physics_fleeing(delta: float) -> void:
	_flee_timer += delta
	
	# Panic sprint speed with obstacle avoidance
	var flee_speed = player_base_speed * flee_speed_multiplier
	var steer_dir = _detect_and_handle_obstacles(delta, _flee_direction, flee_speed)
	
	# Smoothly orient in flee direction
	var target_rot = atan2(steer_dir.x, steer_dir.z)
	rotation.y = lerp_angle(rotation.y, target_rot, delta * 8.0)
	
	velocity.x = steer_dir.x * flee_speed
	velocity.z = steer_dir.z * flee_speed
	
	# Despawn conditions: 4-5 seconds of continuous fleeing OR 60-80 studs traveled
	var my_pos = global_position if is_inside_tree() else position
	var fled_dist = my_pos.distance_to(_flee_start_pos)
	var max_flee_dist = flee_distance_studs * METERS_PER_STUD
	
	if _flee_timer >= flee_duration or fled_dist >= max_flee_dist or my_pos.length() > 70.0:
		_set_hidden(true)

func _physics_idle_stalking(delta: float) -> void:
	if _is_daytime():
		_transition_to_flee()
		return
		
	if not _target_player:
		_connect_signals_and_targets()
	if not _target_player or not _campfire:
		velocity.x = move_toward(velocity.x, 0.0, delta * 6.0)
		velocity.z = move_toward(velocity.z, 0.0, delta * 6.0)
		return
		
	var safe_radius = light_detector.get_safe_radius_meters() if light_detector else 9.8
	var p_pos = _target_player.global_position if _target_player.is_inside_tree() else _target_player.position
	var camp_pos = _campfire.global_position if _campfire.is_inside_tree() else _campfire.position
	var my_pos = global_position if is_inside_tree() else position
	
	var p_dist_fire = p_pos.distance_to(camp_pos)
	
	# If player leaves campfire safe zone, chase them (night only!)
	if p_dist_fire >= safe_radius:
		if _is_daytime():
			_transition_to_flee()
		else:
			current_state = State.CHASING
		return
		
	# Stalk near the light perimeter watching player face-to-face
	var my_dist_fire = my_pos.distance_to(camp_pos)
	var target_dist_fire = safe_radius + 1.2
	
	if my_dist_fire > target_dist_fire + 0.4:
		var dir_to_fire = (camp_pos - my_pos).normalized()
		dir_to_fire.y = 0.0
		velocity.x = dir_to_fire.x * 3.5
		velocity.z = dir_to_fire.z * 3.5
		
		var to_player = (p_pos - my_pos)
		to_player.y = 0.0
		if to_player.length() > 0.5:
			rotation.y = lerp_angle(rotation.y, atan2(to_player.x, to_player.z), delta * 5.0)
	else:
		velocity.x = move_toward(velocity.x, 0.0, delta * 6.0)
		velocity.z = move_toward(velocity.z, 0.0, delta * 6.0)
		
		var to_player = (p_pos - my_pos)
		to_player.y = 0.0
		if to_player.length() > 0.5:
			rotation.y = lerp_angle(rotation.y, atan2(to_player.x, to_player.z), delta * 5.0)

# ==============================================================================
# OBSTACLE NAVIGATION & JUMPING IMPLEMENTATION
# Automatically hops over rocks and whisker-steers around trees/obstacles
# ==============================================================================
func _detect_and_handle_obstacles(delta: float, desired_dir: Vector3, _speed: float) -> Vector3:
	if not is_inside_tree() or get_world_3d() == null:
		return desired_dir
		
	var space = get_world_3d().direct_space_state
	if not space:
		return desired_dir
		
	var my_pos = global_position
	var flat_dir = desired_dir
	flat_dir.y = 0.0
	if flat_dir.length_squared() < 0.01:
		return desired_dir
	flat_dir = flat_dir.normalized()
	
	var my_rid = get_rid()
	var ray_dist = whisker_distance
	
	# Low ray: at rock/knee height (Y = 0.45m)
	var low_from = my_pos + Vector3(0, 0.45, 0)
	var low_to = low_from + flat_dir * ray_dist
	var low_q = PhysicsRayQueryParameters3D.create(low_from, low_to)
	low_q.exclude = [my_rid]
	var low_hit = space.intersect_ray(low_q)
	
	# High ray: at chest/tree trunk height (Y = 1.85m)
	var high_from = my_pos + Vector3(0, 1.85, 0)
	var high_to = high_from + flat_dir * (ray_dist + 0.3)
	var high_q = PhysicsRayQueryParameters3D.create(high_from, high_to)
	high_q.exclude = [my_rid]
	var high_hit = space.intersect_ray(high_q)
	
	# Check for rock / low obstacle ahead
	if not low_hit.is_empty():
		var collider = low_hit.collider
		var c_name = collider.name.to_lower() if collider else ""
		var is_rock = "rock" in c_name or "stone" in c_name or "boulder" in c_name or "pebble" in c_name
		
		# If high ray is completely clear OR collider is explicitly a rock:
		if (high_hit.is_empty() or is_rock) and collider != _target_player:
			# Low obstacle / rock! Jump cleanly over it!
			if is_on_floor() and _jump_cooldown <= 0.0:
				velocity.y = jump_strength
				_jump_cooldown = 0.45
			# Continue forward over the rock
			return flat_dir
			
	# If high ray hits something OR low ray hit a tree/tall obstacle:
	if not high_hit.is_empty() or (not low_hit.is_empty() and low_hit.collider != _target_player):
		var obs_hit = high_hit if not high_hit.is_empty() else low_hit
		var collider = obs_hit.collider
		if collider and collider != _target_player:
			# Whisker checks: cast rays at -angle and +angle to steer around tree trunk
			var angle_rad = deg_to_rad(whisker_angle_deg)
			var left_dir = flat_dir.rotated(Vector3.UP, angle_rad)
			var right_dir = flat_dir.rotated(Vector3.UP, -angle_rad)
			
			var left_q = PhysicsRayQueryParameters3D.create(high_from, high_from + left_dir * ray_dist)
			left_q.exclude = [my_rid]
			var left_hit = space.intersect_ray(left_q)
			
			var right_q = PhysicsRayQueryParameters3D.create(high_from, high_from + right_dir * ray_dist)
			right_q.exclude = [my_rid]
			var right_hit = space.intersect_ray(right_q)
			
			if left_hit.is_empty() and not right_hit.is_empty():
				_obstacle_avoid_bias = 1.0 # steer left
				_avoid_timer = 0.5
			elif right_hit.is_empty() and not left_hit.is_empty():
				_obstacle_avoid_bias = -1.0 # steer right
				_avoid_timer = 0.5
			elif _avoid_timer <= 0.0:
				# Decide based on obstacle normal tangent
				var hit_norm = obs_hit.normal
				var tangent = Vector3(-hit_norm.z, 0.0, hit_norm.x).normalized()
				if tangent.dot(flat_dir) < 0.0:
					tangent = -tangent
				if tangent.cross(flat_dir).y > 0.0:
					_obstacle_avoid_bias = 1.0
				else:
					_obstacle_avoid_bias = -1.0
				_avoid_timer = 0.5
				
			var chosen_dir = left_dir if _obstacle_avoid_bias > 0.0 else right_dir
			return chosen_dir.normalized()
			
	if _avoid_timer <= 0.0:
		_obstacle_avoid_bias = 0.0
	return flat_dir

func _post_slide_obstacle_reaction(delta: float) -> void:
	var col_count = get_slide_collision_count()
	if col_count == 0:
		return
		
	var my_forward = -transform.basis.z.normalized()
	my_forward.y = 0.0
	var my_pos = global_position
	
	for i in range(col_count):
		var col = get_slide_collision(i)
		var collider = col.get_collider()
		if not collider or collider == _target_player:
			continue
			
		var normal = col.get_normal()
		# Ignore ground / floor collisions
		if normal.y > 0.65:
			continue
			
		# Check if collision is in our moving direction
		if normal.dot(my_forward) > 0.2:
			continue
			
		var c_name = collider.name.to_lower()
		var is_rock = "rock" in c_name or "stone" in c_name or "boulder" in c_name or "pebble" in c_name
		
		# If name doesn't specify rock, check height above collision point
		if not is_rock:
			var space = get_world_3d().direct_space_state
			if space:
				var probe_from = my_pos + Vector3(0, 1.6, 0)
				var probe_to = probe_from - normal * 1.6
				var probe_q = PhysicsRayQueryParameters3D.create(probe_from, probe_to)
				probe_q.exclude = [get_rid()]
				var probe_res = space.intersect_ray(probe_q)
				if probe_res.is_empty():
					is_rock = true
					
		if is_rock:
			# Rock collision: jump over rock!
			if is_on_floor() and _jump_cooldown <= 0.0:
				velocity.y = jump_strength
				_jump_cooldown = 0.4
				# Add leap forward impulse
				if my_forward.length_squared() > 0.05:
					velocity += my_forward * 2.2
		else:
			# Tree / tall obstacle collision: wrap and steer along tangent around tree
			var tangent = Vector3(-normal.z, 0.0, normal.x).normalized()
			if tangent.dot(my_forward) < 0.0:
				tangent = -tangent
				
			var cur_spd = velocity.length()
			var base_spd = max(cur_spd, player_base_speed * max_speed_multiplier)
			
			# Slide along tangent + slight outward push from trunk
			var steer_vec = (tangent * 0.85 + normal * 0.25).normalized()
			velocity.x = steer_vec.x * base_spd
			velocity.z = steer_vec.z * base_spd
			
			# Orient body towards tangent direction
			var target_rot = atan2(steer_vec.x, steer_vec.z)
			rotation.y = lerp_angle(rotation.y, target_rot, delta * 14.0)
			_obstacle_avoid_bias = 1.0 if tangent.cross(my_forward).y > 0.0 else -1.0
			_avoid_timer = 0.4
