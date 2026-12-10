# Compilador a Código Intermedio (Flex, Bison y C++)

Compilador desarrollado en **Flex**, **Bison** y **C++** (Grupo **E03** — Yunes Cherqui, Gorka Ituarte y Manex Martin) que traduce programas escritos en un lenguaje imperativo de alto nivel a **código intermedio de tres direcciones**, implementando análisis léxico, sintáctico y generación de código mediante un **Esquema de Traducción Dirigido por la Sintaxis (ETDS / SZIE)** y **backpatching**.

## Características principales

### 1. Análisis Léxico (`tokens.l`)
- **Identificadores y literales:** Reconocimiento de identificadores (`[a-zA-Z](_?[a-zA-Z0-9])*_?`), constantes enteras (`kte_osoko`) y constantes reales (`kte_erreal`) con soporte para notación científica (`e` / `E`).
- **Tipos y palabras reservadas:** Soporte para `int`, `float`, `func`, `main`, `in`, `out`, `if`, `then`, `while`, `forever`, `loop`, `else`, `until`, `exit`, `read`, `println` y `for`.
- **Comentarios:** Soporte para comentarios de una línea (`-- ...`) y comentarios multilínea (`(* ... *)`).

### 2. Análisis Sintáctico y Semántico (`parser.y`)
- **Estructura modular y subprogramas anidados:** Programa principal `func main { ... }` con soporte para declaración de funciones/procedimientos anidados (`func nombre(...)`).
- **Paso de parámetros:** Gestión de parámetros por valor (`in` $\rightarrow$ `val_int` / `val_real`) y por referencia (`out`, `in out` $\rightarrow$ `ref_int` / `ref_real`).
- **Estructuras de control:**
  - Condicionales: `if <expr> then { ... }`
  - Bucles: `while forever { ... }`, `while <expr> loop { ... } else { ... }`, `until <expr> loop { ... }` y `for (id = expr; expr; id = expr) { ... }`
  - Salto de salida de bucle: `exit if <expr>;`
- **Expresiones y precedencia:** Operadores aritméticos (`+`, `-`, `*`, `/`), relacionales (`==`, `/=`, `<`, `>`, `<=`, `>=`) y booleanos con evaluación en cortocircuito (`&&`, `||`, `!`), resolviendo conflictos de precedencia mediante directivas `%left` y `%nonassoc` de Bison.
- **Entrada / Salida:** Instrucciones `read(id);` y `println(expr);`.

### 3. Generación de Código Intermedio
- **Variables temporales:** Generación automática de temporales (`%t1`, `%t2`, ...) para la evaluación de expresiones aritméticas.
- **Backpatching:** Uso de marcadores (`M`, `N`) y listas de referencias pendientes (`true`, `false`, `exit`, `hurrengoa`) para completar dinámicamente las direcciones de salto (`if ... goto`, `goto`).

## Requisitos y compilación

Requiere tener instalados `flex`, `bison` y un compilador de C++ (`g++`).

```bash
# Generar el analizador sintáctico y léxico
bison -d parser.y
flex tokens.l

# Compilar el proyecto
g++ lex.yy.c parser.tab.c *.cpp -o compilador
