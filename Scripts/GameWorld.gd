extends Node2D
class_name GameWorld

@export var music_player : AudioStreamPlayer

@onready var canvas_layer: GameWorldLayer = $CanvasLayer
@onready var main_menu: Control = $CanvasLayer/MainMenu
@onready var credits: Control = $CanvasLayer/Credits
@onready var pause_menu: Control = $CanvasLayer/PauseMenu
@onready var result_screen: Control = $CanvasLayer/ResultScreen
@onready var hud: Control = $CanvasLayer/HUD
@onready var wave_spawner: WaveSpawner = $WaveSpawner
@onready var upgrade_screen: Control = $CanvasLayer/UpgradeScreen
@onready var result_lbl: Label = $CanvasLayer/ResultScreen/ResultLbl

var menu_tween : Tween
var is_called_to_reset : bool = false
var is_game_paused : bool = false
var is_game_started : bool = false
var is_game_ended : bool = true
var is_wave_ended : bool = false
var is_choosing_upgrade : bool = false
var is_upgrade_chosen : bool = false
var player : Player

func _init_reset_properties() -> void:
	is_game_paused = false
	is_game_started = false
	is_game_ended = true
	is_wave_ended = false
	is_choosing_upgrade = false
	is_upgrade_chosen = false
	_toggle_game_pause()
	wave_spawner._reset_waves()
	player = get_node_or_null("NavigationRegion2D/Entities/Player")

	if menu_tween:	menu_tween.kill()

	main_menu.show()
	credits.hide()
	pause_menu.hide()
	hud.hide()
	upgrade_screen.hide()
	result_screen.hide()

	if music_player:
		if is_called_to_reset:
			menu_tween = create_tween()
			menu_tween.tween_property(music_player, "volume_db", -80.0, 0.5)
			await get_tree().create_timer(0.5).timeout
			music_player.stop()
			is_called_to_reset = false

		await get_tree().create_timer(1.0).timeout
		music_player.volume_db = 0.0
		music_player.set("parameters/switch_to_clip", "Main Menu")
		music_player.play()
	return

func _toggle_game_pause() -> void:
	get_tree().paused = is_game_paused
	if is_game_paused:
		pause_menu.show()
		AudioServer.set_bus_effect_enabled(1,1,true)
		AudioServer.set_bus_effect_enabled(2,1,true)
	else:
		pause_menu.hide()
		AudioServer.set_bus_effect_enabled(1,1,false)
		AudioServer.set_bus_effect_enabled(2,1,false)
	return

func _start_game() -> void:
	#Start game and first wave.
	AudioServer.set_bus_effect_enabled(1,0,false)
	AudioServer.set_bus_effect_enabled(2,0,false)
	AudioServer.set_bus_effect_enabled(1,1,false)
	AudioServer.set_bus_effect_enabled(2,1,false)
	AudioServer.set_bus_effect_enabled(2,2,false)
	await get_tree().create_timer(0.5).timeout
	is_game_started = true
	is_game_ended = false
	player.global_position = Vector2(randf_range(-50,50), randf_range(-50,50))
	if wave_spawner:
		wave_spawner.current_wave += 1
		wave_spawner._spawn_units_by_wave(wave_spawner.current_wave)
		await get_tree().create_timer(0.1).timeout
		_setup_wave_monitor()
		#wave_spawner._spawn_units_by_wave(9) #Test purpose.
	return

func _end_game() -> void:
	is_game_ended = true
	var all_units : Array[Node] = get_tree().get_nodes_in_group("Units")
	var enemy_units : Array[Node] = get_tree().get_nodes_in_group("Hostile")
	var covers : Array[Node] = get_tree().get_nodes_in_group("Cover")
	var decorations : Array[Node] = get_tree().get_nodes_in_group("Decoration")
	for a in all_units:
		a.queue_free()
	for e in enemy_units:
		e.queue_free()
	for c in covers:
		if c is PlantCover:
			c._reset_cover()
	for d in decorations:
		if d is PlantDecoration:
			d._reset_decoration()
	return

func _setup_wave_monitor():
	get_tree().node_removed.connect(_on_node_removed)

