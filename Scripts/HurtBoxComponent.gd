extends Area2D
class_name HurtBoxComponent

signal zero_health

##Set the [code]own_name[/code] to match the name of incoming HitBoxComponent's [code]avoid_target_name[/code]. If the name is matched, the incoming attack(s) will be ignored and leave the entity unharmed.\nCurrently, this only to be categorized by "Player" and "Enemy".
@export var own_name : String = ""
@export_enum("Normal","Heavy","Specialist") var class_type : String = "Normal"
##Set the unit's health_point, player character is 150, boss is 300, and the random ally or hostile units to be set a random range between 45 to 60/60 to 80/50 to 65 [Normal/Heavy/Specialist].
@export var health_point : int = 100
@export var armor : int = 0
@export var stats_display : Label3D
@export var health_bar : ProgressBar
##Armor bar display in clear juice in a 2D bar, not merely numbers.
@export var armor_bar : ProgressBar
##The whole stats canvas for boss, were used in GameOff Jam 2022, maybe not used.
@export var boss_canvas : CanvasLayer
##The sound effect player plays sound after getting hit.
@export var get_hit_player : AudioStreamPlayer3D

var is_alive : bool = true
var current_hp : int = 0
var current_armor : int = 0
var current_accumulated_damage : int = 0

var health_tween : Tween
var armor_tween : Tween

func _ready() -> void:
	_update_stats()
	_update_displays()

##Update the stats initially, then can be updated later from wave spawner to ensure the random stats updated correctly.
func _update_stats() -> void:
	current_hp = health_point
	current_armor = armor
	return

func _update_displays() -> void:
	#region Maybe not use, were used for boss stats display during GameOff Jam 2022.
	if boss_canvas:
		var boss_health_bar : ProgressBar = boss_canvas.get_node("%HealthBar")
		boss_health_bar.max_value = health_point
		boss_health_bar.value = current_hp
		boss_health_bar.get_node("Label").text = str(current_hp)
		return
	#endregion
	
	if health_bar:
		health_bar.max_value = health_point
		if health_tween:	health_tween.kill()
		health_tween = create_tween()
		health_tween.tween_property(health_bar, "value", current_hp, 0.2)
		health_bar.get_node("Label").text = str(current_hp)
	if armor_bar:
		#armor_bar.max_value = armor #Hardcoded to use 5 as max armor.
		if armor_tween:	armor_tween.kill()
		armor_tween = create_tween()
		armor_tween.tween_property(armor_bar, "value", current_armor, 0.2)
		armor_bar.get_node("Label").text = str(current_armor)
	return

##[code]value[/code] is a flat shred armor amount, [code]dmg[/code] is an amount to be calculated to shred armor by certain threshold.
func _shred_armor(value : int, dmg : int) -> void:
	if dmg > 0:
		current_accumulated_damage += dmg
		if current_accumulated_damage > 50:
			current_armor -= 1
			current_accumulated_damage = 0
	if value > 0:
		current_armor -= value

	if current_armor <= 0:
		current_armor = 0
	_update_displays()
	return

func _repair_armor(value : int) -> void:
	current_armor += value
	if current_armor >= armor:
		current_armor = armor
	_update_displays()
	return

func _heal(value : int) -> void:
	current_hp += value
	if current_hp >= health_point:
		current_hp = health_point
	_update_displays()
	return

func _damage_health(value : int, shred : int = 0) -> void:
	var current_damage : int = value
	var dmg_before_armor_reduction : int = current_damage
	current_damage -= current_armor
	_shred_armor(shred, dmg_before_armor_reduction)

	if current_damage <= 0:
		current_damage = 0
		return

	if current_hp > 0:
		current_hp -= current_damage
		if get_hit_player and not get_hit_player.is_playing():
			get_hit_player.play()

	if current_hp <= 0 and is_alive:
		current_hp = 0
		is_alive = false
		emit_signal("zero_health")
	_update_displays()
	return
