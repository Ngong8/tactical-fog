extends CharacterBody2D
class_name Boss

@export var velocity_component : VelocityComponent
@export var weapon_component : WeaponComponent
@export var hurt_box_component: HurtBoxComponent

@onready var anim_player: AnimationPlayer = $AnimPlayer

##The [code]is_gained_control[/code] flag is to determine should the player gain control to move around at will.
var is_gained_control : bool = false
var player : Player

func _ready() -> void:
	is_gained_control = true
	weapon_component.current_weapon = weapon_component.WEAPONS.SCATTERGUN
	weapon_component._update_properties()

	await get_tree().create_timer(0.1).timeout
	player = get_tree().root.get_node("GameWorld/NavigationRegion2D/Entities/Player")
	return

func _physics_process(delta: float) -> void:
	if hurt_box_component.health_bar and hurt_box_component.armor_bar:
		hurt_box_component.health_bar.global_position = global_position + Vector2(-40,-90)
		hurt_box_component.armor_bar.global_position = global_position + Vector2(-40,-102)

	var input_dir : Vector2 = Vector2.ZERO
	if is_gained_control:
		if player:
			if player.hurt_box_component.is_alive: 
				if global_position.distance_to(player.global_position) <= 1000.0:
					weapon_component.target_pos = player.global_position

		velocity_component._set_horizontal_velocity(input_dir, delta)
	else:
		velocity_component._set_horizontal_velocity(Vector2(), delta)

	move_and_slide()


func _on_HurtBoxComponent_zero_health() -> void:
	is_gained_control = false
	$Col.set_deferred("disabled", true)
	hurt_box_component.set_deferred("monitorable", false)
	anim_player.play("Dying")

	await get_tree().create_timer(5.0).timeout
	queue_free()
	return
