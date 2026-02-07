extends CharacterBody2D


const SPEED = 300.0
@onready var state_machine = $AnimationTree.get("parameters/playback")


func _physics_process(delta):
	var direction := Input.get_vector("gauche", "droite","haut","bas")
	if direction != Vector2.ZERO:
		$AnimationTree.set("parameters/idle/blend_position", direction)
		$AnimationTree.set("parameters/run/blend_position", direction)
		state_machine.travel("run")
		velocity = direction * SPEED
		
	else:
		state_machine.travel("idle")
		velocity = Vector2.ZERO
	move_and_slide()
func _ready():
	# Le joueur s'abonne au signal du Global dès qu'il apparaît
	GLOBAL.joueur_doit_mourir.connect(_sur_mort)
func _sur_mort():
	print("Je suis le joueur et je viens de recevoir l'ordre de mourir !")
	queue_free() # Le joueur se supprime lui-même
