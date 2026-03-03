# Laboratorio: Estructura de Computadores
# Actividad: Optimización de Pipeline en Procesadores MIPS
# Objetivo: Calcular Y[i] = A * X[i] + B e identificar riesgos de datos.
# Codigo Optimizado

.data
    vector_x: .word 1, 2, 3, 4, 5, 6, 7, 8
    vector_y: .space 32
    const_a:  .word 3
    const_b:  .word 5
    tamano:   .word 8

.text
.globl main

main:
    # --- Inicialización Mejorada ---
    la $s0, vector_x      # Puntero actual X
    la $s1, vector_y      # Puntero actual Y
    lw $t0, const_a       
    lw $t1, const_b       
    lw $t2, tamano        
    
    # Pre-calculamos el límite: t2 = dirección final de vector_x
    sll $t2, $t2, 2       # t2 = 8 * 4 = 32
    addu $t2, $s0, $t2    # t2 = Dirección base + 32

loop:
    # --- 1. Carga de dato ---
    lw $t6, 0($s0)        # Traer X[i]
    
    # --- 2. Planificación (Scheduling) ---
    # Colocamos los incrementos aquí para separar el 'lw' del 'mul'
    # Así el CPU no se detiene a esperar el dato de la memoria
    addi $s0, $s0, 4      # Mover puntero X a la siguiente posición
    addi $s1, $s1, 4      # Mover puntero Y a la siguiente posición
    
    # --- 3. Aritmética ---
    mul $t7, $t6, $t0     # A * X[i] (El dato ya llegó, 0 stalls)
    addu $t8, $t7, $t1    # t7 + B
    
    # --- 4. Almacenamiento ---
    sw $t8, -4($s1)       # Guardar en Y[i] (ajuste de -4 por el incremento previo)
    
    # --- 5. Control de Bucle (Eficiente) ---
    bne $s0, $t2, loop    # Un solo salto: ¿Llegó el puntero al final?

fin:
    li $v0, 10
    syscall