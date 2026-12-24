# Evon

**Evon** es un lenguaje de programación compilado, minimalista y *self-hosted* que genera **LLVM IR** y produce binarios nativos de alto rendimiento mediante `clang`.

Diseñado con solo **16 palabras clave**, combina la simplicidad sintáctica de los lenguajes modernos con control total de bajo nivel (FFI con C, bloques `raw`, aritmética de punteros, ensamblador inline y compilación *freestanding* `--no-std`).

---

## Ejemplo rápido

```evon
use Studio

const APP_NAME: String = "Evon"
const LIMITE: I64 = 1000
let saldo: I64 = 250

func doble(x: I64) -> I64 => x * 2

func depositar(monto: I64) {
    let nuevo = saldo + monto
    when nuevo <= LIMITE {
        saldo = nuevo
    }
}

start {
    depositar(150)
    let resultado = 10 |> doble

    print("=== {APP_NAME} ===")
    print("Saldo: {saldo} / {LIMITE} | Resultado: {resultado}")

    for i in 1..=3 {
        print("Paso {i}")
    }
    return 0
}
```

---

## Características principales

- **Sintaxis minimalista (16 palabras clave):**
  - **Módulos y entrada:** `use`, `start`
  - **Funciones y datos:** `func`, `let` (mutable por defecto), `const` (inmutable), `return`, `defer`
  - **Control de flujo:** `when`, `for`, `in`, `break`, `continue`
  - **Tipos de usuario:** `struct`, `enum`
  - **Sistemas y bajo nivel:** `extern`, `raw`
- **Compilador *self-hosted* verificable:** escrito íntegramente en Evon, con compilación determinista de punto fijo (`Stage 2 == Stage 3`).
- **Rendimiento nativo:** compila directamente a LLVM IR optimizado (`-O3`) sin máquina virtual ni recolector de basura.
- **Rastreo estructural (`nodes.lock` + `evon fix`):** cada función, tipo y constante mantiene identidad estructural por hash; al renombrar símbolos, el compilador detecta el cambio y permite refactorizar referencias automáticamente con `evon fix`.
- **Control total de sistemas:** tipos numéricos exactos (`I8..I64`, `U8..U128`, `F32`, `F64`, `Decimal`), `sizeof`/`alignof`, `volatile_load`/`volatile_store`, inline `asm`, interoperabilidad directa con C/C++ y soporte *freestanding* (`--no-std`, `--target`).
- **Librería estándar integrada (`std/`):** verificación de integridad mediante `std.lock`, soporte de E/S, strings, archivos, redes, memoria, arenas, matemáticas y colecciones.

---

## Requisitos

- `clang` (LLVM)
- `make`
- macOS o Linux

---

## Compilar e instalar

```bash
# Compilar el compilador e instalarlo en ~/.evon/bin junto con la librería estándar
make build

# Verificar el punto fijo self-hosted (Stage 1 -> Stage 2 -> Stage 3)
make bootstrap
```

Agregá el binario a tu `PATH` si aún no lo hiciste:

```bash
export PATH="$HOME/.evon/bin:$PATH"
```

---

## Uso del CLI

```bash
evon new <proyecto>          # Crea un nuevo proyecto ejecutable
evon new --lib <libreria>    # Crea una nueva librería
evon run [archivo.evon]      # Compila (con caché) y ejecuta
evon build [archivo.evon]    # Compila a binario nativo (--no-std, --target, -o)
evon test [dir] [-v]         # Ejecuta la suite de pruebas (pass_* / fail_*)
evon status                  # Muestra el grafo estructural (.evon/nodes.lock)
evon fix                     # Aplica renombres pendientes en todo el proyecto
evon install                 # Instala una librería local en ~/.evon/lib/pkg
```

---

## Licencia

MIT
