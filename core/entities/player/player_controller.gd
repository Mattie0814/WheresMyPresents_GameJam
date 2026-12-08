extends CharacterBody2D
class_name PlayerController

@export var animation_tree: AnimationTree
@export var movement_speed: float = 5.0
@export var pot_hold_distance: float = 30.0
@export_range(0.1, 1.0, 0.05) var pot_carry_speed_multiplier: float = 0.8

@onready var ui_container: Node2D = $UiContainer
@onready var shoot_raycast: RayCast2D = $UiContainer/RayCast2D
@onready var vision_hitbox: Area2D = $VisionHitbox
@onready var vision_raycast: RayCast2D = $VisionRaycast
@onready var vision_check: Timer = $VisionCheck

var held_pot: BoxPot = null
var can_move: bool = true


func _ready() -> void:
	_connect_signals()
	
	GameManager.player = self


func _process(_delta: float) -> void:
	if !can_move:
		return
	
	ui_container.look_at(get_global_mouse_position())

	if Input.is_action_just_pressed("shoot"):
		_shoot()


func _physics_process(_delta: float) -> void:
	if held_pot != null and not is_instance_valid(held_pot):
		held_pot = null

	var input_dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var current_speed := movement_speed * (pot_carry_speed_multiplier if held_pot != null else 1.0)

	velocity = input_dir * current_speed
	move_and_slide()

	if held_pot != null:
		_update_held_pot()

	_handle_animation(input_dir)


func drag_box_pot(box_pot: BoxPot) -> void:
	if not is_instance_valid(box_pot):
		return

	held_pot = box_pot


func drop_box_pot() -> void:
	held_pot = null


func has_pot() -> bool:
	return held_pot != null and is_instance_valid(held_pot)


func _has_line_of_sight(target: Node2D) -> bool:
	vision_raycast.target_position = vision_raycast.to_local(target.global_position)
	vision_raycast.force_raycast_update()
	return vision_raycast.get_collider() == target


func _update_held_pot() -> void:
	var mouse_pos := get_global_mouse_position()
	var dir_to_box := global_position.direction_to(mouse_pos)
	held_pot.global_position = global_position + dir_to_box * pot_hold_distance
	held_pot.look_at(mouse_pos)


func _handle_animation(input_dir: Vector2) -> void:
	if animation_tree == null:
		return

	var state_machine := animation_tree.get("parameters/playback") as AnimationNodeStateMachinePlayback
	if state_machine == null:
		return

	if held_pot == null:
		state_machine.travel("gun_out")
		return

	var dir_to_box := global_position.direction_to(held_pot.global_position)
	var move_dir := input_dir.normalized() if input_dir.length_squared() > 0.0 else Vector2.ZERO
	var direction_dot := move_dir.dot(dir_to_box)

	state_machine.travel("pot_interaction")
	animation_tree.set("parameters/pot_interaction/blend_position", direction_dot)


func _shoot() -> void:
	shoot_raycast.force_raycast_update()
	if not shoot_raycast.is_colliding():
		return

	var collider := shoot_raycast.get_collider()
	if collider is PlantPot:
		collider.spawn_plant(GameManager.current_selected_plant)


func _connect_signals() -> void:
	if !GameManager.game_start.is_connected(_on_game_start):
		GameManager.game_start.connect(_on_game_start)
	
	if !GameManager.game_over.is_connected(_on_game_over):
		GameManager.game_over.connect(_on_game_over)

	if !vision_hitbox.body_entered.is_connected(_on_body_entered):
		vision_hitbox.body_entered.connect(_on_body_entered)
	
	if !vision_check.timeout.is_connected(_on_vision_check_timeout):
		vision_check.timeout.connect(_on_vision_check_timeout)


func _on_game_start() -> void:
	can_move = true


func _on_game_over() -> void:
	can_move = false


func _on_body_entered(body: Node2D) -> void:
	if body is not EnemyElf:
		return
		
	if not _has_line_of_sight(body):
		return
	
	body.spotted.emit()


func _on_vision_check_timeout() -> void:
	if not can_move:
		return

	for body in vision_hitbox.get_overlapping_bodies():
		if body is not EnemyElf:
			continue
		if not _has_line_of_sight(body):
			continue

		body.spotted.emit()
