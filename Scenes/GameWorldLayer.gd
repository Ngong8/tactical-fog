extends CanvasLayer
class_name GameWorldLayer

@export var game_world : GameWorld

@onready var options: Control = $Options

@onready var slow_down_effect: TextureRect = $HUD/SlowDownEffect
@onready var autogun_icon: TextureRect = $HUD/Weaponry/GridContainer/AutogunIcon
@onready var scattergun_icon: TextureRect = $HUD/Weaponry/GridContainer/ScattergunIcon
@onready var piercinggun_icon: TextureRect = $HUD/Weaponry/GridContainer/PiercinggunIcon
@onready var autogun_info_lbl: Label = $HUD/Weaponry/GridContainer/AutogunInfoLbl
@onready var scattergun_info_lbl: Label = $HUD/Weaponry/GridContainer/ScattergunInfoLbl
@onready var piercinggun_info_lbl: Label = $HUD/Weaponry/GridContainer/PiercinggunInfoLbl
@onready var selected_weapon_icon: TextureRect = $HUD/Weaponry/SelectedWeaponIcon

@onready var upgrade_screen: Control = $UpgradeScreen
@onready var upgrade_grid: GridContainer = $UpgradeScreen/GridContainer
@onready var proceed_btn: Button = $UpgradeScreen/ProceedBtn

var game_slow_down : bool = false
var update_ticks : int = 0

const MAX_UPDATE_TICKS : int = 120

func _update_hud_displays() -> void:
	var player : Player = game_world.get_node_or_null("NavigationRegion2D/Entities/Player")
	var player_weaponry : WeaponComponent = player.weapon_component

	if player_weaponry.acquired_weapons.has(player_weaponry.WEAPONS.AUTOGUN):
		autogun_icon.show()
		autogun_info_lbl.show()
	else:
		autogun_icon.hide()
		autogun_info_lbl.hide()
	if player_weaponry.acquired_weapons.has(player_weaponry.WEAPONS.SCATTERGUN):
		scattergun_icon.show()
		scattergun_info_lbl.show()
	else:
		scattergun_icon.hide()
		scattergun_info_lbl.hide()
	if player_weaponry.acquired_weapons.has(player_weaponry.WEAPONS.PIERCINGGUN):
		piercinggun_icon.show()
		piercinggun_info_lbl.show()
	else:
		piercinggun_icon.hide()
		piercinggun_info_lbl.hide()

	autogun_info_lbl.text = "Auto-gun\nFire rate: " + str(Globals.player_current_fire_rate_properties[0]) + "s     Damage: " + str(Globals.player_current_damage_properties[0]) + "\nSpread: " + str(Globals.player_current_spread_properties[0])
	scattergun_info_lbl.text = "Scatter gun\nFire rate: " + str(Globals.player_current_fire_rate_properties[1]) + "s     Damage: " + str(Globals.player_current_damage_properties[1]) + "x5\nSpread: " + str(Globals.player_current_spread_properties[1])
	piercinggun_info_lbl.text = "Piercing gun\nFire rate: " + str(Globals.player_current_fire_rate_properties[2]) + "s     Damage: " + str(Globals.player_current_damage_properties[2]) + "\nSpread: " + str(Globals.player_current_spread_properties[2])

	match player_weaponry.current_weapon:
		player_weaponry.WEAPONS.AUTOGUN:
			selected_weapon_icon.global_position = Vector2(0,0)
		player_weaponry.WEAPONS.SCATTERGUN:
			selected_weapon_icon.global_position = Vector2(0,100)
		player_weaponry.WEAPONS.PIERCINGGUN:
			selected_weapon_icon.global_position = Vector2(0,200)
	#selected_weapon_icon
	return

func _update_upgrades_choices_displays(choice_list : ChoiceList) -> void:
	if not choice_list: return

	var player_choices : Array[WaveChoice] = choice_list.player_choices
	var ally_choices : Array[WaveChoice] = choice_list.ally_choices
	var enemy_choices : Array[WaveChoice] = choice_list.enemy_choices

	var choice_pnls : Array[Node] = upgrade_grid.get_children()
	upgrade_grid.columns = choice_list.player_choices.size()
	print_debug(choice_pnls)
	print_debug(upgrade_grid.columns)
	for c in choice_pnls:
		if c is ChoicePanel:
			c.hide()
	
	for i in upgrade_grid.columns:
		if choice_pnls[i] is ChoicePanel:
			var c : ChoicePanel = choice_pnls[i]
			var player_string : String = ""
			var ally_string : String = ""
			var enemy_string : String = ""
			if player_choices[i]:
				player_string = player_choices[i].description
			if ally_choices[i]:
				ally_string = ally_choices[i].description
			if enemy_choices[i]:
				enemy_string = enemy_choices[i].description
			
			c.choice_name.text = choice_list.choice_name[i]
			#c.choice_icon
			c.choice_content.text = "Player get:\n[ul bullet=-]\n" + player_string + "\n[/ul]\nAlly get:\n[ul bullet=-]\n" + ally_string + "\n[/ul]\nEnemy get:\n[ul bullet=-]\n" + enemy_string + "\n[/ul]"
			c.show()

	proceed_btn.disabled = true
	return

