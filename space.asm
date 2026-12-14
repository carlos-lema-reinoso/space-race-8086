;Paleta de colores CGA
NEGRO EQU 00h
CIAN EQU 01h
MAGENTA EQU 02h
BLANCO EQU 03h

;Limites de la pista vertical
BORDE_IZQ EQU 08h             ;Si el cometa pasa a la izquierda de X = 8, sale de pista
BORDE_DER EQU 137h            ;Si el cometa pasa a la derecha de X = 311, sale de pista
META_Y EQU 0Ah                ;Fila superior de la meta
FONDO_Y EQU 0C3h              ;Limite inferior donde las naves pueden bajar

;Dimensiones y velocidades del cometa, las naves y los obstaculos
COMETA_INI_X EQU 9Eh          ;Centro horizontal de la pista
COMETA_INI_Y EQU 0ACh         ;Zona baja de saque, debajo de los obstaculos
COMETA_TAM EQU 04h            ;Dimension cuadrada del cometa
COMETA_VEL_MAX EQU 06h        ;Velocidad horizontal maxima

NAVE_BASE_Y EQU 0A6h          ;Altura inicial donde inician ambas naves 
NAVE1_X EQU 4Ch               ;Columna fija de la nave izquierda (X = 76)
NAVE2_X EQU 0E9h              ;Columna fija de la nave derecha (X = 233)
NAVE_ANCHO EQU 0Bh            ;11 px
NAVE_ALTO EQU 0Fh             ;15 px
NAVE_PASO EQU 09h             ;Pixeles que sube o baja la nave al presionar una tecla

CANT_AST EQU 04h              ;cantidad de filas de obstaculos
AST_ANCHO EQU 07h             ;7 px
AST_ALTO EQU 03h              ;3 px
AST_VEL_MAX EQU 02h          ;Velocidad maxima de los obstaculos al avanzar la partida
PUNTOS_META EQU 05h           ;Puntos maximos para ganar

STACK SEGMENT PARA STACK
    DB 256 DUP (0)                  
STACK ENDS

DATA SEGMENT PARA 'DATA'

    ;Banderas de control de escenas y puntajes
    CENTESIMA_ANT DB 0            ;Guarda la ultima centesima leida para detectar cambio de tiempo
    ESCENA_ACTUAL DB 0            ;establecido en 0 = muestra el menu principal, 1 = ejecutar partida
    JUEGO_ACTIVO DB 1             ;establecido en 1 = partida en curso, 0 = alguien llego a 5 puntos y apasa a Game Over
    SALIR_JUEGO DB 0              ;Si pasa a 1, cierra el modo grafico y vuelve a DOS
    GANADOR DB 0                  ;Guarda 1 o 2 segun quien anotó los 5 puntos
    ULTIMO_TOQUE DB 0             ;Recuerda quien golpeo el cometa por ultima vez para darle el punto
    PUNTOS_J1 DB 0
    PUNTOS_J2 DB 0

    ;Coordenadas del cometa, su cola de 2 cuadros y la tabla de 4 saques distintos
    COMETA_X DW COMETA_INI_X
    COMETA_Y DW COMETA_INI_Y
    COLA1_X DW COMETA_INI_X       ;Posicion donde estuvo el cometa hace 1 fotograma
    COLA1_Y DW COMETA_INI_Y
    COLA2_X  DW COMETA_INI_X      ;Posicion donde estuvo el cometa hace 2 fotogramas
    COLA2_Y DW COMETA_INI_Y
    RAPIDEZ_COMETA DW 02h          ;Rapidez horizontal actual, esta aumenta en 1 con cada golpe de nave
    COMETA_VX DW 02h              ;Desplazamiento en X (derecha = +,izquierda = -)
    COMETA_VY DW 00h              ;Desplazamiento en Y (0 horizontal, -1 hacia la meta)

    ;Tabla de 4 saques iniciales para diferentes salidas en cada reinicio
    INDICE_SAQUE DW 00h
    SAQUE_X DW 009Eh, 00B0h, 008Ch, 009Eh   ;158, 176, 140, 158
    SAQUE_VX DW 0002h, 0FFFEh, 0002h, 0FFFEh ;+2, -2, +2, -2
    SAQUE_VY DW 0000h, 0FFFFh, 0FFFFh, 0000h  ;0, -1, -1, 0

    ;4 posiciones X distintas cuando el cometa reaparece tras chocar con un asteroide
    INDICE_APAR DW 00h
    TABLA_APAR_X DW 78h, 96h, 0AEh, 0C8h         ; 120, 150, 174, 200

    ;Alturas de las naves y arreglos de los 4 obstaculos
    NAVE1_Y DW NAVE_BASE_Y
    NAVE2_Y DW NAVE_BASE_Y
    CONT_RET_AST DB 00h           ;Contador de retardo de asteroides
    MAX_RET_AST DB 02h            ;Empieza en 2 que es mas lento y baja a 1 cuando se anota el primer punto
    VEL_AST DW 01h
    AST_INI_X DW 28h, 0F0h, 6Eh, 0BEh
    AST_X DW 28h, 0F0h, 6Eh, 0BEh
    AST_Y DW 26h, 48h, 6Ah, 8Ch
    AST_DIR DB 0, 1, 0, 1   ; 0 = avanza a la derecha, 1 = avanza a la izquierda

    ;Variables temporales de dos cajas (AABB) para calcular si dos objetos se traslapan
    CAJA1_X DW 0
    CAJA1_Y DW 0
    CAJA1_ANCHO DW 0
    CAJA1_ALTO DW 0
    CAJA2_X DW 0
    CAJA2_Y DW 0
    CAJA2_ANCHO DW 0
    CAJA2_ALTO DW 0

    ;Dibujo de lanave en bloques horizontales
    ;Fuselaje en blanco (3) y llamas de propulsores en cian (1)
    DIBUJO_NAVE     DB 0,5,1,3, 1,5,1,3, 2,4,3,3, 3,4,3,3
                    DB 4,3,1,3, 4,7,1,3, 5,3,1,3, 5,7,1,3
                    DB 6,3,5,3, 7,3,5,3, 8,1,1,3, 8,3,5,3, 8,9,1,3
                    DB 9,1,9,3, 10,0,11,3, 11,0,11,3
                    DB 12,0,4,3, 12,5,1,3, 12,7,4,3
                    DB 13,2,2,1, 13,7,2,1, 14,3,1,1, 14,7,1,1, 0FFh

    ;Cadenas de texto
    TXT_PTS_J1 DB '0','$'
    TXT_PTS_J2 DB '0','$'
    TXT_HUD_ESC DB 'ESC:Menu','$'

    TXT_TITULO DB 'SPACE RACE 8086','$'
    TXT_SUBTITULO DB 'Arcade Retro - CGA Mode','$'
    TXT_CONTROLES DB 'P1: W/S | P2: O/L | ESC: Menu','$'
    TXT_REGLA DB 'Hit comet UP to finish line!','$'
    TXT_INICIAR DB 'Press SPACE or ENTER to Start','$'
    TXT_SALIR DB 'Press E to Exit to DOS','$'

    TXT_FIN DB 'GAME OVER','$'
    TXT_GANADOR DB 'Player 1 Wins!','$'
    TXT_MARCADOR DB 'Final Score: 0 - 0','$'
    TXT_REINTENTAR DB 'Press R to Play Again','$'
    TXT_MENU DB 'Press E for Main Menu','$'

    ;Tablas de la interfaz
    LISTA_MENU      DB 04h,0Ch
                    DW OFFSET TXT_TITULO
                    DB 06h,08h
                    DW OFFSET TXT_SUBTITULO
                    DB 09h,05h
                    DW OFFSET TXT_CONTROLES
                    DB 0Bh,06h
                    DW OFFSET TXT_REGLA
                    DB 0Fh,05h
                    DW OFFSET TXT_INICIAR
                    DB 11h,09h
                    DW OFFSET TXT_SALIR
                    DB 0FFh

    LISTA_FIN       DB 05h,0Fh
                    DW OFFSET TXT_FIN
                    DB 08h,0Dh
                    DW OFFSET TXT_GANADOR
                    DB 0Ah,0Bh
                    DW OFFSET TXT_MARCADOR
                    DB 0Eh,09h
                    DW OFFSET TXT_REINTENTAR
                    DB 10h,09h
                    DW OFFSET TXT_MENU
                    DB 0FFh

