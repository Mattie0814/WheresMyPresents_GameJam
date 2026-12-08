extends CanvasLayer
class_name Hud

const SELECTED_SCALE: Vector2 = Vector2.ONE * 1.3

@onready var item_list: VBoxContainer = $ItemContainer/VBoxContainer
@onready var plant_list: Control = $PlantContainer
@onready var level_label: Label = $LevelLabel
@onready var return_button: Button = $GameOver/Return
@onready var animation_player: AnimationPlayer = $AnimationPlayer

var current_selected: Control


func _ready() -> void:
	_connect_signals()


func add_item(item: Item) -> void:
	if not is_instance_valid(item):
		return

	item_list.add_child(item)


func remove_item(item: StringName) -> void:
	if item == &"":
		return

	for child in item_list.get_children():
		if child.id == item:
			child.queue_free()
			break


func _connect_signals() -> void:
	if !GameManager.game_start.is_connected(_on_game_start):
		GameManager.game_start.connect(_on_game_start)
	
	if !GameManager.game_over.is_connected(_on_game_over):
		GameManager.game_over.connect(_on_game_over)
	
	if !GameManager.plant_placed.is_connected(_on_plant_placed):
		GameManager.plant_placed.connect(_on_plant_placed)
	
	if !GameManager.selected_plant_changed.is_connected(_on_selected_plant_changed):
		GameManager.selected_plant_changed.connect(_on_selected_plant_changed)
	
	if !return_button.pressed.is_connected(_on_return_button_pressed):
		return_button.pressed.connect(_on_return_button_pressed)
	

func _on_selected_plant_changed(index: int) -> void:
	if index < 0 or index >= plant_list.get_child_count():
		push_warning("Hud: Invalid plant index %d" % index)
		return

	var plant_ui := plant_list.get_child(index) as Control
	if plant_ui == null:
		return

	if is_instance_valid(current_selected) and current_selected != plant_ui:
		current_selected.scale = Vector2.ONE

	current_selected = plant_ui
	current_selected.pivot_offset = current_selected.size * 0.5
	current_selected.scale = SELECTED_SCALE


func _on_game_start() -> void:
	level_label.text = GameManager.get_current_level()
	
	animation_player.play("RESET")
	animation_player.play("Game_Start")


func _on_game_over() -> void:
	animation_player.play("Game_Over")


func _on_plant_placed(_plant: Plant) -> void:
	if is_instance_valid(current_selected):
		current_selected.scale = Vector2.ONE


func _on_return_button_pressed() -> void:
	animation_player.play("RESET")
	
	GameManager.get_root().load_main_menu()
	
