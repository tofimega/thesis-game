extends Node


func _ready() -> void:
	SceneControl.fade_loading(0,0)
	SceneControl.back_to_menu(MenuScene.MenuPanel.TITLE, false)
	queue_free()
