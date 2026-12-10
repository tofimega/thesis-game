extends GutTest

const PLAYER = preload("uid://86ruhs3hrnbv")
const FALSE: PlayerStateCondition = preload("uid://dybp3aynvb2d7")
const TRUE: PlayerStateCondition = preload("uid://b2dqu522t34fw")

var test_case: Player


func before_each():
	test_case = add_child_autoqfree(PLAYER.instantiate())
	var spy_state = double(DoNothingState)
	for s in Player.State.values():
		var state: DoNothingState = spy_state.new()
		state.state_condition = FALSE
		test_case.movement_states[s] = state


func test_signals() -> void:
	watch_signals(test_case)
	watch_signals(test_case.carry_handler)
	watch_signals(test_case.damage_taker)

	assert_connected(test_case.damage_taker.hit, test_case.direction.set_dir_from_vector)
	assert_connected(test_case.damage_taker.hit, test_case.knockback_handler.start_knockback)
	assert_connected(test_case.damage_taker.hit, test_case.animation_handler.set_flicker)
	assert_connected(test_case.damage_taker.iframes_over, test_case.animation_handler.set_flicker)
	assert_connected(test_case.damage_taker.hit, test_case.health.dec_health)

	test_case.damage_taker.hit.emit(Vector2.ZERO)

	assert_signal_emit_count(test_case.carry_handler.try_drop, 1)
	assert_signal_emit_count(test_case.want_drop, 1)

	assert_connected(test_case.carry_handler.carry_set, test_case.animation_handler._on_carry_state_changed)

	var c = 0
	var t = 0
	for i in Player.State.values():
		var state: Player.State = i
		for s in test_case.movement_states:
			if s == i:
				test_case.movement_states[s].state_condition = TRUE
			else:
				test_case.movement_states[s].state_condition = FALSE
		match i:
			Player.State.WALK, Player.State.IDLE:
				c += 1
				t += 1

		test_case.carry_handler.try_carry.emit()
		assert_signal_emit_count(test_case.want_carry, c)

		test_case.carry_handler.try_throw.emit()
		assert_signal_emit_count(test_case.want_throw, t)


# _get_movement_state works correctly
func test_get_state() -> void:
	for i in Player.State.values():
		for j in range(i + 1, Player.State.size()):
			for s in test_case.movement_states.keys():
				if s == i || s == j:
					test_case.movement_states[s].state_condition = TRUE
				else:
					test_case.movement_states[s].state_condition = FALSE

			# highest prioirty valid state is returned
			assert_eq(test_case._get_movement_state(),
				test_case.movement_states.keys().filter(
					func(s):
					return test_case.movement_states[s].state_condition.is_valid(test_case)
					).min())
			# this check should be the same as the one above
			assert_eq(test_case._get_movement_state(), i)


func test_process() -> void:
	for s in Player.State.values():
		for m in test_case.movement_states:
			if m == s: test_case.movement_states[m].state_condition = TRUE
			else: test_case.movement_states[m].state_condition = FALSE

		await wait_physics_frames(1)
		assert_called(test_case.movement_states[s].process_state.bind(test_case))
		assert_eq(test_case.animation_handler.current_animation, test_case.animation_handler.animations[s])
