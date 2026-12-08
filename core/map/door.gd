extends Node2D

@export var is_locked: bool = false
@export var key_id: StringName = &""
@export var open_angle: float = 90.0

var is_open: bool = false
var active_area: InteractionArea


func on_intr_area_entered(area: InteractionArea = null) -> void:
	active_area = area
	handle_text()


func on_intr_area_exited(area: InteractionArea = null) -> void:
	InteractionManager.clear_interactables_for_area(area)
	if active_area == area:
		active_area = null


func handle_text() -> void:
	if active_area == null:
		return

	InteractionManager.clear_interactables_for_area(active_area)

	if is_locked:
		if GameManager.has_item(key_id):
			InteractionManager.add_interactable("Unlock Door", 1.0, Callable(self, "_unlock_door"), active_area)
		return

	if is_open:
		InteractionManager.add_interactable("Close Door", 0.5, Callable(self, "_close_door"), active_area)
	else:
		InteractionManager.add_interactable("Open Door", 0.5, Callable(self, "_open_door"), active_area)


func _open_door() -> void:
	is_open = true
	rotation_degrees += open_angle
	handle_text()


func _close_door() -> void:
	is_open = false
	rotation_degrees -= open_angle
	handle_text()


func _unlock_door() -> void:
	is_locked = false
	
	GameManager.remove_item(key_id)
	
	handle_text()
