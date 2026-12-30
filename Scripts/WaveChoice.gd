extends Resource
##This custom Resource class includes the properties of reward table for both the player side and enemy side, after a wave of enemies is cleared before boss battle and/or last wave.
class_name WaveChoice

#region Other properties
@export_multiline var description : String = ""
#endregion
#region The weaponry upgrades as rewards after clearing a wave.
@export var weapon_reward : WeaponComponent.WEAPONS = WeaponComponent.WEAPONS.NONE
@export var autogun_properties : Dictionary = { "Spread": 0.0, "Fire Rate": 0.0, "Damage": 0, "Bullet Count": 0, "Shred": 0 }
@export var scattergun_properties : Dictionary = { "Spread": 0.0, "Fire Rate": 0.0, "Damage": 0, "Bullet Count": 0, "Shred": 0 }
@export var piercinggun_properties : Dictionary = { "Spread": 0.0, "Fire Rate": 0.0, "Damage": 0, "Bullet Count": 0, "Shred": 0 }
@export var auto_spread : float = 0.0
@export var auto_fire_rate : float = 0.0
@export var auto_damage : int = 0
@export var scatter_spread : float = 0.0
@export var scatter_fire_rate : float = 0.0
@export var scatter_damage : int = 0
@export var piercing_spread : float = 0.0
@export var piercing_fire_rate : float = 0.0
@export var piercing_damage : int = 0
#endregion
#region The units added to either side after clearing a wave.
@export var units : Dictionary = { "Normal": 0, "Heavy": 0, "Specialist": 0 }
@export var normal_units : int = 0
@export var heavy_units : int = 0
@export var specialist_units : int = 0
#endregion
