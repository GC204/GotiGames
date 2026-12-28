extends CanvasLayer

@export var score_label: Label
@export var message_label: Label

# Called by Main when the score changes.
func set_score(score: int) -> void:
	if score_label:
		score_label.text = "Score: %d" % score

# Called by Main when the game is over.
func show_game_over(final_score: int) -> void:
	if message_label:
		message_label.text = "Game Over!\nFinal Score: %d\nTap to restart" % final_score
	message_label.show()

func hide_message() -> void:
	if message_label:
		message_label.hide()
