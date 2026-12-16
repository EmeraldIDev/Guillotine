extends CharacterBody2D


const SPEED = 300.0
const JUMP_VELOCITY = -600.0
const KNOCKBACK_FORCE = 100.0
const FRICTION = 1500.0
const RELOAD_FRAMES = 80

@onready var child_body: CharacterBody2D = $CharacterBody2D

var reload_timer: int = 0


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if reload_timer <= 0:
			var knockback_dir := (global_position - get_global_mouse_position()).normalized()
			velocity = knockback_dir * KNOCKBACK_FORCE
			reload_timer = RELOAD_FRAMES
			_play_hammer_animation()


func _play_hammer_animation() -> void:
	if not child_body:
		return
	var anim_player := child_body.get_node_or_null("AnimationPlayer") as AnimationPlayer
	if anim_player and anim_player.has_animation("Hammer"):
		anim_player.play("Hammer")
		return
	var anim_sprite := child_body.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if anim_sprite and anim_sprite.sprite_frames and anim_sprite.sprite_frames.has_animation("Hammer"):
		anim_sprite.play("Hammer")


func _physics_process(delta: float) -> void:
	if reload_timer > 0:
		reload_timer -= 1

	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("ui_left", "ui_right")
	if direction:
		velocity.x = move_toward(velocity.x, direction * SPEED, FRICTION * delta)
	else:
		velocity.x = move_toward(velocity.x, 0, FRICTION * delta)

	move_and_slide()
