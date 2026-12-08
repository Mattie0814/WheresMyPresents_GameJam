extends Node2D
class_name Level

@export var level_id: StringName = &""
@export var next_level_id: StringName = &""
@export var spawn: Marker2D = null
@export var exit: TransitionZone = null

var player: PlayerController = null


func _ready() -> void:
	_connect_signals()

	player = GameManager.get_player()
	if is_instance_valid(player) and spawn != null:
		player.global_position = get_spawn()


func get_spawn() -> Vector2:
	if !spawn:
		push_error("No Spawn for ", level_id)
		return Vector2(-1, -1)
	
	return spawn.global_position


func _connect_signals() -> void:
	if !GameManager.game_start.is_connected(_on_game_start):
		GameManager.game_start.connect(_on_game_start)
	
	if !exit.exit_reached.is_connected(_on_exit_reached):
		exit.exit_reached.connect(_on_exit_reached)


func _on_game_start() -> void:
	player = GameManager.get_player()


func _on_exit_reached() -> void:
	if next_level_id == &"":
		print("End of levels")
		return
	
	LevelManager.level_complete.emit(level_id, next_level_id)
