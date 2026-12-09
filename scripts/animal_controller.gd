extends CharacterBody3D
class_name AnimalController

# ==============================================================================
# ANIMAL AI CONTROLLER («Кролик, волк, альфа-волк и медведь»)
# Profiles & Stats from Wiki / GameBalance:
# • Кролик (Rabbit): 15 HP, убегает от игрока, оставляет сырой кусочек мяса и лапку (лапка 45%)
# • Волк (Wolf): 45 HP, сближается, кусает на 18 урона, оставляет стейк и шкуру волка
# • Альфа-волк (Alpha Wolf): 85 HP, синие отметины, 28 урона, шкура альфа-волка
# • Медведь (Bear): 160 HP, крупный, 42 урона, медвежья шкура
#
# Safe zone: Горящий костёр прекращает обычную погоню диких животных!
# ==============================================================================

signal animal_died(animal_type: String, loot: Array)

enum AnimalType { RABBIT, WOLF, ALPHA_WOLF, BEAR }
enum State { IDLE, WANDER, FLEE, CHASE, ATTACK }

@export var animal_type: String = "rabbit" # "rabbit", "wolf", "alpha_wolf", "bear"
var current_state: State = State.IDLE

var max_hp: float = 15.0
var hp: float = 15.0
var move_speed: float = 5.5
var attack_damage: float = 0.0
var attack_cooldown: float = 1.4
var _attack_timer: float = 0.0
var is_dead: bool = false

var _target_player: Node3D = null
var _campfire: Node3D = null
var _wander_dir: Vector3 = Vector3.ZERO
var _wander_timer: float = 0.0

func _ready() -> void:
	add_to_group("animals")
	_calibrate_profile()
	_build_visuals()

func _calibrate_profile() -> void:
	var gb = load("res://scripts/game_balance.gd")
	var stats = {}
	if gb and "ANIMAL_STATS" in gb and gb.ANIMAL_STATS.has(animal_type):
		stats = gb.ANIMAL_STATS[animal_type]

	match animal_type:
		"wolf":
			max_hp = stats.get("hp", 45.0)
			move_speed = stats.get("speed", 6.8)
			attack_damage = stats.get("damage", 18.0)
			add_to_group("predators")
		"alpha_wolf":
			max_hp = stats.get("hp", 85.0)
			move_speed = stats.get("speed", 7.4)
			attack_damage = stats.get("damage", 28.0)
			add_to_group("predators")
		"bear":
			max_hp = stats.get("hp", 160.0)
			move_speed = stats.get("speed", 6.2)
			attack_damage = stats.get("damage", 42.0)
			add_to_group("predators")
		_: # "rabbit"
			animal_type = "rabbit"
			max_hp = stats.get("hp", 15.0)
			move_speed = stats.get("speed", 5.5)
			attack_damage = 0.0
			add_to_group("prey")

	hp = max_hp

func _build_visuals() -> void:
	if find_child("AnimalModel", false, false):
		return

	var root = Node3D.new()
	root.name = "AnimalModel"
	add_child(root)

	var mat = StandardMaterial3D.new()
	var body_mesh = BoxMesh.new()

	match animal_type:
		"wolf":
			mat.albedo_color = Color(0.35, 0.35, 0.38) # Gray fur
			body_mesh.size = Vector3(0.55, 0.65, 1.1)
		"alpha_wolf":
			mat.albedo_color = Color(0.20, 0.25, 0.40) # Dark blue markings
			body_mesh.size = Vector3(0.65, 0.75, 1.25)
		"bear":
			mat.albedo_color = Color(0.28, 0.18, 0.12) # Brown grizzly fur
			body_mesh.size = Vector3(0.95, 1.10, 1.65)
		_: # rabbit
			mat.albedo_color = Color(0.85, 0.85, 0.82) # Soft cream fur
			body_mesh.size = Vector3(0.32, 0.30, 0.42)

	var m_inst = MeshInstance3D.new()
	m_inst.mesh = body_mesh
	m_inst.material_override = mat
	m_inst.position = Vector3(0, body_mesh.size.y * 0.5, 0)
	root.add_child(m_inst)

	var col = CollisionShape3D.new()
	var box_col = BoxShape3D.new()
	box_col.size = body_mesh.size
	col.shape = box_col
	col.position = m_inst.position
	add_child(col)

func _physics_process(delta: float) -> void:
	if is_dead:
		return

	if not is_on_floor():
		velocity.y -= 9.8 * delta
	else:
		velocity.y = 0.0

	if _attack_timer > 0.0:
		_attack_timer -= delta

	_find_targets()

	match current_state:
		State.IDLE, State.WANDER:
			_process_wander(delta)
		State.FLEE:
			_process_flee(delta)
		State.CHASE:
			_process_chase(delta)
		State.ATTACK:
			_process_attack(delta)

	if is_inside_tree() and get_world_3d():
		move_and_slide()

func _find_targets() -> void:
	if not _target_player and is_inside_tree():
		_target_player = get_tree().get_first_node_in_group("player") as Node3D
	if not _campfire and is_inside_tree():
		_campfire = get_tree().get_first_node_in_group("campfire") as Node3D

