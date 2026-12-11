extends GutTest

const TEST_ENEMY = preload("uid://cl0o68kbolxpc")

var test_case: Flickerer


func before_each() -> void:
	var n: Enemy = add_child_autoqfree(TEST_ENEMY.instantiate())
	n.set_physics_process(false)
	test_case = n.sprite_flicker
	wait_process_frames(1)


func test_material_set() -> void:
	assert_same(test_case.sprite.material, test_case.ENEMY_FLICKER)


func test_shader_parameters_set() -> void:
	test_case.flicker = false
	assert_eq(test_case.sprite.get_instance_shader_parameter("flicker_on"), false)
	wait_seconds(test_case.flicker_rate - test_case._time + .01)
	assert_eq(test_case.sprite.get_instance_shader_parameter("flicker_on"), false)

	test_case.flicker = true
	test_case._time = 0
	test_case._on = false

	assert_false(test_case.sprite.get_instance_shader_parameter("flicker_on"))
	simulate(test_case, 1, test_case.flicker_rate + 1)
	assert_true(test_case.sprite.get_instance_shader_parameter("flicker_on"))
	assert_true(test_case._on)
	simulate(test_case, 1, test_case.flicker_length + 1)
	assert_false(test_case.sprite.get_instance_shader_parameter("flicker_on"))
	assert_false(test_case._on)
