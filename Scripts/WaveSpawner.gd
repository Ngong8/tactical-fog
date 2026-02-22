extends Node2D
class_name WaveSpawner

@export var wave_1_enemies : Array[Dictionary] = [
	{ "Normal": 15, "Heavy": 1, "Specialist": 0 },
	{ "Normal": 8, "Heavy": 3, "Specialist": 0 },
]
@export var wave_2_enemies : Array[Dictionary] = [
	{ "Normal": 12, "Heavy": 2, "Specialist": 1 },
	{ "Normal": 10, "Heavy": 3, "Specialist": 1 },
	{ "Normal": 7, "Heavy": 3, "Specialist": 2 },
]
@export var wave_3_enemies : Array[Dictionary] = [
	#{ "Normal": 16, "Heavy": 2, "Specialist": 1 },
	#{ "Normal": 11, "Heavy": 6, "Specialist": 2 },
	#{ "Normal": 6, "Heavy": 7, "Specialist": 1 },
	{ "Normal": 25, "Heavy": 5, "Specialist": 5 },
	{ "Normal": 22, "Heavy": 4, "Specialist": 6 },
	{ "Normal": 24, "Heavy": 7, "Specialist": 4 },
]
#region Not enough time to place up to 10 waves, go with 3 waves will do.
@export var wave_4_enemies : Array[Dictionary] = [
	{ "Normal": 4, "Heavy": 8, "Specialist": 2 },
	{ "Normal": 6, "Heavy": 7, "Specialist": 3 },
]
@export var wave_5_enemies : Array[Dictionary] = [
	{ "Normal": 7, "Heavy": 1, "Specialist": 5 },
	{ "Normal": 9, "Heavy": 0, "Specialist": 6 },
	{ "Normal": 5, "Heavy": 0, "Specialist": 7 },
]
@export var wave_6_enemies : Array[Dictionary] = [
	{ "Normal": 14, "Heavy": 2, "Specialist": 0 },
	{ "Normal": 15, "Heavy": 1, "Specialist": 0 },
	{ "Normal": 17, "Heavy": 0, "Specialist": 0 },
]
@export var wave_7_enemies : Array[Dictionary] = [
	{ "Normal": 10, "Heavy": 3, "Specialist": 0 },
	{ "Normal": 8, "Heavy": 1, "Specialist": 1 },
	{ "Normal": 12, "Heavy": 1, "Specialist": 0 },
]
@export var wave_8_enemies : Array[Dictionary] = [
	{ "Normal": 20, "Heavy": 1, "Specialist": 1 },
	{ "Normal": 22, "Heavy": 2, "Specialist": 0 },
]
@export var wave_9_enemies : Array[Dictionary] = [
	{ "Normal": 25, "Heavy": 5, "Specialist": 3 },
	{ "Normal": 20, "Heavy": 7, "Specialist": 4 },
]
@export var wave_10_enemies : Array[Dictionary] = [
	{ "Normal": 15, "Heavy": 5, "Specialist": 5 },
	{ "Normal": 15, "Heavy": 4, "Specialist": 6 },
]
#endregion


@export var wave_1_allies : Array[Dictionary] = [
	{ "Normal": 1, "Heavy": 1, "Specialist": 0 },
	{ "Normal": 3, "Heavy": 0, "Specialist": 0 },
]
@export var wave_2_allies : Array[Dictionary] = [
	{ "Normal": 4, "Heavy": 1, "Specialist": 1 },
	{ "Normal": 5, "Heavy": 3, "Specialist": 1 },
	{ "Normal": 3, "Heavy": 2, "Specialist": 2 },
]
@export var wave_3_allies : Array[Dictionary] = [
	{ "Normal": 8, "Heavy": 5, "Specialist": 2 },
	{ "Normal": 10, "Heavy": 4, "Specialist": 3 },
	{ "Normal": 12, "Heavy": 2, "Specialist": 4 },
]

#Spread is to subtract, Fire Rate is to subtract, Damage is by addition.
@export var wave_2_rewards : Array[Dictionary] = [
	{ "Spread" : 0.1, "Fire Rate": 0.01, "Damage": 2 },
	{ "Spread" : 0.185, "Fire Rate": 0.02, "Damage": 1 },
	{ "Spread" : 0.155, "Fire Rate": 0.015, "Damage": 4 },
]
@export var wave_3_rewards : Array[Dictionary] = [
	{ "Spread" : 0.25, "Fire Rate": 0.025, "Damage": 1 },
	{ "Spread" : 0.278, "Fire Rate": 0.03, "Damage": 2 },
	{ "Spread" : 0.315, "Fire Rate": 0.015, "Damage": 5 },
]

