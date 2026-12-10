extends GutTest

const ROOM = preload("uid://ctnfjng6hqk8g")
const TEST_ENEMY = preload("uid://cl0o68kbolxpc")

var test_case: Room

var enemy_1: Enemy
var enemy_2: Enemy


func before_each():
	test_case = ROOM.instantiate()
	add_child_autoqfree(test_case)
	enemy_1 = TEST_ENEMY.instantiate()
	enemy_1.states.append(preload("uid://dk7tlecullb8m"))
	test_case.dynamic.add_child(enemy_1)
	enemy_2 = TEST_ENEMY.instantiate()
	enemy_2.states.append(preload("uid://dk7tlecullb8m"))
	enemy_1.counted = true
	enemy_2.counted = false
	test_case.dynamic.add_child(enemy_2)
	test_case.spawn_actors()


func test_spawn() -> void:
	assert_connected(enemy_1.kill_me, test_case.remove_enemy)
	assert_connected(enemy_2.kill_me, test_case.remove_enemy)
	assert_eq(test_case.enemy_count, 1) # only one enemy is counted


func test_remove_enemy() -> void:
	watch_signals(test_case)
	enemy_2.kill_me.emit()
	assert_eq(test_case.enemy_count, 1) # no change is made
	enemy_1.kill_me.emit()
	assert_eq(test_case.enemy_count, 0)
	assert_signal_emit_count(test_case.room_cleared, 1)


func test_clear() -> void:
	test_case.clear_room()
	assert_eq(test_case.enemy_count, 0)
	assert_true(enemy_1.is_queued_for_deletion())
	assert_true(enemy_2.is_queued_for_deletion())
