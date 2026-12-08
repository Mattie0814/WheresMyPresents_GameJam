extends Level

@onready var map_container: Node = $MapContainer
@onready var main_menu: CanvasLayer = $MainMenu
@onready var hud: Hud = $Hud


func _ready() -> void:
	load_main_menu()
	_connect_signals()


func load_main_menu() -> void:
	main_menu.show()
	hud.hide()
	
	for i in map_container.get_children():
		i.queue_free()


func get_map_container() -> Node:
	return map_container


func _play_game() -> void:
	LevelManager.level_complete.emit(level_id, next_level_id)


func _quit_game() -> void:
	get_tree().quit()


func _connect_signals() -> void:
	$MainMenu/Panel/VBoxContainer/PlayButton.pressed.connect(_play_game)
	$MainMenu/Panel/VBoxContainer/QuitButton.pressed.connect(_quit_game)
	
	if !GameManager.game_start.is_connected(_on_game_start):
		GameManager.game_start.connect(_on_game_start)


func _on_game_start() -> void:
	if main_menu.visible == true:
		main_menu.hide()
	hud.show()