func _process_wander(delta: float) -> void:
	_wander_timer -= delta
	if _wander_timer <= 0.0:
		_wander_timer = randf_range(2.0, 5.0)
		if randf() < 0.4:
			velocity.x = 0.0
			velocity.z = 0.0
			current_state = State.IDLE
		else:
			var ang = randf_range(0, TAU)
			_wander_dir = Vector3(cos(ang), 0, sin(ang))
			current_state = State.WANDER

	if current_state == State.WANDER:
		velocity.x = _wander_dir.x * (move_speed * 0.4)
		velocity.z = _wander_dir.z * (move_speed * 0.4)
		rotation.y = atan2(_wander_dir.x, _wander_dir.z)

	# Prey checks for nearby player to flee
	if animal_type == "rabbit" and _target_player:
		var p_pos = _target_player.global_position if _target_player.is_inside_tree() else _target_player.position
		var my_pos = global_position if is_inside_tree() else position
		if my_pos.distance_to(p_pos) < 8.0:
			current_state = State.FLEE
	# Predators check for nearby player to hunt
	elif animal_type != "rabbit" and _target_player:
		var p_pos = _target_player.global_position if _target_player.is_inside_tree() else _target_player.position
		var my_pos = global_position if is_inside_tree() else position
		if my_pos.distance_to(p_pos) < 14.0:
			current_state = State.CHASE

func _process_flee(_delta: float) -> void:
	if not _target_player:
		current_state = State.IDLE
		return

	var p_pos = _target_player.global_position if _target_player.is_inside_tree() else _target_player.position
	var my_pos = global_position if is_inside_tree() else position
	var away = (my_pos - p_pos)
	away.y = 0.0
	if away.length() > 14.0:
		current_state = State.IDLE
		return

	var dir = away.normalized()
	velocity.x = dir.x * move_speed
	velocity.z = dir.z * move_speed
	rotation.y = atan2(dir.x, dir.z)

func _process_chase(delta: float) -> void:
	if not _target_player:
		current_state = State.IDLE
		return

	# Campfire safe zone check: wild animals NEVER pursue player into campfire safe zone!
	if _campfire and "is_lit" in _campfire and _campfire.is_lit:
		var camp_pos = _campfire.global_position if _campfire.is_inside_tree() else _campfire.position
		var p_pos = _target_player.global_position if _target_player.is_inside_tree() else _target_player.position
		camp_pos.y = p_pos.y
		if p_pos.distance_to(camp_pos) <= 10.0:
			# Player entered safe zone! Stop chase and flee
			current_state = State.FLEE
			return

	var p_pos = _target_player.global_position if _target_player.is_inside_tree() else _target_player.position
	var my_pos = global_position if is_inside_tree() else position
	var to_p = (p_pos - my_pos)
	to_p.y = 0.0
	var dist = to_p.length()

	if dist > 20.0:
		current_state = State.IDLE
		return

	if dist <= 2.2 and _attack_timer <= 0.0:
		current_state = State.ATTACK
		return

	var dir = to_p.normalized()
	velocity.x = dir.x * move_speed
	velocity.z = dir.z * move_speed
	rotation.y = lerp_angle(rotation.y, atan2(dir.x, dir.z), delta * 8.0)

func _process_attack(_delta: float) -> void:
	velocity.x = 0.0
	velocity.z = 0.0
	if _target_player and _target_player.has_method("take_damage"):
		var cause = "Медведь" if animal_type == "bear" else ("Альфа-волк" if animal_type == "alpha_wolf" else "Волк")
		_target_player.take_damage(attack_damage, true, cause)
	_attack_timer = attack_cooldown
	current_state = State.CHASE

func take_damage(amount: float, _is_crit: bool = false, _attacker: Node = null) -> void:
	if is_dead:
		return
	hp -= amount
	if hp <= 0.0:
		die()
	elif animal_type == "rabbit":
		current_state = State.FLEE
	else:
		current_state = State.CHASE

func die() -> void:
	if is_dead:
		return
	is_dead = true
	var dropped: Array = []
	var parent_map = get_parent() if get_parent() else get_tree().current_scene
	var spawn_pos = global_position + Vector3(0, 0.2, 0)

	# Loot spawn
	var MeatClass = load("res://scripts/meat_item.gd")
	if MeatClass:
		var meat = MeatClass.new()
		meat.food_type = "raw_steak" if animal_type in ["wolf", "alpha_wolf", "bear"] else "raw_morsel"
		meat.position = spawn_pos
		parent_map.add_child(meat)
		dropped.append(meat.food_type)

	# Trophy drops (paw / pelt)
	var TrophyClass = load("res://scripts/trophy_item.gd")
	if TrophyClass:
		var trophy_id = ""
		match animal_type:
			"rabbit":
				if randf() <= 0.45:
					trophy_id = "rabbit_paw"
			"wolf":
				trophy_id = "wolf_pelt"
			"alpha_wolf":
				trophy_id = "alpha_wolf_pelt"
			"bear":
				trophy_id = "bear_pelt"
		if trophy_id != "":
			var tr = TrophyClass.new()
			tr.trophy_type = trophy_id
			tr.position = spawn_pos + Vector3(0.2, 0.1, 0.2)
			parent_map.add_child(tr)
			dropped.append(trophy_id)

	emit_signal("animal_died", animal_type, dropped)
	print("AnimalController: %s died! Dropped loot: %s" % [animal_type, str(dropped)])
	queue_free()
