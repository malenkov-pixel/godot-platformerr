# MainMenu - Главное меню
extends Control

func _ready() -> void:
	$VBoxContainer/StartButton.pressed.connect(_on_start_pressed)
	$VBoxContainer/SettingsButton.pressed.connect(_on_settings_pressed)
	$VBoxContainer/QuitButton.pressed.connect(_on_quit_pressed)
	
	# Воспроизведение музыки главного меню
	# AudioManager.play_music("res://assets/sounds/music/menu.ogg")

func _on_start_pressed() -> void:
	GameManager.load_level(1)

func _on_settings_pressed() -> void:
	print("Settings not yet implemented")

func _on_quit_pressed() -> void:
	get_tree().quit()
