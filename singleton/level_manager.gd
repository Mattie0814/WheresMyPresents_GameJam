extends Node

var level_scenes: Dictionary[StringName, PackedScene] = {
	&"MAIN_MENU": preload("uid://bygtti40xw53k"),
	&"LEVEL_TEMP_1": preload("uid://urgcl10kn805"),
	&"LEVEL_TEMP_2": preload("uid://bawhlbv2hwfee")
}

var completed_levels: Array[StringName] = []

signal level_complete(completed: StringName, next: StringName)


func _ready() -> void:
	level_complete.connect(_on_level_complete)


func get_level(id: StringName) -> PackedScene:
	return level_scenes.get(id)


func _on_level_complete(completed: StringName, next: StringName) -> void:
	if not completed_levels.has(completed):
		completed_levels.append(completed)

	var next_scene := get_level(next)

	if next_scene == null:
		push_error("LevelManager: Level not found: %s" % next)
		return

	LoadingScreenManager.load_level(next_scene)
	
	await LoadingScreenManager.transition_started
	
	GameManager.game_start.emit()
