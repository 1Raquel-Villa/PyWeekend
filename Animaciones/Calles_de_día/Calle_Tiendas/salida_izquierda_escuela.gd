extends Area2D

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Ninuo":
		get_tree().call_deferred("change_scene_to_file", "res://escuela.tscn")
