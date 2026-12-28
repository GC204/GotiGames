extends CanvasLayer

# Called by Main when the score changes.
func set_score(score: int) -> void:
	var score_label = get_node_or_null("ScoreLabel")
	if score_label:
		score_label.text = "Score: %d" % score

# Called by Main when the level changes.
func set_level(level: int) -> void:
	var level_label = get_node_or_null("LevelLabel")
	if level_label:
		level_label.text = "Level: %d" % level

# Called by Main when XP changes.
func set_xp(current: int, required: int) -> void:
	var xp_label = get_node_or_null("XPLabel")
	if xp_label:
		xp_label.text = "XP: %d / %d" % [current, required]

# Called by Main when the game is over.
func show_game_over(final_score: int) -> void:
	var message_label = get_node_or_null("MessageLabel")
	if message_label:
		message_label.text = "Game Over!\nFinal Score: %d\nTap to restart" % final_score
		message_label.show()

func hide_message() -> void:
	var message_label = get_node_or_null("MessageLabel")
	if message_label:
		message_label.hide()
