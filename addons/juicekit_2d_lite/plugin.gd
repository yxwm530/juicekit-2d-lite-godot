@tool
extends EditorPlugin

const AUTOLOAD_NAME: String = "Juice"
const AUTOLOAD_PATH: String = "res://addons/juicekit_2d_lite/core/juice_manager_lite.gd"


func _enter_tree() -> void:
	if not ProjectSettings.has_setting("autoload/" + AUTOLOAD_NAME):
		add_autoload_singleton(AUTOLOAD_NAME, AUTOLOAD_PATH)


func _enable_plugin() -> void:
	add_autoload_singleton(AUTOLOAD_NAME, AUTOLOAD_PATH)


func _disable_plugin() -> void:
	remove_autoload_singleton(AUTOLOAD_NAME)
