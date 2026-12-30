extends StaticBody2D
class_name StoneCover

enum TYPE { SMALL, LARGE }

@export var hurt_box_component : HurtBoxComponent
@export var small_stone_static_col : CollisionShape2D
@export var large_stone_static_col : CollisionShape2D
@export var small_stone_hurt_col : CollisionShape2D
@export var large_stone_hurt_col : CollisionShape2D

var stone_type : TYPE = TYPE.LARGE
@onready var small_graphics: Node2D = $SmallGraphics
@onready var small_stone: Sprite2D = $SmallGraphics/SmallStone
@onready var large_graphics: Node2D = $LargeGraphics
@onready var large_stone_1: Sprite2D = $LargeGraphics/LargeStone1
@onready var large_stone_2: Sprite2D = $LargeGraphics/LargeStone2
@onready var destroyed_graphics: Node2D = $DestroyedGraphics

func _reset_cover() -> void:
	match stone_type:
		TYPE.SMALL:
			small_graphics.show()
			small_stone.show()
			large_graphics.hide()
			destroyed_graphics.hide()

			small_stone_static_col.set_deferred("disabled", false)
			large_stone_static_col.set_deferred("disabled", true)
			small_stone_hurt_col.set_deferred("disabled", false)
			large_stone_hurt_col.set_deferred("disabled", true)
			hurt_box_component.health_point = 175
		TYPE.LARGE:
			small_graphics.hide()
			large_graphics.show()
			destroyed_graphics.hide()

			if randf() > 0.5:
				large_stone_1.show()
				large_stone_2.hide()
			else:
				large_stone_1.hide()
				large_stone_2.show()

			small_stone_static_col.set_deferred("disabled", true)
			large_stone_static_col.set_deferred("disabled", false)
			small_stone_hurt_col.set_deferred("disabled", true)
			large_stone_hurt_col.set_deferred("disabled", false)
			hurt_box_component.health_point = 450

	hurt_box_component.set_deferred("monitorable", true)
	hurt_box_component._update_stats()
	return

# Called when the node enters the scene stone for the first time.
func _ready() -> void:
	_reset_cover()
	return


func _on_HurtBoxComponent_zero_health() -> void:
	small_stone_static_col.set_deferred("disabled", true)
	large_stone_static_col.set_deferred("disabled", true)
	small_stone_hurt_col.set_deferred("disabled", true)
	large_stone_hurt_col.set_deferred("disabled", true)
	hurt_box_component.set_deferred("monitorable", false)
	small_graphics.hide()
	large_graphics.hide()
	destroyed_graphics.show()
	return
