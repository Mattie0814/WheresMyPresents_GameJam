
extends CharacterBody2D
class_name PlayerController

@export var animation_tree: AnimationTree

@export var movement_speed: float = 5.0
@export var pot_hold_distance: float = 30.0

var held_pot: BoxPot = null


func _process(_delta):
	$UiContainer.look_at(get_global_mouse_position())
	
	if Input.is_action_just_pressed("shoot"):
		_shoot()


func _physics_process(_delta):
	var input_dir := Input.get_vector(
		"move_left", "move_right", "move_up", "move_down"
	)
	
	velocity = input_dir * movement_speed
	move_and_slide()
	
	if held_pot != null:
		var dir_to_box = global_position.direction_to(get_global_mouse_position())
		var target_pos = global_position + (dir_to_box * pot_hold_distance)
		
		held_pot.global_position = target_pos
		
		held_pot.look_at(get_global_mouse_position())
	
	_handle_animation(input_dir)


func _handle_animation(input_dir: Vector2) -> void:
	var state_machine: AnimationNodeStateMachinePlayback = animation_tree.get("parameters/playback")
	
	if held_pot == null:
		state_machine.travel("gun_out")
		return
	
	var dir_to_box = global_position.direction_to(held_pot.global_position)
	
	var direction_dot = input_dir.normalized().dot(dir_to_box)
	
	state_machine.travel("pot_interaction")
	
	animation_tree.set("parameters/pot_interaction/blend_position", direction_dot)


func drag_box_pot(box_pot: BoxPot) -> void:
	if box_pot == null:
		return
	
	held_pot = box_pot


func drop_box_pot() -> void:
	held_pot = null


func has_pot() -> bool:
	return held_pot != null


func _shoot() -> void:
	if !$UiContainer/RayCast2D.is_colliding():
		return
	
	var plant = $UiContainer/RayCast2D.get_collider()
	
	if plant is PlantPot:
		plant.spawn_plant()
