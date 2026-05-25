extends Node3D

var jhonisAlive = 4
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var enemies = get_tree().get_nodes_in_group('enemy')
	for inimigo in enemies:
		inimigo.morreu.connect(_on_morreu)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if jhonisAlive == 0:
		$Vitoria.show()
		$Player/PlayerUI/Aim.hide()
		$Player.alive = false

func _on_morreu():
	jhonisAlive -= 1
