extends CharacterBody2D
class_name Soldier

@export_enum("Ally", "Enemy") var team_type = "Ally"
@export var weapon_component : WeaponComponent
@export var velocity_component : VelocityComponent
@export var hurt_box_component : HurtBoxComponent

@onready var selectable_area: Selectables = $SelectableArea
@onready var ally_graphics: Node2D = $AllyGraphics
@onready var enemy_graphics: Node2D = $EnemyGraphics

@onready var normal_graphics: Sprite2D = %NormalGraphics
@onready var heavy_graphics: Sprite2D = %HeavyGraphics
@onready var specialist_graphics: Sprite2D = %SpecialistGraphics
@onready var normal_enemy_graphics: Sprite2D = %NormalEnemyGraphics
@onready var heavy_enemy_graphics: Sprite2D = %HeavyEnemyGraphics
@onready var specialist_enemy_graphics: Sprite2D = %SpecialistEnemyGraphics
@onready var anim_player: AnimationPlayer = $AnimPlayer

##The [code]is_gained_control[/code] flag is to determine should the unit gain control to move around at will.
var is_gained_control : bool = false
var direction : Vector2 = Vector2.ZERO
var player : Player

func _ready() -> void:
	if hurt_box_component and weapon_component and velocity_component:
		if team_type == "Ally":
			selectable_area.is_selectable = true
			ally_graphics.show()
			enemy_graphics.hide()
			weapon_component.team_type = "Ally"
			hurt_box_component.own_name = "Player"
			match hurt_box_component.class_type:
				"Normal":
					weapon_component.current_weapon = weapon_component.WEAPONS.AUTOGUN
					hurt_box_component.health_point = randi_range(45,60)
					hurt_box_component.armor = randi_range(0,1)
					normal_graphics.show()
					heavy_graphics.hide()
					specialist_graphics.hide()
				"Heavy":
					weapon_component.current_weapon = weapon_component.WEAPONS.SCATTERGUN
					hurt_box_component.health_point = randi_range(60,80)
					hurt_box_component.armor = randi_range(3,5)
					normal_graphics.hide()
					heavy_graphics.show()
					specialist_graphics.hide()
				"Specialist":
					weapon_component.current_weapon = weapon_component.WEAPONS.PIERCINGGUN
					hurt_box_component.health_point = randi_range(50,65)
					hurt_box_component.armor = randi_range(1,3)
					normal_graphics.hide()
					heavy_graphics.hide()
					specialist_graphics.show()
		elif team_type == "Enemy":
			add_to_group("Hostile")
			selectable_area.is_selectable = false
			ally_graphics.hide()
			enemy_graphics.show()
			weapon_component.team_type = "Enemy"
			hurt_box_component.own_name = "Enemy"
			match hurt_box_component.class_type:
				"Normal":
					weapon_component.current_weapon = weapon_component.WEAPONS.AUTOGUN
					hurt_box_component.health_point = randi_range(45,60)
					hurt_box_component.armor = randi_range(0,1)
					normal_enemy_graphics.show()
					heavy_enemy_graphics.hide()
					specialist_enemy_graphics.hide()
				"Heavy":
					weapon_component.current_weapon = weapon_component.WEAPONS.SCATTERGUN
					hurt_box_component.health_point = randi_range(55,65)
					hurt_box_component.armor = randi_range(2,4)
					normal_enemy_graphics.hide()
					heavy_enemy_graphics.show()
					specialist_enemy_graphics.hide()
				"Specialist":
					weapon_component.current_weapon = weapon_component.WEAPONS.PIERCINGGUN
					hurt_box_component.health_point = randi_range(50,55)
					hurt_box_component.armor = randi_range(1,2)
					normal_enemy_graphics.hide()
					heavy_enemy_graphics.hide()
					specialist_enemy_graphics.show()
		hurt_box_component._update_stats()
		hurt_box_component._update_displays()
		weapon_component._update_properties()
		weapon_component._switch_weapon(true, weapon_component.current_weapon)

	is_gained_control = true
	await get_tree().create_timer(0.1).timeout
	player = get_tree().root.get_node("GameWorld/NavigationRegion2D/Entities/Player")
	return

func _physics_process(delta: float) -> void:
	if hurt_box_component.health_bar and hurt_box_component.armor_bar:
		hurt_box_component.health_bar.global_position = global_position + Vector2(-40,-50)
		hurt_box_component.armor_bar.global_position = global_position + Vector2(-40,-62)

	if is_gained_control:
		var hostiles : Array[Node] = get_tree().get_nodes_in_group("Hostile")
		if hostiles.size() <= 0:
			weapon_component.target_pos = Vector2()
			return

		if player:
			var check_name : String = player.hurt_box_component.own_name
			if hurt_box_component.own_name != check_name and player.hurt_box_component.is_alive: 
				if global_position.distance_to(player.global_position) <= 650.0:
					weapon_component.target_pos = player.global_position
					return
				else:
					weapon_component.target_pos = Vector2()

		var opponents : Array[Node] = get_tree().get_nodes_in_group("Units")
		for o in opponents:
			if o is Soldier:
				var check_name : String = o.hurt_box_component.own_name
				if hurt_box_component.own_name != check_name and o.hurt_box_component.is_alive:
					if  global_position.distance_to(o.global_position) <= 1000.0:
						weapon_component.target_pos = o.global_position
						break
					else:
						weapon_component.target_pos = Vector2()
						break
			if o is Boss:
				var check_name : String = o.hurt_box_component.own_name
				if hurt_box_component.own_name != check_name and o.hurt_box_component.is_alive:
					if global_position.distance_to(o.global_position) <= 1000.0:
						weapon_component.target_pos = o.global_position
						break
					else:
						weapon_component.target_pos = Vector2()
						break

		velocity_component._set_horizontal_velocity(direction, delta)
	else:
		velocity_component._set_horizontal_velocity(Vector2(), delta)

	move_and_slide()
	return

func _on_HurtBoxComponent_zero_health() -> void:
	is_gained_control = false
	$Col.set_deferred("disabled", true)
	velocity_component._set_horizontal_velocity(Vector2(), 1.0)
	selectable_area.is_selectable = false
	selectable_area.is_selected = false
	hurt_box_component.set_deferred("monitorable", false)
	anim_player.play("Dying")
	await get_tree().create_timer(1.0).timeout
	queue_free()
	return
