extends GutTest

const GAME = preload("uid://6px8hpqxwfe2")
const RESERVED_SAVE_INDEX: int = 9999998

var test_case: GameScene


func before_all() -> void:
	SaveGame.load_game(RESERVED_SAVE_INDEX, [])


func before_each() -> void:
	test_case = add_child_autoqfree(GAME.instantiate())


# correct level is loaded
# added to LevelHolder
# signals are connected
func test_load_level() -> void:
	fail_test("no test")


# current_room is cleared
# camera moves to rght spot
# next room is loaded
func test_next_room() -> void:
	fail_test("no test")


# if no powerup -> null
# if same powerup -> null
# if new powerup -> new powerup
func test_find_powerup() -> void:
	fail_test("no test")


class TestCarryController extends GutTest:
	var game: GameScene
	var test_case: CarryController
	var bomb: Bomb
	var exp: Explosion
	var p: Player


	func before_each() -> void:
		game = add_child_autoqfree(GAME.instantiate())
		test_case = game.carry_controller
		bomb = double(Bomb).new()
		test_case.bomb = bomb
		exp = double(Explosion).new()
		test_case.explosion = exp
		p = double(Player).new()


	func test_signals_connected() -> void:
		assert_true(game._player.want_carry.is_connected(test_case.try_carry))
		assert_true(game._player.want_throw.is_connected(test_case.try_throw))
		assert_true(test_case.get_node("Bomb").exploded.is_connected(test_case.on_explosion))


	# if bomb mode is not carried, do nothing
	# else player's do_throw is called
	func test_try_throw() -> void:
		fail_test("no test")


	func test_try_carry() -> void:
		fail_test("no test")


	func test_on_explosion() -> void:
		fail_test("no test")
