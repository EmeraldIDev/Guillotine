extends CharacterBody2D


const SPEED = 300.0
const JUMP_VELOCITY = -600.0
const KNOCKBACK_FORCE = 700.0
const FRICTION = 800.0
const RELOAD_FRAMES = 40
const DRY_SOUND: AudioStream = preload("res://Assets/Sounds/Dry.mp3")
# Add this near the top with your other constants:
const BULLET_SCENE: PackedScene = preload("res://Scenes/Bullet.tscn")

@onready var child_body: Node2D = $Gun

var reload_timer: int = 0
var dry_player: AudioStreamPlayer


func _ready() -> void:
	dry_player = AudioStreamPlayer.new()
	dry_player.stream = DRY_SOUND
	add_child(dry_player)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if reload_timer <= 0:
			var mouse_pos := get_global_mouse_position()
			var shoot_dir := (mouse_pos - global_position).normalized()
			
			# Apply recoil knockback
			velocity = -shoot_dir * KNOCKBACK_FORCE
			reload_timer = RELOAD_FRAMES
			_play_hammer_animation()
			_spawn_bullet(shoot_dir)
		else:
			dry_player.play()

func _spawn_bullet(dir: Vector2) -> void:
	if not child_body:
		return
	var bullet := BULLET_SCENE.instantiate()
	var muzzle := child_body.get_node_or_null("Muzzle") as Marker2D
	
	# Spawn at the barrel tip if Muzzle exists, otherwise at the gun's origin
	bullet.global_position = muzzle.global_position if muzzle else child_body.global_position
	bullet.direction = dir
	bullet.rotation = dir.angle()
	
	# Add to the main scene so the bullet doesn't move with the player
	get_tree().current_scene.add_child(bullet)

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
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("move_left", "move_right")
	if direction:
		velocity.x = move_toward(velocity.x, direction * SPEED, FRICTION * delta)
	else:
		velocity.x = move_toward(velocity.x, 0, FRICTION * delta)

	move_and_slide()
