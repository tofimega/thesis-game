extends GutTest

var test_case: Targeter
var test_target: Node2D


func before_each():
	test_case = add_child_autoqfree(Targeter.new())
	test_target = add_child_autoqfree(Node2D.new())
	test_case.target = test_target


func test_direction_to_target() -> void:
	test_target.global_position = Vector2(randf(), randf())
	assert_eq(test_case.get_direction_to_target(), test_case.global_position.direction_to(test_target.global_position))
