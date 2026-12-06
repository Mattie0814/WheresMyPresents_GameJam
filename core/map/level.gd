extends Node2D
class_name Level

@onready var player = get_tree().get_first_node_in_group("Player")

@export var level_id: StringName = &""
@export var next_level_id: StringName = &""
@export var spawn: Marker2D = null
@export var exit: TransitionZone = null


func _ready() -> void:
	if exit == null:
		return
	
	if !exit.exit_reached.is_connected(_on_exit_reached):
		exit.exit_reached.connect(_on_exit_reached)
	
	if player == null:
		return
	
	player.global_position = get_spawn()


func get_spawn() -> Vector2:
	if !spawn:
		push_error("No Spawn for ", level_id)
		return Vector2(-1, -1)
	
	return spawn.global_position


func _on_exit_reached() -> void:
	if next_level_id == &"":
		print("End of levels")
		return
	
	LevelManager.level_complete.emit(level_id, next_level_id)