func _toggle_game_slowdown() -> void:
	Engine.time_scale = 0.2 if game_slow_down else 1.0

	slow_down_effect.visible = game_slow_down
	AudioServer.set_bus_effect_enabled(1,0,game_slow_down)
	AudioServer.set_bus_effect_enabled(2,0,game_slow_down)
	AudioServer.set_bus_effect_enabled(2,2,game_slow_down)
	return

func _ready() -> void:
	options.hide()
	upgrade_screen.hide()
	slow_down_effect.hide()
	return

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_game_slowdown") and game_world.is_game_started:
		game_slow_down = !game_slow_down
		_toggle_game_slowdown()
	
	if event.is_action_pressed("cancel_pause"):
		var player : Player = game_world.get_node_or_null("NavigationRegion2D/Entities/Player")
		if player and (player.is_gained_control or not player.hurt_box_component.is_alive):
			game_world.is_game_paused = !game_world.is_game_paused
			game_world._toggle_game_pause()

func _physics_process(_delta: float) -> void:
	update_ticks += 1
	if update_ticks > MAX_UPDATE_TICKS:
		_update_hud_displays()
		update_ticks = 0
	return

func _on_StartBtn_pressed() -> void:
	game_world._start_game()
	var player : CharacterBody2D = game_world.get_node_or_null("NavigationRegion2D/Entities/Player")
	if player:
		player.is_gained_control = true
		game_world.main_menu.hide()
		game_world.pause_menu.hide()
		game_world.hud.show()
		game_world.music_player.set("parameters/switch_to_clip", "Normal")
	return

func _on_OptionsBtn_pressed() -> void:
	options.show()
	game_world.credits.hide()
	game_world.main_menu.hide()
	game_world.pause_menu.hide()
	upgrade_screen.hide()
	game_world.hud.hide()
	return

func _on_CreditsBtn_pressed() -> void:
	game_world.credits.show()
	game_world.main_menu.hide()
	game_world.pause_menu.hide()
	upgrade_screen.hide()
	game_world.hud.hide()
	return

func _on_CloseMenuBtn_pressed() -> void:
	options.hide()
	game_world.credits.hide()
	game_world.main_menu.show()
	return

func _on_ResumeBtn_pressed() -> void:
	var player : CharacterBody2D = game_world.get_node_or_null("NavigationRegion2D/Entities/Player")
	if player and player.is_gained_control and game_world.is_game_paused:
		game_world.is_game_paused = false
		game_world._toggle_game_pause()
	return

func _on_MainMenuBtn_pressed() -> void:
	var player : Player = game_world.get_node_or_null("NavigationRegion2D/Entities/Player")
	if player:
		player.is_gained_control = false
		player.global_position = Vector2.ZERO
		player.hurt_box_component.is_alive = true
		player.hurt_box_component._repair_armor(10)
		player.hurt_box_component._heal(1000)
		player.get_node("Col").set_deferred("disabled", false)
		player.hurt_box_component.set_deferred("monitorable", true)

	game_slow_down = false
	_toggle_game_slowdown()
	game_world._end_game()
	AudioServer.set_bus_effect_enabled(1,0,false)
	AudioServer.set_bus_effect_enabled(2,0,false)
	AudioServer.set_bus_effect_enabled(1,1,false)
	AudioServer.set_bus_effect_enabled(2,1,false)
	AudioServer.set_bus_effect_enabled(2,2,false)
	game_world.is_called_to_reset = true
	game_world._init_reset_properties()
	return

func _on_ProceedBtn_pressed() -> void:
	var chosen_choice : int = 0
	var choice_pnls : Array[Node] = upgrade_grid.get_children()
	for c in choice_pnls:
		if c is ChoicePanel:
			if c.is_selected:
				break
			chosen_choice += 1
	
	upgrade_screen.hide()
	game_world._trigger_next_wave(chosen_choice)
	_update_hud_displays()
	return

func _on_QuitBtn_pressed() -> void:
	get_tree().quit()
	return
