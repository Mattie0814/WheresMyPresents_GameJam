extends CharacterBody2D
class_name EnemyElf

@onready var navigation_agent: NavigationAgent2D = $NavigationAgent2D
@onready var ui_container: Node2D = $UiContainer
@onready var vision_hitbox: Area2D = $UiContainer/VisionHitbox
@onready var vision_cone: PointLight2D = $UiContainer/VisionCone
@onready var vision_raycast: RayCast2D = $UiContainer/RayCast2D
@onready var highlight_visual: Sprite2D = $Highlight
@onready var highlight_area: Area2D = $HighlightArea

@onready var spotted_timer: Timer = $SpottedTimer
@onready var player_spotted_timer: Timer = $PlayerSpottedTimer
@onready var move_cooldown: Timer = $MoveCooldown
@onready var rotate_cooldown: Timer = $RotateCooldown

@export_category("Data")
@export var movement_speed: float = 5.0
@export var highlight_delay: float = 0.3
@export var turn_speed: float = 5.0
@export var patrol_path: Path2D = null
@export var scan_arc_radians: float = PI * 0.75
@export var stun_duration: float = 3.0
@export var distraction_duration: float = 5.0

@export_category("Toggles")
@export var random_rotate: bool = false

var player: PlayerController = null
var patrol_index: int = 0

var is_highlighted: bool = false
var is_stunned: bool = false
var is_distracted: bool = false

var base_look_angle: float = 0.0
var target_look_angle: float = 0.0
var sweep_direction: float = 1.0

signal spotted


func _ready() -> void:
	vision_raycast.add_exception(self)
	base_look_angle = ui_container.rotation
	target_look_angle = base_look_angle
	_connect_signals()

	if _has_valid_patrol_path():
		navigation_agent.target_position = _get_next_patrol_position()
	elif rotate_cooldown:
		rotate_cooldown.start()


func _physics_process(delta: float) -> void:
	if is_stunned:
		velocity = Vector2.ZERO
		move_and_slide()
		return
	
	var turn_weight := 1.0 - exp(-turn_speed * delta)
	velocity = Vector2.ZERO

	if player != null:
		if not is_instance_valid(player) or not _has_line_of_sight(player):
			_clear_spotted_player()
		else:
			move_and_slide()
			_look_at_world_pos(player.global_position, 1.0)
			return

	if _has_valid_patrol_path() and not navigation_agent.is_navigation_finished():
		var next_position := navigation_agent.get_next_path_position()
		var direction := global_position.direction_to(next_position)
		velocity = direction * movement_speed
		if direction != Vector2.ZERO:
			target_look_angle = direction.angle()

	move_and_slide()
	_rotate_toward_angle(target_look_angle, turn_weight)


func highlight() -> void:
	if is_highlighted:
		return

	is_highlighted = true
	await get_tree().create_timer(highlight_delay).timeout

	if not is_inside_tree():
		return

	highlight_visual.show()
	vision_cone.show()
	_propagate_highlight()


func stun() -> void:
	if is_stunned:
		return

	is_stunned = true
	vision_hitbox.monitoring = false
	vision_cone.hide()
	get_tree().create_timer(stun_duration).timeout.connect(_end_stun)


func distract(plant: Node2D) -> void:
	if is_stunned or not is_instance_valid(plant):
		return

	is_distracted = true
	navigation_agent.target_position = plant.global_position
	get_tree().create_timer(distraction_duration).timeout.connect(_end_distraction)


func _end_stun() -> void:
	if not is_stunned:
		return
	
	is_stunned = false
	vision_hitbox.monitoring = true


func _end_distraction() -> void:
	if not is_distracted:
		return
	
	is_distracted = false
	
	if _has_valid_patrol_path():
		navigation_agent.target_position = _get_next_patrol_position()
	
	elif rotate_cooldown:
		rotate_cooldown.start()


