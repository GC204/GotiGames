extends Control

# Called when the Start button is pressed.
func _on_start_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/Main.tscn")

# Called when the Quit button is pressed.
func _on_quit_button_pressed() -> void:
	get_tree().quit()
