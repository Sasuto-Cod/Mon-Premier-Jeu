extends CanvasLayer
@onready var barre_verte = $Fond/Barre/Zone_verte
@onready var barre_noir = $Fond/Barre
@onready var curseur= $Fond/Barre/Curseur
@onready var speed = GLOBAL.bonheur_player/10
@onready var direction=1
@onready var playing = false
func _ready():
	hide()
	barre_verte.position.x=0
func lancement_jeux():
	show()
	playing=true
func _process(delta):
	if not playing :
		return
	barre_verte.position.x += speed * direction
	if (barre_verte.position.x + barre_verte.size.x) >= barre_noir.size.x:
		direction=-1
	elif barre_verte.position.x < barre_noir.position.x:
		direction=1
func _input(event):
	if playing and event.is_action_pressed("ui_accept"): # Touche Espace / Entrée
		verifier_victoire()
func verifier_victoire():
	if barre_verte.position.x <= curseur.position.x and curseur.position.x <= (barre_verte.position.x + barre_verte.size.x):
		print("Gagner")
		GLOBAL.bonheur_player +=10
	else:
		print("perdu")
	await get_tree().create_timer(0.5).timeout
	hide()
