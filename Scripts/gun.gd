extends Node2D

@onready var muzzle: Marker2D = get_node_or_null("Muzzle")
var default_muzzle_y: float = 0.0

func _ready() -> void:
	if muzzle:
		default_muzzle_y = muzzle.position.y

func _physics_process(_delta: float) -> void:
	update_aim()

func update_aim() -> void:
	var mouse_pos := get_global_mouse_position()
	look_at(mouse_pos)

	var should_flip := mouse_pos.x < global_position.x
	for child in get_children():
		if child is Sprite2D or child is AnimatedSprite2D:
			child.flip_v = should_flip
	
	if muzzle:
		muzzle.position.y = -default_muzzle_y if should_flip else default_muzzle_y
