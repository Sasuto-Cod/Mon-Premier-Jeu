extends Node
signal joueur_doit_mourir
signal bonheur_maj(new_value)
var bonheur_player=100:
	set(valeur):
		bonheur_player = valeur
		bonheur_maj.emit(bonheur_player)
		if bonheur_player <= 0:
			# On émet le signal (on "crie")
			joueur_doit_mourir.emit()
	
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
