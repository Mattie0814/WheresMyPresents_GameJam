extends PlantPot
class_name BoxPot

var player: PlayerController = null

var is_dragging: bool = false
var active_area: InteractionArea



func _ready() -> void:
	_connect_signals()


func on_intr_area_entered(area: InteractionArea = null) -> void:
	active_area = area
	handle_text()


func on_intr_area_exited(area: InteractionArea = null) -> void:
	InteractionManager.clear_interactables_for_area(area)
	
	if active_area == area:
		active_area = null


func handle_text():
	if active_area == null:
		return
	
	if not is_instance_valid(player):
		player = GameManager.get_player()
	if player == null or player.has_pot():
		return
	
	InteractionManager.clear_interactables_for_area(active_area)
	
	if is_dragging:
		InteractionManager.add_interactable("Drop Pot", 0.2, Callable(self, "_stop_drag"), active_area)
	else:
		InteractionManager.add_interactable("Drag Pot", 0.2, Callable(self, "_start_drag"), active_area)


func _connect_signals() -> void:
	if !GameManager.game_start.is_connected(_on_game_start):
		GameManager.game_start.connect(_on_game_start)


func _start_drag() -> void:
	if not is_instance_valid(player):
		player = GameManager.get_player()
	if player == null:
		return
	is_dragging = true
	handle_text()
	
	player.drag_box_pot(self)


func _stop_drag() -> void:
	is_dragging = false
	
	if is_instance_valid(player):
		player.drop_box_pot()
	handle_text()


func _on_game_start() -> void:
	player = GameManager.get_player()
