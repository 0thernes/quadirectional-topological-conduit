# Clean-Machine Replication Guide (`REPLICATION.md`)

**Project:** `quadirectional-topological-conduit` (`v1.0.0`)

Every theorem, computational certificate, quantum simulation, figure, and white-paper PDF in this repository can be reproduced deterministically from source.

## 1. Toolchain Versions (Verified Reference Environment)

| Component | Exact Version | Purpose |
|---|---|---|
| Lean 4 | `leanprover/lean4:v4.35.0` (zero Mathlib) | Formal proofs + 6 independent kernels (`lean`, `leanchecker`, `leanchecker-paranoid`, `con-leche`, `con-ron`, `nanoda_bin`) |
| GCC / G++ / GNU `as` | `16.1.0` (WinLibs MinGW-w64 UCRT) | ISO C11 oracle, x86-64 assembly, static C++23 physics simulator, QGTL C driver |
| LLVM Clang | `21.x` | `-fsanitize=undefined -fsanitize-trap=undefined` C11 sanitizer check |
| Rust / Cargo | `1.94.1` (`#![forbid(unsafe_code)]`) | Euclidean cross-radius counterexample & Pólya/rack certifier |
| Zig | `0.17.1` (`-OReleaseFast`) | Tropical $O(n^2)$ pruning atlas & exhaustive order-$4$ rack census |
| Eshkol | Native LLVM compiler (`eshkol-run`) | Forward-mode dual-number autodiff (`BBH` gap, $\xi$, entanglement) |
| Node.js | `v25.8.2` | Vendored MIT Tsotchke Moonlab WASM v1.2.1 $6$-qubit simulator |
| Python / `uv` | Python `3.13` via `uv` | Verification pipeline, QRNG benchmark, figures, pytest, archival export |
| Tectonic | `0.17.0` | Reproducible AMS-LaTeX PDF build & clean-room arXiv tarball compile |

## 2. Step-by-Step Full Reproduction Commands

> **Windows Bracket-Safety Note:** If your clone path contains brackets (e.g., `[Vibe Coded (AI)]`), pass `-LiteralPath` to PowerShell cmdlets (`Set-Location -LiteralPath ...`).

### Step A — Six-Kernel Independent Lean 4.35.0 Verification
```powershell
uv run python scripts/verify_lean_six_kernels.py
uv run python scripts/check_readme_axioms.py
```
Outputs: `dist/AXIOMS.txt` (54 audited declarations, `0` `Classical.choice`) and `dist/six_kernel_report.json` (`6/6` kernels PASS, live tamper rejection `rc=1`).

### Step B — Polyglot Native Engines (C11, x86-64 ASM, Rust, Zig, C++23)
```powershell
# C11 + x86-64 Assembly differential oracle + Clang-21 UBSan check
gcc -std=c11 -O3 -Wall -Wextra -Werror -c engines/c_oracle/tropical_oracle.c -o engines/c_oracle/tropical_oracle.o
as --64 engines/asm_x64/tropical_rack_x64.s -o engines/asm_x64/tropical_rack_x64.o
gcc -O3 engines/c_oracle/tropical_oracle.o engines/asm_x64/tropical_rack_x64.o -o engines/c_oracle/tropical_oracle.exe
./engines/c_oracle/tropical_oracle.exe data/c_asm_differential.json

# Safe Rust 1.94.1 certifier (zero unsafe, strict clippy)
cargo clippy --manifest-path engines/rust_certifier/Cargo.toml --all-targets -- -D warnings
cargo run --manifest-path engines/rust_certifier/Cargo.toml --release -- data/rust_certificates.json

# Zig 0.17.1 tropical pruning & exhaustive order-4 rack census
zig build-exe engines/zig_tropical/src/main.zig -OReleaseFast --name zig_tropical
./zig_tropical.exe data/zig_tropical_atlas.json

# Static C++23 BBH ED, Helmholtz PMD, BSST capacity, hardware budgets
g++ -std=c++23 -O3 -static -Wall -Wextra -Werror engines/cpp_physics/bbh_conduit_sim.cpp -o engines/cpp_physics/bbh_conduit_sim.exe
./engines/cpp_physics/bbh_conduit_sim.exe data/cpp_physics_results.json
```

