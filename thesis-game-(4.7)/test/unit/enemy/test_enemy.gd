extends GutTest

const TEST_ENEMY: PackedScene = preload("uid://cl0o68kbolxpc")
const TEST_STATE_0: TestEnemyState = preload("uid://dk7tlecullb8m")
const TEST_STATE_1: TestEnemyState = preload("uid://dfnm4xogbvdsr")

var test_case: Enemy
var doubled_test_case: Enemy


func before_each() -> void:
	test_case = TEST_ENEMY.instantiate()
	test_case.states.append(TEST_STATE_0)
	test_case.states.append(TEST_STATE_1)
	add_child_autoqfree(test_case)
	doubled_test_case = TEST_ENEMY.instantiate()
	doubled_test_case.states.clear()
	var d: TestEnemyState = partial_double(TestEnemyState).new()
	d.signal_switches["sig"] = 1
	d.anim_name = &"default0"
	doubled_test_case.states.append(d)
	d = partial_double(TestEnemyState).new()
	d.signal_switches["sig"] = 0
	d.anim_name = &"default1"
	doubled_test_case.states.append(d)
	add_child_autoqfree(doubled_test_case)


func test_states_copied() -> void:
	assert_not_same(test_case.states[0], TEST_STATE_0)
	assert_not_same(test_case.states[1], TEST_STATE_1)


func test_states_initialized() -> void:
	for s: EnemyState in doubled_test_case.states:
		assert_called(s.init_state)


func test_state_switch() -> void:
	var old_state: TestEnemyState = doubled_test_case.current_state
	old_state.sig.emit()
	assert_called(old_state.exit_state)
	assert_called(doubled_test_case.current_state.enter_state)
	assert_eq(doubled_test_case.states.find(doubled_test_case.current_state), old_state.signal_switches["sig"])


func test_ignore_inactive_state() -> void:
	var old_state: TestEnemyState = test_case.current_state
	var other_states: Array[EnemyState] = test_case.states.filter(func(t: EnemyState)->bool: return t != old_state)
	for s: TestEnemyState in other_states:
		s.sig.emit()
		assert_same(test_case.current_state, old_state)


func test_process_active_state() -> void:
	simulate(doubled_test_case, 1, 1)
	assert_called_count(doubled_test_case.current_state.check_switch, 1)
	assert_called_count(doubled_test_case.current_state.process_enemy, 1)
	var other_states: Array[EnemyState] = doubled_test_case.states.filter(func(t: EnemyState)->bool: return t != doubled_test_case.current_state)
	for s: EnemyState in other_states:
		assert_not_called(s.check_switch)
		assert_not_called(s.process_enemy)
	


func test_can_explode() -> void:
	watch_signals(test_case)
	for i in test_case.states.size():
		test_case._switch_state(i)
		test_case.bomb_damage_taker.hit.emit(Vector2.ZERO)
		if test_case.current_state.can_explode:
			assert_signal_emitted(test_case.kill_me)
		else:
			assert_signal_not_emitted(test_case.kill_me)


func test_can_hurt() -> void:
	watch_signals(test_case.health)
	for i in test_case.states.size():
		test_case._switch_state(i)
		test_case.damage_taker.hit.emit(Vector2.ZERO)
		if test_case.current_state.can_hurt:
			assert_signal_emitted(test_case.health.health_changed)
		else:
			assert_signal_not_emitted(test_case.health.health_changed)


func test_die_on_health_depleted() -> void:
	watch_signals(test_case)
	test_case.health.health_depleted.emit()
	assert_signal_emitted(test_case.kill_me)


func test_ignore_block_direction() -> void:
	for i in test_case.states.size():
		test_case._switch_state(i)
		assert_eq(test_case.damage_taker.ignore_exclusions, test_case.current_state.ignore_block_direction)
		assert_eq(test_case.bomb_damage_taker.ignore_exclusions, test_case.current_state.ignore_block_direction)


func test_animation_end_switch() -> void:
	for i in test_case.states.size():
		test_case._switch_state(i)
		var old_state: EnemyState = test_case.current_state
		test_case.animated_sprite_2d.animation_finished.emit()
		if old_state.animation_end_switch == -1:
			assert_same(test_case.current_state, old_state)
		else:
			assert_same(test_case.current_state, test_case.states[old_state.animation_end_switch])

	for i in test_case.states.size():
		test_case._switch_state(i)
		var old_state: EnemyState = test_case.current_state
		test_case.animated_sprite_2d.animation_looped.emit()
		if old_state.animation_end_switch == -1:
			assert_same(test_case.current_state, old_state)
		else:
			assert_same(test_case.current_state, test_case.states[old_state.animation_end_switch])


func test_state_animation() -> void:
	for i in test_case.states.size():
		test_case._switch_state(i)
		assert_eq(test_case.animated_sprite_2d.current_animation, test_case.current_state.anim_name)
