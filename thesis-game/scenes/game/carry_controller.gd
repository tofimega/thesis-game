class_name CarryController
extends Node2D

@onready var player: Player = $Player
@onready var bomb: Bomb = $Bomb
@onready var explosion: Explosion = $Explosion


func try_carry() -> void:
	if bomb.bomb_mode != Bomb.BombMode.INACTIVE: return
	if !bomb.is_inside_tree(): add_child(bomb)
	player.do_carry(bomb)


func try_throw() -> void:
	if bomb.bomb_mode != Bomb.BombMode.CARRIED: return
	player.do_throw()


func on_explosion() -> void:
	player.reset_carry_state()
	if bomb.is_inside_tree(): remove_child(bomb)
	explosion.spawn(bomb.global_position)

func try_drop()->void:
	if bomb.bomb_mode != Bomb.BombMode.CARRIED: return
	player.do_drop()


func stop() -> void:
	player.reset_carry_state()
	player.set_physics_process(false)
	player.set_process_input(false)
	player.carry_handler.set_process_input(false)
	player.visible = false
	bomb.cancel_explosion()
	if bomb.is_inside_tree(): remove_child(bomb)
	explosion.stop()


func start() -> void:
	player.reset()
	player.set_physics_process(true)
	player.set_process_input(true)
	player.carry_handler.set_process_input(true)
	player.visible = true
