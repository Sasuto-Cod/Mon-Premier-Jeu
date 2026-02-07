extends CanvasLayer
func _ready():
	
	# On cache tout au démarrage
	hide()
	
	# On écoute le signal global de mort
	GLOBAL.joueur_doit_mourir.connect(_on_game_over)
func _on_game_over():
	show()
	
	get_tree().paused=true
	


func _on_rejouer_pressed():
	get_tree().paused = false
	# On réinitialise la vie dans le Global
	GLOBAL.bonheur_player = 100
	# On recharge la scène actuelle
	get_tree().reload_current_scene()



func _on_quitter_pressed() -> void:
	get_tree().quit() # Replace with function body.
