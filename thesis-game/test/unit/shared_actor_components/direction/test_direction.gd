extends GutTest

var test_case: Direction


func before_each():
	test_case = add_child_autoqfree(Direction.new())


func test_direction_rotates() -> void:
	for i: Direction.Dir in Direction.Dir.values():
		test_case.face_direction = i
		assert_eq(test_case.rotation, test_case.get_vector(i).angle())


func test_get_vector() -> void:
	var d: Direction.Dir = Direction.Dir.values().pick_random()
	test_case.face_direction = d
	for i: Direction.Dir in Direction.Dir.values():
		if i == d:
			assert_eq(test_case.get_vector(), test_case.get_vector(i))
		else:
			assert_ne(test_case.get_vector(), test_case.get_vector(i))


func test_from_vector() -> void:
	test_case.set_dir_from_vector(Vector2.RIGHT)
	assert_eq(test_case.face_direction, Direction.Dir.RIGHT)
	test_case.set_dir_from_vector(Vector2.LEFT)
	assert_eq(test_case.face_direction, Direction.Dir.LEFT)
	test_case.set_dir_from_vector(Vector2.UP)
	assert_eq(test_case.face_direction, Direction.Dir.UP)
	test_case.set_dir_from_vector(Vector2.DOWN)
	assert_eq(test_case.face_direction, Direction.Dir.DOWN)

	for x: int in 2000:
		var randvec: Vector2 = Vector2.RIGHT.rotated(randf() * TAU)
		test_case.set_dir_from_vector(randvec)
		var diff: float = abs(test_case.get_vector().angle_to(randvec))
		for i: Direction.Dir in Direction.Dir.values():
			assert_gte(abs(test_case.get_vector(i).angle_to(randvec)), diff)
