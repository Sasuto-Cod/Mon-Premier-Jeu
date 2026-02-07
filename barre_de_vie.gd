extends CanvasLayer
@onready var Progress_bar=$ProgressBar
func _ready():
	Progress_bar.value = GLOBAL.bonheur_player
	GLOBAL.bonheur_maj.connect(_actualiser_barre)
func _actualiser_barre(nouveau_bonheur):
	Progress_bar.value= nouveau_bonheur
