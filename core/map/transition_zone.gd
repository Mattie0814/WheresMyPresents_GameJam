extends Area2D
class_name TransitionZone

signal exit_reached


func _ready() -> void:
	if !body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body is PlayerController:
		exit_reached.emit()
