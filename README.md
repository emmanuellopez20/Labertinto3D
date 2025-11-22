# 🎮 LABERINTO 3D

<div align="center">

![Godot Version](https://img.shields.io/badge/Godot-4.5-blue.svg)
![License](https://img.shields.io/badge/License-MIT-green.svg)
![Status](https://img.shields.io/badge/Status-Completed-success.svg)

**Un juego de laberinto 3D desarrollado en Godot 4.5**

[Descargar](#-descarga) • [Controles](#-controles) • [Características](#-características) • [Videos](#-videos-y-capturas)

</div>

---

## 📋 Tabla de Contenidos

- [Portada](#-laberinto-3d)
- [Créditos](#-créditos)
- [Descripción](#-descripción)
- [Características](#-características)
- [Controles](#-controles)
- [Videos y Capturas](#-videos-y-capturas)
- [Instalación](#-instalación)
- [Descarga](#-descarga)
- [Assets Utilizados](#-assets-utilizados)
- [Licencia](#-licencia)
- [Código](#-código-opcional)

---

## 👥 Créditos

### Información del Proyecto

- **Proyecto:** Laberinto 3D
- **Motor:** Godot Engine 4.5
- **Lenguaje:** GDScript
- **Plataforma:** Windows, Linux, macOS

### Información Académica

- **Curso:** [Nombre de la Clase]
- **Profesor:** [Nombre del Profesor]
- **Semestre:** Octavo Semestre
- **Asignatura:** Videojuegos 3D
- **Institución:** [Nombre de la Institución]

### Desarrollador

- **Estudiante:** [Nombre del Estudiante]
- **Grupo:** [Número de Grupo]
- **Fecha de Entrega:** [Fecha]

### Agradecimientos

Agradecimientos especiales a:
- **KayKit** por los assets gratuitos de personajes y objetos
- **Godot Engine** por el motor de juego open source
- La comunidad de Godot por su apoyo y recursos

---

## 📖 Descripción

**Laberinto 3D** es un juego de aventura y exploración donde controlas a un **Barbarian** atrapado en un laberinto tridimensional. Tu objetivo es navegar por el laberinto, recolectar todos los objetos dispersos, evitar a los enemigos que patrullan las áreas y alcanzar la meta para completar el nivel.

### Objetivo del Juego

1. **Recolectar Objetos:** Encuentra y recolecta todos los objetos (mínimo 10) distribuidos estratégicamente en el laberinto
2. **Evitar Enemigos:** Los enemigos patrullan el laberinto entre waypoints. Si te tocan, perderás una vida
3. **Alcanzar la Meta:** Una vez recolectados todos los objetos, dirígete a la meta para completar el nivel
4. **Sobrevivir:** Tienes 3 vidas. Si las pierdes todas, el juego termina

### Mecánicas Principales

- **Movimiento Libre:** Navega por el laberinto en todas las direcciones
- **Sistema de Vidas:** Tienes 3 vidas al inicio del juego
- **Sistema de Puntuación:** Gana puntos por cada objeto recolectado
- **Múltiples Rutas:** El laberinto tiene al menos 2 rutas posibles hacia la meta
- **Patrullaje de Enemigos:** Los enemigos siguen rutas predefinidas entre waypoints

---

## ✨ Características

### Características Mínimas Implementadas (70%)

#### 🎮 Sistema de Jugador
- ✅ Movimiento fluido en todas las direcciones (WASD)
- ✅ Rotación de cámara con mouse
- ✅ Rotación de cámara con teclas (Q, E, R, F)
- ✅ Sistema de salto
- ✅ Detección de colisiones con paredes
- ✅ Personaje: Barbarian (KayKit Adventurers)
- ✅ Animaciones del personaje (caminar, idle, saltar)

#### 🏛️ Sistema de Laberinto
- ✅ Laberinto de 20x20 celdas
- ✅ Al menos 2 rutas posibles hacia la meta
- ✅ Paredes con colisiones funcionales
- ✅ Diseño manual del laberinto con múltiples caminos
- ✅ Piso con textura personalizable
- ✅ Paredes y contenedores con modelos 3D

#### 💎 Sistema de Recolección
- ✅ Mínimo 10 objetos recolectables distribuidos
- ✅ Combinación de monedas y objetos de Adventurers
- ✅ Efecto visual al recolectar (escala y desvanecimiento)
- ✅ Animación de rotación y flotación en los objetos
- ✅ Contador en UI mostrando objetos recolectados/total
- ✅ Sistema de puntuación por objeto

#### 👾 Sistema de Enemigos
- ✅ Mínimo 2 enemigos con patrullaje entre waypoints
- ✅ Detección de colisión con el jugador
- ✅ Pérdida de vida al contacto
- ✅ Sistema de recuperación de daño (cooldown)
- ✅ Detección de atascamiento y recuperación automática
- ✅ Waypoints dinámicos basados en espacios abiertos

#### ❤️ Sistema de Vidas
- ✅ Mínimo 3 vidas al inicio
- ✅ Indicador de vidas en UI
- ✅ Pérdida de vida al contacto con enemigo
- ✅ Sistema de Game Over cuando se agotan las vidas
- ✅ Reinicio de vidas al reiniciar el juego

#### 📊 Sistema de Puntuación
- ✅ Contador de objetos recolectados
- ✅ Puntuación por objeto recolectado
- ✅ Display en UI en tiempo real
- ✅ Puntuación final en pantalla de victoria

#### 🖥️ Pantallas de UI
- ✅ Pantalla de Game Over con puntuación
- ✅ Pantalla de Victoria con puntuación
- ✅ UI durante el juego (contadores de objetos, vidas, puntuación)
- ✅ Menú Principal con opciones
- ✅ Pantalla de Configuración/Controles
- ✅ Menú de Pausa funcional

### Características Avanzadas Implementadas (30%)

#### ⏸️ Menú de Pausa
- ✅ Funcional con ESC o P
- ✅ Opción para reanudar o salir
- ✅ Congela el juego completamente
- ✅ UI centrada y funcional

#### 🎵 Sistema de Audio
- ✅ Música de fondo para menú principal
- ✅ Música de fondo durante el juego
- ✅ Efectos de sonido al recolectar objetos
- ✅ Efectos de sonido al recibir daño
- ✅ Efectos de sonido al alcanzar la meta
- ✅ Efectos de sonido al perder (Game Over)
- ✅ Sistema de AudioManager con múltiples reproductores

#### 🎨 Sistema Visual
- ✅ Texturas personalizables para el piso
- ✅ Fondos personalizables para todas las pantallas UI
- ✅ Animaciones de objetos recolectables
- ✅ Efectos visuales al recolectar

---

## 🎮 Controles

### Controles de Movimiento

| Tecla | Acción |
|-------|--------|
| **W** | Mover hacia adelante |
| **A** | Mover hacia la izquierda |
| **S** | Mover hacia atrás |
| **D** | Mover hacia la derecha |
| **Espacio** | Saltar |

### Controles de Cámara

| Control | Acción |
|---------|--------|
| **Mouse** | Rotar la cámara (horizontal y vertical) |
| **Q** | Rotar cámara hacia la izquierda |
| **E** | Rotar cámara hacia la derecha |
| **R** | Rotar cámara hacia arriba |
| **F** | Rotar cámara hacia abajo |

### Controles del Juego

| Tecla | Acción |
|-------|--------|
| **ESC** o **P** | Pausar/Reanudar el juego |
| **Click Izquierdo** | Interactuar con botones en menús |

### Notas sobre los Controles

- El movimiento es relativo a la dirección de la cámara
- La cámara sigue automáticamente al jugador
- El mouse debe estar capturado para rotar la cámara (automático en el juego)
- Los controles de cámara con teclas son opcionales pero útiles

---

## 🎥 Videos y Capturas

### Videos de Gameplay

> **Nota:** Agrega aquí los enlaces o archivos de video del gameplay

#### Video 1: Gameplay Completo
```
[Agregar enlace o archivo de video mostrando el gameplay completo]
```

#### Video 2: Sistema de Recolección
```
[Agregar video mostrando el sistema de recolección de objetos]
```

#### Video 3: Combate y Enemigos
```
[Agregar video mostrando la interacción con enemigos]
```

#### Video 4: Pantallas de UI
```
[Agregar video mostrando las diferentes pantallas del juego]
```

### Capturas de Pantalla

#### Menú Principal
![Menú Principal](screenshots/main_menu.png)
*Pantalla principal del juego con opciones de inicio, configuración y salida*

#### Gameplay
![Gameplay](screenshots/gameplay.png)
*Vista del juego mostrando el laberinto, jugador y objetos recolectables*

#### Pantalla de Victoria
![Victoria](screenshots/victory.png)
*Pantalla que se muestra al completar el nivel exitosamente*

#### Pantalla de Game Over
![Game Over](screenshots/game_over.png)
*Pantalla que se muestra al perder todas las vidas*

#### Pantalla de Configuración
![Configuración](screenshots/settings.png)
*Pantalla de configuración mostrando los controles del juego*

#### Menú de Pausa
![Pausa](screenshots/pause.png)
*Menú de pausa con opciones para reanudar o salir*

> **Nota:** Agrega las capturas de pantalla en una carpeta `screenshots/` en la raíz del proyecto y actualiza las rutas de las imágenes.

---

## 📦 Instalación

### Requisitos del Sistema

- **Sistema Operativo:** Windows 10/11, Linux (Ubuntu 20.04+), macOS 10.14+
- **Godot Engine:** Versión 4.5 o superior
- **RAM:** Mínimo 4 GB
- **Espacio en Disco:** ~500 MB
- **Tarjeta Gráfica:** Compatible con OpenGL 3.3 o superior

### Instalación desde el Código Fuente

1. **Clonar o descargar el repositorio:**
   ```bash
   git clone [URL_DEL_REPOSITORIO]
   cd laberinto-3d
   ```

2. **Abrir en Godot:**
   - Abre Godot Engine 4.5
   - Click en "Import"
   - Selecciona la carpeta `laberinto-3d`
   - Click en "Import & Edit"

3. **Esperar la importación:**
   - Godot importará automáticamente todos los assets
   - Esto puede tomar varios minutos la primera vez

4. **Configurar la escena principal:**
   - Ve a Project Settings → Application → Run
   - Establece "Main Scene" a `scenes/ui/main_menu.tscn`

5. **Ejecutar el juego:**
   - Presiona F5 o click en "Play Project"
   - El juego debería iniciar desde el menú principal

### Instalación desde la Versión Exportada

1. **Descargar el ejecutable:**
   - Descarga el archivo comprimido de la sección [Descarga](#-descarga)
   - Extrae el contenido en una carpeta

2. **Ejecutar:**
   - Windows: Doble click en `Laberinto3D.exe`
   - Linux: Ejecuta `Laberinto3D.x86_64` desde la terminal
   - macOS: Abre `Laberinto3D.app`

---

## 💾 Descarga

### Versión del Proyecto

**Versión:** 1.0.0  
**Fecha de Lanzamiento:** [Fecha]  
**Godot Version:** 4.5

### Enlaces de Descarga

#### Código Fuente
```
[Agregar enlace de descarga del código fuente]
```

#### Versión Exportada - Windows
```
[Agregar enlace de descarga para Windows]
```

#### Versión Exportada - Linux
```
[Agregar enlace de descarga para Linux]
```

#### Versión Exportada - macOS
```
[Agregar enlace de descarga para macOS]
```

### Archivos Incluidos

- ✅ Código fuente completo (GDScript)
- ✅ Assets del proyecto
- ✅ Escenas de Godot (.tscn)
- ✅ Documentación
- ✅ README.md
- ✅ Licencia

---

## 🎨 Assets Utilizados

### KayKit Adventurers 2.0 FREE

**Licencia:** [Verificar licencia del asset]  
**Autor:** KayKit  
**Enlace:** [URL del asset]

#### Personajes
- `barbarian.glb` - Personaje principal (Jugador)
- `mage.glb` - Enemigo

#### Objetos Recolectables
- `Coin_A.bin`, `Coin_B.bin`, `Coin_C.bin` - Monedas
- `mug_full.bin` - Taza
- `spellbook_closed.bin` - Libro de hechizos
- `wand.bin` - Varita
- `dagger.bin` - Daga
- `sword_1handed.bin` - Espada
- `staff.bin` - Bastón

### KayKit Prototype Bits 1.1 FREE

**Licencia:** [Verificar licencia del asset]  
**Autor:** KayKit  
**Enlace:** [URL del asset]

#### Ambiente
- `container.fbx` - Contenedores para paredes del laberinto
- `Floor.gltf` / `Floor_Dirt.gltf` - Suelos del laberinto
- `Wall.bin` - Paredes del laberinto
- Texturas: `prototypebits_texture.png`, `tex_container_2.jpg`, `tex_warehouse_1.jpg`

### Otros Assets

#### Audio
- Música de fondo: [Especificar fuente]
- Efectos de sonido: [Especificar fuente]

#### Texturas
- Textura del piso: `floor_texture.png` (personalizada)
- Fondos de UI: [Especificar fuente]

### Notas sobre Licencias

- Todos los assets utilizados son de uso gratuito o tienen licencias compatibles
- Se respetan los términos de uso de cada asset
- Los créditos se mantienen según lo requerido por cada licencia

---

## 📄 Licencia

Este proyecto está bajo la Licencia MIT. Ver el archivo [LICENSE](LICENSE) para más detalles.

### Resumen de la Licencia MIT

```
MIT License

Copyright (c) 2024 [Nombre del Estudiante]

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

### Notas sobre Licencias de Assets

Los assets de terceros (KayKit, etc.) mantienen sus propias licencias. Consulta los archivos de licencia de cada asset para más información.

---

## 💻 Código (Opcional)

### Estructura del Código

```
laberinto-3d/
├── scripts/
│   ├── audio/
│   │   └── audio_manager.gd          # Gestor de audio
│   ├── collectibles/
│   │   └── collectible_item.gd       # Lógica de objetos recolectables
│   ├── enemies/
│   │   └── enemy_patrol.gd           # Sistema de patrullaje de enemigos
│   ├── game/
│   │   ├── game_manager.gd           # Gestor principal del juego
│   │   ├── lives_manager.gd           # Gestor de vidas
│   │   └── score_manager.gd          # Gestor de puntuación
│   ├── maze/
│   │   ├── maze_generator.gd         # Generador de laberinto
│   │   ├── maze_setup.gd             # Configuración del laberinto
│   │   └── goal_reward.gd            # Lógica de la meta
│   ├── player/
│   │   ├── player_controller.gd      # Controlador del jugador
│   │   └── view.gd                   # Controlador de cámara
│   └── ui/
│       ├── main_menu.gd              # Menú principal
│       ├── settings_screen.gd         # Pantalla de configuración
│       ├── game_ui.gd                # UI durante el juego
│       ├── victory_screen.gd          # Pantalla de victoria
│       ├── game_over_screen.gd        # Pantalla de game over
│       └── pause_menu.gd             # Menú de pausa
```

### Lenguaje y Convenciones

- **Lenguaje:** GDScript (Godot Script)
- **Versión:** Compatible con Godot 4.5
- **Convenciones:** 
  - Nombres en inglés
  - snake_case para variables y funciones
  - PascalCase para clases
  - Comentarios en inglés

### Ejemplo de Código

#### Ejemplo: Sistema de Recolección

```gdscript
extends Area3D

signal collected()

@export var points_value: int = 10
var is_collected: bool = false

func _ready():
    body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node3D) -> void:
    if body.is_in_group("player") and not is_collected:
        collect()

func collect() -> void:
    is_collected = true
    collected.emit()
    # Efecto visual y sonido
    play_collect_effect()
    queue_free()
```

### Documentación del Código

Para más información sobre el código, consulta:
- Comentarios en los scripts
- Archivos de documentación en la carpeta raíz
- Guías de implementación en los archivos `.md`

---

## 📝 Notas Adicionales

### Problemas Conocidos

1. **Ninguno reportado actualmente** - El juego está completamente funcional

### Mejoras Futuras

- [ ] Sistema de power-ups (velocidad, invencibilidad)
- [ ] Múltiples tipos de enemigos con comportamientos distintos
- [ ] Minimapa o sistema de brújula
- [ ] Efectos de partículas mejorados
- [ ] Múltiples niveles de dificultad
- [ ] Sistema de guardado de progreso

### Contribuciones

Este es un proyecto académico. Las contribuciones no son esperadas, pero los comentarios y sugerencias son bienvenidos.

---

## 📞 Contacto

Para preguntas o comentarios sobre este proyecto:

- **Estudiante:** [Nombre del Estudiante]
- **Email:** [Email]
- **GitHub:** [URL del perfil de GitHub]

---

<div align="center">

**Desarrollado con ❤️ usando Godot Engine 4.5**

[⬆ Volver arriba](#-laberinto-3d)

</div>

