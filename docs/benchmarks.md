# Benchmarks & Verification Budgets (`docs/benchmarks.md`)

All timings below were measured live on Windows 11 x86-64 (ReFS Dev Drive `Z:\`) on December 3, 2026.

## 1. Six-Kernel Lean 4.35.0 Replay Timings (`dist/six_kernel_report.json`)

| Kernel / Verification Step | Declarations / Scope | Wall Time | Status |
|---|---|---:|---|
| `lean.exe` v4.35.0 (`lake build`) | `11` modules, `88` theorems | `0.18 s` (incr.) / `~11 s` (cold) | PASS |
| `leanchecker.exe --fresh Solution` | Full `Solution` environment | `44.12 s` | PASS |
| `leanchecker.exe --fresh QuadConduit` | Full `QuadConduit` environment | `42.05 s` | PASS |
| `leanchecker-paranoid.exe --fresh Solution` | Strict paranoid kernel mode | `51.16 s` | PASS |
| `leanexport.exe Solution` | `351.9 MB` serialized environment | `12.53 s` | PASS |
| `con-leche.exe --verified` (Rust) | `58,465` declarations | `18.60 s` | PASS |
| `con-ron.exe --verified` (Rust) | `58,465` declarations | `11.22 s` | PASS |
| `nanoda_bin.exe` (Rust) | `59,905` declarations, `0` TC errors | `40.65 s` | PASS |
| Live Negative Tamper Test (`0 = 1 := rfl`) | Kernel rejection check | `0.84 s` | PASS (`rc = 1`) |

## 2. Polyglot Engine Performance & Throughput

| Engine | Workload | Wall Time / Throughput | Verification Outcome |
|---|---|---:|---|
| **ISO C11 (`gcc -O3`)** | `25,000` Floyd–Warshall tropical closures (`n = 16`) | `17.00 ms` (`1.47M closures/s`) | `0` mismatches vs. ASM |
| **x86-64 GNU Assembly** | `25,000` Floyd–Warshall tropical closures (`n = 16`, scalar) | `30.00 ms` (`833K closures/s`) | `0` mismatches vs. C11 |
| **Zig 0.17.1 (`-OReleaseFast`)** | Exhaustive order-$4$ rack scan (`331,776` tables) + pruning | `< 0.5 s` | `114` racks, `0` kink failures |
| **Safe Rust 1.94.1 (`--release`)** | Euclidean witness + Pólya $\Lambda \le 10{,}000$ + order-$3$ racks | `< 0.2 s` | `0` violations |
| **Static C++23 (`g++ -O3 -static`)** | BBH ED (`N=4,6,8`, `K=200` disorder) + Helmholtz + BSST | `~1.8 s` | `93.88 dB` @ `N=8`, `+68.07%` PMD |
| **Moonlab WASM v1.2.1 (Node)** | `200` $6$-qubit states + `20`-step shielding + entropy sweep | `~0.6 s` | `0.000` err; `100.0000%` retention |
| **QGTL C11** | `120` orth pairs + geodesic + `19`-pt BBH $g_{rr}$ sweep | `< 0.2 s` | `0.000` orth; `1,997.89x` peak |
| **Eshkol Native LLVM** | Dual-number BBH + entanglement stationary derivative | `< 0.1 s` | `dΔ/dr = -2√2`, `9.18e-17` |

## 3. Why C11 `-O3` Outperforms Scalar x86-64 Assembly (`17 ms` vs. `30 ms`)
GCC `16.1.0 -O3` auto-vectorizes the inner `j` loop of the `n = 16` max-plus tropical closure using SSE/AVX2 `vpaddq`/`vpmaxsq`-style unrolling, whereas `engines/asm_x64/tropical_rack_x64.s` is deliberately written as a clean, human-auditable scalar reference implementation (`cmp` + `cmovg`) to serve as an independent ABI/assembly differential oracle.
