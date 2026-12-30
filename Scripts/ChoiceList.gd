extends Resource
##This custom Resource class can store a list of WaveChoice custom Resource files, for the player and enemy sides. This displays in the UpgradeScreen node, up to 3 choices in a list in maximum.
class_name ChoiceList

@export var choice_name : Array[String] = []
@export var choice_icon : Array[Texture] = []
@export var player_choices : Array[WaveChoice] = []
@export var ally_choices : Array[WaveChoice] = []
@export var enemy_choices : Array[WaveChoice] = []
