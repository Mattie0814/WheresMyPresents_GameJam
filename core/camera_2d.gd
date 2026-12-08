extends Camera2D
class_name PlayerCam

@onready var player: PlayerController = get_tree().get_first_node_in_group("Player")

var follow_player = true
var camera_anchor = Vector2.ZERO

@export_category("Camera Lean")
@export var x_sensitivity := 4
@export var y_sensitivity := 5
@export var max_lean_distance := 100.0
@export var lean_speed: float = 8


func _ready() -> void:
	_connect_signals()

func _process(_delta):
	if is_instance_valid(player) and follow_player:
		_CameraLean()

func _CameraLean():
	camera_anchor = player.global_position
	
	var target_position = camera_anchor
	var mouse_position = get_global_mouse_position()

	var cam_offset = mouse_position - target_position
	if cam_offset.length() > max_lean_distance:
		cam_offset = cam_offset.normalized() * max_lean_distance

	var lean_cam_offset = Vector2(cam_offset.x / x_sensitivity, cam_offset.y / y_sensitivity)
	global_position = global_position.lerp(target_position + lean_cam_offset, lean_speed * get_process_delta_time())


func _connect_signals() -> void:
	if !GameManager.game_start.is_connected(_on_game_start):
		GameManager.game_start.connect(_on_game_start)
	
	if !GameManager.game_over.is_connected(_on_game_over):
		GameManager.game_over.connect(_on_game_over)


func _on_game_start() -> void:
	player = GameManager.get_player()
	
	follow_player = true
	enabled = true


func _on_game_over() -> void:
	follow_player = false
	enabled = false
