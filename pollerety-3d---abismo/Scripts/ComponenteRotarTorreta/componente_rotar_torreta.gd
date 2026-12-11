extends Node

# Pide la torreta para saber si hay alguien subido (esta_ocupada)
@export var torreta: Torreta

# Pide el nodo EjeHorizontal encargado de girar a izquierda y derecha (eje Y)
@export var eje_horizontal: Node3D

# Pide el nodo EjeVertical encargado de inclinar arriba y abajo (eje X)
@export var eje_vertical: Node3D

# Qué tan rápido gira la minigun al mover el mouse
@export var sensibilidad: float = 0.0025

# Ángulo máximo en grados hacia abajo (negativo = apuntar al piso)
@export var limite_abajo: float = -40.0

# Ángulo máximo en grados hacia arriba (positivo = apuntar al cielo)
@export var limite_arriba: float = 40.0

# Guardan el ángulo exacto con el que empezó la torreta al iniciar el nivel
var _rot_inicial_y: float = 0.0
var _rot_inicial_x: float = 0.0


# Se ejecuta una sola vez al empezar el juego para recordar la posición original
func _ready() -> void:
	if eje_horizontal:
		_rot_inicial_y = eje_horizontal.rotation.y
	if eje_vertical:
		_rot_inicial_x = eje_vertical.rotation.x


# Se ejecuta en cada frame: apenas te bajás, devuelve la minigun de golpe a su posición inicial
# El guion bajo en "_delta" evita la advertencia amarilla de Godot porque acá no necesitamos delta
func _process(_delta: float) -> void:
	# Si falta asignar la torreta O si hay alguien subido usándola, no la resetea
	if not torreta or torreta.esta_ocupada:
		return

	# Pone instantáneamente el eje horizontal en su ángulo original (sin animación)
	if eje_horizontal:
		eje_horizontal.rotation.y = _rot_inicial_y

	# Pone instantáneamente el eje vertical en su ángulo original (sin animación)
	if eje_vertical:
		eje_vertical.rotation.x = _rot_inicial_x


# Se ejecuta cada vez que movés el mouse mientras estás subido
func _unhandled_input(event: InputEvent) -> void:
	# Si falta asignar la torreta o nadie está subido, no rota
	if not torreta or not torreta.esta_ocupada:
		return

	if event is InputEventMouseMotion:
		# Gira a izquierda/derecha sobre el eje Y
		if eje_horizontal:
			eje_horizontal.rotate_y(-event.relative.x * sensibilidad)

		# Inclina arriba/abajo sobre el eje X respetando los límites
		if eje_vertical:
			eje_vertical.rotate_x(-event.relative.y * sensibilidad)
			eje_vertical.rotation.x = clamp(
				eje_vertical.rotation.x,
				deg_to_rad(limite_abajo),
				deg_to_rad(limite_arriba)
			)
