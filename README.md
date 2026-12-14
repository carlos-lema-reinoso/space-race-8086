# Space Race 8086

Juego arcade para dos jugadores escrito en ensamblador x86 (16 bits) para MS-DOS, inspirado en el clásico Space Race y adaptado a partir de la estructura base de Pong. Cada jugador controla una nave lateral para impulsar el cometa hacia la línea de meta superior evitando los asteroides. Gana el primero en llegar a 5 puntos.

## Enlaces
- **Repositorio en GitHub:** https://github.com/carlos-lema-reinoso/space-race-8086
- **Video demostrativo (español):** https://youtu.be/IrUBMxO2zjg
- **Video demostrativo (inglés):** https://youtu.be/3BzmTCBN1_U

## Modificaciones implementadas
- Pista vertical con línea de meta a cuadros en la parte superior y dos naves laterales con sprites pixel-art.
- Aceleración progresiva del cometa con cada golpe de las naves.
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
mount c c:\ruta\de\tu\carpeta
c:
masm /a space.asm;
link space;
space.exe´´´
<img width="640" height="430" alt="image" src="https://github.com/user-attachments/assets/2d81deea-30bf-45a8-a1cf-e8869cf720a5" />
<img width="635" height="431" alt="image" src="https://github.com/user-attachments/assets/6a524cb4-a36f-46d2-9d6d-49f371188df1" />
<img width="631" height="420" alt="image" src="https://github.com/user-attachments/assets/1224b086-a959-488e-840d-73a8cb692b9d" />

