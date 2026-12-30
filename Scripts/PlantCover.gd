extends StaticBody2D
class_name PlantCover

enum TYPE { SMALL, LARGE }

@export var hurt_box_component : HurtBoxComponent
@export var small_tree_static_col : CollisionShape2D
@export var large_tree_static_col : CollisionShape2D
@export var small_tree_hurt_col : CollisionShape2D
@export var large_tree_hurt_col : CollisionShape2D

var plant_type : TYPE = TYPE.LARGE
@onready var small_graphics: Node2D = $SmallGraphics
@onready var large_graphics: Node2D = $LargeGraphics
@onready var small_tree_1: Sprite2D = $SmallGraphics/SmallTree1
@onready var small_tree_2: Sprite2D = $SmallGraphics/SmallTree2
@onready var large_tree_1: Sprite2D = $LargeGraphics/LargeTree1
@onready var large_tree_2: Sprite2D = $LargeGraphics/LargeTree2
@onready var empty_tree: Sprite2D = $EmptyTree
@onready var grass: Sprite2D = $Grass

func _reset_cover() -> void:
	match plant_type:
		TYPE.SMALL:
			small_graphics.show()
			large_graphics.hide()
			empty_tree.hide()
			grass.hide()

			if randf() > 0.5:
				small_tree_1.show()
				small_tree_2.hide()
			else:
				small_tree_1.hide()
				small_tree_2.show()

			small_tree_static_col.set_deferred("disabled", false)
			large_tree_static_col.set_deferred("disabled", true)
			small_tree_hurt_col.set_deferred("disabled", false)
			large_tree_hurt_col.set_deferred("disabled", true)
			hurt_box_component.health_point = 80
		TYPE.LARGE:
			small_graphics.hide()
			large_graphics.show()
			empty_tree.hide()
			grass.hide()

			if randf() > 0.5:
				large_tree_1.show()
				large_tree_2.hide()
			else:
				large_tree_1.hide()
				large_tree_2.show()

			small_tree_static_col.set_deferred("disabled", true)
			large_tree_static_col.set_deferred("disabled", false)
			small_tree_hurt_col.set_deferred("disabled", true)
			large_tree_hurt_col.set_deferred("disabled", false)
			hurt_box_component.health_point = 200

	hurt_box_component.set_deferred("monitorable", true)
	hurt_box_component._update_stats()
	return

func _ready() -> void:
	var random_seed : int = randi() % 100 + 1
	if random_seed <= 25:
		plant_type = TYPE.SMALL
	else:
		plant_type = TYPE.LARGE

	_reset_cover()
	return

func _on_HurtBoxComponent_zero_health() -> void:
	small_tree_static_col.set_deferred("disabled", true)
	large_tree_static_col.set_deferred("disabled", true)
	small_tree_hurt_col.set_deferred("disabled", true)
	large_tree_hurt_col.set_deferred("disabled", true)
	hurt_box_component.set_deferred("monitorable", false)
	small_graphics.hide()
	large_graphics.hide()
	empty_tree.show()
	grass.hide()
	return
