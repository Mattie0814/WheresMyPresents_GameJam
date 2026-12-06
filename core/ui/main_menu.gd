extends CanvasLayer


func _ready() -> void:
	$Panel/VBoxContainer/PlayButton.pressed.connect(_play_game)
	$Panel/VBoxContainer/QuitButton.pressed.connect(_quit_game)
	
	if !GameManager.game_start.is_connected(_on_game_start):
		GameManager.game_start.connect(_on_game_start)
	

func _play_game() -> void:
	LoadingScreenManager.load_level(LevelManager.get_level(&"LEVEL_TEMP_1"))
	
	GameManager.game_start.emit()


func _quit_game() -> void:
	get_tree().quit()


func _on_game_start() -> void:
	hide()
