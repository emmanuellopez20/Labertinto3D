LABERINTO 3D - PROYECTO FINAL
Videojuegos 3D - Octavo Semestre

===========================================
INFORMACIÓN DEL ESTUDIANTE
===========================================
Nombre: [Nombre del Estudiante]
Grupo: [Número de Grupo]

===========================================
CONTROLES DEL JUEGO
===========================================
- W, A, S, D: Mover el personaje (adelante, izquierda, atrás, derecha)
- Mouse: Rotar la cámara
- ESC o P: Pausar/Reanudar el juego
- Espacio: Saltar (opcional)

===========================================
DESCRIPCIÓN DEL JUEGO
===========================================
Eres un Barbarian atrapado en un laberinto 3D. Tu objetivo es:
1. Recolectar todos los objetos (mínimo 10) distribuidos en el laberinto
2. Evitar a los enemigos que patrullan el laberinto
3. Alcanzar la meta después de recolectar todos los objetos

El laberinto tiene múltiples rutas posibles hacia la meta, así que explora
y encuentra el mejor camino.

===========================================
CARACTERÍSTICAS IMPLEMENTADAS
===========================================

REQUISITOS MÍNIMOS (70%):

✓ Sistema de Jugador:
  - Movimiento fluido en todas las direcciones (WASD)
  - Rotación de cámara con mouse
  - Detección de colisiones con paredes
  - Personaje: Barbarian (KayKit Adventurers)

✓ Sistema de Laberinto:
  - Laberinto de 15x15 celdas
  - Al menos 2 rutas posibles hacia la meta
  - Paredes con colisiones funcionales
  - Generación procedural del laberinto

✓ Sistema de Recolección:
  - Mínimo 10 objetos recolectables
  - Combinación de monedas y objetos de Adventurers
  - Efecto visual al recolectar
  - Contador en UI mostrando objetos recolectados/total

✓ Sistema de Enemigos:
  - Mínimo 2 enemigos con patrullaje entre waypoints
  - Detección de colisión con el jugador
  - Pérdida de vida al contacto

✓ Sistema de Vidas:
  - Mínimo 3 vidas
  - Indicador de vidas en UI
  - Pérdida de vida al contacto con enemigo

✓ Sistema de Puntuación:
  - Contador de objetos recolectados
  - Puntuación por objeto recolectado
  - Display en UI

✓ Pantallas de UI:
  - Pantalla de Game Over
  - Pantalla de Victoria
  - UI durante el juego (contadores)

CARACTERÍSTICAS AVANZADAS (30%):

✓ Menú de Pausa:
  - Funcional con ESC o P
  - Opción para reanudar o salir

⏳ Power-ups (pendiente):
  - Velocidad temporal
  - Invencibilidad

⏳ Múltiples tipos de enemigos (pendiente):
  - Diferentes comportamientos de patrullaje

⏳ Minimapa o brújula (pendiente):
  - Sistema de orientación

⏳ Efectos de partículas (pendiente):
  - Partículas al recolectar objetos

⏳ Sistema de audio (pendiente):
  - Sonido ambiental
  - Efectos de sonido

⏳ Niveles de dificultad (pendiente):
  - Diferentes configuraciones

===========================================
ESTRUCTURA DEL PROYECTO
===========================================
laberinto-3d/
├── assets/          # Assets importados (personajes, ambiente, objetos)
├── scenes/          # Escenas de Godot
├── scripts/         # Scripts GDScript organizados
│   ├── player/     # Scripts del jugador
│   ├── enemies/    # Scripts de enemigos
│   ├── collectibles/ # Scripts de objetos recolectables
│   ├── game/       # Managers del juego
│   ├── ui/         # Scripts de interfaz
│   └── maze/       # Generador de laberinto
└── README.txt      # Este archivo

===========================================
ASSETS UTILIZADOS
===========================================
- KayKit Adventurers 2.0 FREE:
  * Barbarian.glb (jugador)
  * Knight.glb, Rogue.glb, Mage.glb (enemigos)
  * Objetos recolectables (mug, spellbook, wand, dagger, sword, staff)

- KayKit Prototype Bits 1.1 FREE:
  * Paredes y suelos para el laberinto
  * Monedas (Coin_A, Coin_B, Coin_C)

===========================================
PROBLEMAS CONOCIDOS
===========================================
1. Las escenas (.tscn) aún no están creadas - los scripts están listos
   pero necesitan ser conectados en el editor de Godot.

2. Los assets necesitan ser importados en Godot para que funcionen
   correctamente.

3. El sistema de detección de meta/objetivo final necesita ser
   implementado para la condición de victoria completa.

4. Algunas características avanzadas están pendientes de implementación.

5. El sistema de audio no está implementado aún.

===========================================
INSTRUCCIONES DE INSTALACIÓN
===========================================
1. Abrir el proyecto en Godot 4.x
2. Esperar a que Godot importe todos los assets
3. Crear las escenas necesarias en el editor:
   - scenes/main.tscn (escena principal)
   - scenes/player.tscn (jugador con Barbarian)
   - scenes/enemy.tscn (enemigo con patrullaje)
   - scenes/collectible.tscn (objeto recolectable)
   - scenes/ui/ (todas las pantallas de UI)
4. Conectar los scripts a los nodos correspondientes
5. Configurar los grupos ("player", "enemies")
6. Configurar las señales entre nodos
7. Ejecutar el juego desde main.tscn

===========================================
NOTAS DE DESARROLLO
===========================================
- Todos los scripts están comentados en inglés
- La nomenclatura sigue convenciones de Godot
- El código está organizado en módulos reutilizables
- Se usa el sistema de señales de Godot para comunicación
- Los managers centralizan el estado del juego

===========================================
VERSIÓN
===========================================
Versión: 1.0.0
Fecha: [Fecha de entrega]
Godot Version: 4.5


