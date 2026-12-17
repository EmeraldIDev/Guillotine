extends CharacterBody2D

const SPEED = 300.0
const JUMP_VELOCITY = -600.0
const KNOCKBACK_FORCE = 500.0
const FRICTION = 800.0
const RELOAD_FRAMES = 40
<<<<<<< HEAD
const HAMMER_TRIGGER_FRAME = 18

const DRY_SOUND_PATH = "res://Assets/Sounds/Dry.mp3"
const HAMMER_SOUND_PATH = "res://Assets/Hammer.mp3"
const HAMMER_SOUND_FALLBACK = "res://Assets/Sounds/Hammer.mp3"
const BULLET_SCENE_PATH = "res://Scenes/Bullet.tscn"
const FIRE_SOUND_PATH = "res://Assets/Sounds/fire1.mp3"
=======

const DRY_SOUND_PATH = "res://Assets/Sounds/Dry.mp3"
const HAMMER_SOUND_PATH = "res://Assets/Sounds/Hammer.mp3"
const BULLET_SCENE_PATH = "res://Scenes/Bullet.tscn"
>>>>>>> d213867f04b70edf7dd1aa22266d30ac78ddb48f

@onready var child_body: Node2D = get_node_or_null("Gun")

var reload_timer: int = 0
var hammer_cocked: bool = true
var dry_player: AudioStreamPlayer
var hammer_player: AudioStreamPlayer
var bullet_scene: PackedScene
<<<<<<< HEAD
var fire_player: AudioStreamPlayer
=======

>>>>>>> d213867f04b70edf7dd1aa22266d30ac78ddb48f

func _ready() -> void:
	add_to_group("player")
	
<<<<<<< HEAD
	dry_player = _create_sfx_player(DRY_SOUND_PATH, 4)
	fire_player = _create_sfx_player(FIRE_SOUND_PATH, 4)
	
	var actual_hammer_path := HAMMER_SOUND_PATH if ResourceLoader.exists(HAMMER_SOUND_PATH) else HAMMER_SOUND_FALLBACK
	hammer_player = _create_sfx_player(actual_hammer_path, 4)
=======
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
	add_child(hammer_player)
>>>>>>> d213867f04b70edf7dd1aa22266d30ac78ddb48f
	
	if ResourceLoader.exists(BULLET_SCENE_PATH):
		bullet_scene = load(BULLET_SCENE_PATH)
	else:
		push_warning("Missing Bullet scene at: " + BULLET_SCENE_PATH)

<<<<<<< HEAD
func _create_sfx_player(path: String, polyphony: int = 4) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.max_polyphony = polyphony
	if ResourceLoader.exists(path):
		player.stream = load(path)
	else:
		push_warning("Missing sound at: " + path)
	add_child(player)
	return player
=======
>>>>>>> d213867f04b70edf7dd1aa22266d30ac78ddb48f

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if reload_timer <= 0:
<<<<<<< HEAD
			var shoot_dir := child_body.global_transform.x.normalized() if child_body else (get_global_mouse_position() - global_position).normalized()
=======
			var mouse_pos := get_global_mouse_position()
			var shoot_dir := (mouse_pos - global_position).normalized()
>>>>>>> d213867f04b70edf7dd1aa22266d30ac78ddb48f
			if shoot_dir == Vector2.ZERO:
				shoot_dir = Vector2.RIGHT
			
			velocity = -shoot_dir * KNOCKBACK_FORCE
			reload_timer = RELOAD_FRAMES
<<<<<<< HEAD
			hammer_cocked = false
			_play_fire_animation()
			if fire_player and fire_player.stream:
				fire_player.play()
=======
			_play_hammer_animation()
			if hammer_player and hammer_player.stream:
				hammer_player.play()
>>>>>>> d213867f04b70edf7dd1aa22266d30ac78ddb48f
			_spawn_bullet(shoot_dir)
		else:
			if dry_player and dry_player.stream:
				dry_player.play()
<<<<<<< HEAD
=======

>>>>>>> d213867f04b70edf7dd1aa22266d30ac78ddb48f

func _spawn_bullet(dir: Vector2) -> void:
	if not bullet_scene:
		return
	var bullet := bullet_scene.instantiate()
	var muzzle := child_body.get_node_or_null("Muzzle") as Marker2D if child_body else null
	
	var spawn_pos := muzzle.global_position if muzzle else (child_body.global_position if child_body else global_position)
<<<<<<< HEAD
	var aim_dir := child_body.global_transform.x.normalized() if child_body else dir
=======
	var aim_dir := (get_global_mouse_position() - spawn_pos).normalized()
>>>>>>> d213867f04b70edf7dd1aa22266d30ac78ddb48f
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
		if reload_timer <= HAMMER_TRIGGER_FRAME and not hammer_cocked:
			hammer_cocked = true
			_play_hammer_animation()
			if hammer_player and hammer_player.stream:
				hammer_player.play()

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