func _connect_signals() -> void:
	if !vision_hitbox.body_entered.is_connected(_on_body_entered):
		vision_hitbox.body_entered.connect(_on_body_entered)

	if !vision_hitbox.body_exited.is_connected(_on_body_exited):
		vision_hitbox.body_exited.connect(_on_body_exited)

	if !navigation_agent.navigation_finished.is_connected(_on_navigation_finished):
		navigation_agent.navigation_finished.connect(_on_navigation_finished)

	if !spotted_timer.timeout.is_connected(_on_spotted_timer_timeout):
		spotted_timer.timeout.connect(_on_spotted_timer_timeout)

	if !player_spotted_timer.timeout.is_connected(_on_player_spotted_timer_timeout):
		player_spotted_timer.timeout.connect(_on_player_spotted_timer_timeout)

	if !move_cooldown.timeout.is_connected(_on_move_cooldown_timeout):
		move_cooldown.timeout.connect(_on_move_cooldown_timeout)

	if !rotate_cooldown.timeout.is_connected(_on_rotate_cooldown_timeout):
		rotate_cooldown.timeout.connect(_on_rotate_cooldown_timeout)

	if !spotted.is_connected(_on_spotted):
		spotted.connect(_on_spotted)


func _has_valid_patrol_path() -> bool:
	if patrol_path == null:
		return false

	if patrol_path.curve == null or patrol_path.curve.point_count == 0:
		push_warning("EnemyElf: Patrol path has no points.")
		return false

	return true


func _get_next_patrol_position() -> Vector2:
	if not _has_valid_patrol_path():
		return global_position

	var curve := patrol_path.curve
	var next_position := patrol_path.to_global(curve.get_point_position(patrol_index))
	patrol_index = (patrol_index + 1) % curve.point_count
	
	return next_position


func _look_at_world_pos(target_pos: Vector2, weight: float) -> void:
	var target_angle := (target_pos - ui_container.global_position).angle()
	_rotate_toward_angle(target_angle, weight)


func _rotate_toward_angle(target_angle: float, weight: float) -> void:
	ui_container.rotation = lerp_angle(ui_container.rotation, target_angle, clampf(weight, 0.0, 1.0))


func _pick_next_look_angle() -> void:
	if random_rotate:
		target_look_angle = randf_range(-PI, PI)
		return

	var half_arc := scan_arc_radians * 0.5
	target_look_angle = base_look_angle + (sweep_direction * half_arc)
	sweep_direction *= -1.0


func _propagate_highlight() -> void:
	for body in highlight_area.get_overlapping_bodies():
		if body == self:
			continue
		
		if body is EnemyElf and body.is_highlighted:
			continue
		
		if not body.has_method("highlight"):
			continue
		
		if not _has_line_of_sight(body):
			continue

		body.highlight()


func _has_line_of_sight(target: Node2D) -> bool:
	if not is_instance_valid(target):
		return false
	
	vision_raycast.target_position = vision_raycast.to_local(target.global_position)
	vision_raycast.force_raycast_update()
	
	return vision_raycast.get_collider() == target


func _clear_spotted_player() -> void:
	player = null
	
	if player_spotted_timer:
		player_spotted_timer.stop()


func _on_body_entered(body: Node2D) -> void:
	if body is not PlayerController or not _has_line_of_sight(body):
		return

	player = body
	
	if player_spotted_timer and player_spotted_timer.is_stopped():
		player_spotted_timer.start()


func _on_body_exited(body: Node2D) -> void:
	if body == player:
		_clear_spotted_player()


func _on_spotted() -> void:
	if is_stunned:
		return
	
	vision_cone.show()
	spotted_timer.start()


func _on_navigation_finished() -> void:
	if is_distracted:
		_end_distraction()
		return
	
	move_cooldown.start()


func _on_spotted_timer_timeout() -> void:
	vision_cone.hide()


func _on_player_spotted_timer_timeout() -> void:
	if player == null or not is_instance_valid(player):
		return

	rotate_cooldown.stop()
	move_cooldown.stop()
	velocity = Vector2.ZERO
	_look_at_world_pos(player.global_position, 1.0)
	GameManager.game_over.emit()


func _on_move_cooldown_timeout() -> void:
	if player != null:
		return
	
	if is_distracted:
		return
	
	if _has_valid_patrol_path():
		navigation_agent.target_position = _get_next_patrol_position()


func _on_rotate_cooldown_timeout() -> void:
	if player != null:
		return

	if is_stunned or is_distracted:
		return

	if not _has_valid_patrol_path() or navigation_agent.is_navigation_finished():
		_pick_next_look_angle()
