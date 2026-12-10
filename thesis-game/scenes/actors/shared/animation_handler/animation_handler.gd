class_name AnimationHandler
extends AnimatedSprite2D

@export var animations: Dictionary[Player.State, StringName]
@export var direction: Direction = null

var flicker: bool:
	set = set_flicker
var current_animation: StringName = ""

var _current_state: Player.State = Player.State.SPAWN
var _carry_state: CarryHandler.CarryState = CarryHandler.CarryState.FREE

var _last_dir: Direction.Dir = Direction.Dir.DOWN
var _last_carry: CarryHandler.CarryState = CarryHandler.CarryState.FREE

@onready var timer: Timer = $Timer


func _ready() -> void:
	if animation != "":
		current_animation = animation.trim_suffix("_carry").trim_suffix("_left").trim_suffix("_right").trim_suffix("_up").trim_suffix("_down")


func _process(_delta: float) -> void:
	if (direction != null and direction.face_direction != _last_dir) or _last_carry != _carry_state:
		if !is_playing(): return
		_last_dir = direction.face_direction if direction != null else _last_dir
		_last_carry = _carry_state
		switch_anim_string(current_animation)


func set_flicker(on: bool) -> void:
	flicker = on
	if flicker:
		timer.start()
	else:
		timer.stop()
		visible = true


func switch_anim(state: Player.State) -> void:
	_current_state = state
	var anim_name: StringName = _get_anim_name(_current_state)
	switch_anim_string(anim_name)


func switch_anim_string(a: StringName) -> void:
	var anim_name: StringName = a

	var dir_anim_name: String = anim_name + "_" + direction.Dir.find_key(direction.face_direction).to_lower() if direction != null else ""
	var selected_animation: String = ""

	if direction != null && sprite_frames.has_animation(dir_anim_name): selected_animation = dir_anim_name
	elif sprite_frames.has_animation(anim_name): selected_animation = anim_name

	if _carry_state == CarryHandler.CarryState.CARRY:
		var carry_anim_name: String = anim_name + "_carry"
		var dir_carry_anim_name: String = dir_anim_name + "_carry"
		if direction != null && sprite_frames.has_animation(dir_carry_anim_name): selected_animation = dir_carry_anim_name
		elif sprite_frames.has_animation(carry_anim_name): selected_animation = carry_anim_name

	if selected_animation == "": push_error("No animation of name " + a)
	else:
		current_animation = anim_name
		play(selected_animation)


func _get_anim_name(state: Player.State) -> StringName:
	return animations[state]


func _on_carry_state_changed(state: CarryHandler.CarryState) -> void:
	_carry_state = state


func _on_timer_timeout() -> void:
	visible = !visible
