extends Node2D
class_name PlantDecoration

@export var hurt_box_component : HurtBoxComponent

@onready var grass_graphics: Sprite2D = $Grass
@onready var small_shadow: Sprite2D = $SmallShadow

func _reset_decoration() -> void:
	grass_graphics.show()
	small_shadow.show()
	hurt_box_component.set_deferred("monitorable", true)
	hurt_box_component._update_stats()
	return

func _ready() -> void:
	_reset_decoration()
	return

func _on_HurtBoxComponent_zero_health() -> void:
	grass_graphics.hide()
	small_shadow.hide()
	hurt_box_component.set_deferred("monitorable", false)
	return
