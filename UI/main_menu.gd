extends Control

@onready var main_panel: Control = $Main
@onready var settings_panel: Control = $Settings
@onready var settings_menu: Control = $Settings/VBoxContainer
@onready var video_settings_panel: Control = $Settings/Settings
@onready var exit_confirmation: Control = $Exit
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var resume_dialog: AcceptDialog = AcceptDialog.new()
@onready var video_settings_button: Button = $Settings/VBoxContainer/Buttons/Settings
@onready var fullscreen_toggle: CheckButton = $Settings/Settings/VBoxContainer/Buttons/Fullscreen
@onready var vsync_toggle: CheckButton = $Settings/Settings/VBoxContainer/Buttons/VSync
@onready var fps_30: CheckBox = $Settings/Settings/VBoxContainer/Buttons/FrameRateOptions/FPS30
@onready var fps_60: CheckBox = $Settings/Settings/VBoxContainer/Buttons/FrameRateOptions/FPS60
@onready var fps_120: CheckBox = $Settings/Settings/VBoxContainer/Buttons/FrameRateOptions/FPS120


func _ready() -> void:
	settings_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	exit_confirmation.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	settings_panel.hide()
	video_settings_panel.hide()
	exit_confirmation.hide()

	add_child(resume_dialog)
	resume_dialog.title = "Resume Game"
	resume_dialog.dialog_text = "No saved game is available yet."

	$Main/Buttons/Start.pressed.connect(_on_start_pressed)
	var resume_button := get_node_or_null("Main/Buttons/Resume") as Button
	if resume_button != null:
		resume_button.pressed.connect(_on_resume_pressed)
	$Main/Buttons/Settings.pressed.connect(_on_settings_pressed)
	$Main/Buttons/Exit.pressed.connect(_on_exit_pressed)
	$Settings/VBoxContainer/Buttons/Return.pressed.connect(_on_return_pressed)
	video_settings_button.pressed.connect(_on_video_settings_pressed)
	$Settings/Settings/VBoxContainer/Buttons/Return.pressed.connect(_on_video_settings_return_pressed)
	$Exit/Panel/HBoxContainer/Yes.pressed.connect(_on_quit_confirmed)
	$Exit/Panel/HBoxContainer/No.pressed.connect(_on_quit_cancelled)

	var frame_rate_group := ButtonGroup.new()
	fps_30.button_group = frame_rate_group
	fps_60.button_group = frame_rate_group
	fps_120.button_group = frame_rate_group
	fps_60.button_pressed = true
	Engine.max_fps = 60

	_connect_volume_slider($Settings/VBoxContainer/Buttons/Master/HSlider, &"Master")
	_connect_volume_slider($Settings/VBoxContainer/Buttons/Music/HSlider, &"Music")
	_connect_volume_slider($Settings/VBoxContainer/Buttons/SFX/HSlider, &"SFX")

	var window_mode := DisplayServer.window_get_mode()
	fullscreen_toggle.button_pressed = window_mode in [
		DisplayServer.WINDOW_MODE_FULLSCREEN,
		DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
	]
	vsync_toggle.button_pressed = DisplayServer.window_get_vsync_mode() != DisplayServer.VSYNC_DISABLED

	fullscreen_toggle.toggled.connect(_on_fullscreen_toggled)
	vsync_toggle.toggled.connect(_on_vsync_toggled)
	fps_30.toggled.connect(_on_frame_rate_toggled.bind(30))
	fps_60.toggled.connect(_on_frame_rate_toggled.bind(60))
	fps_120.toggled.connect(_on_frame_rate_toggled.bind(120))

	animation_player.play("Start")


func _on_start_pressed() -> void:
	LevelManager.level_complete.emit(&"MAIN_MENU", &"LEVEL_TEMP_1")


func _on_resume_pressed() -> void:
	resume_dialog.popup_centered()


func _on_settings_pressed() -> void:
	main_panel.hide()
	settings_panel.show()


func _on_return_pressed() -> void:
	settings_panel.hide()
	main_panel.show()


func _on_exit_pressed() -> void:
	main_panel.hide()
	settings_panel.hide()
	exit_confirmation.show()


func _on_quit_confirmed() -> void:
	get_tree().quit()


func _on_quit_cancelled() -> void:
	exit_confirmation.hide()
	main_panel.show()


func _on_video_settings_pressed() -> void:
	settings_menu.hide()
	video_settings_panel.show()


func _on_video_settings_return_pressed() -> void:
	video_settings_panel.hide()
	settings_menu.show()


func _on_fullscreen_toggled(enabled: bool) -> void:
	var mode := DisplayServer.WINDOW_MODE_FULLSCREEN if enabled else DisplayServer.WINDOW_MODE_WINDOWED
	DisplayServer.window_set_mode(mode)


func _on_vsync_toggled(enabled: bool) -> void:
	var mode := DisplayServer.VSYNC_ENABLED if enabled else DisplayServer.VSYNC_DISABLED
	DisplayServer.window_set_vsync_mode(mode)


func _on_frame_rate_toggled(enabled: bool, fps: int) -> void:
	if enabled:
		Engine.max_fps = fps


func _connect_volume_slider(slider: HSlider, bus_name: StringName) -> void:
	var bus_index := AudioServer.get_bus_index(bus_name)
	if bus_index < 0:
		slider.editable = false
		slider.tooltip_text = "The %s audio bus is not configured." % bus_name
		return

	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.01
	slider.value = db_to_linear(AudioServer.get_bus_volume_db(bus_index))
	slider.value_changed.connect(_on_volume_changed.bind(bus_index))


func _on_volume_changed(value: float, bus_index: int) -> void:
	AudioServer.set_bus_volume_db(bus_index, linear_to_db(maxf(value, 0.0001)))
