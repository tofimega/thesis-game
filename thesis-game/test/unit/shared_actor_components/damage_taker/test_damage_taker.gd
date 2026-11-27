extends GutTest

const TEST_SCENE = preload("uid://bmaf0owjnqr0r")

var test_case: DamageTaker
var test_area: Area2D
var test_body: PhysicsBody2D
var test_point_out: Marker2D
var test_point_in: Marker2D
var test_point_away: Marker2D


func before_each() -> void:
	var test_scene = TEST_SCENE.instantiate()
	add_child_autoqfree(test_scene)
	test_case = test_scene.get_node(^"TestDamageTaker")
	test_area = test_scene.get_node(^"TestArea")
	test_body = test_scene.get_node(^"TestBody")
	test_point_in = test_scene.get_node(^"DirectionIn")
	test_point_out = test_scene.get_node(^"DirectionOut")
	test_point_away = test_scene.get_node(^"Away")
	test_area.global_position = test_point_away.global_position
	test_body.global_position = test_point_away.global_position
	await wait_for_signal(test_case.ready, 1)

func test_allow_bodies() -> void:
	watch_signals(test_case)
	assert_eq(test_case.damage_sources, 0)
	test_case.allow_bodies = false
	test_body.global_position = test_point_out.global_position
	await wait_physics_frames(1)
	assert_eq(test_case.damage_sources, 0)
	assert_signal_not_emitted(test_case.hit)
	test_body.global_position = test_point_away.global_position
	await wait_physics_frames(1)
	test_case.allow_bodies = true
	test_body.global_position = test_point_out.global_position
	await wait_physics_frames(1)
	assert_eq(test_case.damage_sources, 1)
	assert_signal_emitted(test_case.hit)


func test_allow_areas() -> void:
	watch_signals(test_case)
	assert_eq(test_case.damage_sources, 0)
	test_case.allow_areas = false
	test_area.global_position = test_point_out.global_position
	await wait_physics_frames(1)
	assert_eq(test_case.damage_sources, 0)
	assert_signal_not_emitted(test_case.hit)
	test_area.global_position = test_point_away.global_position
	await wait_physics_frames(1)
	test_case.allow_areas = true
	test_area.global_position = test_point_out.global_position
	await wait_physics_frames(1)
	assert_eq(test_case.damage_sources, 1)
	assert_signal_emitted(test_case.hit)


func test_invin_time() -> void:
	watch_signals(test_case)

	assert_true(test_case.invincibility_timer.is_stopped())
	test_body.global_position = test_point_out.global_position
	await wait_physics_frames(1)
	assert_true(test_case.invincibility_timer.is_stopped())
	test_area.global_position = test_point_out.global_position
	await wait_physics_frames(1)
	test_body.global_position = test_point_away.global_position
	test_area.global_position = test_point_away.global_position
	await wait_physics_frames(1)
	assert_false(test_case.invincibility_timer.is_stopped())
	await wait_seconds(test_case.invincibility_timer.time_left+1)
	assert_signal_emitted(test_case.iframes_over)
	assert_signal_emit_count(test_case.hit, 1)


func test_direction_exclusions() -> void:
	watch_signals(test_case)
	test_case.ignore_exclusions = false
	test_area.global_position = test_point_in.global_position
	await wait_physics_frames(1)
	assert_signal_emitted(test_case.hit_blocked)
	assert_signal_not_emitted(test_case.hit)


func test_ignore_direction_exclusions() -> void:
	watch_signals(test_case)
	test_case.ignore_exclusions = true
	test_area.global_position = test_point_in.global_position
	await wait_physics_frames(1)
	assert_signal_emitted(test_case.hit)
	assert_signal_not_emitted(test_case.hit_blocked)
