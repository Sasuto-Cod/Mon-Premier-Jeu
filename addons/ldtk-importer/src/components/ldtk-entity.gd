@icon("ldtk-entity.svg")
@tool
class_name LDTKEntity
extends Node2D

# --- VARIABLES LDtk (Originales) ---
@export var iid: String
@export var identifier := "EntityPlaceholder"
@export var fields := {}
@export var pivot := Vector2.ZERO
@export var size := Vector2.ZERO
@export var smart_color := Color.hex(0xffcc0088)
@export var definition := {}

# --- TES VARIABLES D'INTERFACE ---
@onready var label = $Label
@onready var panel = $PanelContainer
@onready var vbox = $PanelContainer/VBoxContainer
@onready var zone_clic = $Area2D
@onready var sprite: Sprite2D = $Sprite
@onready var mini_jeux= get_tree().current_scene.find_child("barre_mini_jeux", true, false)

var Type_fruit = []

# --- VARIABLES DE DESSIN (Originales) ---
var _refs := []
var _points := []
var _drawPaths := false

func _ready() -> void:
	# 1. CACHER L'INTERFACE AU DÉPART
	# On vérifie si les nœuds existent pour éviter les erreurs au premier lancement
	if label: label.hide()
	if panel: panel.hide()
	
	# 2. CONNEXIONS DES SIGNAUX (Seulement en jeu)
	if not Engine.is_editor_hint() and zone_clic:
		zone_clic.mouse_entered.connect(_on_mouse_enter)
		zone_clic.mouse_exited.connect(_on_mouse_exit)
		zone_clic.input_event.connect(_on_input_event)

	# --- LOGIQUE D'IMPORTATION ORIGINALE ---
	_points.append(Vector2.ZERO)
	for key in fields:
		if fields[key] is NodePath:
			_refs.append(fields[key])
		elif fields[key] is Vector2i:
			_points.append(fields[key])
		elif fields[key] is Array:
			for value in fields[key]:
				if value is NodePath:
					_refs.append(value)
				elif value is Vector2i:
					_points.append(value)
				else:
					break
	_drawPaths = _refs.size() > 0 or _points.size() > 0
	_points = _parse_points(_points)
	queue_redraw()

# --- NOUVELLES FONCTIONS D'INTERACTION ---

func _on_mouse_enter():
	if label: label.show()

func _on_mouse_exit():
	if label: label.hide()

func _on_input_event(_viewport, event, _shape_idx):
	if event is InputEventMouseButton:
		# On vérifie le clic gauche pressé
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			_afficher_menu_fruits()

func _afficher_menu_fruits():
	# On récupère les données fraîches depuis 'fields' (injecté par LDtk)
	Type_fruit = fields.get("Type_fruit", [])
	
	if vbox:
		# On nettoie les anciens boutons
		for child in vbox.get_children():
			child.queue_free()
		
		# On crée un bouton par fruit
		for fruit_nom in Type_fruit:
			var btn = Button.new()
			btn.text = "Prendre : " + str(fruit_nom)
			btn.pressed.connect(func(): _on_fruit_choisi(fruit_nom))
			vbox.add_child(btn)
	
	if panel: panel.show()

func _on_fruit_choisi(nom):
	print("Tu as choisi : ", nom)
	GLOBAL.bonheur_player -= 10
	fields["fruit_manger"]=true
	print(GLOBAL.bonheur_player)
	if panel: panel.hide()
	mini_jeux.lancement_jeux()

# --- FONCTIONS DE DESSIN ET CALCUL (Originales) ---

func _draw() -> void:
	if definition.is_empty():
		return

	match definition.renderMode:
		"Ellipse":
			if definition.hollow:
				draw_arc((size * 0.5) + size * -pivot, size.x * 0.5, 0, TAU, 24, smart_color, 1.0)
			else:
				draw_circle((size * 0.5) + size * -pivot, size.x * 0.5, smart_color)
		"Rectangle":
			if definition.hollow:
				draw_rect(Rect2(size * -pivot, size), smart_color, false, 1.0)
			else:
				draw_rect(Rect2(size * -pivot, size), smart_color, true)
		"Cross":
			draw_line(Vector2.ZERO, size, smart_color, 3.0)
			draw_line(Vector2(0, size.y), Vector2(size.x, 0), smart_color, 3.0)
		"Tile":
			if definition.tile == null:
				pass
			if definition.tile is Texture2D:
				if sprite: sprite.texture = definition.tile

	if _drawPaths:
		for path in _refs:
			if path is not NodePath:
				continue
			elif path.is_empty():
				continue
			var node = get_node(path)
			if node != null:
				draw_dashed_line(Vector2.ZERO, node.global_position - global_position, smart_color)

		var previousPoint = _points[0]
		for point in _points:
			if point == previousPoint:
				continue
			draw_dashed_line(Vector2(previousPoint), Vector2(point), smart_color, 1.0, 4.0)
			draw_arc(point, 4.0, 0, TAU, 5, smart_color, 1.0)
			previousPoint = point

func _parse_points(points: Array) -> Array:
	if points.size() == 0:
		return points
	if get_parent() is SubViewport:
		return points
	
	# On s'assure que le parent a bien les propriétés requises
	var parent_node = get_parent()
	var origin = parent_node.global_position - global_position
	
	# On récupère la taille de la grille (par défaut 16 si non trouvé)
	var gridSize = 16 
	if "definition" in parent_node and parent_node.definition.has("gridSize"):
		gridSize = parent_node.definition.gridSize
		
	var cellOffset = Vector2(gridSize, gridSize) * Vector2(0.5, 0.5)
	
	for index in range(1, points.size()):
		# CORRECTION : On définit 'cell' avant de l'utiliser
		var cell = points[index] 
		var pixelCoord = Vector2(cell) * gridSize
		points[index] = origin + pixelCoord + cellOffset
		
	return points
