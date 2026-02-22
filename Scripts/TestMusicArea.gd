@tool
extends Area2D
class_name TestMusicComponent

#enum Music {MAIN_MENU, NORMAL, DIALOGUE, BOSS, VICTORY, LOSS}
var music_list : Array[String] = ["Main Menu", "Normal", "Dialogue", "Boss", "Victory", "Loss"]

@export var music_player : AudioStreamPlayer
@export_enum("Main Menu", "Normal", "Dialogue", "Boss", "Victory", "Loss") var music_name : String:
	set(value):
		music_name = value
		$Label.text = "Music: <" + music_name + ">"

func _on_area_entered(area: Area2D) -> void:
	if area is HurtBoxComponent and music_player and area.find_parent("Player"):
		var stream : AudioStream = music_player.stream
		if stream is AudioStreamInteractive:
			music_player.set("parameters/switch_to_clip", music_name)
	return