@onready var game_world: GameWorld = $".."

const MAX_WAVES : int = 3
const SOLDIER = preload("res://Scenes/Soldier.tscn")
const BOSS = preload("res://Scenes/Boss.tscn")

var current_wave : int = 0
var utilise_wave_enemies : Dictionary = {}
var utilise_wave_allies : Dictionary = {}
var utilise_wave_rewards : Dictionary = {}

func _give_rewards_by_wave() -> void:
	if current_wave > 1:
		match current_wave:
			2:
				utilise_wave_rewards = wave_2_rewards.pick_random()
			3:
				utilise_wave_rewards = wave_3_rewards.pick_random()
			_:
				utilise_wave_rewards = { "Spread": 0, "Fire Rate": 0, "Damage": 0 }

		#Player properties
		Globals.player_current_spread_properties[0] -= utilise_wave_rewards.get("Spread")
		Globals.player_current_spread_properties[1] -= utilise_wave_rewards.get("Spread")
		Globals.player_current_spread_properties[2] -= utilise_wave_rewards.get("Spread")
		Globals.player_current_fire_rate_properties[0] -= utilise_wave_rewards.get("Fire Rate")
		Globals.player_current_fire_rate_properties[1] -= utilise_wave_rewards.get("Fire Rate")
		Globals.player_current_fire_rate_properties[2] -= utilise_wave_rewards.get("Fire Rate")
		Globals.player_current_damage_properties[0] += utilise_wave_rewards.get("Damage")
		Globals.player_current_damage_properties[1] += utilise_wave_rewards.get("Damage")
		Globals.player_current_damage_properties[2] += utilise_wave_rewards.get("Damage")
		#Ally properties
		Globals.ally_current_spread_properties[0] -= utilise_wave_rewards.get("Spread")
		Globals.ally_current_spread_properties[1] -= utilise_wave_rewards.get("Spread")
		Globals.ally_current_spread_properties[2] -= utilise_wave_rewards.get("Spread")
		Globals.ally_current_damage_properties[0] += 1
		Globals.ally_current_damage_properties[1] += 1
		Globals.ally_current_damage_properties[2] += 2
		#Enemy properties
		Globals.enemy_current_spread_properties[0] -= utilise_wave_rewards.get("Spread")
		Globals.enemy_current_spread_properties[1] -= utilise_wave_rewards.get("Spread")
		Globals.enemy_current_spread_properties[2] -= utilise_wave_rewards.get("Spread")
		Globals.enemy_current_damage_properties[0] += 1
		Globals.enemy_current_damage_properties[1] += 1
		Globals.enemy_current_damage_properties[2] += randi_range(1,2)
	return

func _spawn_units_by_wave(wave : int = 0):
	current_wave = wave
	_give_rewards_by_wave()

	match wave:
		1:
			utilise_wave_enemies = wave_1_enemies.pick_random()
			utilise_wave_allies = wave_1_allies.pick_random()
		2:
			utilise_wave_enemies = wave_2_enemies.pick_random()
			utilise_wave_allies = wave_2_allies.pick_random()
		3:
			utilise_wave_enemies = wave_3_enemies.pick_random()
			utilise_wave_allies = wave_3_allies.pick_random()
		4:
			utilise_wave_enemies = wave_4_enemies.pick_random()
		5:
			utilise_wave_enemies = wave_5_enemies.pick_random()
		6:
			utilise_wave_enemies = wave_6_enemies.pick_random()
		7:
			utilise_wave_enemies = wave_7_enemies.pick_random()
		8:
			utilise_wave_enemies = wave_8_enemies.pick_random()
		9:
			utilise_wave_enemies = wave_9_enemies.pick_random()
		10:
			utilise_wave_enemies = wave_10_enemies.pick_random()
		_:
			utilise_wave_enemies = { "Normal": 0, "Heavy": 0, "Specialist": 0 }
			utilise_wave_allies = { "Normal": 0, "Heavy": 0, "Specialist": 0 }

	var entities : Node2D = $"../NavigationRegion2D/Entities"
	var normal_enemies : int = utilise_wave_enemies.get("Normal")
	var heavy_enemies : int = utilise_wave_enemies.get("Heavy")
	var specialist_enemies : int = utilise_wave_enemies.get("Specialist")
	var normal_allies : int = utilise_wave_allies.get("Normal")
	var heavy_allies : int = utilise_wave_allies.get("Heavy")
	var specialist_allies : int = utilise_wave_allies.get("Specialist")

	#For now, 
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

func _ready() -> void:
	_reset_waves()
	return
