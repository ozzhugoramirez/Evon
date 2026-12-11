# evon_self

Compilador *self-hosted* de **Evon** que genera LLVM IR y compila a binario nativo mediante `clang`.

## Compilar e instalar

## Estado actual

- Condicionales `when` (bloque directo y ramas con `->` y `_`)
- Bucle unificado `for` (infinito, condicional, rangos `..` / `..=`, elemento `for x in col`, índice+elemento `for i, x in col`)
- Funciones con parámetros agrupados y expresión flecha `=>`, además de bloque `start` y encabezados `allow`
- Inferencia de tipos en `let` y `mut`
- Soporte de `struct` (construcción posicional/nombrada y acceso/mutación de campos)

## Roadmap

- Operador pipe `>>` y mejoras en `print`
- Migración progresiva de los módulos internos a la sintaxis nueva