class_name SoundPlayer
extends Node

const POOL_SIZE: int = 8
const STREAMS: Dictionary[StringName, AudioStream] = {
	&"serve": preload("res://assets/audio/serve.wav"),
	&"buy": preload("res://assets/audio/buy.wav"),
	&"day": preload("res://assets/audio/day.wav"),
	&"finish": preload("res://assets/audio/finish.wav"),
}

var _players: Array[AudioStreamPlayer] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for index in POOL_SIZE:
		var player := AudioStreamPlayer.new()
		add_child(player)
		_players.append(player)


func play(sound: StringName, pitch_variation: float = 0.0) -> void:
	for player in _players:
		if not player.playing:
			player.stream = STREAMS[sound]
			player.pitch_scale = randf_range(1.0 - pitch_variation, 1.0 + pitch_variation)
			player.play()
			return


static func set_volume(linear_volume: float) -> void:
	var volume := clampf(linear_volume, 0.0, 1.0)
	AudioServer.set_bus_mute(0, is_zero_approx(volume))
	if volume > 0.0:
		AudioServer.set_bus_volume_db(0, linear_to_db(volume))
