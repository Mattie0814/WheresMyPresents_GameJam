extends CanvasLayer
class_name LoadingScreen

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var progress_bar: TextureProgressBar = $ProgressBar

signal started_loading
signal finished_loading
signal transition_finished


func _ready() -> void:
	animation_player.play("start_load")
	started_loading.emit()


func _process(_delta: float) -> void:
	if not animation_player.is_playing():
		finished_loading.emit()
		set_process(false)


func play_transition() -> void:
	set_process(false)  # Stop loading checks
	animation_player.play("transition")


func _on_animation_player_animation_finished(anim_name: String) -> void:
	if anim_name == "transition":
		transition_finished.emit()
