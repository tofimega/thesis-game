class_name BounceState
extends HopState

@export var distance: float = 16
@export var bounce_sfx: AudioStream = null


func enter_state(_enemy: Enemy) -> void:
	super(_enemy)
	if bounce_sfx: Audio.play_one_shot(bounce_sfx)
	_enemy.direction.set_dir_from_vector(-_enemy.direction.get_vector())


func process_enemy(_enemy: Enemy, _delta: float) -> void:
	super(_enemy, _delta)
	if !timer_node: return
	_enemy.velocity = _enemy.direction.get_vector() * (distance / timer_node.wait_time)
	_enemy.move_and_slide()
