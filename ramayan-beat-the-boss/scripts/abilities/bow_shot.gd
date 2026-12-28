extends Ability

@export var projectile_scene: PackedScene
@export var projectile_speed: float = 600.0
@export var projectile_damage: float = 10.0
@export var projectile_range: float = 500.0
@export var shot_cooldown: float = 0.5

var last_shot_time: float = 0.0

func _on_upgraded() -> void:
	projectile_damage *= 1.5
	shot_cooldown *= 0.8

func _on_activated() -> void:
	# Bow shot is auto-fired by the player, not manually activated.
	pass

func try_shoot(aim_direction: Vector2) -> bool:
	if not player:
		return false
	var now = Time.get_ticks_msec() / 1000.0
	if now - last_shot_time < shot_cooldown:
		return false
	last_shot_time = now

	# Spawn projectile.
	if projectile_scene:
		var projectile = projectile_scene.instantiate()
		projectile.global_position = player.global_position
		projectile.velocity = aim_direction.normalized() * projectile_speed
		projectile.damage = projectile_damage * (1.0 + 0.5 * (level - 1))
		projectile.range = projectile_range
		projectile.start_pos = player.global_position
		projectile.hit.connect(_on_projectile_hit)
		get_tree().get_root().add_child(projectile)
		return true
	return false

func _on_projectile_hit(target: Node2D, damage: float) -> void:
	# If the target is an enemy, deal damage.
	if target.has_method("take_damage"):
		target.take_damage(damage)
