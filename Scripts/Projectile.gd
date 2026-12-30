extends Node2D
class_name Projectiles

enum TYPE { BULLET, ELECTRIC }

@export var distance_to_despawn : int = 2000

@onready var tracer_graphics: Sprite2D = $TracerGraphics
@onready var electric_graphics: Line2D = $ElectricGraphics
@onready var velocity_component = $VelocityComponent as VelocityComponent
@onready var bullet_hit_box_component: HitBoxComponent = $BulletHitBoxComponent
@onready var electric_hit_box_component: HitBoxComponent = $ElectricHitBoxComponent

var starting_pos : Vector2
var velocity : Vector2
var is_despawning : bool = false
var is_available : bool = false
var despawn_tween : Tween

func _projectile_type(_type : TYPE) -> void:
	match _type:
		TYPE.BULLET:
			tracer_graphics.show()
			electric_graphics.hide()
			bullet_hit_box_component.set_deferred("monitoring", true)
			electric_hit_box_component.set_deferred("monitoring", false)
			#bullet_hit_box_component.spawn_sparks = true
			#bullet_hit_box_component.can_pierce = false
			#bullet_hit_box_component.damage_falloff = true
			return
		TYPE.ELECTRIC: #The electric bolt will stay at its position hitting all the targets in its path.
			tracer_graphics.hide()
			electric_graphics.show()
			electric_graphics.global_skew = deg_to_rad(randf_range(-25,25))
			bullet_hit_box_component.set_deferred("monitoring", false)
			electric_hit_box_component.set_deferred("monitoring", true)
			#electric_hit_box_component.spawn_sparks = true
			#electric_hit_box_component.can_pierce = true
			#electric_hit_box_component.damage_falloff = false
			_despawn_deactivate_projectile()
			return
	return

func _ready() -> void:
	if starting_pos == Vector2.ZERO:
		starting_pos = global_position
	return

func _physics_process(delta: float) -> void:
	velocity = Vector2(velocity_component.move_speed, 0).rotated(rotation)
	global_position += velocity * delta

	if global_position.distance_squared_to(starting_pos) > pow(distance_to_despawn, 2) and not is_despawning:
		_despawn_deactivate_projectile()
	return

func _activate_projectile() -> void:
	remove_from_group("Availables")
	starting_pos = global_position
	is_despawning = false
	is_available = false
	tracer_graphics.self_modulate = Color.WHITE
	electric_graphics.self_modulate = Color.WHITE
	set_physics_process(true)
	#hit_box_component.set_deferred("monitoring", true)
	return

func _despawn_deactivate_projectile() -> void:
	is_despawning = true
	if despawn_tween:	despawn_tween.kill()
	despawn_tween = create_tween().parallel()
	despawn_tween.tween_property(tracer_graphics, "self_modulate", Color.TRANSPARENT, 0.05)
	despawn_tween.tween_property(electric_graphics, "self_modulate", Color.TRANSPARENT, 0.25)
	set_physics_process(false)
	await get_tree().create_timer(0.25).timeout
	bullet_hit_box_component.set_deferred("monitoring", false)
	electric_hit_box_component.set_deferred("monitoring", false)
	is_available = true
	add_to_group("Availables")
	#queue_free()
