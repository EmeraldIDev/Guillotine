extends Area2D

const SPEED = 1500.0
var direction := Vector2.RIGHT

func _ready() -> void:
	# Clean up the bullet if it flies off-screen for too long
	get_tree().create_timer(3.0).timeout.connect(queue_free)
	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	position += direction * SPEED * delta

func _on_body_entered(body: Node2D) -> void:
	# Prevent the bullet from immediately hitting the player who shot it
	if body.is_in_group("player"):
		return
	queue_free()
