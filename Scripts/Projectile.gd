extends Node2D
class_name Projectiles

@export var distance_to_despawn : int = 2000

@onready var tracer_graphics: Sprite2D = $TracerGraphics
@onready var velocity_component = $VelocityComponent as VelocityComponent
@onready var hit_box_component = $HitBoxComponent as HitBoxComponent

var starting_pos : Vector2
var velocity : Vector2
var is_despawning : bool = false
var despawn_tween : Tween

func _ready() -> void:
	#starting_pos = global_position
	return

func _physics_process(delta: float) -> void:
	if starting_pos == Vector2.ZERO:
		starting_pos = global_position
	velocity = Vector2(velocity_component.move_speed, 0).rotated(rotation)
	global_position += velocity * delta

	if global_position.distance_squared_to(starting_pos) > pow(distance_to_despawn, 2) and not is_despawning:
		_despawn_projectile()
	return

func _despawn_projectile() -> void:
	if despawn_tween:	despawn_tween.kill()

	is_despawning = true

	despawn_tween = create_tween()
	despawn_tween.tween_property(tracer_graphics, "self_modulate", Color.TRANSPARENT, 0.25)
	set_physics_process(false)
	hit_box_component.set_deferred("monitoring", false)
	await get_tree().create_timer(0.5).timeout
	queue_free()
