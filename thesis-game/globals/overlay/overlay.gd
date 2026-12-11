extends Control

@export var default_powerup_texture: Texture

@onready var loading: TextureRect = $Loading

@onready var viewport: TextureRect = $HBoxContainer/Viewport
@onready var info_text: ScrollingLabel = SceneControl.label
@onready var health: TextureRect = $HBoxContainer/NinePatchRect/LeftPanel/VBoxContainer/Health
@onready var powerup_icon: TextureRect = $HBoxContainer/NinePatchRect/LeftPanel/VBoxContainer/PowerupIcon

@onready var _info_text: TextureRect = $HBoxContainer/NinePatchRect/LeftPanel/VBoxContainer/InfoText


func _ready() -> void:
	viewport.texture = SceneControl.game_view.get_texture()
	_info_text.texture = SceneControl.info_text.get_texture()
	health.texture = SceneControl.health_display.get_texture()
	powerup_icon.texture = SceneControl.powerup_display.get_texture()
