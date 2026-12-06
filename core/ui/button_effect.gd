extends Node
class_name ButtonEffect

@onready var button = get_parent()

@export var TweenEase: Tween.EaseType
@export var TweenTransition: Tween.TransitionType
@export var scale_offset: Vector2 = Vector2.ONE
@export var rotation_offset: float
@export var anim_duration: float = 0.6

var tween: Tween

func _ready() -> void:
	button.pivot_offset_ratio = Vector2(0.5,0.5)
	
	button.pressed.connect(_on_button_pressed)
	button.mouse_entered.connect(_on_button_hovered.bind(true))
	button.mouse_exited.connect(_on_button_hovered.bind(false))


func _on_button_pressed() -> void:
	_reset_tween()
	tween.tween_property(button, "scale", 
		scale_offset, anim_duration).from(Vector2.ONE)
	tween.tween_property(button, "rotation_degrees", 
		rotation_offset * [-1,1].pick_random(), anim_duration).from(0)


func _on_button_hovered(is_hovering: bool) -> void:
	_reset_tween()
	tween.tween_property(button, "scale", 
		scale_offset if is_hovering else Vector2.ONE, anim_duration).from(Vector2.ONE)
	tween.tween_property(button, "rotation_degrees", 
		rotation_offset * [-1,1].pick_random() if is_hovering else 0.0, anim_duration).from(0)


func _reset_tween() -> void:
	if tween:
		tween.kill()
	tween = create_tween().set_ease(TweenEase).set_trans(TweenTransition).set_parallel(true)
