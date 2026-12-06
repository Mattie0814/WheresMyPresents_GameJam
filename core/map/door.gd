extends Node2D

@export var is_locked: bool = false
@export var key_id: StringName = &""

var is_open: bool = false
var active_area: InteractionArea


func on_intr_area_entered(area: InteractionArea = null):
	active_area = area
	handle_text(area)


func on_intr_area_exited(area: InteractionArea = null):
	InteractionManager.clear_interactables_for_area(area)
	if active_area == area:
		active_area = null


func handle_text(area: InteractionArea = null):
	InteractionManager.clear_interactables_for_area(area)
	
	if is_locked:
		if GameManager.has_item(key_id):
			InteractionManager.add_interactable("Door is Locked", 1, Callable(self, "_unlock_door"), area)
	else:
		if is_open:
			InteractionManager.add_interactable("Close Door", 0.5, Callable(self, "_close_door"), area)
		else:
			InteractionManager.add_interactable("Open Door", 0.5, Callable(self, "_open_door"), area)


func _open_door() -> void:
	is_open = true
	rotation_degrees += 90
	handle_text(active_area)


func _close_door() -> void:
	is_open = false
	rotation_degrees -= 90
	handle_text(active_area)


func _unlock_door() -> void:
	is_locked = false
	handle_text(active_area)
