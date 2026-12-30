extends Node2D
class_name WaveSpawner

#TODO: Change all of these hardcoded lists to use custom Resource files (WaveChoice and ChoiceList) properties to use.
#TODO: First and final wave always not leaving the player a choice of upgrades to take, only spawning units in both sides right away.
@export var wave_1_properties : ChoiceList
@export var wave_2_properties : ChoiceList
@export var wave_3_properties : ChoiceList
@export var wave_4_properties : ChoiceList
@export var wave_5_properties : ChoiceList
@export var wave_6_properties : ChoiceList
@export var wave_7_properties : ChoiceList
@export var wave_8_properties : ChoiceList
@export var wave_9_properties : ChoiceList
@export var wave_10_properties : ChoiceList



#TODO: Want to give scatter gun as a compulsory reward in wave 2, give piercing gun as a compulsory reward in wave 6.

@onready var game_world: GameWorld = $".."

const MAX_WAVES : int = 3
const SOLDIER = preload("res://Scenes/Soldier.tscn")
const BOSS = preload("res://Scenes/Boss.tscn")
const PLANT_COVER = preload("res://Scenes/PlantCover.tscn")

var current_wave : int = 0
var utilise_wave_enemies : Dictionary = {}
var utilise_wave_allies : Dictionary = {}
var utilise_wave_rewards : Dictionary = {}

func _list_choices() -> ChoiceList:
	var current_choice_list : ChoiceList
	
	match current_wave:
		1:
			current_choice_list = wave_1_properties
			print_debug(wave_1_properties)
		2:
			current_choice_list = wave_2_properties
			print_debug(wave_2_properties)
		3:
			current_choice_list = wave_3_properties
			print_debug(wave_3_properties)
		4:
			current_choice_list = wave_4_properties
			print_debug(wave_4_properties)
		5:
			current_choice_list = wave_5_properties
			print_debug(wave_5_properties)
		6:
			current_choice_list = wave_6_properties
			print_debug(wave_6_properties)
		7:
			current_choice_list = wave_7_properties
			print_debug(wave_7_properties)
		8:
			current_choice_list = wave_8_properties
			print_debug(wave_8_properties)
		9:
			current_choice_list = wave_9_properties
			print_debug(wave_9_properties)
		10:
			current_choice_list = wave_10_properties
			print_debug(wave_10_properties)
		_:
			current_choice_list = null

	return current_choice_list

func _give_rewards_by_wave(choice_idx : int) -> void:
	var player_rewards : WaveChoice
	var ally_rewards : WaveChoice
	var enemy_rewards : WaveChoice
	
	if current_wave > 1:
		match current_wave:
			2:
				player_rewards = wave_2_properties.player_choices[choice_idx]
				ally_rewards = wave_2_properties.ally_choices[choice_idx]
				enemy_rewards = wave_2_properties.enemy_choices[choice_idx]
			3:
				player_rewards = wave_3_properties.player_choices[choice_idx]
				ally_rewards = wave_3_properties.ally_choices[choice_idx]
				enemy_rewards = wave_3_properties.enemy_choices[choice_idx]
			_:
				utilise_wave_rewards = { "Spread": 0, "Fire Rate": 0, "Damage": 0 }

		#Player properties
		if player_rewards:
			Globals.player_current_spread_properties[0] -= player_rewards.auto_spread
			Globals.player_current_spread_properties[1] -= player_rewards.scatter_spread
			Globals.player_current_spread_properties[2] -= player_rewards.piercing_spread
			Globals.player_current_fire_rate_properties[0] -= player_rewards.auto_fire_rate
			Globals.player_current_fire_rate_properties[1] -= player_rewards.scatter_fire_rate
			Globals.player_current_fire_rate_properties[2] -= player_rewards.piercing_fire_rate
			Globals.player_current_damage_properties[0] += player_rewards.auto_damage
			Globals.player_current_damage_properties[1] += player_rewards.scatter_damage
			Globals.player_current_damage_properties[2] += player_rewards.piercing_damage
		#Ally properties
		if ally_rewards:
			Globals.ally_current_spread_properties[0] -= ally_rewards.auto_spread
			Globals.ally_current_spread_properties[1] -= ally_rewards.scatter_spread
			Globals.ally_current_spread_properties[2] -= ally_rewards.piercing_spread
			Globals.ally_current_fire_rate_properties[0] -= ally_rewards.auto_fire_rate
			Globals.ally_current_fire_rate_properties[1] -= ally_rewards.scatter_fire_rate
			Globals.ally_current_fire_rate_properties[2] -= ally_rewards.piercing_fire_rate
			Globals.ally_current_damage_properties[0] += ally_rewards.auto_damage
			Globals.ally_current_damage_properties[1] += ally_rewards.scatter_damage
			Globals.ally_current_damage_properties[2] += ally_rewards.piercing_damage
		#Enemy properties
		if enemy_rewards:
			Globals.enemy_current_spread_properties[0] -= enemy_rewards.auto_spread
			Globals.enemy_current_spread_properties[1] -= enemy_rewards.scatter_spread
			Globals.enemy_current_spread_properties[2] -= enemy_rewards.piercing_spread
			Globals.enemy_current_fire_rate_properties[0] -= enemy_rewards.auto_fire_rate
			Globals.enemy_current_fire_rate_properties[1] -= enemy_rewards.scatter_fire_rate
			Globals.enemy_current_fire_rate_properties[2] -= enemy_rewards.piercing_fire_rate
			Globals.enemy_current_damage_properties[0] += enemy_rewards.auto_damage
			Globals.enemy_current_damage_properties[1] += enemy_rewards.scatter_damage
			Globals.enemy_current_damage_properties[2] += enemy_rewards.piercing_damage
	return

