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
##Set the shred armor value via inspector, usually set through the [code]WeaponComponent[/code].
@export var shred_armor : int = 0
##Set whether the hit box can pierce target, the projectile with this enabled will not despawn by contacting anything unless its damage is reduced to 0 or travel at certain distances.
@export var can_pierce : bool = false
@export var damage_falloff : bool = false

var current_damage : int

##The sparks particle scene for generic effect.
const SPARKS = preload("res://Scenes/Sparks.tscn")

func _get_available_spark() -> Sparks:
	var proj : Sparks = get_tree().get_first_node_in_group("Sparks")

	if proj.is_finished_emitted:
		return proj
	return null

func _spawning_object_pooling(target_pos : Vector2, use_object_pool : bool = false) -> void:
	var sparks_inst : Sparks

	if use_object_pool:
		sparks_inst = _get_available_spark()
		sparks_inst.is_finished_emitted = false
		sparks_inst.global_transform = global_transform
		sparks_inst._activate_projectile()
	else:
		sparks_inst = SPARKS.instantiate()
		sparks_inst.name = "Sparks_" + str(sparks_inst.get_instance_id())
		get_tree().root.get_node("GameWorld/NavigationRegion2D/Entities").add_child(sparks_inst)
		sparks_inst.is_finished_emitted = false
		sparks_inst.global_transform = global_transform
	sparks_inst.global_position = target_pos
	return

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
		
		if area.own_name.contains("Cover"):
			if entity is Projectiles:
				if entity.starting_pos.distance_to(area.global_position) <= 100.0: #Close to nearby cover will pass through
					return
				match area.own_name: #Chance to pass through cover without damaging
					"PlantCover":
						if randf() <= 0.3:
							return
					"StoneCover":
						if randf() <= 0.1:
							return
		elif area.own_name == "Decoration": #"Background" decorations are designed to not get hit easily.
			if entity is Projectiles:
				if entity.starting_pos.distance_to(area.global_position) <= 200.0:
					return
				if randf() < 0.98:
					return

		area._damage_health(current_damage, shred_armor)
		if can_pierce and damage_falloff:
			if area.own_name == "Cover":
				current_damage -= randi_range(3,5)
			else:
				current_damage -= randi_range(1,2)

		if spawn_sparks:
			var pos : Vector2 = area.global_position
			# Physics query to detect colliders with area mask
			var space_state = get_world_2d().direct_space_state
			var query = PhysicsRayQueryParameters2D.create(global_position, pos, 5)
			query.collide_with_areas = true  # Set area mask to true
			query.collide_with_bodies = false

			var result = space_state.intersect_ray(query)
			if result and result.collider is HitBoxComponent:
				pos = result.position
			
			var sparks : int = get_tree().get_node_count_in_group("Sparks")
			if sparks > 1000:
				_spawning_object_pooling(pos, true)
			else:
				_spawning_object_pooling(pos)
				

		if (entity and not can_pierce) or current_damage <= 0:
			if entity is Projectiles:
				entity._despawn_deactivate_projectile()
			#entity.queue_free()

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
