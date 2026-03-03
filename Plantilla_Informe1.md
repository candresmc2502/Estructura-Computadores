# Informe de Laboratorio: Estructura de Computadores

**Nombre del Estudiante:** [Carlos Andres Mora Cuellar]  
**Fecha:** [02/03/2026]  
**Asignatura:** Estructura de Computadores
 
**Enlace del repositorio en GitHub:** [(https://github.com/candresmc2502/Estructura-Computadores.git)]  
 

---

## 1. Análisis del Código Base

### 1.1. Evidencia de Ejecución
Adjunte aquí las capturas de pantalla de la ejecución del `programa_base.asm` utilizando las siguientes herramientas de MARS:
*   **MIPS X-Ray** (Ventana con el Datapath animado).
*   **Instruction Counter** (Contador de instrucciones totales).
*   **Instruction Statistics** (Desglose por tipo de instrucción).

> [capturas de pantalla - MIPS X-Ray]

![Descripción de la imagen]("C:\Users\ANDRES MORA\Documents\UNIR\Estructura de Computadores\Nueva carpeta\Nueva carpeta\COUNTING.jpg")
![Descripción de la imagen]("C:\Users\ANDRES MORA\Documents\UNIR\Estructura de Computadores\Nueva carpeta\Nueva carpeta\STATICS.jpg")
![Descripción de la imagen]("C:\Users\ANDRES MORA\Documents\UNIR\Estructura de Computadores\Nueva carpeta\Nueva carpeta\MIPS X RAY.jpg")


### 1.2. Identificación de Riesgos (Hazards)
Completa la siguiente tabla identificando las instrucciones que causan paradas en el pipeline:

| Instrucción Causante | Instrucción Afectada | Tipo de Riesgo (Load-Use, etc.) | Ciclos de Parada |
|----------------------|----------------------|---------------------------------|------------------|
| `lw $t6, 0($t5)`     | `mul $t7, $t6, $t0`  | Load-Use                        |     1 Ciclo      |
|  `mul $t7, $t6, $t0` | `addu $t8, $t7, $t1` | Data Hazard (ALU)               |   0 a 1 ciclos*  |
|  `beq $t3, $t2, fin` | `sll $t4, $t3, 2`    | Control Hazard                  |     1 ciclos     |

### 1.2. Estadísticas y Análisis Teórico
Dado que MARS es un simulador funcional, el número de instrucciones ejecutadas será igual en ambas versiones. Sin embargo, en un procesador real, el tiempo de ejecución (ciclos) varía. Completa la siguiente tabla de análisis teórico:

| Métrica | Código Base | Código Optimizado |
|---------|-------------|-------------------|
| Instrucciones Totales (según MARS) |             |                   |
| Stalls (Paradas) por iteración |             |                   |
| Total de Stalls (8 iteraciones) |             |                   |
| **Ciclos Totales Estimados** (Inst + Stalls) |             |                   |
| **CPI Estimado** (Ciclos / Inst) |             |                   |

---

## 2. Optimización Propuesta

### 2.1. Evidencia de Ejecución (Código Optimizado)
Adjunte aquí las capturas de pantalla de la ejecución del `programa_optimizado.asm` utilizando las mismas herramientas que en el punto 1.1:
*   **MIPS X-Ray**.
![Descripción de la imagen]("C:\Users\ANDRES MORA\Documents\UNIR\Estructura de Computadores\Nueva carpeta\Nueva carpeta\MIPS X RAY_OPTIMIZADO.jpg")
*   **Instruction Counter**.
![Descripción de la imagen]("C:\Users\ANDRES MORA\Documents\UNIR\Estructura de Computadores\Nueva carpeta\Nueva carpeta\COUNTING_OPTIMIZADO.jpg")
*   **Instruction Statistics**.
![Descripción de la imagen]("C:\Users\ANDRES MORA\Documents\UNIR\Estructura de Computadores\Nueva carpeta\Nueva carpeta\STATICS_OPTIMIZADO.jpg")

> [Inserte aquí las capturas de pantalla]

### 2.2. Código Optimizado
Pega aquí el fragmento de tu bucle `loop` reordenado:

```asm
# Pega tu código aquí
```main:
    # --- Inicializaci�n Mejorada ---
    la $s0, vector_x      # Puntero actual X
    la $s1, vector_y      # Puntero actual Y
    lw $t0, const_a       
    lw $t1, const_b       
    lw $t2, tamano        
    
    # Pre-calculamos el l�mite: t2 = direcci�n final de vector_x
    sll $t2, $t2, 2       # t2 = 8 * 4 = 32
    addu $t2, $s0, $t2    # t2 = Direcci�n base + 32

loop:
    # --- 1. Carga de dato ---
    lw $t6, 0($s0)        # Traer X[i]
    
    # --- 2. Planificaci�n (Scheduling) ---
    # Colocamos los incrementos aqu� para separar el 'lw' del 'mul'
    # As� el CPU no se detiene a esperar el dato de la memoria
    addi $s0, $s0, 4      # Mover puntero X a la siguiente posici�n
    addi $s1, $s1, 4      # Mover puntero Y a la siguiente posici�n
    
    # --- 3. Aritm�tica ---
    mul $t7, $t6, $t0     # A * X[i] (El dato ya lleg�, 0 stalls)
    addu $t8, $t7, $t1    # t7 + B
    
    # --- 4. Almacenamiento ---
    sw $t8, -4($s1)       # Guardar en Y[i] (ajuste de -4 por el incremento previo)
    
    # --- 5. Control de Bucle (Eficiente) ---
    bne $s0, $t2, loop    # Un solo salto: �Lleg� el puntero al final?

fin:
    li $v0, 10
    syscall


### 2.2. Justificación Técnica de la Mejora
Explica qué instrucción moviste y por qué colocarla entre el `lw` y el `mul` elimina el riesgo de datos:
> [A. Eliminación del Load-Use Hazard
En el código original, el mul depende directamente del lw anterior.
Se movio los incrementos de los punteros (addi) para que queden justo después del lw.
Resultado: Mientras el procesador espera a que el dato llegue desde la RAM, ejecuta las instrucciones de incremento. Cuando llega al mul, el dato $t6 ya está disponible. Ahorro: 1 ciclo de parada por iteración.

B. Sustitución de Índices por Punteros
El código original hacía sll (multiplicar por 4) y addu (sumar a la base) en cada iteración.
Avanzamos las direcciones de memoria directamente ($s0 = $s0 + 4).
Resultado: Eliminamos 2 instrucciones aritméticas por cada vuelta del bucle.

C. Reducción de Riesgos de Control
El código original usaba un beq al inicio para verificar la salida y un j al final para volver.
Calculamos la dirección límite del vector antes de entrar al bucle y usamos un solo salto condicional bne al final.
Resultado: Menos instrucciones de salto, lo que reduce la probabilidad de vaciar el pipeline por predicciones de salto incorrectas.
]

---

## 3. Comparativa de Resultados

| Métrica | Código Base | Código Optimizado | Mejora (%) |
|---------|-------------|-------------------|------------|
| Ciclos Totales |   94 |      70           |    26      |
| Stalls (Paradas) | 94 |      70           |    26      |
| CPI              |    |                   |            |

---

## 4. Conclusiones
¿Qué impacto tiene la segmentación en el diseño de software de bajo nivel? ¿Es siempre posible eliminar todas las paradas?
> [La segmentacion permite separar la carga de memoria de su uso para que el procesador no se detenga
> No se puede eliminar completamente las paradas se pueden mitigar pero existen limites
> El objetico de la optimizacion es que los ciclos por instruccion esten mas cercanos a 1]
