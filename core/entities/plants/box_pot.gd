extends PlantPot
class_name BoxPot

@onready var player = get_tree().get_first_node_in_group("Player")

var is_dragging: bool = false
var active_area: InteractionArea


func on_intr_area_entered(area: InteractionArea = null):
	active_area = area
	handle_text(area)


func on_intr_area_exited(area: InteractionArea = null):
	InteractionManager.clear_interactables_for_area(area)
	
	if active_area == area:
		active_area = null


func handle_text(area: InteractionArea = null):
	if area == null:
		return
	
	if player.has_pot():
		return
	
	InteractionManager.clear_interactables_for_area(area)
	
	if is_dragging:
		InteractionManager.add_interactable("Drop Pot", 1.0, Callable(self, "_stop_drag"), area)
	else:
		InteractionManager.add_interactable("Drag Pot", 1.0, Callable(self, "_start_drag"), area)


func _start_drag() -> void:
	is_dragging = true
	handle_text(active_area)
	
	player.drag_box_pot(self)


func _stop_drag() -> void:
	is_dragging = false
	
	player.drop_box_pot()
	handle_text(active_area)