DATA ENDS

CODE SEGMENT PARA 'CODE'

	MAIN PROC FAR
	ASSUME CS:CODE, DS:DATA, SS:STACK   ;Indica al ensamblador que segmento corresponde a cada registro
		MOV AX, DATA                        
		MOV DS, AX
		MOV ES, AX                         

	BUCLE_PRINCIPAL:
		CMP SALIR_JUEGO, 01h                 ;El usuario quiero salir desde el menu (Si -> cierra el programa)
		JE SALIR_A_DOS
		CMP ESCENA_ACTUAL, 00h               ;Estamos en escena 0? (Si -> muestra el menu principal)
		JE IR_A_MENU
		CMP JUEGO_ACTIVO, 00h               ;La partida ya termino en 5 puntos? (Si -> muestra Game Over)
		JE IR_A_FIN


		MOV AH, 2Ch
		INT 21h
		CMP DL, CENTESIMA_ANT                ;Sigue en la misma centesima? (Si -> espera, No -> avanza frame)
		JE BUCLE_PRINCIPAL
		MOV CENTESIMA_ANT, DL                ;Actualiza la marca de tiempo para el siguiente fotograma

		;En el ciclo de cad cuadro borra posiciones viejas, lee teclado, mueve, choca con un avion, redibuja
		CALL BORRAR_OBJETOS
		CALL MOVER_NAVES
		CMP ESCENA_ACTUAL, 00h              ;Si el jugador presiono ESC dentro del juego, salta al menu
		JE IR_A_MENU

		CALL MOVER_ASTEROIDES
		CALL MOVER_COMETA
		CALL REVISAR_CHOQUES

		CALL DIBUJAR_NAVES
		CALL DIBUJAR_ASTEROIDES
		MOV BL, 01h                         ;BL = 1 indica pintar el cometa en color (BL = 0 lo borra)
		CALL PINTAR_COMETA
		JMP BUCLE_PRINCIPAL

	IR_A_MENU:
		CALL PANTALLA_MENU
		JMP BUCLE_PRINCIPAL
	IR_A_FIN:
		CALL PANTALLA_FIN
		JMP BUCLE_PRINCIPAL
	SALIR_A_DOS:
		MOV AX, 0003h                   ;Regresa la pantalla al modo texto 
		INT 10h
		MOV AX, 4C00h                   ;Finaliza el proceso y libera memoria en MS-DOS
		INT 21h
	MAIN ENDP

	; Configuracion del modo grafico CGA de 320x200 de 4 colores
	ACTIVAR_CGA PROC NEAR
		;Activar modo grafico CGA con 4 colores simultaneos
		MOV AX, 0004h         ;AH = 00h establece el modo de video
							  ;AL = 04h modo CGA grafico 320x200 a color
		INT 10h               ;Limpia la pantalla

		;Establece el color de fondo / borde de la pantalla
		MOV AX, 0B00h         ;AH = 0Bh establece la paleta y fondo CGA
		XOR BX, BX            ;BH = 00h selecciona el color de fondo
							  ;BL = 00h, indice 0 = Negro
		INT 10h               ;Aplicar el fondo negro a toda la pantalla

		;Seleccion de la paleta de 4 colores
		MOV AX, 0B01h         ;AH = 0Bh establece la paleta y fondo CGA
		MOV BX, 0101h         ;BH = 01h subfuncion que seleccion una paleta fija
							  ;BL = 01h (En la paleta 1: 0=Fondo, 1=Cian, 2=Magenta, 3=Blanco)
		INT 10h
			
		MOV DX, 03D9h           ;Cargar direccion del puerto Color Select del chip CGA
		MOV AL, 30h             ;Mascara de bits: Paleta 1 + Brillo alto
		OUT DX, AL              ;Envia byte directamente al hardware de video

		RET
	ACTIVAR_CGA ENDP

	;Limpia la pantalla en CGA y dibuja todos los elementos iniciales de la partida
	PREPARAR_PISTA PROC NEAR
		CALL ACTIVAR_CGA
		CALL DIBUJAR_META
		CALL DIBUJAR_NAVES
		CALL DIBUJAR_ASTEROIDES
		MOV BL, 01h
		CALL PINTAR_COMETA
		CALL MOSTRAR_MARCADOR
		RET
	PREPARAR_PISTA ENDP

	;Dibuja una linea horizontal de BX pixeles hacia la derecha partiendo de CX y DX con color AL
	TRAZAR_LINEA_H PROC NEAR
		PUSH CX                             ;Respaldamos CX y BX
		PUSH BX
		MOV AH, 0Ch                         ;Funcion BIOS para encender un pixel en (CX, DX) con color AL
		XOR BH, BH
	SIG_PIXEL_H:
		CMP BX, 00h                         ;Ya se pintaron todos los pixeles del ancho? (Si -> sale)
		JE FIN_LINEA_H
		INT 10h
		INC CX                              ;Avanza una columna a la derecha
		DEC BX                              ;Descuenta un pixel pendiente
		JMP SIG_PIXEL_H
	FIN_LINEA_H:
		POP BX
		POP CX
		RET
	TRAZAR_LINEA_H ENDP

	;Dibuja el rectangulo relleno de DI filas de ancho SI
	TRAZAR_RECT PROC NEAR
		PUSH BX                             
		PUSH CX
		PUSH DX
		PUSH DI
	SIG_FILA_RECT:
		CMP DI, 00h                         ;Ya se completaron todas las filas de alto? (Si -> termina)
		JE FIN_RECT
		MOV BX, SI
		CALL TRAZAR_LINEA_H
		INC DX                              ; Baja una fila en pantalla
		DEC DI
		JMP SIG_FILA_RECT
	FIN_RECT:
		POP DI
		POP DX
		POP CX
		POP BX
		RET
	TRAZAR_RECT ENDP

	;Traza la linea de meta superior alternando bloques blancos de 4x2 pixeles en tablero
	DIBUJAR_META PROC NEAR
		MOV CX, BORDE_IZQ
		MOV AL, BLANCO
	BUCLE_CUADROS:
		CMP CX, BORDE_DER - 4               ;Si CX llega al borde derecho, detiene el patron de meta
		JGE FIN_META
		MOV DX, META_Y                      ;Dibuja cuadro superior de 2 filas de alto x 4 px de ancho
		MOV BX, 04h
		CALL TRAZAR_LINEA_H
		INC DX
		CALL TRAZAR_LINEA_H
		ADD CX, 04h
		CMP CX, BORDE_DER - 4               ;Verifica otra vez antes del cuadro desplazado para no salir de pista
		JGE FIN_META
		MOV DX, META_Y + 2                  ;Dibuja cuadro inferior 2 filas mas abajo
		MOV BX, 04h
		CALL TRAZAR_LINEA_H
		INC DX
		CALL TRAZAR_LINEA_H
		ADD CX, 04h
		JMP BUCLE_CUADROS
	FIN_META:
		RET
	DIBUJAR_META ENDP

	;Dibuja o borra el cometa: si BL = 0 pinta todo en negro, si BL = 1 pinta cola cian y cabeza blanca
	PINTAR_COMETA PROC NEAR
		MOV AL, NEGRO
		CMP BL, 00h                         ;Modo borrado (BL = 0)? (Si -> negro, No -> cian)
		JE COLOR_COLA_LISTO
		MOV AL, CIAN
	COLOR_COLA_LISTO:
		MOV CX, COLA2_X                     ;Segmento mas antiguo de la cola del cometa
		INC CX
		MOV DX, COLA2_Y
		INC DX
		MOV SI, 02h
		MOV DI, 02h
		CALL TRAZAR_RECT

		MOV CX, COLA1_X                     ;Segmento intermedio de la cola 
		INC CX
		MOV DX, COLA1_Y
		INC DX
		MOV SI, 03h
		MOV DI, 03h
		CALL TRAZAR_RECT

		CMP BL, 00h                         ;Si estamos borrando (BL = 0), la cabeza tambien va en negro
		JE COLOR_CABEZA_LISTO
		MOV AL, BLANCO
	COLOR_CABEZA_LISTO:
		MOV CX, COMETA_X                    ; Cabeza principal del cometa (4x4 px)
		MOV DX, COMETA_Y
		MOV SI, COMETA_TAM
		MOV DI, COMETA_TAM
		CALL TRAZAR_RECT
		RET
	PINTAR_COMETA ENDP

	;Borra unicamente los objetos que cambian de lugar para evitar el parpadeo de limpiar toda la pantalla
	BORRAR_OBJETOS PROC NEAR
		XOR BL, BL                          ;BL = 0 borra cometa y cola en su posicion anterior
		CALL PINTAR_COMETA

		MOV CX, NAVE1_X                     ;Borra el rectangulo que ocupaba la nave izquierda
		MOV DX, NAVE1_Y
		MOV SI, NAVE_ANCHO
		MOV DI, NAVE_ALTO
		MOV AL, NEGRO
		CALL TRAZAR_RECT

		MOV CX, NAVE2_X                     ;Borra el rectangulo que ocupaba la nave derecha
		MOV DX, NAVE2_Y
		CALL TRAZAR_RECT

		MOV AL, NEGRO                       ;Borra los 4 obstaculos reutilizando el ciclo de dibujo
		CALL PINTAR_LOTE_AST
		RET
	BORRAR_OBJETOS ENDP

	; Dibuja una nave partiendo de su esquina superior izquierda, leyendo tramos de 4 bytes desde DIBUJO_NAVE hasta FFh
	DIBUJAR_NAVE PROC NEAR
		LEA BP, DIBUJO_NAVE
	CICLO_SPRITE:
		MOV AL, DS:[BP]                     ;Lee desplazamiento vertical de la franja
		CMP AL, 0FFh                        ;Encontro el marcador de fin FFh? (Si -> termina el sprite)
		JE FIN_SPRITE
		XOR AH, AH
		MOV DX, DI
		ADD DX, AX                          ;Y en pantalla = Y base de la nave + dy
		MOV AL, DS:[BP+1]                   ;Lee desplazamiento horizontal dx
		MOV CX, SI
		ADD CX, AX                          ;X en pantalla = X base de la nave + dx
		MOV BL, DS:[BP+2]                   ;Lee ancho en pixeles de esa franja
		XOR BH, BH
		MOV AL, DS:[BP+3]                   ;Lee color (3 = blanco fuselaje, 1 = cian propulsor)
		CALL TRAZAR_LINEA_H
		ADD BP, 04h                         ;Avanza al siguiente bloque de 4 bytes en la tabla
		JMP CICLO_SPRITE
	FIN_SPRITE:
		RET
	DIBUJAR_NAVE ENDP

	;Dibuja la nave izquierda y la nave derecha en sus posiciones Y actuales
	DIBUJAR_NAVES PROC NEAR
		MOV SI, NAVE1_X
		MOV DI, NAVE1_Y
		CALL DIBUJAR_NAVE
		MOV SI, NAVE2_X
		MOV DI, NAVE2_Y
		CALL DIBUJAR_NAVE
		RET
	DIBUJAR_NAVES ENDP

	;Recorre los 4 obstaculos y los dibuja en magenta (o en negro si viene desde BORRAR_OBJETOS)
	DIBUJAR_ASTEROIDES PROC NEAR
		MOV AL, MAGENTA
	PINTAR_LOTE_AST:
		XOR BX, BX                         
		MOV CX, CANT_AST
	CICLO_DIBUJAR_AST:
		PUSH CX
		MOV CX, [AST_X + BX]
		MOV DX, [AST_Y + BX]
		MOV SI, AST_ANCHO
		MOV DI, AST_ALTO
		CALL TRAZAR_RECT
		POP CX
		ADD BX, 02h
		DEC CX
		JNZ CICLO_DIBUJAR_AST               ;Si aun quedan obstaculos por pintar, repite el ciclo
		RET
	DIBUJAR_ASTEROIDES ENDP

	;Revisa hasta 4 teclas pendientes en el bufer para que ambos jugadores puedan moverse simultaneamente
	MOVER_NAVES PROC NEAR
		MOV BX, NAVE_PASO
		MOV CX, 04h
	LEER_TECLA:
		MOV AH, 01h                         ;Consulta sin detener el juego si hay alguna tecla esperando
		INT 16h
		JZ LIMITAR_NAVES                    ;Si ZF = 1 (no hay teclas), pasa directo a verificar limites
		MOV AH, 00h                         ;Extrae la tecla del bufer y deja su codigo ASCII en AL
		INT 16h
		CMP AL, 1Bh                         ;Es la tecla ESC (1Bh)? (Si -> regresa al menu principal)
		JNE REVISAR_MOVIMIENTO
		MOV ESCENA_ACTUAL, 00h
		RET
	REVISAR_MOVIMIENTO:
		OR AL, 20h                          ;Convierte letras mayusculas a minusculas (ej. 'W' 57h -> 'w' 77h)
		CMP AL, 'w'
		JE J1_SUBE
		CMP AL, 's'
		JE J1_BAJA
		CMP AL, 'o'
		JE J2_SUBE
		CMP AL, 'l'
		JE J2_BAJA
		JMP SIGUIENTE_TECLA                 ;Si fue otra tecla distinta, la ignora y revisa la siguiente
	J1_SUBE:
		SUB NAVE1_Y, BX
		JMP SIGUIENTE_TECLA
	J1_BAJA:
		ADD NAVE1_Y, BX
		JMP SIGUIENTE_TECLA
	J2_SUBE:
		SUB NAVE2_Y, BX
		JMP SIGUIENTE_TECLA
	J2_BAJA:
		ADD NAVE2_Y, BX
	SIGUIENTE_TECLA:
		DEC CX
		JNZ LEER_TECLA

	LIMITAR_NAVES:
		MOV SI, META_Y + 6                  ;Tope superior para que la nave no pise la linea de meta
		MOV DI, FONDO_Y - NAVE_ALTO - 2     ;Tope inferior
		MOV AX, NAVE1_Y
		CALL AJUSTAR_RANGO
		MOV NAVE1_Y, AX
		MOV AX, NAVE2_Y
		CALL AJUSTAR_RANGO
		MOV NAVE2_Y, AX
		RET
	MOVER_NAVES ENDP

	;Verifica que AX este dentro de [SI, DI]; si se pasa por arriba o abajo lo corrige al limite
	AJUSTAR_RANGO PROC NEAR
		CMP AX, SI                          ;La posicion es mayor o igual al tope superior? (Si ->revisa abajo)
		JGE REVISAR_MAXIMO
		MOV AX, SI                          ;Si subio de mas, la fija exactamente en el tope superior SI
		RET
	REVISAR_MAXIMO:
		CMP AX, DI                          ;La posicion es menor o igual al tope inferior? (Si -> sigue)
		JLE RANGO_OK
		MOV AX, DI
	RANGO_OK:
		RET
	AJUSTAR_RANGO ENDP

	;Desplaza los 4 obstaculos lateralmente y al llegar a un borde reaparecen por el lado opuesto
	MOVER_ASTEROIDES PROC NEAR
		INC CONT_RET_AST
		MOV AL, CONT_RET_AST
		CMP AL, MAX_RET_AST                 ;Ya pasaron suficientes frames para mover obstaculos? (No -> sale)
		JL FIN_MOVER_AST
		MOV CONT_RET_AST, 00h

		XOR BX, BX                          ;Reinicia el indice de 8 bits, avanza un byte por iteracion para leer AST_DIR
		XOR SI, SI                          ;Reinicia el indice de 16 bits, avanza 2 bytes por iteracion para leer/escribir AST_X
		MOV CX, CANT_AST
		MOV DX, BORDE_DER - AST_ANCHO
	CICLO_MOVER_AST:
		MOV AX, [AST_X + SI]
		CMP [AST_DIR + BX], 00h             ;Direccion es 0? (0 -> derecha, 1 -> salta a AST_HACIA_IZQ)
		JNE AST_HACIA_IZQ
		ADD AX, VEL_AST
		CMP AX, DX                          ;No ha rebasado el borde derecho? (Si -> guarda posicion)
		JLE GUARDAR_POS_AST
		MOV AX, BORDE_IZQ                   ;Si salio por la derecha, entra de nuevo por la izquierda
		JMP GUARDAR_POS_AST
	AST_HACIA_IZQ:
		SUB AX, VEL_AST
		CMP AX, BORDE_IZQ                   ;No ha rebasado el borde izquierdo? (Si -> guarda posicion)
		JGE GUARDAR_POS_AST
		MOV AX, DX                          ;Si salio por la izquierda, entra de nuevo por la derecha
	GUARDAR_POS_AST:
		MOV [AST_X + SI], AX
		INC BX
		ADD SI, 02h
		DEC CX
		JZ FIN_MOVER_AST
		JMP CICLO_MOVER_AST
	FIN_MOVER_AST:
		RET
	MOVER_ASTEROIDES ENDP

	;Actualiza la cola del cometa, aplica velocidad en X e Y y detecta salida lateral o llegada a la meta
	MOVER_COMETA PROC NEAR
		;Desplaza el historial: COLA2 toma la posicion de COLA1, y COLA1 toma la del cometa
		MOV AX, COLA1_X
		MOV COLA2_X, AX
		MOV AX, COLA1_Y
		MOV COLA2_Y, AX
		MOV AX, COMETA_X
		MOV COLA1_X, AX
		MOV AX, COMETA_Y
		MOV COLA1_Y, AX

		;Movimiento horizontal y revision de limites izquierdo y derecho
		MOV AX, COMETA_VX
		ADD COMETA_X, AX
		CMP COMETA_X, BORDE_IZQ             ;Choca con el limite izquierdo? (Si -> reinicia al centro)
		JLE COMETA_POR_BORDE
		CMP COMETA_X, BORDE_DER - COMETA_TAM ;Choca con el limite derecho? (Si -> reinicia al centro)
		JGE COMETA_POR_BORDE

		; Movimiento vertical ascendente hacia la linea de meta
		MOV AX, COMETA_VY
		ADD COMETA_Y, AX
		CMP COMETA_Y, META_Y + 3            ;Alcanzo la linea de meta superior? (Si -> anota punto)
		JBE META_ALCANZADA
		RET

	COMETA_POR_BORDE:
		MOV AX, 2400                        ;Tono que indica que el cometa se escapo por un lado
		MOV DX, 01h
		CALL EMITIR_SONIDO
		CALL REINICIAR_COMETA
		RET

	META_ALCANZADA:
		CMP ULTIMO_TOQUE, 02h               ;Fue el Jugador 2 quien topó el cometa? (No -> punto para J1)
		JE PUNTO_PARA_J2
		INC PUNTOS_J1
		MOV AL, PUNTOS_J1
		MOV GANADOR, 01h
		JMP DESPUES_DE_PUNTO
	PUNTO_PARA_J2:
		INC PUNTOS_J2
		MOV AL, PUNTOS_J2
		MOV GANADOR, 02h
	DESPUES_DE_PUNTO:
		CMP AL, PUNTOS_META                 ;El jugador que anoto ya alcanzo los 5 puntos? (No -> sigue)
		JL SEGUIR_PARTIDA
		MOV JUEGO_ACTIVO, 00h               ;Marca fin de partida para abrir Game Over en el siguiente ciclo
	SEGUIR_PARTIDA:
		;Incrementa la dificultad en cada punto reduciendo el retardo o subiendo velocidad de obstaculos
		CMP MAX_RET_AST, 01h
		JLE ACELERAR_AST
		DEC MAX_RET_AST
		JMP EFECTOS_DE_GOL
	ACELERAR_AST:
		CMP VEL_AST, AST_VEL_MAX            ;Si aun no llega a velocidad maxima (2), acelera obstaculos
		JGE EFECTOS_DE_GOL
		INC VEL_AST
	EFECTOS_DE_GOL:
		MOV AX, 850                         ;Sonido agudo por punto anotado
		MOV DX, 02h
		CALL EMITIR_SONIDO
		MOV AX, 580
		CALL EMITIR_SONIDO
		CALL REINICIAR_COMETA
		MOV NAVE1_Y, NAVE_BASE_Y            ;Devuelve ambas naves a la posicion base inferior
		MOV NAVE2_Y, NAVE_BASE_Y
		CALL DIBUJAR_META                   ;Repinta la meta por si el cometa borro cuadros al cruzarla
		CALL MOSTRAR_MARCADOR
		RET
	MOVER_COMETA ENDP

	;Revisa choques del cometa contra las 2 naves y de cometa o naves contra los 4 obstaculos
	REVISAR_CHOQUES PROC NEAR
		CALL CARGAR_CAJA_COMETA
		MOV CAJA2_ANCHO, NAVE_ANCHO
		MOV CAJA2_ALTO, NAVE_ALTO

		;Colision entre el cometa (CAJA1) y la nave izquierda (CAJA2)
		MOV CAJA2_X, NAVE1_X
		MOV AX, NAVE1_Y
		MOV CAJA2_Y, AX
		CALL HAY_COLISION
		CMP AL, 01h                         ;Hubo impacto con Nave 1? (No -> pasa a probar Nave 2)
		JNE PROBAR_NAVE2
		MOV ULTIMO_TOQUE, 01h
		MOV COMETA_X, NAVE1_X + NAVE_ANCHO + 1 ;Separa el cometa 1 px a la derecha para evitar doble toque
		CALL IMPULSAR_COMETA
		MOV AX, RAPIDEZ_COMETA              ;Sale hacia la derecha con velocidad positiva (+RAPIDEZ_COMETA)
		MOV COMETA_VX, AX

		;Colision entre el cometa (CAJA1) y la nave derecha (CAJA2)
	PROBAR_NAVE2:
		MOV CAJA2_X, NAVE2_X
		MOV AX, NAVE2_Y
		MOV CAJA2_Y, AX
		CALL HAY_COLISION
		CMP AL, 01h                         ;Hubo impacto con Nave 2? (No -> revisa obstaculos)
		JNE REVISAR_OBSTACULOS
		MOV ULTIMO_TOQUE, 02h
		MOV COMETA_X, NAVE2_X - COMETA_TAM - 1 ;Separa el cometa 1 px a la izquierda de Nave 2
		CALL IMPULSAR_COMETA
		MOV AX, RAPIDEZ_COMETA
		NEG AX                              ;Invierte signo para enviarlo a la izquierda (-RAPIDEZ_COMETA)
		MOV COMETA_VX, AX

		;Recorre los 4 obstaculos probando choque contra el cometa y contra ambas naves
	REVISAR_OBSTACULOS:
		XOR SI, SI
		MOV CX, CANT_AST
	CICLO_CHOQUE_AST:
		PUSH CX
		MOV AX, [AST_X + SI]
		MOV CAJA2_X, AX
		MOV AX, [AST_Y + SI]
		MOV CAJA2_Y, AX
		MOV CAJA2_ANCHO, AST_ANCHO
		MOV CAJA2_ALTO, AST_ALTO

		CALL CARGAR_CAJA_COMETA
		CALL HAY_COLISION
		CMP AL, 01h                         ;El cometa toco este obstaculo? (No -> prueba si lo toco una nave)
		JNE CHOQUE_NAVES_AST
		MOV AX, 4560                        ;Tono grave de choque contra asteroide
		MOV DX, 02h
		CALL EMITIR_SONIDO
		CALL REINICIAR_COMETA_AZAR          ;Reinicia el cometa en uno de los 4 puntos inferiores
		POP CX
		RET

	CHOQUE_NAVES_AST:
		MOV AX, NAVE1_X
		MOV DX, NAVE1_Y
		CALL PROBAR_NAVE_CON_AST
		CMP AL, 01h                         ;Nave 1 toco el obstaculo? (Si -> la devuelve a la base Y = 166)
		JNE CHOQUE_N2_AST
		MOV NAVE1_Y, NAVE_BASE_Y

	CHOQUE_N2_AST:
		MOV AX, NAVE2_X
		MOV DX, NAVE2_Y
		CALL PROBAR_NAVE_CON_AST
		CMP AL, 01h                         ;Nave 2 toco el obstaculo? (Si -> la devuelve a la base Y = 166)
		JNE SIG_CHOQUE_AST
		MOV NAVE2_Y, NAVE_BASE_Y

	SIG_CHOQUE_AST:
		POP CX
		ADD SI, 02h
		DEC CX
		JZ FIN_CHOQUES
		JMP CICLO_CHOQUE_AST
	FIN_CHOQUES:
		RET
	REVISAR_CHOQUES ENDP

	;Copia las coordenadas y tamaño del cometa en CAJA1 antes de evaluar colisiones
	CARGAR_CAJA_COMETA PROC NEAR
		MOV AX, COMETA_X
		MOV CAJA1_X, AX
		MOV AX, COMETA_Y
		MOV CAJA1_Y, AX
		MOV CAJA1_ANCHO, COMETA_TAM
		MOV CAJA1_ALTO, COMETA_TAM
		RET
	CARGAR_CAJA_COMETA ENDP

	;Evalua si una nave en choca contra el obstaculo cargado en CAJA2; devuelve AL = 1 si choca
	PROBAR_NAVE_CON_AST PROC NEAR
		MOV CAJA1_X, AX
		MOV CAJA1_Y, DX
		MOV CAJA1_ANCHO, NAVE_ANCHO
		MOV CAJA1_ALTO, NAVE_ALTO
		CALL HAY_COLISION
		CMP AL, 01h                         ;Hubo impacto nave-obstaculo? (No -> retorna sin sonido)
		JNE NAVE_SIN_CHOQUE
		MOV AX, 2400
		MOV DX, 01h
		CALL EMITIR_SONIDO
		MOV AL, 01h
	NAVE_SIN_CHOQUE:
		RET
	PROBAR_NAVE_CON_AST ENDP

	; Acelera el cometa tras golpear una nave, lo impulsa hacia arriba y emite pitido agudo
	IMPULSAR_COMETA PROC NEAR
		CMP RAPIDEZ_COMETA, COMETA_VEL_MAX  ; Ya alcanzo el tope de velocidad (6)? (Si -> mantiene velocidad)
		JGE MANTENER_RAPIDEZ
		INC RAPIDEZ_COMETA
	MANTENER_RAPIDEZ:
		MOV COMETA_VY, 0FFFFh               ; -1 en complemento a dos: hace que suba 1 px por fotograma
		MOV AX, 1193
		MOV DX, 01h
		CALL EMITIR_SONIDO
		RET
	IMPULSAR_COMETA ENDP

	;Compara dos CAJA1 y CAJA2, si alguna de las 4 separaciones se cumple, no hay choque
	HAY_COLISION PROC NEAR
		MOV AX, CAJA1_X
		ADD AX, CAJA1_ANCHO
		CMP AX, CAJA2_X                     ;Borde derecho de CAJA1 <= borde izquierdo de CAJA2? (Si -> no chocan)
		JLE SIN_COLISION

		MOV AX, CAJA2_X
		ADD AX, CAJA2_ANCHO
		CMP CAJA1_X, AX                     ;Borde izquierdo de CAJA1 >= borde derecho de CAJA2? (Si -> no chocan)
		JGE SIN_COLISION

		MOV AX, CAJA1_Y
		ADD AX, CAJA1_ALTO
		CMP AX, CAJA2_Y                     ;Borde inferior de CAJA1 <= borde superior de CAJA2? (Si -> no chocan)
		JLE SIN_COLISION

		MOV AX, CAJA2_Y
		ADD AX, CAJA2_ALTO
		CMP CAJA1_Y, AX                     ;Borde superior de CAJA1 >= borde inferior de CAJA2? (Si -> no chocan)
		JGE SIN_COLISION

		MOV AL, 01h                         ;Ninguna separacion se cumplio, entonces los rectangulos se traslapan
		RET
	SIN_COLISION:
		MOV AL, 00h
		RET
	HAY_COLISION ENDP

	;Reinicia el cometa en la zona inferior eligiendo una de las 4 combinaciones de saque
	REINICIAR_COMETA PROC NEAR
		MOV AL, CENTESIMA_ANT               ;Usa las centesimas del reloj como semilla pseudoaleatoria
		XOR AH, AH
		ADD AX, INDICE_SAQUE
		AND AX, 0006h                       ;Mascara binaria 0110b: deja solo indices pares (0, 2, 4 o 6)
		MOV INDICE_SAQUE, AX
		MOV BX, AX
		MOV AX, [SAQUE_X + BX]
		MOV COMETA_X, AX
		MOV AX, [SAQUE_VX + BX]
		MOV COMETA_VX, AX
		MOV AX, [SAQUE_VY + BX]
		MOV COMETA_VY, AX
		JMP ESTADO_INICIAL_COMETA

	REINICIAR_COMETA_AZAR:
		MOV BX, INDICE_APAR                 ;Usa indice rotativo (0, 2, 4, 6) tras chocar con obstaculo
		MOV AX, [TABLA_APAR_X + BX]
		MOV COMETA_X, AX
		MOV AX, [SAQUE_VX + BX]
		MOV COMETA_VX, AX
		MOV AX, [SAQUE_VY + BX]
		MOV COMETA_VY, AX
		ADD BX, 02h
		AND BX, 06h                         ;Si BX llega a 8 (1000b), con la operacion AND 06h lo regresa a 0
		MOV INDICE_APAR, BX

	ESTADO_INICIAL_COMETA:
		MOV COMETA_Y, COMETA_INI_Y
		MOV AX, COMETA_X
		MOV COLA1_X, AX                     ;Iguala la cola a la cabeza para no dejar rastro al reaparecer
		MOV COLA2_X, AX
		MOV COLA1_Y, COMETA_INI_Y
		MOV COLA2_Y, COMETA_INI_Y
		MOV RAPIDEZ_COMETA, 02h
		MOV ULTIMO_TOQUE, 00h
		RET
	REINICIAR_COMETA ENDP

	; Emite un tono por el altavoz interno (AX = divisor de frecuencia, DX = ciclos de duracion)
	EMITIR_SONIDO PROC NEAR
		PUSH AX
		PUSH BX
		PUSH CX
		PUSH DX
		MOV BX, AX
		MOV AL, 0B6h                        ;Configura canal 2 del temporizador 8253 en onda cuadrada
		OUT 43h, AL
		MOV AX, BX
		OUT 42h, AL                         ;Envia byte bajo del divisor de frecuencia
		MOV AL, AH
		OUT 42h, AL                         ;Envia byte alto del divisor de frecuencia
		IN AL, 61h                          ;Lee estado actual del puerto 61h y enciende bits 0 y 1 (altavoz)
		OR AL, 03h
		OUT 61h, AL
		MOV CX, DX
	ESPERA_EXTERNA:
		PUSH CX
		MOV CX, 0FFFFh
	ESPERA_INTERNA:
		LOOP ESPERA_INTERNA
		POP CX
		LOOP ESPERA_EXTERNA
		IN AL, 61h                          ;Apaga bits 0 y 1 del puerto 61h para silenciar el altavoz
		AND AL, 0FCh
		OUT 61h, AL
		POP DX
		POP CX
		POP BX
		POP AX
		RET
	EMITIR_SONIDO ENDP

	; Recorre una tabla (fila, columna, direccion) imprimiendo textos en pantalla y limpia el teclado
	IMPRIMIR_LISTA PROC NEAR
	CICLO_TEXTO:
		MOV DH, [SI]                        ;DH = fila en pantalla (0..24)
		CMP DH, 0FFh                        ;Encontro el fin de tabla FFh? (Si -> vacia teclas pendientes)
		JE VACIAR_TECLADO
		MOV DL, [SI+1]                      ;DL = columna en pantalla (0..39 en modo CGA)
		MOV AH, 02h                         ;Posiciona el cursor invisible donde se imprimira la cadena
		XOR BH, BH
		INT 10h
		MOV DX, [SI+2]                       ;Carga la direccion de memoria del texto terminado en '$'
		MOV AH, 09h                         ;Imprime la cadena en pantalla mediante DOS
		INT 21h
		ADD SI, 04h                         ;Avanza 4 bytes a la siguiente entrada de la tabla
		JMP CICLO_TEXTO
	VACIAR_TECLADO:
		MOV AH, 01h                         ;Revisa si quedaron teclas presionadas durante el juego
		INT 16h
		JZ FIN_VACIAR                       ;Si el bufer ya esta vacio, termina el procedimiento
		MOV AH, 00h                         ;Descarta la tecla residual para no saltar menus por accidente
		INT 16h
		JMP VACIAR_TECLADO
	FIN_VACIAR:
		RET
	IMPRIMIR_LISTA ENDP

	;Dibuja en la fila inferior los puntajes de J1 y J2 junto con la opcion de salir ESC:Menu
	MOSTRAR_MARCADOR PROC NEAR
		MOV AL, PUNTOS_J1
		ADD AL, 30h                         ;Convierte el numero a caracter ASCII (ej. 2 + 30h = '2')
		MOV [TXT_PTS_J1], AL
		MOV AX, 0200h
		XOR BX, BX
		MOV DX, 1702h                       ;DH = 17h (fila 23), DL = 02h (columna 2)
		INT 10h
		MOV AH, 09h
		LEA DX, TXT_PTS_J1
		INT 21h

		MOV AX, 0200h
		MOV DX, 1710h                       ;DH = 17h (fila 23), DL = 10h (columna 16)
		INT 10h
		MOV AH, 09h
		LEA DX, TXT_HUD_ESC
		INT 21h

		MOV AL, PUNTOS_J2
		ADD AL, 30h                         ;Convierte puntaje de J2 a caracter ASCII ('0'..'5')
		MOV [TXT_PTS_J2], AL
		MOV AX, 0200h
		MOV DX, 1725h                       ;DH = 17h (fila 23), DL = 25h (columna 37)
		INT 10h
		MOV AH, 09h
		LEA DX, TXT_PTS_J2
		INT 21h
		RET
	MOSTRAR_MARCADOR ENDP

	;Despliega el menu principal y espera SPACE/ENTER para jugar o E para salir a MS-DOS
	PANTALLA_MENU PROC NEAR
		CALL ACTIVAR_CGA
		LEA SI, LISTA_MENU
		CALL IMPRIMIR_LISTA
	ESPERAR_EN_MENU:
		MOV AH, 00h                         ;Espera bloqueado hasta que el usuario presione una tecla
		INT 16h
		CMP AL, ' '                         ;Presiono Barra Espaciadora? (Si -> inicia la partida)
		JE ARRANCAR_PARTIDA
		CMP AL, 0Dh                         ;Presiono ENTER (0Dh)? (Si -> inicia la partida)
		JE ARRANCAR_PARTIDA
		OR AL, 20h
		CMP AL, 'e'                         ;Presiono 'E' o 'e'? (Si -> marca salida a DOS)
		JE CERRAR_PROGRAMA
		JMP ESPERAR_EN_MENU                 ;Cualquier otra tecla se ignora y sigue esperando
	ARRANCAR_PARTIDA:
		CALL REINICIAR_TODO
		MOV ESCENA_ACTUAL, 01h
		MOV JUEGO_ACTIVO, 01h
		CALL PREPARAR_PISTA
		RET
	CERRAR_PROGRAMA:
		MOV SALIR_JUEGO, 01h
		RET
	PANTALLA_MENU ENDP

	;Muestra la pantalla de Game Over con el ganador y el marcador final; espera R o E
	PANTALLA_FIN PROC NEAR
		CALL ACTIVAR_CGA
		MOV AL, GANADOR
		ADD AL, 30h                         ;Pasa GANADOR (1 o 2) a ASCII y lo inserta en 'Player X Wins!'
		MOV [TXT_GANADOR + 7], AL
		MOV AL, PUNTOS_J1
		ADD AL, 30h                         ;Inserta puntaje final de J1 en 'Final Score: 0 - 0'
		MOV [TXT_MARCADOR + 13], AL
		MOV AL, PUNTOS_J2
		ADD AL, 30h                         ;Inserta puntaje final de J2 en 'Final Score: 0 - 0'
		MOV [TXT_MARCADOR + 17], AL
		LEA SI, LISTA_FIN
		CALL IMPRIMIR_LISTA
	ESPERAR_EN_FIN:
		MOV AH, 00h
		INT 16h
		OR AL, 20h
		CMP AL, 'r'                         ;Presiono 'R' o 'r'? (Si -> reinicia puntajes y vuelve a jugar)
		JE REINICIAR_PARTIDA
		CMP AL, 'e'                         ;Presiono 'E' o 'e'? (Si -> reinicia y regresa al menu)
		JE VOLVER_AL_MENU
		JMP ESPERAR_EN_FIN
	REINICIAR_PARTIDA:
		CALL REINICIAR_TODO
		MOV JUEGO_ACTIVO, 01h
		CALL PREPARAR_PISTA
		RET
	VOLVER_AL_MENU:
		CALL REINICIAR_TODO
		MOV ESCENA_ACTUAL, 00h
		RET
	PANTALLA_FIN ENDP

	;Restaura los puntajes a cero, las velocidades iniciales y las posiciones bases antes de empezar de nuevo
	REINICIAR_TODO PROC NEAR
		MOV PUNTOS_J1, 00h
		MOV PUNTOS_J2, 00h
		MOV GANADOR, 00h
		MOV CONT_RET_AST, 00h
		MOV MAX_RET_AST, 02h
		MOV VEL_AST, 01h
		CLD                                 ;Direccion ascendente (DF = 0) para copiar de izquierda a derecha
		LEA SI, AST_INI_X
		LEA DI, AST_X
		MOV CX, CANT_AST
		REP MOVSW                           ;Copia las 4 palabras (8 bytes) de AST_INI_X hacia AST_X
		MOV INDICE_SAQUE, 00h
		MOV INDICE_APAR, 00h
		MOV NAVE1_Y, NAVE_BASE_Y
		MOV NAVE2_Y, NAVE_BASE_Y
		CALL REINICIAR_COMETA
		RET
	REINICIAR_TODO ENDP

CODE ENDS
END MAIN