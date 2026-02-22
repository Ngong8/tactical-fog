extends Area2D
class_name Selectables

@onready var circle_select_graphics: Sprite2D = $CircleSelectGraphics

##Determine if the unit can be selected by mouse click, set through the WeaponComponent's [code]team_type[/code].
var is_selectable : bool = false
##Determine if the unit is selected from mouse click or existed group(s).
var is_selected : bool = false

func _ready() -> void:
	circle_select_graphics.hide()
	return

func _toggle_selected() -> void:
	if is_selectable:
		is_selected = !is_selected
		circle_select_graphics.visible = is_selected
	return
