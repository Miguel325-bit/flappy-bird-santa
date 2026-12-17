extends Node2D

const ICICLES_SCENE = preload("res://scenes/icicles.tscn")

const SPACING = 450.0
const SPAWN_AHEAD = 1500.0

const GAP_Y_MIN = 200.0
const GAP_Y_MAX = 568.0

var next_icicle_x = 900.0
var icicle_list = []

var score = 0
var game_over = false
var can_restart = false

@onready var player = $Player
@onready var borders = $Borders
@onready var score_label = $UI/ScoreLabel
@onready var message_label = $UI/MessageLabel

func _ready() -> void:
	player.died.connect(_on_player_died)

func _process(_delta: float) -> void:
	borders.position.x = player.position.x

	# Ocultar el mensaje cuando el jugador empieza a volar
	if player.started and not game_over:
		message_label.hide()

	while next_icicle_x < player.position.x + SPAWN_AHEAD:
		spawn_icicles(next_icicle_x)
		next_icicle_x += SPACING

	if icicle_list.size() > 0 and icicle_list[0].position.x < player.position.x - 1000.0:
		icicle_list.pop_front().queue_free()

	# Reiniciar con espacio una vez que perdiste
	if can_restart and Input.is_action_just_pressed("flap"):
		get_tree().reload_current_scene()

func spawn_icicles(x: float) -> void:
	var icicles = ICICLES_SCENE.instantiate()
	icicles.position = Vector2(x, randf_range(GAP_Y_MIN, GAP_Y_MAX))
	icicles.scored.connect(_on_scored)
	add_child(icicles)
	move_child(icicles, $GroundScroll.get_index())
	icicle_list.append(icicles)

func _on_scored() -> void:
	score += 1
	score_label.text = str(score)
	$PointSound.play()	

func _on_player_died() -> void:
	game_over = true
	message_label.text = "¡Perdiste!\nPresiona espacio para intentarlo de nuevo"
	message_label.show()
	# Esperar medio segundo para no reiniciar por accidente
	await get_tree().create_timer(0.5).timeout
	can_restart = true
