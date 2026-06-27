# AudioManager - Управление звуком и музыкой
extends Node

var music_player: AudioStreamPlayer
var sfx_players: Array[AudioStreamPlayer] = []
var music_volume: float = 0.7
var sfx_volume: float = 0.8

func _ready() -> void:
	music_player = AudioStreamPlayer.new()
add_child(music_player)
	# Создаём пул SFX игроков
	for i in range(16):
		var sfx_player = AudioStreamPlayer.new()
		add_child(sfx_player)
		sfx_players.append(sfx_player)

func play_music(music_path: String, loop: bool = true) -> void:
	if ResourceLoader.exists(music_path):
		var music = load(music_path)
		if music:
			music_player.stream = music
			music_player.bus = "Music"
			music_player.volume_db = linear2db(music_volume)
			music_player.play()
			print("Playing music: %s" % music_path)
	func play_sfx(sfx_path: String, volume: float = 1.0) -> void:
	if ResourceLoader.exists(sfx_path):
		var sfx = load(sfx_path)
		if sfx:
			# Найти первого свободного игрока
			for player in sfx_players:
				if not player.playing:
					player.stream = sfx
					player.bus = "SFX"
					player.volume_db = linear2db(sfx_volume * volume)
					player.play()
					return
			print("No free SFX players available")

func stop_music() -> void:
	music_player.stop()

func set_music_volume(volume: float) -> void:
	music_volume = clamp(volume, 0.0, 1.0)
	music_player.volume_db = linear2db(music_volume)

func set_sfx_volume(volume: float) -> void:
	sfx_volume = clamp(volume, 0.0, 1.0)
