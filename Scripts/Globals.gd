extends Node

#All weaponry properties categorized by team types[Player, Ally, Enemy] and weapon types[AUTOGUN, SCATTERGUN, PIERCINGGUN]
#region Player global properties
##Fire rate for every weapon acquired by player character.
var player_fire_rate_properties : Array[float] = [0.2, 0.7, 1.05]
##Spread for every weapon acquired by player character.
var player_spread_properties : Array[float] = [2.0, 5.0, 1.0]
##Damage for every weapon acquired by player character.
var player_damage_properties : Array[int] = [6, 5, 15]

var player_current_fire_rate_properties : Array[float]
var player_current_spread_properties : Array[float]
var player_current_damage_properties : Array[int]
#endregion

#region Ally global properties
##Fire rate for every weapon acquired by ally units.
var ally_fire_rate_properties : Array[float] = [0.3, 1.0, 1.35]
##Spread for every weapon acquired by ally units.
var ally_spread_properties : Array[float] = [2.75, 5.75, 1.5]
##Damage for every weapon acquired by ally units.
var ally_damage_properties : Array[int] = [5, 4, 10]

var ally_current_fire_rate_properties : Array[float]
var ally_current_spread_properties : Array[float]
var ally_current_damage_properties : Array[int]
#endregion

#region Enemy global properties
##Fire rate for every weapon acquired by enemy units.
var enemy_fire_rate_properties : Array[float] = [0.3, 1.0, 1.35]
##Spread for every weapon acquired by enemy units.
var enemy_spread_properties : Array[float] = [3.5, 7.0, 1.8]
##Damage for every weapon acquired by enemy units.
var enemy_damage_properties : Array[int] = [4, 3, 8]

var enemy_current_fire_rate_properties : Array[float]
var enemy_current_spread_properties : Array[float]
var enemy_current_damage_properties : Array[int]
#endregion

##Reset to default properties after completed a run, either failure or victorious.
func _reset_to_default_properties() -> void:
	player_current_fire_rate_properties.clear()
	player_current_spread_properties.clear()
	player_current_damage_properties.clear()
	ally_current_fire_rate_properties.clear()
	ally_current_spread_properties.clear()
	ally_current_damage_properties.clear()
	enemy_current_fire_rate_properties.clear()
	enemy_current_spread_properties.clear()
	enemy_current_damage_properties.clear()

	player_current_fire_rate_properties.append_array(player_fire_rate_properties)
	player_current_spread_properties.append_array(player_spread_properties)
	player_current_damage_properties.append_array(player_damage_properties)
	ally_current_fire_rate_properties.append_array(ally_fire_rate_properties)
	ally_current_spread_properties.append_array(ally_spread_properties)
	ally_current_damage_properties.append_array(ally_damage_properties)
	enemy_current_fire_rate_properties.append_array(enemy_fire_rate_properties)
	enemy_current_spread_properties.append_array(enemy_spread_properties)
	enemy_current_damage_properties.append_array(enemy_damage_properties)
	return
