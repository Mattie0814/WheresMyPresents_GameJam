
extends CharacterBody2D
class_name Enemy

@export var movement_speed: float = 5.0
@export var highlight_delay: float = 0.3
@export var patrol_path: Path2D = null

var highlighted: bool = false
var current_pos: int = 0


@onready var navigation_agent: NavigationAgent2D = $NavigationAgent2D
@onready var move_cooldown: Timer = $MoveCooldown


func _ready() -> void:
	if !$UiContainer/VisionHitbox.body_entered.is_connected(_on_body_entered):
		$UiContainer/VisionHitbox.body_entered.connect(_on_body_entered)

	if !navigation_agent.navigation_finished.is_connected(_on_navigation_finished):
		navigation_agent.navigation_finished.connect(_on_navigation_finished)

	if !move_cooldown.timeout.is_connected(_on_move_cooldown_timeout):
		move_cooldown.timeout.connect(_on_move_cooldown_timeout)

	if patrol_path == null:
		push_warning("Enemy: No patrol path assigned.")
		return

	if patrol_path.curve.point_count == 0:
		push_warning("Enemy: Patrol path has no points.")
		return

	navigation_agent.target_position = _get_next_position()



func _physics_process(delta: float) -> void:
	if navigation_agent.is_navigation_finished():
		velocity = Vector2.ZERO
		move_and_slide()
		return

	var next_position = navigation_agent.get_next_path_position()

	var direction = global_position.direction_to(next_position)

	velocity = direction * movement_speed

	if direction != Vector2.ZERO:
		smooth_look_at(global_position + direction, 5.0 * delta)

	move_and_slide()



func smooth_look_at(target_pos: Vector2, speed: float):
	var target_angle = (target_pos - $UiContainer.global_position).angle()
	var new_rotation = lerp_angle($UiContainer.rotation, target_angle, speed)
	$UiContainer.rotation = new_rotation


func highlight() -> void:
	if highlighted:
		return

	highlighted = true

	await get_tree().create_timer(highlight_delay).timeout

	$Highlight.show()
	$UiContainer/VisionCone.show()

	var detection_area = $HighlightArea

	for body in detection_area.get_overlapping_bodies():
		if body == self:
			continue

		if body is Enemy and body.highlighted:
			continue

		if !body.has_method("highlight"):
			continue

		var ray = RayCast2D.new()
		ray.target_position = to_local(body.global_position)
		ray.collision_mask = $HighlightArea.collision_mask
		ray.add_exception(self)

		add_child(ray)
		ray.force_raycast_update()

		var collider = ray.get_collider()
		ray.queue_free()

		if collider != body:
			continue

		print("Found body: ", body.name)
		body.highlight()


func _get_next_position() -> Vector2:
	if patrol_path == null:
		push_warning("Enemy: No patrol path assigned.")
		return global_position
	
	var curve = patrol_path.curve

	if curve.point_count == 0:
		return global_position

	var next_position = patrol_path.to_global(curve.get_point_position(current_pos))

	current_pos = (current_pos + 1) % curve.point_count

	return next_position


func _on_body_entered(body: Node2D) -> void:
	if body is not PlayerController:
		return
	
	print("Player Found, Oh noes")
	GameManager.player_spotted.emit()


func _on_navigation_finished() -> void:
	move_cooldown.start()


func _on_move_cooldown_timeout() -> void:
	navigation_agent.target_position = _get_next_position()
