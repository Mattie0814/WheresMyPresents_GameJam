
extends Node2D
class_name EnemyCamera

@onready var ui_container: Node2D = $UiContainer
@onready var vision_hitbox: Area2D = $UiContainer/VisionHitbox
@onready var vision_cone: PointLight2D = $UiContainer/VisionCone
@onready var vision_raycast: RayCast2D = $UiContainer/RayCast2D

@onready var player_spotted_timer: Timer = $PlayerSpottedTimer
@onready var rotate_cooldown: Timer = $RotateCooldown

@export var turn_speed: float = 3.0
@export var rotation_cooldown: float = 3.0
@export var look_positions: Array[Marker2D] = []

var look_at_indx: int = 0
var player: PlayerController = null

var target_look_angle: float = 0.0
var player_spotted: bool = false


func _ready() -> void:
	target_look_angle = ui_container.global_rotation

	_connect_signals()

	if not look_positions.is_empty():
		look_at_indx %= look_positions.size()

		var marker := look_positions[look_at_indx]
		if is_instance_valid(marker):
			target_look_angle = _angle_to_world_pos(marker.global_position)

		look_at_indx = (look_at_indx + 1) % look_positions.size()

	rotate_cooldown.start(rotation_cooldown)


func _physics_process(delta: float) -> void:
	if player_spotted:
		return
	
	var turn_weight := 1.0 - exp(-turn_speed * delta)

	if is_instance_valid(player):
		if _has_line_of_sight(player):
			target_look_angle = _angle_to_world_pos(player.global_position)

			if player_spotted_timer.is_stopped():
				player_spotted_timer.start()
		else:
			# Player is temporarily hidden.
			player_spotted_timer.stop()
	else:
		player = null

	_rotate_toward_angle(target_look_angle, turn_weight)


func _has_line_of_sight(target: Node2D) -> bool:
	if not is_instance_valid(target):
		return false

	vision_raycast.target_position = vision_raycast.to_local(target.global_position)
	vision_raycast.force_raycast_update()

	return vision_raycast.get_collider() == target


func _angle_to_world_pos(target_pos: Vector2) -> float:
	return (target_pos - ui_container.global_position).angle()


func _rotate_toward_angle(target_angle: float, weight: float) -> void:
	ui_container.global_rotation = lerp_angle(ui_container.global_rotation, target_angle, clampf(weight, 0.0, 1.0) )


func _connect_signals() -> void:
	if !vision_hitbox.body_entered.is_connected(_on_body_entered):
		vision_hitbox.body_entered.connect(_on_body_entered)

	if !vision_hitbox.body_exited.is_connected(_on_body_exited):
		vision_hitbox.body_exited.connect(_on_body_exited)

	if !player_spotted_timer.timeout.is_connected(_on_player_spotted_timer_timeout):
		player_spotted_timer.timeout.connect(_on_player_spotted_timer_timeout)

	if !rotate_cooldown.timeout.is_connected(_on_rotate_cooldown_timeout):
		rotate_cooldown.timeout.connect(_on_rotate_cooldown_timeout)


func _clear_spotted_player() -> void:
	player = null
	player_spotted_timer.stop()


func _on_body_entered(body: Node2D) -> void:
	if body is not PlayerController or player_spotted:
		return

	player = body as PlayerController

	if _has_line_of_sight(player):
		if player_spotted_timer.is_stopped():
			player_spotted_timer.start()


func _on_body_exited(body: Node2D) -> void:
	if body != player:
		return

	_clear_spotted_player()
	rotate_cooldown.start(rotation_cooldown)


func _on_player_spotted_timer_timeout() -> void:
	if player_spotted or not is_instance_valid(player):
		return

	if not _has_line_of_sight(player):
		return

	player_spotted = true
	rotate_cooldown.stop()

	# Immediately face the player.
	_rotate_toward_angle(
		_angle_to_world_pos(player.global_position),
		1.0
	)

	GameManager.game_over.emit()


func _on_rotate_cooldown_timeout() -> void:
	if player_spotted or is_instance_valid(player):
		return

	if look_positions.is_empty():
		return

	look_at_indx %= look_positions.size()

	var marker := look_positions[look_at_indx]

	if is_instance_valid(marker):
		target_look_angle = _angle_to_world_pos(marker.global_position)

	look_at_indx = (look_at_indx + 1) % look_positions.size()

	rotate_cooldown.start(rotation_cooldown)
