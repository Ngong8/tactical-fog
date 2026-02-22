extends Area2D
class_name HitBoxComponent

##The [code]entity[/code] (usually) points to the root parent node.
@export var entity : Node2D
##The flag to determine whether to spawn a spark on the surface it hits, note that not every situation it will get used even [code]spawn_sparks[/code] is set to [code]true[/code].
@export var spawn_sparks : bool = false
##Set the [code]avoid_target_name[/code] to match the name of incoming HurtBoxComponent's [code]own_name[/code]. If the name is matched, the hit box will ignore the specific hurt box and deal no damage to it.
@export var avoid_target_name : String =  ""
##Set the damage via inspector, usually set through the [code]WeaponComponent[/code].
@export var damage : int = 5
##Set whether the hit box can pierce target, the projectile with this enabled will not despawn by contacting anything unless its damage is reduced to 0 or travel at certain distances.
@export var can_pierce : bool = false

var current_damage : int

##The sparks particle scene for generic effect.
const SPARKS = preload("res://Scenes/Sparks.tscn")

##Update the stats initially, then can be updated later from wave spawner to ensure the damage stats updated correctly.
func _update_stats() -> void:
	current_damage = damage
	return

func _ready() -> void:
	_update_stats()
	return

func _on_area_entered(area: Area2D) -> void:
	if area is HurtBoxComponent:
		if area.own_name == avoid_target_name:	return

		area._damage_health(current_damage)
		if can_pierce:
			current_damage -= randi_range(1,3)

		if spawn_sparks:
			var spark_inst = SPARKS.instantiate()
			get_tree().root.get_node("GameWorld/NavigationRegion2D/Entities").add_child(spark_inst)
			spark_inst.global_transform = global_transform

		if (entity and not can_pierce) or current_damage <= 0:
			entity.queue_free()

func _on_body_entered(body: Node2D) -> void:
	#if body.collision_layer == 1:
		#if spawn_sparks:
			#var spark_inst = SPARKS.instantiate()
			#get_tree().root.get_node("GameWorld/NavigationRegion2D/Entities").add_child(spark_inst)
			#spark_inst.global_transform = global_transform
#
		#if entity and not can_pierce:
			#entity.queue_free()
	return
