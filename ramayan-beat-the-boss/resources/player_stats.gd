extends Resource

# Base player stats that scale with level.
@export var base_speed: float = 300.0
@export var base_damage: float = 10.0
@export var base_health: float = 100.0
@export var base_xp_per_second: float = 1.0
@export var base_cooldown_reduction: float = 0.0

# XP required per level (index = level - 1).
@export var xp_per_level: PackedFloatArray = PackedFloatArray([50, 150, 300, 500, 800, 1200, 1700, 2300, 3000, 4000])

# Stat multiplier applied per level after level 1.
@export var speed_per_level: float = 0.05      # +5% per level
@export var damage_per_level: float = 0.10     # +10% per level
@export var health_per_level: float = 0.10     # +10% per level

func get_speed(level: int) -> float:
	return base_speed * (1.0 + speed_per_level * (level - 1))

func get_damage(level: int) -> float:
	return base_damage * (1.0 + damage_per_level * (level - 1))

func get_health(level: int) -> float:
	return base_health * (1.0 + health_per_level * (level - 1))

func get_xp_required(level: int) -> float:
	if level <= 1:
		return 0
	if level - 1 < xp_per_level.size():
		return xp_per_level[level - 1]
	# Extrapolate for levels beyond the table.
	return xp_per_level[xp_per_level.size() - 1] + 400.0 * (level - 1 - xp_per_level.size() + 1)
