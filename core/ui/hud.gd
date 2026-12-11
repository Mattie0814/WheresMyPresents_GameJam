extends CanvasLayer
class_name Hud

const SELECTED_SCALE: Vector2 = Vector2.ONE * 1.3
const KEYCARD_PING_EDGE_MARGIN: float = 32.0
const KEYCARD_PING_AREA_SCALE: float = 0.7
const KEYCARD_PING_BOB_DURATION: float = 3.0
const KEYCARD_PING_FADE_DURATION: float = 0.5
const KEYCARD_PING_BOB_HEIGHT: float = 10.0
const KEYCARD_PING_BOB_FREQUENCY: float = 1.5

@onready var item_list: VBoxContainer = $ItemContainer/VBoxContainer
@onready var plant_list: Control = $PlantContainer
@onready var level_label: Label = $LevelLabel
@onready var return_button: Button = $GameOver/Return
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var keycard_ping: Polygon2D = $KeycardPing

var current_selected: Control
var keycard_target: Node2D
var keycard_was_on_screen: bool = false
var keycard_ping_active: bool = false
var keycard_ping_elapsed: float = 0.0


func _ready() -> void:
	_connect_signals()


func _process(delta: float) -> void:
	_update_keycard_ping(delta)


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
	_clear_keycard_ping()
	_find_keycard_target()
	
	animation_player.play("RESET")
	animation_player.play("Game_Start")


func _on_game_over() -> void:
	_clear_keycard_ping()
	animation_player.play("Game_Over")


func _on_plant_placed(_plant: Plant) -> void:
	if is_instance_valid(current_selected):
		current_selected.scale = Vector2.ONE


func _on_return_button_pressed() -> void:
	animation_player.play("RESET")
	
	GameManager.get_root().load_main_menu()


func _find_keycard_target() -> void:
	var active_level := LoadingScreenManager.current_level
	if not is_instance_valid(active_level):
		return

	for node in get_tree().get_nodes_in_group("Keycard"):
		if node is Node2D and active_level.is_ancestor_of(node) and not node.is_queued_for_deletion():
			keycard_target = node
			return


func _update_keycard_ping(delta: float) -> void:
	if not is_instance_valid(keycard_target) or keycard_target.is_queued_for_deletion():
		_clear_keycard_ping()
		return

	var viewport := get_viewport()
	var screen_position: Vector2 = viewport.get_canvas_transform() * keycard_target.global_position
	var viewport_rect := viewport.get_visible_rect()
	var ping_area_size := viewport_rect.size * KEYCARD_PING_AREA_SCALE
	var ping_area_position := viewport_rect.position + (viewport_rect.size - ping_area_size) * 0.5
	var ping_area := Rect2(ping_area_position, ping_area_size)

	if not ping_area.has_point(screen_position):
		keycard_was_on_screen = false
		keycard_ping_active = false
		keycard_ping_elapsed = 0.0
		keycard_ping.visible = true
		keycard_ping.modulate.a = 1.0
		_update_compass_position(screen_position, ping_area, viewport_rect.get_center())
		return

	if not keycard_was_on_screen:
		keycard_was_on_screen = true
		keycard_ping_active = true
		keycard_ping_elapsed = 0.0

	if not keycard_ping_active:
		keycard_ping.hide()
		return

	keycard_ping_elapsed += delta
	if keycard_ping_elapsed >= KEYCARD_PING_BOB_DURATION + KEYCARD_PING_FADE_DURATION:
		keycard_ping_active = false
		keycard_ping.hide()
		return

	var bob_offset := 0.0
	var alpha := 1.0
	if keycard_ping_elapsed <= KEYCARD_PING_BOB_DURATION:
		bob_offset = sin(keycard_ping_elapsed * TAU * KEYCARD_PING_BOB_FREQUENCY) * KEYCARD_PING_BOB_HEIGHT
	else:
		var fade_progress := (keycard_ping_elapsed - KEYCARD_PING_BOB_DURATION) / KEYCARD_PING_FADE_DURATION
		alpha = 1.0 - clampf(fade_progress, 0.0, 1.0)

	keycard_ping.position = screen_position + Vector2(0.0, -28.0 + bob_offset)
	keycard_ping.rotation = PI
	keycard_ping.modulate.a = alpha
	keycard_ping.show()


func _update_compass_position(
	target_position: Vector2,
	ping_area: Rect2,
	direction_origin: Vector2
) -> void:
	var margin := Vector2.ONE * KEYCARD_PING_EDGE_MARGIN
	var edge_position := target_position.clamp(
		ping_area.position + margin,
		ping_area.end - margin
	)
	var direction := target_position - direction_origin
	if direction.is_zero_approx():
		direction = Vector2.UP

	keycard_ping.position = edge_position
	keycard_ping.rotation = direction.angle() + PI / 2.0


func _clear_keycard_ping() -> void:
	keycard_target = null
	keycard_was_on_screen = false
	keycard_ping_active = false
	keycard_ping_elapsed = 0.0
	keycard_ping.hide()
	
