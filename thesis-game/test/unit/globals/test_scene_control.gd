extends GutTest


func after_each() -> void:
	SceneControl.current_scene.queue_free()
	SceneControl.loaded_scene_path = ""
	await wait_idle_frames(1)


func test_begin_game() -> void:
	SceneControl.back_to_menu(MenuScene.MenuPanel.TITLE, false) # setup, assume this works
	await wait_idle_frames(1)

	SceneControl.begin_game(0, null, false)
	assert_true(SceneControl.current_scene.is_queued_for_deletion())
	await wait_idle_frames(1)
	assert_eq(SceneControl.loaded_scene_path, SceneControl.GAME)
	assert_true(SceneControl.current_scene is GameScene)


func test_back_to_menu() -> void:
	SceneControl.begin_game(0, null, false) # setup, assume this works
	await wait_idle_frames(1)

	SceneControl.back_to_menu(MenuScene.MenuPanel.TITLE, false)
	assert_true(SceneControl.current_scene.is_queued_for_deletion())
	await wait_idle_frames(2)
	assert_engine_error_count(1)
	assert_eq(SceneControl.loaded_scene_path, SceneControl.MENU)
	assert_true(SceneControl.current_scene is MenuScene)
