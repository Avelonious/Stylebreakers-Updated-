extends Control
@onready var player: CharacterBody2D = $"../../Player"
@onready var player_2: CharacterBody2D = $"../../Player2"



@onready var player_health: ProgressBar = $PlayerHealth
@onready var enemy_health: ProgressBar = $Player2Health
@onready var p_1_meter: ProgressBar = $p1_meter
@onready var p_2_meter: ProgressBar = $p2_meter


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Health Signals
	player.health_changed.connect(_on_player_health_changed)
	player_health.max_value = player.max_health
	player_2.health_changed.connect(_on_enemy_health_changed)
	enemy_health.max_value = player_2.max_health
	
	p_1_meter.max_value = player.METER_MAX
	p_2_meter.max_value = player_2.METER_MAX
	# Meter Signals
	player.connect("meter_changed", _on_p1_meter_changed)
	player_2.connect("meter_changed", _on_p2_meter_changed)

func _on_p1_meter_changed(current_meter: float, max_meter: float):
	p_1_meter.value = (current_meter / max_meter) * 100
func _on_p2_meter_changed(current_meter: float, max_meter: float):
	p_2_meter.value = (current_meter / max_meter) * 100


func _on_player_health_changed(current: int, _max: int) -> void:
	player_health.value = current
func _on_enemy_health_changed(current: int, _max: int) -> void:
	enemy_health.value = current
func end_of_match(winner_name):
	$Message.text = winner_name + "Wins!"
	$Message.visiblity = true
