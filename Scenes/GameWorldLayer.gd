extends CanvasLayer

@export var game_world : GameWorld

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("cancel_pause"):
		var player : Player = game_world.get_node_or_null("NavigationRegion2D/Entities/Player")
		if player and (player.is_gained_control or not player.hurt_box_component.is_alive):
			game_world.is_game_paused = !game_world.is_game_paused
			game_world._toggle_game_pause()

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

func _on_CreditsBtn_pressed() -> void:
	game_world.credits.show()
	game_world.main_menu.hide()
	game_world.pause_menu.hide()
	game_world.hud.hide()
	return

func _on_CloseCreditsBtn_pressed() -> void:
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

	game_world._end_game()
	AudioServer.set_bus_effect_enabled(1,0,false)
	AudioServer.set_bus_effect_enabled(2,0,false)
	AudioServer.set_bus_effect_enabled(1,1,false)
	AudioServer.set_bus_effect_enabled(2,1,false)
	game_world.is_called_to_reset = true
	game_world.result_screen.hide()
	game_world._init_reset_properties()
	return