### Step C — Eshkol, Tsotchke Moonlab WASM, Tsotchke QGTL, and QRNG Benchmark
```powershell
# Eshkol native LLVM autodiff (ensure CUDA redist DLL directory is on PATH if required by local eshkol-run)
eshkol-run engines/eshkol/conduit_autodiff.esk -o engines/eshkol/conduit_autodiff.exe
./engines/eshkol/conduit_autodiff.exe > data/eshkol_autodiff.txt

# Vendored MIT Tsotchke Moonlab WASM v1.2.1 (Node.js)
node engines/quantum_moonlab/conduit_moonlab.cjs

# Vendored MIT Tsotchke QGTL C differential geometry
gcc -std=c11 -O3 -Wall -Wextra -Werror -Ithird_party/qgtl -Ithird_party/qgtl/stub `
    engines/quantum_qgtl/conduit_qgtl.c third_party/qgtl/differential_geometry.c -lm `
    -o engines/quantum_qgtl/conduit_qgtl.exe
./engines/quantum_qgtl/conduit_qgtl.exe data/qgtl_geometry_results.json

# Pre-registered paired QRNG vs. PRNG benchmark (see PREREGISTRATION.md & DEVIATIONS.md)
uv run python engines/quantum_qrng/qrng_conduit_benchmark.py
```

### Step D — Figures, Citations, AMS-LaTeX White Paper, and Pytest Suite
```powershell
uv run python scripts/verify_citations.py
uv run --with matplotlib --with numpy python scripts/generate_figures.py
Set-Location -LiteralPath paper
tectonic -X compile main.tex --outdir build --keep-intermediates --keep-logs
Set-Location -LiteralPath ..
uv run --with pytest --with pyyaml --with jsonschema pytest -v
pwsh -File scripts/Audit-Repo.ps1 -Path . -Json dist/repo_audit.json -Markdown dist/repo_audit.md
```

### Step E — Clean-Room arXiv Tarball & SHA-256 Hash Audit
```powershell
uv run python scripts/verify_hashes.py
```
Extracting `dist/arxiv_submission.tar.gz` into a fresh empty temporary directory and running `tectonic -X compile main.tex` compiles cleanly with exit code `0` and zero warnings.

## 3. Independent Kernel & Clean-Room Replication Log

| Date | Environment / Independent Verifier | Scope Replicated | Result |
|---|---|---|---|
| 2026-12-03 | `lean.exe` v4.35.0 + `leanchecker.exe --fresh` | All 11 Lean modules (`88` theorems, `54` audited, `0` `Classical.choice`) | **PASS** (`44.1s` / `42.0s`) |
| 2026-12-03 | `leanchecker-paranoid.exe --fresh` | Strict paranoid kernel replay of `Solution` | **PASS** (`51.2s`) |
| 2026-12-03 | `con-leche.exe --verified` (independent Rust kernel) | Full `58,465`-declaration export replay | **PASS** (`18.6s`) |
| 2026-12-03 | `con-ron.exe --verified` (arena Rust kernel) | Full `58,465`-declaration export replay | **PASS** (`11.2s`) |
| 2026-12-03 | `nanoda_bin.exe` (third independent Rust kernel) | Full `59,905`-declaration export replay (`0` TC errors) | **PASS** (`40.6s`) |
| 2026-12-03 | Clean-room `dist/arxiv_submission.tar.gz` temp build | Fresh empty temp dir -> `tectonic -X compile main.tex` | **PASS** (`rc = 0`, `407,965 B`, `0` warnings) |
| 2026-12-03 | LLVM-21 Clang UBSan (`-fsanitize=undefined -fsanitize-trap=undefined`) | Full C11 tropical & rack oracle (`10,000` graphs + `5,000` pairs) | **PASS** (`0` traps) |
