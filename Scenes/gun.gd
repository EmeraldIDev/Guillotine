extends CharacterBody2D


func _physics_process(_delta: float) -> void:
	var mouse_pos := get_global_mouse_position()
	look_at(mouse_pos)

	# Flip the visual vertically when aiming to the left side of the body
	# so the sprite doesn't appear upside down.
	var should_flip := mouse_pos.x < global_position.x
	for child in get_children():
		if child is Sprite2D or child is AnimatedSprite2D:
			child.flip_v = should_flip
