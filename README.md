# AUPL — Achilles Universal Programming Language

A self-hosting, natively compiled systems programming language with zero external runtime, linker, assembler, or virtual machine dependencies.

## Features

- **Native Code Generation**: Emits standalone executables directly:
  - **macOS ARM64 (Apple Silicon)**: Native Mach-O 64-bit executables with embedded SHA-256 ad-hoc `LC_CODE_SIGNATURE` (no external `ld` or `codesign` required).
  - **Linux x86-64**: Native static ELF64 executables.
  - Cross-compilation supported via `--target arm64-macos` or `--target x86_64-linux`.
- **Self-Hosting Compiler**: Written entirely in AUPL ([`compiler/auplc.aupl`](compiler/auplc.aupl)).
- **Raw Machine-Code Binary Bootstrap**: Stage 0 seeds ([`bootstrap/stage0-arm64.bits`](bootstrap/stage0-arm64.bits) and [`bootstrap/stage0-x86_64.bits`](bootstrap/stage0-x86_64.bits)) are stored in ASCII `0`/`1` binary notation and decoded with POSIX `sh` + `perl` via [`bootstrap/seed.sh`](bootstrap/seed.sh).
- **Language Capabilities**:
  - Variables (`let`, `var`), compile-time constants (`const`), primitive types (`i64`, `u8`, `bool`, `ptr`, `void`), hex/decimal/char/string literals.
  - Arithmetic (`+`, `-`, `*`, `/`, `%`, unary `-`), bitwise (`&`, `|`, `^`, `~`, `<<`, `>>`), comparisons (`==`, `!=`, `<`, `<=`, `>`, `>=`), and short-circuit logical operators (`&&`, `||`, `!`).
  - Functions, recursion, mutual recursion, and forward calls.
  - Control flow: `if` / `else if` / `else`, `while`, `break`, `continue`, `return`.
  - Pointers and memory operations: `&var`, `load8`/`store8`, `load32`/`store32`, `load64`/`store64`.
  - Native OS syscalls (`syscall(num, ...)`) and file I/O.

## Quick Install

```sh
curl -fsSL https://hub.mandrusia.tech/AchillesOrg/AUPL/raw/main/install.sh | sh
```

## Quick Start & Reproducible Self-Compilation

```sh
# 1. Decode stage0 compiler from raw machine-code binary notation
sh bootstrap/seed.sh auplc-stage0

# 2. Compile the AUPL compiler using stage0 -> stage1
./auplc-stage0 compiler/auplc.aupl auplc-stage1

# 3. Compile the AUPL compiler using stage1 -> stage2
./auplc-stage1 compiler/auplc.aupl auplc-stage2

# 4. Verify byte-for-byte reproducible self-compilation
cmp auplc-stage0 auplc-stage1
cmp auplc-stage1 auplc-stage2
```

Or run the full bootstrap, self-compilation, cross-compilation, and language test suite:

```sh
sh tests/run_tests.sh
```

## Compiling & CLI Usage

```sh
# Compile an AUPL program
./auplc-stage2 program.aupl program
./program

# Initialize a Git repository with AUPL .gitattributes rules
./auplc-stage2 git init my-project

# View the manual page
man man/aupl.1
```

## Repository Layout

- `bootstrap/seed.sh` — Platform-detecting binary notation decoder.
- `bootstrap/stage0-arm64.bits` — Stage 0 macOS ARM64 Mach-O compiler in raw binary notation.
- `bootstrap/stage0-x86_64.bits` — Stage 0 Linux x86-64 ELF compiler in raw binary notation.
- `compiler/auplc.aupl` — Self-hosting AUPL compiler and `aupl` CLI (including `aupl git init`).
- `man/aupl.1` — Manual page for `aupl`.
- `.gitattributes` — GitHub Linguist override rules mapping `*.aupl` to AUPL.
- `tests/suite.aupl` — Language feature and native file I/O test suite.
- `tests/run_tests.sh` — End-to-end bootstrap, reproducibility, CLI, cross-compile, and test runner.
