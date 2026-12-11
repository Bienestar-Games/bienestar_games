class_name TitleScreen
extends Control
## Title screen (GDD §12): the first scene of the game. Shows the game title and the
## best wave ever reached (SaveManager), and lets the player start a run or quit.

const MAIN_SCENE := "res://scenes/main/main.tscn"

@onready var _best_wave_label: Label = %BestWaveLabel
@onready var _play_button: Button = %PlayButton
@onready var _quit_button: Button = %QuitButton

func _ready() -> void:
	# Only show a record once there is one, so the first launch stays clean
	_best_wave_label.visible = SaveManager.best_wave > 0
	_best_wave_label.text = "Best wave: %d" % SaveManager.best_wave
	_play_button.pressed.connect(_on_play_pressed)
	_quit_button.pressed.connect(_on_quit_pressed)
	_play_button.grab_focus()

func _on_play_pressed() -> void:
	# main.gd starts the run (or the first-time tutorial) once the scene loads
	get_tree().change_scene_to_file(MAIN_SCENE)

func _on_quit_pressed() -> void:
	get_tree().quit()
