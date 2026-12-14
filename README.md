# Space Race 8086

Juego arcade para dos jugadores escrito en ensamblador x86 (16 bits) para MS-DOS, inspirado en el clásico Space Race. Cada jugador controla una nave lateral para impulsar el cometa hacia la línea de meta superior evitando los asteroides. Gana el primero en llegar a 5 puntos.

## Controles

- **Jugador 1 (nave izquierda):** `W` (subir) / `S` (bajar)
- **Jugador 2 (nave derecha):** `O` (subir) / `L` (bajar)
- **Menú principal:** `SPACE` o `ENTER` para iniciar, `E` para salir a DOS
- **En partida:** `ESC` para volver al menú principal
- **Fin de partida:** `R` para volver a jugar, `E` para ir al menú

## Requisitos

- DOSBox (0.74-3 o DOSBox-X)
- MASM 5.00 y LINK 3.60

## Compilación y ejecución

1. Abre DOSBox y monta la carpeta donde está `space.asm` y ejecuta:
   mount c C:\ruta\de\tu\carpeta
   c:
   masm /a space.asm;
   link space;
   space.exe

link video español: https://youtu.be/IrUBMxO2zjg
link video inglés: https://youtu.be/3BzmTCBN1_U
