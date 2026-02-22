extends Node2D
class_name WeaponComponent

##A enum type for acquired weapons in an unit's inventory, including the player controlled character.
enum WEAPONS { AUTOGUN, SCATTERGUN, PIERCINGGUN }

##This array stores [code]WEAPONS[/code] enum type. The dictionary always obtained up to three weapons at maximum no matter how the game gives new weapon and weapon upgrades for player. Only player character use this array variable.
@export var acquired_weapons : Array[WEAPONS] = [WEAPONS.AUTOGUN]
@export var entity : CharacterBody2D
@export_enum("Player", "Ally", "Enemy") var team_type = "Player"

@onready var autogun: Sprite2D = $Graphics/Autogun
@onready var scattergun: Sprite2D = $Graphics/Scattergun
@onready var piercinggun: Sprite2D = $Graphics/Piercinggun
@onready var autogun_muzzle: Sprite2D = $Graphics/Autogun/Muzzle5
@onready var scattergun_muzzle: Sprite2D = $Graphics/Scattergun/Muzzle2
@onready var piercinggun_muzzle: Sprite2D = $Graphics/Piercinggun/Muzzle1

@onready var auto_gun_sfx: AudioStreamPlayer2D = $AutoGunSFX
@onready var scatter_gun_sfx: AudioStreamPlayer2D = $ScatterGunSFX
@onready var piercing_gun_sfx: AudioStreamPlayer2D = $PiercingGunSFX
@onready var delay_timer: Timer = $DelayTimer
@onready var anim_player: AnimationPlayer = $AnimPlayer

const PROJECTILE = preload("res://Scenes/Projectile.tscn")

##Currently selected weapon.
var current_weapon : WEAPONS
var can_fire : bool = false
var target_pos : Vector2 = Vector2()
var current_look_pos : Vector2 = Vector2()
##Assigned with [code]team_type[/code], assign this to HitBoxComponent's [code]avoid_target_name[/code] to prevent friendly fire from own side.
var avoid_team : String = ""
var unit_fire_rate : Array[float]
var unit_spread : Array[float]
var unit_damage : Array[int]
var played_sfx : int = 0

func _update_properties(use_default : bool = false) -> void:
	#if use_default:
		#Globals._reset_to_default_properties()

	match team_type:
		"Player":
			current_weapon = WEAPONS.AUTOGUN
			avoid_team = "Player"
			unit_fire_rate = Globals.player_current_fire_rate_properties
			unit_spread = Globals.player_current_spread_properties
			unit_damage = Globals.player_current_damage_properties
		"Ally":
			avoid_team = "Player"
			unit_fire_rate = Globals.ally_current_fire_rate_properties
			unit_spread = Globals.ally_current_spread_properties
			unit_damage = Globals.ally_current_damage_properties
		"Enemy":
			avoid_team = "Enemy"
			unit_fire_rate = Globals.enemy_current_fire_rate_properties
			unit_spread = Globals.enemy_current_spread_properties
			unit_damage = Globals.enemy_current_damage_properties
	return

func _reset_weaponry() -> void:
	acquired_weapons = [WEAPONS.AUTOGUN]
	#region for player weaponry testing only
	acquired_weapons.push_back(WEAPONS.SCATTERGUN)
	acquired_weapons.push_back(WEAPONS.PIERCINGGUN)
	#endregion
	#_update_properties(true)
	return

func _switch_weapon(use_override : bool = false, wpn_idx : WEAPONS = WEAPONS.AUTOGUN) -> void:
	can_fire = false
	if not use_override and team_type == "Player":
		if current_weapon < acquired_weapons.size() - 1:
			current_weapon = acquired_weapons[current_weapon + 1]
		else:
			current_weapon = WEAPONS.AUTOGUN
	else:
		current_weapon = wpn_idx

	delay_timer.stop()
	delay_timer.start(1.0) #Hardcoded to delay firing while switching weaponry.
	anim_player.play("Switching")
	await get_tree().create_timer(0.3).timeout

	match current_weapon:
		WEAPONS.AUTOGUN:
			autogun.show()
			scattergun.hide()
			piercinggun.hide()
		WEAPONS.SCATTERGUN:
			autogun.hide()
			scattergun.show()
			piercinggun.hide()
		WEAPONS.PIERCINGGUN:
			autogun.hide()
			scattergun.hide()
			piercinggun.show()
		_:
			autogun.hide()
			scattergun.hide()
			piercinggun.hide()
	return

