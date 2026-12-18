class_name OneShotSound
extends Node

@export var audio: AudioStream
@export_range(0, 1) var volume: float = 1.0

func play(a: AudioStream = null) -> void:
	if a != null: audio = a
	if audio == null: push_warning("No audio set")
	Audio.play_one_shot(audio, volume)