func _on_node_removed(node: Node):
	if node.is_in_group("Hostile") and is_game_started and not is_game_ended and not is_wave_ended:
		call_deferred("_check_wave_completion")

func _check_wave_completion():
	var remaining_enemies = get_tree().get_nodes_in_group("Hostile")
	if remaining_enemies.size() == 0:
		_trigger_wave_completion()

func _trigger_wave_completion():
	print_debug("Wave completed: " + str(wave_spawner.current_wave))
	is_wave_ended = true
	await get_tree().create_timer(1.5).timeout
	if wave_spawner.current_wave < wave_spawner.MAX_WAVES:
		print_debug("Upgrades appearing, please choose one...")
		wave_spawner.current_wave += 1
		var choice_list : ChoiceList = wave_spawner._list_choices()
		
		canvas_layer.upgrade_screen.show()
		canvas_layer._update_upgrades_choices_displays(choice_list)
		music_player.set("parameters/switch_to_clip", "Dialogue")
	else:
		await get_tree().create_timer(2.0).timeout
		music_player.set("parameters/switch_to_clip", "Victory")
		result_lbl.text = "Victory!"
		result_screen.show()
		print_debug("Victory!!!")

		if player:
			player._end_gameplay()
		is_game_ended = true

func _trigger_next_wave(choice_idx : int) -> void:
	if wave_spawner.current_wave < wave_spawner.MAX_WAVES:
		print_debug("Current wave: " + str(wave_spawner.current_wave))
		wave_spawner._give_rewards_by_wave(choice_idx)
		wave_spawner._spawn_units_by_wave(wave_spawner.current_wave, choice_idx)
		player.global_position = Vector2(randf_range(-50,50), randf_range(-50,50))
		player.hurt_box_component._heal(1000)
		player.hurt_box_component._repair_armor(10)
		music_player.set("parameters/switch_to_clip", "Normal")
		is_wave_ended = false
	return

func _ready() -> void:
	_init_reset_properties()
	return

func _physics_process(_delta: float) -> void:
	if not is_game_started or is_game_ended:	return
	
	if player:
		if Input.is_key_pressed(KEY_L): #Debug kill for testing purpose.
			player.hurt_box_component._damage_health(1000, randi_range(1,5))
		if not player.hurt_box_component.is_alive:
			is_wave_ended = true
			is_game_ended = true
			music_player.set("parameters/switch_to_clip", "Loss")
			result_lbl.text = "Defeated..."
			result_screen.show()
			print_debug("Defeated...")
			return

	#var enemy_units : Array[Node] = get_tree().get_nodes_in_group("Hostile")
	#print_debug(enemy_units.size())
	#if enemy_units.size() <= 0 and not is_wave_ended:
		#is_wave_ended = true
		#await get_tree().create_timer(1.5).timeout
		#if wave_spawner.current_wave < wave_spawner.MAX_WAVES:
			##TODO: The choosing upgrade logic need to migrate to one shot only.
			#if not is_choosing_upgrade and not is_upgrade_chosen:
				#print_debug("Upgrades appearing, please choose one...")
				#is_choosing_upgrade = true
				#wave_spawner.current_wave += 1
				#var choice_list : ChoiceList = wave_spawner._list_choices()
				#
				#canvas_layer.upgrade_screen.show()
				#canvas_layer._update_upgrades_choices_displays(choice_list)
				#music_player.set("parameters/switch_to_clip", "Dialogue")
#
			#if is_upgrade_chosen:
				#wave_spawner._spawn_units_by_wave(wave_spawner.current_wave)
				#player.global_position = Vector2(randf_range(-50,50), randf_range(-50,50))
				#player.hurt_box_component._heal(1000)
				#player.hurt_box_component._repair_armor(10)
				#music_player.set("parameters/switch_to_clip", "Normal")
				#is_choosing_upgrade = false
				#is_upgrade_chosen = false
		#else:
			#await get_tree().create_timer(2.0).timeout
			#music_player.set("parameters/switch_to_clip", "Victory")
			#result_lbl.text = "Victory!"
			#result_screen.show()
			#print_debug("Victory!!!")
#
			#if player:
				#player._end_gameplay()
			#is_game_ended = true
		#is_wave_ended = false
	
	