func _shoot_thing() -> void:
	can_fire = false
	if anim_player.is_playing():
		anim_player.stop()
	anim_player.play("Shooting")
	var spread : float = 0.0
	
	var sfx : Array[Node] = get_tree().get_nodes_in_group("SFXs")
	for s in sfx:
		if s is AudioStreamPlayer2D:
			if s.is_playing():
				played_sfx += 1
			if played_sfx > 50:
				played_sfx = 0
				break

	match current_weapon:
		WEAPONS.AUTOGUN:
			if played_sfx < 45:
				auto_gun_sfx.play()

			spread += randf_range(-unit_spread[0],unit_spread[0])
			var proj_inst : Projectiles = PROJECTILE.instantiate()
			get_tree().root.get_node_or_null("GameWorld/NavigationRegion2D/Entities").add_child(proj_inst)
			proj_inst.global_transform = global_transform
			proj_inst.global_rotation_degrees += spread
			proj_inst.distance_to_despawn = 1500
			proj_inst.velocity_component.move_speed = 800
			proj_inst.hit_box_component.avoid_target_name = avoid_team
			proj_inst.hit_box_component.damage = unit_damage[0]
			proj_inst.hit_box_component.can_pierce = false
			proj_inst.hit_box_component._update_stats()
		WEAPONS.SCATTERGUN:
			if played_sfx < 45:
				scatter_gun_sfx.play()

			for i in range(8):
				spread += randf_range(-unit_spread[1],unit_spread[1])
				var proj_inst : Projectiles = PROJECTILE.instantiate()
				get_tree().root.get_node_or_null("GameWorld/NavigationRegion2D/Entities").add_child(proj_inst)
				proj_inst.global_transform = global_transform
				proj_inst.global_rotation_degrees += spread
				proj_inst.distance_to_despawn = 1250
				proj_inst.velocity_component.move_speed = 950
				proj_inst.hit_box_component.avoid_target_name = avoid_team
				proj_inst.hit_box_component.damage = unit_damage[1]
				proj_inst.hit_box_component.can_pierce = false
				proj_inst.hit_box_component._update_stats()
		WEAPONS.PIERCINGGUN:
			if played_sfx < 45:
				piercing_gun_sfx.play()

			spread += randf_range(-unit_spread[2],unit_spread[2])
			var proj_inst : Projectiles = PROJECTILE.instantiate()
			get_tree().root.get_node_or_null("GameWorld/NavigationRegion2D/Entities").add_child(proj_inst)
			proj_inst.global_transform = global_transform
			proj_inst.global_rotation_degrees += spread
			proj_inst.distance_to_despawn = 2000
			proj_inst.velocity_component.move_speed = 1250
			proj_inst.hit_box_component.avoid_target_name = avoid_team
			proj_inst.hit_box_component.damage = unit_damage[2]
			proj_inst.hit_box_component.can_pierce = true
			proj_inst.hit_box_component._update_stats()

	var shoot_delay : float = unit_fire_rate[current_weapon]
	delay_timer.start(shoot_delay)
	return

func _ready() -> void:
	autogun_muzzle.hide()
	scattergun_muzzle.hide()
	piercinggun_muzzle.hide()
	_reset_weaponry()
	_switch_weapon(true, current_weapon)
	#anim_player.play("RESET")
	return

func _physics_process(_delta: float) -> void:
	if not entity:	return
	if not entity.is_gained_control:	return
	if entity is Player:
		if entity.is_in_cmd_mode:	return

		if Input.is_action_just_pressed("toggle_weapon") and delay_timer.is_stopped():
			_switch_weapon()

		if Input.is_action_pressed("fire_weapon") and can_fire:
			_shoot_thing()
	else:
		if target_pos != Vector2() and can_fire:
			_shoot_thing()
		

	if team_type == "Player":
		current_look_pos = get_global_mouse_position()
		look_at(get_global_mouse_position())
	else:
		current_look_pos = target_pos
		look_at(target_pos)

	# Will flip weapon's graphic when turn into opposite direction (left or right)
	var weapon_dir = sign(current_look_pos.x - global_position.x)
	if weapon_dir < 0:
		autogun.set_flip_v(true)
		scattergun.set_flip_v(true)
		piercinggun.set_flip_v(true)
	elif weapon_dir >= 0:
		autogun.set_flip_v(false)
		scattergun.set_flip_v(false)
		piercinggun.set_flip_v(false)
	return

func _acquire_weapon(weapon_type : WEAPONS) -> void:
	if weapon_type == WEAPONS.AUTOGUN:
		acquired_weapons.insert(0, WEAPONS.AUTOGUN)
	elif weapon_type == WEAPONS.SCATTERGUN:
		acquired_weapons.insert(1, WEAPONS.SCATTERGUN)
	elif weapon_type == WEAPONS.PIERCINGGUN:
		acquired_weapons.insert(2, WEAPONS.PIERCINGGUN)
	return

func _on_DelayTimer_timeout() -> void:
	can_fire = true
	return
