# Space Race 8086

Juego arcade para dos jugadores escrito en ensamblador x86 (16 bits) para MS-DOS, inspirado en el clásico Space Race y adaptado a partir de la estructura base de Pong. Cada jugador controla una nave lateral para impulsar el cometa hacia la línea de meta superior evitando los asteroides. Gana el primero en llegar a 5 puntos.

## Enlaces
- **Repositorio en GitHub:** [https://github.com/carlos-lema-reinoso/space-race-8086](https://github.com/carlos-lema-reinoso/space-race-8086)
- **Video demostrativo (español):** [https://youtu.be/IrUBMxO2zjg](https://youtu.be/IrUBMxO2zjg)
- **Video demostrativo (inglés):** [https://youtu.be/3BzmTCBN1_U](https://youtu.be/3BzmTCBN1_U)

## Modificaciones implementadas
- Pista vertical con línea de meta a cuadros en la parte superior y dos naves laterales con geometría por franjas horizontales.
- Aceleración progresiva del cometa con cada golpe de las naves y estela visual en cian.
- Cuatro obstáculos móviles que reinician el cometa al chocar (y regresan a la base a las naves si los tocan), aumentando su velocidad con cada punto.
- Gráficos en modo CGA `04h` (320x200, 4 colores) con borrado selectivo para evitar parpadeo y efectos de sonido mediante PC Speaker.

## Controles
- **Jugador 1 (nave izquierda):** `W` (subir) / `S` (bajar)
- **Jugador 2 (nave derecha):** `O` (subir) / `L` (bajar)
- **Menú principal:** `SPACE` o `ENTER` para iniciar, `E` para salir a DOS
- **En partida:** `ESC` para volver al menú principal
- **Fin de partida:** `R` para volver a jugar, `E` para ir al menú

## Requisitos y configuración
- DOSBox (`0.74-3` o DOSBox-X) con configuración recomendada `cycles=3000`
- MASM `5.00` y LINK `3.60`

## Compilación y ejecución
1. Abre DOSBox, monta la carpeta donde está `space.asm` (junto con `MASM.EXE` y `LINK.EXE`) y ejecuta:

```bat
mount c C:\ruta\de\tu\carpeta
c:
masm /a space.asm;
link space;
space.exe
```

## Capturas del juego
*(Nota: Las imágenes `menu.png`, `game.png` y `gameover.png` son capturas ilustrativas para este README; todos los gráficos del juego se dibujan directamente por código mediante interrupciones CGA `INT 10h` sin archivos externos.)*

### Menú Principal
![Menú Principal de Space Race 8086](https://github.com/carlos-lema-reinoso/space-race-8086/blob/main/menu.png?raw=true)

### En Partida
![Partida de Space Race 8086](https://github.com/carlos-lema-reinoso/space-race-8086/blob/main/game.png?raw=true)

### Fin de Partida (Game Over)
![Pantalla de Game Over de Space Race 8086](https://github.com/carlos-lema-reinoso/space-race-8086/blob/main/gameover.png?raw=true)
