extends Node
class_name StateMachine

@export var entity : CharacterBody2D
@export var nav_agent : NavigationAgent2D
@export_range(250.0, 1000.0, 1.0) var attack_dist : float = 500.0 #This distance is by pixels.
@export_range(1.0, 10.0, 0.1) var idle_weight : float = 2.5 #Weight for idle behavior priority.
@export_enum("Player","Enemy") var team_type = "Player"

enum State { IDLE, ATTACKING, MOVING, FOLLOWING }
var current_state : State = State.IDLE
var current_target : Node2D = null
var move_target_pos : Vector2 = Vector2.ZERO
var last_target_time : float = 0.0
var target_check_interval : float = 0.5
func _attack_moving(target_pos : Vector2) -> void:
	if not entity: return
	if not nav_agent: return

	current_state = State.ATTACKING
	move_target_pos = target_pos
	
	var distance_to_target = entity.global_position.distance_to(target_pos)
	
	if distance_to_target > attack_dist:
		nav_agent.target_position = target_pos
		if nav_agent.is_navigation_finished():
			entity.direction = (target_pos - entity.global_position).normalized()
		else:
			entity.direction = nav_agent.get_next_path_position().direction_to(entity.global_position) * -1
	else:
		entity.direction = Vector2()
		if entity.has_method("_attack_target"):
			entity._attack_target(current_target)
		elif entity.weapon_component:
			entity.weapon_component.target_pos = target_pos
			#entity.weapon_component._shoot_thing()
	return

func _moving(target_pos : Vector2) -> void:
	if not entity: return
	if not nav_agent: return

	current_state = State.MOVING
	move_target_pos = target_pos
	
	var distance_to_target = entity.global_position.distance_to(target_pos)
	
	if distance_to_target > 10.0:  # Stop when close enough
		nav_agent.target_position = target_pos
		if nav_agent.is_navigation_finished():
			entity.direction = (target_pos - entity.global_position).normalized()
		else:
			entity.direction = nav_agent.get_next_path_position().direction_to(entity.global_position) * -1
	else:
		entity.direction = Vector2()
		current_state = State.IDLE
	return

func _ready() -> void:
	if entity and nav_agent:
		nav_agent.velocity_computed.connect(_on_velocity_computed)
		last_target_time = Time.get_time_dict_from_system().hour * 3600 + Time.get_time_dict_from_system().minute * 60 + Time.get_time_dict_from_system().second

func _physics_process(_delta: float) -> void:
	if not entity or not nav_agent:
		return
	
	# Update navigation
	if current_state == State.ATTACKING or current_state == State.MOVING:
		if nav_agent.is_navigation_finished():
			if current_state == State.ATTACKING and current_target:
				_attack_moving(current_target.global_position)
		else:
			var next_path_position = nav_agent.get_next_path_position()
			var direction = (next_path_position - entity.global_position).normalized()
			nav_agent.set_velocity(direction * entity.velocity_component.speed if entity.velocity_component else direction * 200.0)
	
	# Check for new targets when idle
	if current_state == State.IDLE:
		var current_time = Time.get_time_dict_from_system().hour * 3600 + Time.get_time_dict_from_system().minute * 60 + Time.get_time_dict_from_system().second
		if current_time - last_target_time > target_check_interval:
			_find_and_attack_nearest_target()
			last_target_time = current_time

func _on_velocity_computed(safe_velocity: Vector2) -> void:
	if entity and entity.velocity_component:
		entity.velocity_component._set_horizontal_velocity(safe_velocity.normalized() * (entity.velocity_component.speed if entity.velocity_component else 200.0), get_physics_process_delta_time())

func _find_and_attack_nearest_target() -> void:
	if not entity:
		return
	
	var nearest_target : Node2D = null
	var nearest_distance : float = attack_dist
	
	# Check for player target
	if team_type == "Enemy":
		var player = get_tree().root.get_node("GameWorld/NavigationRegion2D/Entities/Player")
		if player and player.hurt_box_component.is_alive:
			var distance = entity.global_position.distance_to(player.global_position)
			if distance < nearest_distance:
				nearest_target = player
				nearest_distance = distance
	
	# Check for soldier targets
	var soldiers = get_tree().get_nodes_in_group("Units")
	for soldier in soldiers:
		if soldier != entity and soldier.hurt_box_component.is_alive:
			var is_enemy = false
			if team_type == "Player" and soldier.team_type == "Enemy":
				is_enemy = true
			elif team_type == "Enemy" and soldier.team_type == "Ally":
				is_enemy = true
			
			if is_enemy:
				var distance = entity.global_position.distance_to(soldier.global_position)
				if distance < nearest_distance:
					nearest_target = soldier
					nearest_distance = distance
	
	# Check for boss target
	var bosses = get_tree().get_nodes_in_group("Boss")
	for boss in bosses:
		if boss != entity and boss.hurt_box_component.is_alive:
			var is_enemy = false
			if team_type == "Player":
				is_enemy = true
			elif team_type == "Enemy":
				is_enemy = false
			
			if is_enemy:
				var distance = entity.global_position.distance_to(boss.global_position)
				if distance < nearest_distance:
					nearest_target = boss
					nearest_distance = distance
	
	if nearest_target:
		current_target = nearest_target
		_attack_moving(nearest_target.global_position)

func set_command_target(target_pos : Vector2, is_attack_move : bool = false) -> void:
	if is_attack_move:
		_attack_moving(target_pos)
	else:
		_moving(target_pos)

func clear_target() -> void:
	current_target = null
	current_state = State.IDLE
	entity.direction = Vector2()
	if entity.weapon_component:
		entity.weapon_component.target_pos = Vector2()
