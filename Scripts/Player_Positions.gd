extends Node

@onready var player = $"../Player"
@onready var gun = $"../Player/Gun"

@onready var position_player =[player.position, ]
@onready var position_gun =[gun.rotation, ]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	position_gun.append(gun.rotation)
	position_player.append(player.position)
