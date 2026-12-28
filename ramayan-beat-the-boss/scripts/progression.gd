extends Node

# Emitted when the player levels up.
signal level_up(new_level: int)

# Emitted when XP changes.
signal xp_changed(current: int, required: int)

# Reference to stats resource.
@export var stats: Resource

var current_level: int = 1
var current_xp: int = 0
var total_xp: int = 0

func _ready() -> void:
	# Default stats if none assigned.
	if not stats:
		stats = load("res://resources/player_stats.gd")

func get_xp_required_for_level(level: int) -> float:
	if stats and stats.has_method("get_xp_required_for_level"):
		return stats.get_xp_required_for_level(level)
	return 50.0 * level

func add_xp(amount: int) -> void:
	current_xp += amount
	total_xp += amount

	# Check for level up.
	while current_xp >= get_xp_required_for_level(current_level):
		current_xp = int(current_xp - get_xp_required_for_level(current_level))
		current_level += 1
		level_up.emit(current_level)

	xp_changed.emit(current_xp, int(get_xp_required_for_level(current_level)))

func get_level() -> int:
	return current_level

func get_xp() -> int:
	return current_xp

func get_xp_required() -> int:
	return int(get_xp_required_for_level(current_level))
