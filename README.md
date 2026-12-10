# Compiler to Intermediate Code (Flex, Bison, and C++)

A compiler developed using **Flex**, **Bison**, and **C++** (Group **E03** — Yunes Cherqui, Gorka Ituarte, and Manex Martin) that translates programs written in a high-level imperative language into **three-address intermediate code**. It implements lexical and syntactic analysis, as well as code generation, using a **Syntax-Directed Translation Scheme (SDTS)** and **backpatching**.

## Key Features

### 1. Lexical Analysis (`tokens.l`)
- **Identifiers and literals:** Recognition of identifiers (`[a-zA-Z](_?[a-zA-Z0-9])*_?`), integer constants (`kte_osoko`), and real constants (`kte_erreal`), including support for scientific notation (`e` / `E`).
- **Types and reserved words:** Support for `int`, `float`, `func`, `main`, `in`, `out`, `if`, `then`, `while`, `forever`, `loop`, `else`, `until`, `exit`, `read`, `println`, and `for`.
- **Comments:** Support for single-line comments (`-- ...`) and multi-line comments (`(* ... *)`).

### 2. Syntactic and Semantic Analysis (`parser.y`)
- **Modular structure and nested subprograms:** A main program `func main { ... }` with support for the declaration of nested functions/procedures (`func name(...)`).
- **Parameter passing:** Handling of parameters by value (`in` $\rightarrow$ `val_int` / `val_real`) and by reference (`out`, `in out` $\rightarrow$ `ref_int` / `ref_real`). - **Control structures:**
- Conditionals: `if <expr> then { ... }`
- Loops: `while forever { ... }`, `while <expr> loop { ... } else { ... }`, `until <expr> loop { ... }`, and `for (id = expr; expr; id = expr) { ... }`
- Loop exit: `exit if <expr>;`
- **Expressions and precedence:** Arithmetic operators (`+`, `-`, `*`, `/`), relational operators (`==`, `/=`, `<`, `>`, `<=`, `>=`), and boolean operators with short-circuit evaluation (`&&`, `||`, `!`); precedence conflicts are resolved using Bison’s `%left` and `%nonassoc` directives.
- **Input/Output:** `read(id);` and `println(expr);` instructions.

### 3. Intermediate Code Generation
- **Temporary variables:** Automatic generation of temporaries (`%t1`, `%t2`, ...) for the evaluation of arithmetic expressions.
- **Backpatching:** Use of markers (`M`, `N`) and lists of pending references (`true`, `false`, `exit`, `hurrengoa`) to dynamically resolve jump addresses (`if ... goto`, `goto`).

## Requirements and Compilation

Requires `flex`, `bison`, and a C++ compiler (`g++`) to be installed.

```bash
# Generate the parser and lexer
bison -d parser.y
flex tokens.l

# Compile the project
g++ lex.yy.c parser.tab.c *.cpp -o compilador