func _spawn_units_by_wave(wave : int = 0, choice_idx : int = 0) -> void:
	utilise_wave_allies = {}
	utilise_wave_enemies = {}

	print_debug(choice_idx)
	match wave:
		1:
			if wave_1_properties.ally_choices[0]:
				utilise_wave_allies = wave_1_properties.ally_choices[0].units
			if wave_1_properties.enemy_choices[0]:
				utilise_wave_enemies = wave_1_properties.enemy_choices[0].units
		2:
			print_debug(wave_2_properties.ally_choices)
			if wave_2_properties.ally_choices[choice_idx]:
				utilise_wave_allies = wave_2_properties.ally_choices[choice_idx].units
			if wave_2_properties.enemy_choices[choice_idx]:
				utilise_wave_enemies = wave_2_properties.enemy_choices[choice_idx].units
		3:
			if wave_3_properties.ally_choices[choice_idx]:
				utilise_wave_allies = wave_3_properties.ally_choices[choice_idx].units
			if wave_3_properties.enemy_choices[choice_idx]:
				utilise_wave_enemies = wave_3_properties.enemy_choices[choice_idx].units
		4:
			if wave_4_properties.ally_choices[choice_idx]:
				utilise_wave_allies = wave_4_properties.ally_choices[choice_idx].units
			if wave_4_properties.enemy_choices[choice_idx]:
				utilise_wave_enemies = wave_4_properties.enemy_choices[choice_idx].units
		5:
			if wave_5_properties.ally_choices[choice_idx]:
				utilise_wave_allies = wave_5_properties.ally_choices[choice_idx].units
			if wave_5_properties.enemy_choices[choice_idx]:
				utilise_wave_enemies = wave_5_properties.enemy_choices[choice_idx].units
		6:
			if wave_6_properties.ally_choices[choice_idx]:
				utilise_wave_allies = wave_6_properties.ally_choices[choice_idx].units
			if wave_6_properties.enemy_choices[choice_idx]:
				utilise_wave_enemies = wave_6_properties.enemy_choices[choice_idx].units
		7:
			if wave_7_properties.ally_choices[choice_idx]:
				utilise_wave_allies = wave_7_properties.ally_choices[choice_idx].units
			if wave_7_properties.enemy_choices[choice_idx]:
				utilise_wave_enemies = wave_7_properties.enemy_choices[choice_idx].units
		8:
			if wave_8_properties.ally_choices[choice_idx]:
				utilise_wave_allies = wave_8_properties.ally_choices[choice_idx].units
			if wave_8_properties.enemy_choices[choice_idx]:
				utilise_wave_enemies = wave_8_properties.enemy_choices[choice_idx].units
		9:
			if wave_9_properties.ally_choices[choice_idx]:
				utilise_wave_allies = wave_9_properties.ally_choices[choice_idx].units
			if wave_9_properties.enemy_choices[choice_idx]:
				utilise_wave_enemies = wave_9_properties.enemy_choices[choice_idx].units
		10:
			if wave_10_properties.ally_choices[choice_idx]:
				utilise_wave_allies = wave_10_properties.ally_choices[choice_idx].units
			if wave_10_properties.enemy_choices[choice_idx]:
				utilise_wave_enemies = wave_10_properties.enemy_choices[choice_idx].units
		_:
			utilise_wave_allies = { "Normal": 0, "Heavy": 0, "Specialist": 0 }
			utilise_wave_enemies = { "Normal": 0, "Heavy": 0, "Specialist": 0 }

	print_debug(utilise_wave_allies)
	print_debug(utilise_wave_enemies)

	var entities : Node2D = $"../NavigationRegion2D/Entities"
	var normal_enemies : int = utilise_wave_enemies.get("Normal") if utilise_wave_enemies else 0
	var heavy_enemies : int = utilise_wave_enemies.get("Heavy") if utilise_wave_enemies else 0
	var specialist_enemies : int = utilise_wave_enemies.get("Specialist") if utilise_wave_enemies else 0
	var normal_allies : int = utilise_wave_allies.get("Normal") if utilise_wave_allies else 0
	var heavy_allies : int = utilise_wave_allies.get("Heavy") if utilise_wave_allies else 0
	var specialist_allies : int = utilise_wave_allies.get("Specialist") if utilise_wave_allies else 0

	for a in normal_allies:
		var inst : Soldier = SOLDIER.instantiate()
		inst.team_type = "Ally"
		inst.hurt_box_component.class_type = "Normal"
		inst.global_position = Vector2(randf_range(-100.0,350.0), randf_range(-250.0,250.0))
		entities.add_child(inst)
	for b in heavy_allies:
		var inst : Soldier = SOLDIER.instantiate()
		inst.team_type = "Ally"
		inst.hurt_box_component.class_type = "Heavy"
		inst.global_position = Vector2(randf_range(-50.0,400.0), randf_range(-200.0,200.0))
		entities.add_child(inst)
	for c in specialist_allies:
		var inst : Soldier = SOLDIER.instantiate()
		inst.team_type = "Ally"
		inst.hurt_box_component.class_type = "Specialist"
		inst.global_position = Vector2(randf_range(-50.0,300.0), randf_range(-100.0,100.0))
		entities.add_child(inst)

	for n in normal_enemies:
		var inst : Soldier = SOLDIER.instantiate()
		inst.team_type = "Enemy"
		inst.hurt_box_component.class_type = "Normal"
		inst.global_position = Vector2(randf_range(650.0,1000.0), randf_range(-250.0,250.0))
		entities.add_child(inst)
	for h in heavy_enemies:
		var inst : Soldier = SOLDIER.instantiate()
		inst.team_type = "Enemy"
		inst.hurt_box_component.class_type = "Heavy"
		inst.global_position = Vector2(randf_range(500.0,850.0), randf_range(-225.0,225.0))
		entities.add_child(inst)
	for s in specialist_enemies:
		var inst : Soldier = SOLDIER.instantiate()
		inst.team_type = "Enemy"
		inst.hurt_box_component.class_type = "Specialist"
		inst.global_position = Vector2(randf_range(600.0,900.0), randf_range(-150.0,150.0))
		entities.add_child(inst)
	#print_debug(get_tree().get_nodes_in_group("Units"))
	#print_debug(get_tree().get_nodes_in_group("Units").size())

	#for cover in range(20):
		#var inst : PlantCover = PLANT_COVER.instantiate()
		#inst.global_position = Vector2(randf_range(250.0,600.0), randf_range(-300.0,300.0))
		#entities.add_child(inst)

	if current_wave >= MAX_WAVES:
		game_world.music_player.set("parameters/switch_to_clip", "Boss")
		var inst : Boss = BOSS.instantiate()
		inst.global_position = Vector2(randf_range(850.0,1250.0), randf_range(-100.0,100.0))
		entities.add_child(inst)

	return

func _reset_waves() -> void:
	current_wave = 0
	utilise_wave_enemies = {}
	utilise_wave_allies = {}
	utilise_wave_rewards = {}
	Globals._reset_to_default_properties()
	return
