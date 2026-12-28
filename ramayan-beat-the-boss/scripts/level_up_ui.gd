extends Control

# Emitted when the player makes an ability choice.
signal ability_chosen(ability_name: String)

# Reference to the three ability choice buttons.
@export var choice_a_button: Button
@export var choice_b_button: Button
@export var choice_c_button: Button

# Label showing the new level.
@export var level_label: Label

var current_level: int = 1

func _ready() -> void:
	# Hide by default.
	hide()

	# Connect button signals.
	if choice_a_button:
		choice_a_button.pressed.connect(func(): _emit_choice("choice_a"))
	if choice_b_button:
		choice_b_button.pressed.connect(func(): _emit_choice("choice_b"))
	if choice_c_button:
		choice_c_button.pressed.connect(func(): _emit_choice("choice_c"))

func show_level_up(level: int) -> void:
	current_level = level
	if level_label:
		level_label.text = "Level %d!" % level

	# Randomly pick 3 abilities to offer.
	var available = ["Bow Shot", "Fire Arrow", "Dash", "Arrow Rain"]
	available.shuffle()

	var choices = available[0:3]

	if choice_a_button:
		choice_a_button.text = choices[0] if choices.size() > 0 else "Ability"
	if choice_b_button:
		choice_b_button.text = choices[1] if choices.size() > 1 else "Ability"
	if choice_c_button:
		choice_c_button.text = choices[2] if choices.size() > 2 else "Ability"

	show()
	get_tree().paused = true

func _emit_choice(choice: String) -> void:
	get_tree().paused = false
	hide()

	# Map choice back to ability name.
	var text = ""
	if choice == "choice_a" and choice_a_button:
		text = choice_a_button.text
	elif choice == "choice_b" and choice_b_button:
		text = choice_b_button.text
	elif choice == "choice_c" and choice_c_button:
		text = choice_c_button.text

	ability_chosen.emit(text)
