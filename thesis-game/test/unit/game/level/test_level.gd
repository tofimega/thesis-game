extends GutTest

const LEVEL = preload("uid://bedknwwgpddhc")
const ROOM = preload("uid://ctnfjng6hqk8g")

var spy_room_1: Room
var spy_room_2: Room

var test_case: Level


func before_each():
	test_case = LEVEL.instantiate()
	add_child_autoqfree(test_case)
	spy_room_1 = double(ROOM).instantiate()
	test_case._rooms.add_child(spy_room_1)
	spy_room_2 = double(ROOM).instantiate()
	test_case._rooms.add_child(spy_room_2)


func test_load_room() -> void:
	for r: Room in test_case._rooms.get_children():
		var final: bool = test_case.last_room()
		var x = test_case.load_next_room()

		if final:
			assert_push_error_count(1)
			assert_null(x)
			assert_null(test_case._current_room)
		else:
			assert_eq(x, r.player_spawn)
			assert_eq(test_case._current_room, r)
			assert_connected(r.room_cleared, test_case.advance_room)
			assert_true(r.room_cleared.get_connections()[0]["flags"] & CONNECT_ONE_SHOT > 0)
			await wait_frames(1)
			assert_called(r.spawn_actors)


func test_advance_room() -> void:
	watch_signals(test_case)
	for r: Room in test_case._rooms.get_children():
		test_case.load_next_room()
		test_case.advance_room()
		assert_called(test_case._current_room.clear_room)
		if test_case.last_room():
			assert_signal_emitted(test_case.level_clear)
		else:
			assert_signal_emitted(test_case.room_over)
