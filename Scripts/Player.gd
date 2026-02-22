extends CharacterBody2D
class_name Player

@export var velocity_component : VelocityComponent
@export var weapon_component : WeaponComponent
@export var hurt_box_component: HurtBoxComponent

@onready var camera_2d: Camera2D = $Camera2D

##The [code]is_gained_control[/code] flag is to determine should the player gain control to move around at will.
var is_gained_control : bool = false
var game_slow_down : bool = false
var is_in_cmd_mode : bool = false

var selected_units : Array = []

func _group_units() -> void: #TODO: Need adjustment and testing...
	var player = get_tree().get_nodes_in_group("PlayerUnits")
	# Grouping units by pressing Ctrl + 1-0, select grouped units by pressing 1-0...
	for i in range(0,10):
		if selected_units.size() > 0 && Input.is_action_pressed("setting_group") && Input.is_action_just_pressed(var_to_str(i)):	# Ungroup non-selected units then group current selected units.
			for p in player:
				if p.is_in_group(var_to_str(i)):	p.remove_from_group(var_to_str(i))
			for s in selected_units:
				pass
				#if s.team == team:
					#s.add_to_group(var_to_str(i))
		elif Input.is_action_just_pressed(var_to_str(i)):
			for s in selected_units:
				s.deselect()
			for p in player:
				if p.is_in_group(var_to_str(i)):
					p.select()
					continue
			selected_units = get_tree().get_nodes_in_group("Selected")
	return

func _ready() -> void:
	#is_gained_control = true
	weapon_component._update_properties()
	return

func _input(event: InputEvent) -> void:
	if not is_gained_control:
		return

	if event.is_action_pressed("toggle_cmd_mode"):
		is_in_cmd_mode = !is_in_cmd_mode

	if event.is_action_pressed("toggle_game_slowdown"):
		game_slow_down = !game_slow_down
		Engine.time_scale = 0.2 if game_slow_down else 1.0

		AudioServer.set_bus_effect_enabled(1,0,game_slow_down)
		AudioServer.set_bus_effect_enabled(2,0,game_slow_down)
	
	if is_in_cmd_mode and event.is_action_pressed("select_unit"):
		var mouse_pos : Vector2 = get_global_mouse_position()
		var space_state : PhysicsDirectSpaceState2D = get_world_2d().direct_space_state
		var param_2d : PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.create(global_position, mouse_pos, 4)
		param_2d.collide_with_areas = true
		param_2d.collide_with_bodies = false
		var result := space_state.intersect_ray(param_2d)
		if result:
			if result.collider is Selectables:
				var select_area : Selectables = result.collider
				select_area._toggle_selected()
		#print_debug(result)
		
	return

func _physics_process(delta: float) -> void:
	if hurt_box_component.health_bar and hurt_box_component.armor_bar:
		hurt_box_component.health_bar.global_position = global_position + Vector2(-40,-60)
		hurt_box_component.armor_bar.global_position = global_position + Vector2(-40,-72)

	var input_dir : Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if is_gained_control:
		velocity_component._set_horizontal_velocity(input_dir, delta, Input.is_action_pressed("sprint"))
	else:
		velocity_component._set_horizontal_velocity(Vector2(), delta)

	move_and_slide()

func _end_gameplay() -> void:
	is_gained_control = false
	is_in_cmd_mode = false
	game_slow_down = false
	return

func _on_HurtBoxComponent_zero_health() -> void:
	_end_gameplay()
	$Col.set_deferred("disabled", true)
	hurt_box_component.set_deferred("monitorable", false)

	await get_tree().create_timer(2.0).timeout
	#AudioServer.set_bus_effect_enabled(1,1,true)
	AudioServer.set_bus_effect_enabled(2,1,true)
	AudioServer.set_bus_effect_enabled(1,0,false)
	AudioServer.set_bus_effect_enabled(2,0,false)
	return
