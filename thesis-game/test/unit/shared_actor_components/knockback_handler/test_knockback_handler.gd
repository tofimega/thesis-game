extends GutTest

var test_case: KnockBackHandler
var test_body: CharacterBody2D
var timer: Timer


func before_each():
	timer = add_child_autoqfree(Timer.new())
	test_body = add_child_autoqfree(CharacterBody2D.new())
	test_body.global_position = Vector2.ZERO
	test_case = KnockBackHandler.new()
	test_case.knockback_body = test_body
	test_case.knockback_timer = timer
	test_case.knockback_speed = 10
	add_child_autoqfree(test_case)
	await wait_for_signal(test_case.ready, 1)


func test_default_state() -> void:
	assert_true(timer.is_stopped())
	assert_false(test_case.is_physics_processing())


func test_knockback() -> void:
	var source_pos: Vector2 = Vector2.RIGHT.rotated(randf()*TAU)
	test_case.start_knockback(source_pos)
	assert_false(timer.is_stopped())
	assert_true(test_case.is_physics_processing())
	var starting_pos: Vector2 = test_body.global_position
	await wait_physics_frames(2)
	gut.p(str(test_body.velocity))
	assert_almost_eq(test_body.velocity.length_squared(), (-test_body.global_position.direction_to(source_pos)*test_case.knockback_speed).length_squared(), .001)
	assert_almost_eq(test_body.velocity.angle(), (-test_body.global_position.direction_to(source_pos)*test_case.knockback_speed).angle(), .001)
	await wait_for_signal(timer.timeout, timer.time_left+1)
	assert_almost_eq(starting_pos.direction_to(test_body.global_position).angle(), test_body.velocity.angle(), .001)
	assert_false(test_case.is_physics_processing())
