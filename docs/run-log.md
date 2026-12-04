# Verification Run Log (`docs/run-log.md`)

Chronological log of verified machine runs for `v1.0.0` (2026-12-03, Windows 11 x86-64, ReFS Dev Drive `Z:\`):

| Step | Command / Artifact | Verified Outcome |
|---|---|---|
| 1. Pre-Registration | `git commit f27ac8c` (`PREREGISTRATION.md`) | Committed strictly BEFORE running empirical/quantum benchmarks |
| 2. Lean 4.35.0 Six-Kernel Verification | `scripts/verify_lean_six_kernels.py` -> `dist/six_kernel_report.json`, `dist/AXIOMS.txt` | **6/6 kernels PASS** (`88` thms, `54` audited, `10` zero-axiom, `0` `Classical.choice`, tamper test `rc=1`) |
| 3. ISO C11 + x86-64 ASM + Clang-21 UBSan | `engines/c_oracle/tropical_oracle.exe` -> `data/c_asm_differential.json` | `10,000` graphs + `5,000` multistep + `1,002` racks: `0` mismatches; `CLANG21_UBSAN_TRAP_PASS` |
| 4. Safe Rust 1.94.1 Certifier | `cargo clippy -D warnings` + `rust_certifier.exe` -> `data/rust_certificates.json` | Euclidean $b=3.80 \to b'=0.20$ certified; Pólya $\Lambda \le 10{,}000$ (`0` violations) |
| 5. Zig 0.17.1 Atlas & Census | `zig_tropical.exe` -> `data/zig_tropical_atlas.json` | Pruning `64.50% -> 0.00%`; `331,776` tables -> `114` racks (`0` kink failures) |
| 6. Static C++23 Physics Simulator | `bbh_conduit_sim.exe` -> `data/cpp_physics_results.json` | BBH `93.88 dB` @ `N=8`; `K=200` disorder; Helmholtz `+68.07%` PMD; BSST curves |
| 7. Eshkol Native LLVM Autodiff | `conduit_autodiff.exe` -> `data/eshkol_autodiff.txt` | `dΔ/dr = -2√2`; `dξ/dr: 1.852 -> 16.111`; `dS_L4/dθ(π) = 9.18e-17` |
| 8. Moonlab WASM v1.2.1 (Node) | `conduit_moonlab.cjs` -> `data/moonlab_conduit_results.json` | `200` 6-qubit states (`0.000` err); `2.000` bits; `100.0000%` orbit retention vs `77.19%` |
| 9. QGTL C11 Differential Geometry | `conduit_qgtl.exe` -> `data/qgtl_geometry_results.json` | `120/120` orth (`0.000`); `g_tt=0.25 ± 6.9e-9`; `1,997.89x` BBH peak at `r=1.0000` |
| 10. Pre-Registered QRNG Benchmark | `qrng_conduit_benchmark.py` -> `data/qrng_benchmark_results.json` | Strict + Deviation D1 both confirm `NULL_CONFIRMED` (`p_Holm = 1.000`) |
| 11. Live Crossref DOI Audit | `scripts/verify_citations.py` -> `data/verified_citations.json` | **21/21 DOIs VERIFIED** (`0` failed, `0` retracted) |
| 12. Publication Figures & PDF | `generate_figures.py` + `tectonic` + clean-room tarball check | 4 figs visually inspected; 15-page PDF (`0` warnings, `0` overfull/underfull); clean-room tarball `rc=0` |
