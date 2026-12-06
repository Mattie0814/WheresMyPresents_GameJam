
extends Node


const loading_screen_scene: PackedScene = preload("uid://ddad3mwoqle13")

var loading_screen: LoadingScreen

signal loading_started
signal loading_finished
signal transition_started
signal transition_finished

var current_level: Level = null


func load_level(level: PackedScene) -> void:
	if level == null:
		push_error("LoadingScreenManager: Invalid level")
		return

	if is_loading():
		push_warning("LoadingScreenManager: Already loading a level")
		return

	if current_level and current_level.scene_file_path == level.resource_path:
		push_warning("LoadingScreenManager: Loading the same level")
		return

	var new_level := level.instantiate() as Level

	if new_level == null:
		push_error("LoadingScreenManager: Failed to instantiate level")
		return

	loading_screen = loading_screen_scene.instantiate()
	get_tree().root.add_child(loading_screen)

	# Connect loading screen signals
	loading_screen.started_loading.connect(_on_loading_started)
	loading_screen.finished_loading.connect(_on_loading_finished.bind(new_level))
	loading_screen.transition_finished.connect(_on_transition_finished)

	loading_started.emit()


func _on_loading_started() -> void:
	print("LoadingScreenManager: Loading started")


func _on_loading_finished(new_level: Level) -> void:
	print("LoadingScreenManager: Loading finished, starting transition")

	if current_level:
		current_level.queue_free()

	current_level = new_level
	
	var root = get_tree().get_first_node_in_group("Root")
	
	root.get_map_container().add_child(current_level)

	transition_started.emit()
	loading_screen.play_transition()


func _on_transition_finished() -> void:
	print("LoadingScreenManager: Transition finished, cleaning up loading screen")

	if loading_screen:
		loading_screen.queue_free()
		loading_screen = null

	transition_finished.emit()
	loading_finished.emit()

	print("LoadingScreenManager: Seamless loading complete")


func is_loading() -> bool:
	return loading_screen != null


func cancel_load() -> void:
	if loading_screen:
		loading_screen.queue_free()
		loading_screen = null

	print("LoadingScreenManager: Load cancelled")
