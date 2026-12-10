extends Node2D
class_name EnemyMonkey

@onready var ui_container: Node2D = $UiContainer
@onready var vision_hitbox: Area2D = $UiContainer/VisionHitbox
@onready var vision_raycast: RayCast2D = $UiContainer/RayCast2D
@onready var detection_area: Area2D = $DetectionArea
@onready var player_spotted_timer: Timer = $PlayerSpottedTimer

var player: PlayerController = null
var enemies_found: Array[EnemyElf]


func _ready() -> void:
	_connect_signals()


func _distract_enemies() -> void:
	for enemy in enemies_found:
		if !enemy.has_method("distract"):
			continue
		
		enemy.distract(self)


func _has_line_of_sight(target: Node2D) -> bool:
	if not is_instance_valid(target):
		return false

	vision_raycast.target_position = vision_raycast.to_local(target.global_position)
	vision_raycast.force_raycast_update()
	
	return vision_raycast.get_collider() == target


func _connect_signals() -> void:
	if !vision_hitbox.body_entered.is_connected(_on_body_entered):
		vision_hitbox.body_entered.connect(_on_body_entered)

	if !vision_hitbox.body_exited.is_connected(_on_body_exited):
		vision_hitbox.body_exited.connect(_on_body_exited)
	
	if !detection_area.body_entered.is_connected(_on_body_entered):
		detection_area.body_entered.connect(_on_body_entered)

	if !detection_area.body_exited.is_connected(_on_body_exited):
		detection_area.body_exited.connect(_on_body_exited)
	
	if !player_spotted_timer.timeout.is_connected(_on_player_spotted_timer_timeout):
		player_spotted_timer.timeout.connect(_on_player_spotted_timer_timeout)


func _clear_spotted_player() -> void:
	player = null
	if player_spotted_timer:
		player_spotted_timer.stop()


func _on_body_entered(body: Node2D) -> void:
	if body is PlayerController:
		player = body as PlayerController
		if _has_line_of_sight(player) and player_spotted_timer and player_spotted_timer.is_stopped():
			player_spotted_timer.start()
		return
	
	elif body is EnemyElf:
		enemies_found.append(body)


func _on_body_exited(body: Node2D) -> void:
	if body == player:
		_clear_spotted_player()
	
	elif body is EnemyElf:
		enemies_found.erase(body)


func _on_player_spotted_timer_timeout() -> void:
	if player == null or not is_instance_valid(player):
		return
	
	if not _has_line_of_sight(player):
		return

	_distract_enemies()
