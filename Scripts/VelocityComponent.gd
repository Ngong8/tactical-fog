extends Node2D
class_name VelocityComponent

@export var entity : CharacterBody2D ## Set the parent entity.
@export var move_speed : float = 20.0 ## The speed of moving the entity in non-liquids.
@export var move_speed_thru_liquids : float = 15.0 ## The speed of moving the entity in liquids.
var is_in_liquid : bool = false ## Check if the entity is inside the liquid blocks, with the help of liquid detector area node.

@export var acceleration : float = 20.0 ## The value of accelerating the movement speed.
@export var friction : float = 5.0 ## The value of slowing down when stop moving.
@export var steer_force : float = 12.0 ## The value of steering force determines how fast it turns to the target.
var current_move_speed : float
var current_acceleration : float
var current_friction : float
func _ready() -> void:
	current_friction = friction
	current_acceleration = acceleration

## Input the x axis value for calculating the velocity in x axis and in time-dependence delta value, for moving horizontally only.
func _set_horizontal_velocity(input_dir : Vector2, _delta : float, is_sprinting : bool = false) -> void:
	var temp_move_speed : float = move_speed
	var temp_move_speed_thru_liquids : float = move_speed_thru_liquids
	temp_move_speed = move_speed * 2 if is_sprinting else move_speed
	temp_move_speed_thru_liquids = move_speed_thru_liquids * 2 if is_sprinting else move_speed_thru_liquids
	current_friction = friction
	current_acceleration = acceleration
	current_move_speed = temp_move_speed if not is_in_liquid else temp_move_speed_thru_liquids
	if input_dir != Vector2():
		var direction : Vector2 = Vector2(input_dir.x, input_dir.y).normalized()
		entity.velocity.x = move_toward(entity.velocity.x, direction.x * current_move_speed, current_acceleration)
		entity.velocity.y = move_toward(entity.velocity.y, direction.y * current_move_speed, current_acceleration)
	else:
		entity.velocity.x = move_toward(entity.velocity.x, 0.0, current_friction)
		entity.velocity.y = move_toward(entity.velocity.y, 0.0, current_friction)
	return
