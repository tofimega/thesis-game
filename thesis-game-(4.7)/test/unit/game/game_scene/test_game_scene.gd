extends GutTest

const GAME: PackedScene = preload("uid://6px8hpqxwfe2")
const TEST_MAP: LevelMap = preload("uid://dmps3lyfvrxmx")
const BOMB: PackedScene = preload("uid://duufvf2275q3y")

const RESERVED_SAVE_INDEX: int = 9999998

var test_case: GameScene


func before_all() -> void:
	SaveGame.load_game(RESERVED_SAVE_INDEX, [])


func before_each() -> void:
	test_case = add_child_autoqfree(GAME.instantiate())
	test_case.initialize_game(0, TEST_MAP)
	await wait_idle_frames(2) # wait for camera tween to finish


func test_load_level() -> void:
	var idx: int = randi_range(0, TEST_MAP.map.size() - 1)
	var old_level: Level = test_case._current_level
	test_case.load_level(idx)

	assert_true(old_level.is_queued_for_deletion())
	assert_same(load(test_case._current_level.scene_file_path), load(TEST_MAP.map[idx]))
	assert_same(test_case._current_level.get_parent(), test_case._level_holder)

	assert_true(test_case._current_level.level_clear.is_connected(test_case.next_level))
	assert_true(test_case._current_level.room_over.is_connected(test_case.next_room))


func test_next_room() -> void:
	var old_room_index: int = test_case._current_level.room_index
	var room_nodes: Array[Node] = test_case._current_level._current_room.dynamic.get_children()
	await test_case.next_room() # load second room
	assert_eq(test_case._current_level.room_index, old_room_index + 1)


func test_find_powerup() -> void:
	assert_null(test_case.find_powerup(0)) # no powerup when clearing level 0
	assert_not_null(test_case.find_powerup(1)) # new powerup when clearing level 1
	assert_null(test_case.find_powerup(2)) # same powerup when clearing level 2
	assert_null(test_case.find_powerup(3)) # oob (no level 3)


class TestCarryController extends GutTest:
	var game: GameScene
	var test_case: CarryController
	var bomb: Bomb
	var exp: Explosion
	var p: Player


	func before_all() -> void:
		SaveGame.load_game(RESERVED_SAVE_INDEX, [])


	func before_each() -> void:
		game = add_child_autoqfree(GAME.instantiate())
		test_case = game.carry_controller
		bomb = double(BOMB).instantiate()
		add_child_autoqfree(bomb)
		test_case.bomb = bomb
		exp = double(Explosion).new()
		test_case.explosion = exp
		p = double(Player).new()
		test_case.player = p


	func test_signals_connected() -> void:
		assert_true(game._player.want_carry.is_connected(test_case.try_carry))
		assert_true(game._player.want_throw.is_connected(test_case.try_throw))
		assert_true(test_case.get_node("Bomb").exploded.is_connected(test_case.on_explosion))


	func test_try_throw() -> void:
		stub(bomb, "set_bomb_mode").to_call_super()
		var c: int = 0
		for b: Bomb.BombMode in Bomb.BombMode.values():
			bomb.bomb_mode = b
			test_case.try_throw()
			if b == Bomb.BombMode.CARRIED: c += 1
			assert_called_count(p.do_throw, c)


	func test_try_carry() -> void:
		stub(bomb, "set_bomb_mode").to_call_super()
		var c: int = 0
		for b: Bomb.BombMode in Bomb.BombMode.values():
			bomb.bomb_mode = b
			test_case.try_carry()
			gut.p(bomb.bomb_mode)
			if b == Bomb.BombMode.INACTIVE: c += 1
			assert_called_count(p.do_carry, c)


	func test_on_explosion() -> void:
		test_case.on_explosion()
		assert_called_count(p.reset_carry_state, 1)
		assert_called_count(exp.spawn.bind(bomb.global_position), 1)
