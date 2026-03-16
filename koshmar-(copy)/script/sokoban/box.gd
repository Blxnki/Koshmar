# Hereda de CharacterBody2D, lo que permite que este nodo tenga propiedades físicas básicas
# como posición, velocidad y detección de colisiones, aunque aquí usamos lógica personalizada.
extends CharacterBody2D

# Define el nombre de la clase como "box". Esto permite instanciar este script desde otros lugares
# escribiendo `Box.new()` o asignándolo fácilmente en el editor.
class_name box

# Constante que define el tamaño de cada celda o movimiento.
# Al ser 32, el personaje se moverá exactamente un "tile" (casilla) a la vez.
const tilesize = 32

# Referencia al nodo RayCast2D hijo.
# "@onready" asegura que esta variable se asigne solo cuando el nodo y sus hijos estén completamente cargados en la escena.
# El símbolo "$" busca al hijo llamado "RayCast2D" dentro de la jerarquía del nodo actual.
@onready var ray: RayCast2D = $RayCast2D

# Diccionario que mapea nombres de direcciones (texto) a vectores matemáticos (Vector2).
# Esto facilita llamar a las direcciones por nombre legible ("up", "left") en lugar de recordar coordenadas.
var inputs = {
	"up": Vector2.UP,      # Equivale a Vector2(0, -1)
	"down": Vector2.DOWN,  # Equivale a Vector2(0, 1)
	"right": Vector2.RIGHT,# Equivale a Vector2(1, 0)
	"left": Vector2.LEFT   # Equivale a Vector2(-1, 0)
}

# Función principal para intentar mover la caja en una dirección específica.
# Recibe 'dir' como un string (ej: "up", "right").
func can_move(dir):
	# Calcula la distancia exacta a recorrer multiplicando la dirección vectorial por el tamaño del tile.
	# Ejemplo: Si dir es "right", vector_pos será (32, 0).
	var vector_pos = inputs[dir] * tilesize
	
	# Configura el RayCast para que apunte hacia la nueva posición potencial.
	# No movemos el rayo físicamente, solo cambiamos su objetivo relativo al origen.
	ray.target_position = vector_pos
	
	# Fuerza al motor de física a calcular inmediatamente si el rayo choca con algo.
	# Esto es necesario porque los raycasts normalmente se actualizan al final del frame de física.
	ray.force_raycast_update()
	
	# Verifica si el rayo NO está colisionando con ningún obstáculo.
	if not ray.is_colliding():
		# Si hay camino libre, actualiza la posición real del nodo sumando el vector calculado.
		position += vector_pos
		# Retorna verdadero indicando que el movimiento fue exitoso.
		return true
	
	# Si el código llega aquí, significa que hubo una colisión (el movimiento falló).
	# Llama a la función de animación para dar feedback visual de que la caja chocó.
	animation()
	
	# Retorna falso indicando que no se pudo mover.
	return false

# Función que crea una animación de "rebote" o "temblor" usando Tweens.
# Un Tween permite interpolizar valores (cambiarlos suavemente entre dos puntos) a lo largo del tiempo.
func animation():
	# Crea una nueva instancia de Tween asociada a este nodo.
	var tween = create_tween()
	
	# Primera etapa de la animación:
	# Estira la caja verticalmente y la encoge horizontalmente (efecto de aplastamiento inicial).
	# Escala a (0.8, 1.2) en 0.05 segundos.
	tween.tween_property(self, "scale", Vector2(0.8, 1.2), 0.05)
	
	# Segunda etapa:
	# Invierte la deformación: la estira horizontalmente y la encoge verticalmente.
	# Escala a (1.2, 0.8) en 0.05 segundos.
	tween.tween_property(self, "scale", Vector2(1.2, 0.8), 0.05)
	
	# Tercera etapa:
	# Restaura la escala original a (1, 1) para que la caja vuelva a su tamaño normal.
	# Ocurre en 0.05 segundos.
	tween.tween_property(self, "scale", Vector2(1, 1), 0.05)
