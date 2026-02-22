extends Node
class_name StateMachine

@export var entity : CharacterBody2D
@export var nav_agent : NavigationAgent2D
@export_range(250.0, 1000.0, 1.0) var attack_dist : float = 500.0 #This distance is by pixels.
@export_range(1.0, 10.0, 0.1) var idle_weight : float = 2.5 #This distance is by pixels.
@export_enum("Player","Enemy") var team_type = "Player"

##TODO: Abandoned, use "static" combat against each other including the Boss character instead! Command modes also on hold for now.
func _attack_moving(target_pos : Vector2) -> void:
	if not entity:	return
	if not nav_agent: return

	if entity is Soldier:
		if entity.global_position.distance_squared_to(target_pos) > attack_dist:
			nav_agent.target_position = target_pos
			entity.direction = target_pos
		else:
			entity.direction = Vector2()
			#TODO: Attack target logic.
			return
	return

func _moving(target_pos : Vector2) -> void:
	if not entity:	return
	if not nav_agent: return

	if entity is Soldier:
		if entity.global_position.distance_squared_to(target_pos) > attack_dist:
			nav_agent.target_position = target_pos
			entity.direction = target_pos
		else:
			entity.direction = Vector2()
			#TODO: Stop logic.
			return

	return
