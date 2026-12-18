extends Node

@export var state_enter: Dictionary[int, AudioStream] = {}


func play_enter(state: int)->void:
	if state_enter.has(state): Audio.play_one_shot(state_enter[state])
