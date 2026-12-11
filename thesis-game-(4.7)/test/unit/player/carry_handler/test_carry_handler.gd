extends GutTest

const BOMB = preload("uid://duufvf2275q3y")

var test_case: CarryHandler

var test_bomb: Bomb


func before_each():
	test_case = add_child_autoqfree(CarryHandler.new())
	test_bomb = add_child_autoqfree(BOMB.instantiate())


func test_input() -> void:
	watch_signals(test_case)
	var down = GutInputFactory.action_down("action_a")
	var up = GutInputFactory.action_up("action_a")
	test_case._carry_state = CarryHandler.CarryState.FREE

	Input.parse_input_event(down)
	await wait_idle_frames(1)
	Input.parse_input_event(up)

	assert_signal_emit_count(test_case.try_carry, 1)

	test_case._carry_state = CarryHandler.CarryState.CARRY

	Input.parse_input_event(down)
	await wait_idle_frames(1)
	Input.parse_input_event(up)

	assert_signal_emit_count(test_case.try_throw, 1)


func test_set_carry() -> void:
	test_case.set_carry(test_bomb)
	assert_eq(test_case.get_carry_state(), CarryHandler.CarryState.CARRY)
	assert_eq(test_case.remote_path, test_bomb.get_path())
	assert_eq(test_bomb.bomb_mode, Bomb.BombMode.CARRIED)

	test_case.clear_carry()
	assert_eq(test_case.get_carry_state(), CarryHandler.CarryState.FREE)
	assert_eq(test_case.remote_path, ^"")
