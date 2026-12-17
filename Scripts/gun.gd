extends Node2D


func _physics_process(_delta: float) -> void:
	var mouse_pos := get_global_mouse_position()
	look_at(mouse_pos)

	var should_flip := mouse_pos.x < global_position.x
	for child in get_children():
		if child is Sprite2D or child is AnimatedSprite2D:
			child.flip_v = should_flip
		elif child is Marker2D:
			child.position.y = -abs(child.position.y) if should_flip else abs(child.position.y)
