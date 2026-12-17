extends CharacterBody2D

const SPEED = 300.0
const JUMP_VELOCITY = -600.0
const KNOCKBACK_FORCE = 200.0
const FRICTION = 800.0
const RELOAD_FRAMES = 40

const DRY_SOUND_PATH = "res://Assets/Sounds/Dry.mp3"
const HAMMER_SOUND_PATH = "res://Assets/Sounds/Hammer.mp3"
const BULLET_SCENE_PATH = "res://Scenes/Bullet.tscn"
const FIRE_SOUND_PATH = "res://Assets/Sounds/fire"

@onready var child_body: Node2D = get_node_or_null("Gun")

var reload_timer: int = 0
var dry_player: AudioStreamPlayer
var hammer_player: AudioStreamPlayer
var bullet_scene: PackedScene
var fire_player: AudioStreamPlayer

func _ready() -> void:
	add_to_group("player")
	
	dry_player = AudioStreamPlayer.new()
	if ResourceLoader.exists(DRY_SOUND_PATH):
		dry_player.stream = load(DRY_SOUND_PATH)
	else:
		push_warning("Missing Dry sound at: " + DRY_SOUND_PATH)
	add_child(dry_player)
	
	hammer_player = AudioStreamPlayer.new()
	if ResourceLoader.exists(HAMMER_SOUND_PATH):
		hammer_player.stream = load(HAMMER_SOUND_PATH)
	else:
		push_warning("Missing Hammer sound at: " + HAMMER_SOUND_PATH)
	add_child(fire_player)
	fire_player = AudioStreamPlayer.new()
	if ResourceLoader.exists(FIRE_SOUND_PATH):
		fire_player.stream = load(FIRE_SOUND_PATH)
	else:
		push_warning("Missing Hammer sound at: " + HAMMER_SOUND_PATH)
	add_child(fire_player)
	if ResourceLoader.exists(BULLET_SCENE_PATH):
		bullet_scene = load(BULLET_SCENE_PATH)
	else:
		push_warning("Missing Bullet scene at: " + BULLET_SCENE_PATH)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if reload_timer <= 0:
			var mouse_pos := get_global_mouse_position()
			var shoot_dir := (mouse_pos - global_position).normalized()
			if shoot_dir == Vector2.ZERO:
				shoot_dir = Vector2.RIGHT
			
			velocity = -shoot_dir * KNOCKBACK_FORCE
			reload_timer = RELOAD_FRAMES
			_play_fire_animation()
			if fire_player and fire_player.stream:
				fire_player.play()
			_spawn_bullet(shoot_dir)
		else:
			if dry_player and dry_player.stream:
				dry_player.play()


func _spawn_bullet(dir: Vector2) -> void:
	if not bullet_scene:
		return
	var bullet := bullet_scene.instantiate()
	var muzzle := child_body.get_node_or_null("Muzzle") as Marker2D if child_body else null
	
	var spawn_pos := muzzle.global_position if muzzle else (child_body.global_position if child_body else global_position)
	var aim_dir := (get_global_mouse_position() - spawn_pos).normalized()
	if aim_dir == Vector2.ZERO:
		aim_dir = dir
		
	bullet.global_position = spawn_pos
	if "direction" in bullet:
		bullet.direction = aim_dir
	bullet.rotation = aim_dir.angle()
	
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

func _play_fire_animation() -> void:
	if not child_body:
		return
	var anim_player := child_body.get_node_or_null("AnimationPlayer") as AnimationPlayer
	if anim_player and anim_player.has_animation("Fire"):
		anim_player.play("Fire")
		return
	var anim_sprite := child_body.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if anim_sprite and anim_sprite.sprite_frames and anim_sprite.sprite_frames.has_animation("Fire"):
		anim_sprite.play("Fire")

func _physics_process(delta: float) -> void:
	if reload_timer > 0:
		reload_timer -= 1

	if not is_on_floor():
		velocity += get_gravity() * delta

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var direction := Input.get_axis("move_left", "move_right")
	if direction:
		velocity.x = move_toward(velocity.x, direction * SPEED, FRICTION * delta)
	else:
		velocity.x = move_toward(velocity.x, 0, FRICTION * delta)

	move_and_slide()
