extends Panel
class_name ChoicePanel

@export var choice_list_grid : GridContainer
@export var proceed_btn : Button

@onready var choice_name: Label = $ChoiceName
@onready var choice_icon: TextureRect = $ChoiceIcon
@onready var choice_content: RichTextLabel = $ChoiceContent

var is_selected : bool = false

func _update_selected_highlight() -> void:
	modulate = Color.WHITE if is_selected else Color(0.784, 0.784, 0.784, 0.784)
	return

func _update_click_trigger() -> void:
	if not choice_list_grid or not proceed_btn:	return

	for c in choice_list_grid.get_children():
		if c is ChoicePanel:
			if c.is_selected:
				c.is_selected = false
				c._update_selected_highlight()

	is_selected = true
	proceed_btn.disabled = false
	_update_selected_highlight()
	return 

func _ready() -> void:
	_update_selected_highlight()
	return

func _on_ChoiceBtn_pressed() -> void:
	_update_click_trigger()
	return 
