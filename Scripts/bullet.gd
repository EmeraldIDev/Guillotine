extends Area2D

const SPEED = 1500.0
var direction := Vector2.RIGHT

func _ready() -> void:
	get_tree().create_timer(3.0).timeout.connect(queue_free)
	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	var next_pos := global_position + direction * SPEED * delta
	
	# Raycast between current and next position to prevent fast bullets tunneling through walls
	var space_state := get_world_2d().direct_space_state
	var query := PhysicsRayQueryParameters2D.create(global_position, next_pos)
	query.collision_mask = collision_mask
	var hit := space_state.intersect_ray(query)
	
	if hit and not hit.collider.is_in_group("player"):
		queue_free()
		return
		
	global_position = next_pos

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		return
	queue_free()
