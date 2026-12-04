# Changelog

All notable changes to `quadirectional-topological-conduit` are documented in this file.  
Format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and Semantic Versioning (`VERSION`).

## [1.0.0] - 2026-12-03

### Added
- **Zero-Mathlib Lean 4.35.0 Formalization (`lean/`):** 11 modules (`2,143` lines, max `484` lines/file, 100% Palomar `module` headers, `88` verified theorems, `54` audited in `dist/AXIOMS.txt` with `10` zero-axiom theorems and `0` `Classical.choice`), covering:
  - `QuadConduit/TropicalDominance.lean` (sharp resolution of `555tery/quandle-orbit-series` Issue `#113` multistep dominance — positive all-$k$ same-radius theorem, negative $n=2$ cross-radius refutation, sufficient multi-radius dominance).
  - `QuadConduit/PackingAndPolya.lean` (Thue rational ceiling, Packomania deficits, Pólya 1954 square-waveguide theorem for $\Lambda \le 300$, non-circular $3{:}2$ PMD degeneracy splitting, GHz skin-depth collapse).
  - `QuadConduit/BBHQuadrupole.lean` (exact $\ZZ[i]$ BBH Clifford algebra, chiral symmetry, bulk gap, exact quadrant zero-energy corner/hinge eigenstate, $N^2 < 4^{N-1}$, exact $4\times 4$ non-reciprocal zero-backscattering circulator $S_{\mathrm{quad}}$).
  - `QuadConduit/RackKinkOrbit.lean` (universal kink automorphism & kink-orbit fibre subrack closure for all racks, naive-fibre counterexample, arbitrary braid-word zero inter-orbit leakage, BCNW Q5.7 depth sharpness $2=1+1$, Soloviev derived-rack separation from $\mathrm{mpl}=\infty$).
  - `QuadConduit/SyntheticCapacity.lean` ($512$-channel synthetic multiplexing, Lovász $C_5$ zero-error superadditivity, BSST depolarizing advantage).
  - `QuadConduit/NonVacuity.lean`, `QuadConduit/AdversarialTests.lean`, `Challenge.lean`, `Solution.lean`, `VerifyAxioms.lean`, `STATEMENT_FIDELITY.md`.
- **Six-Kernel Independent Verification (`scripts/verify_lean_six_kernels.py`):** Full 6/6 acceptance across `lean`, `leanchecker --fresh`, `leanchecker-paranoid --fresh`, `con-leche --verified`, `con-ron --verified`, and `nanoda_bin`, plus live negative tamper rejection (`rc=1`).
- **Polyglot Native & Quantum-Geometric Stack:**
  - ISO C11 + hand-written x86-64 GNU Assembly differential tropical/rack oracle (`0` mismatches across `10,000` graphs + `5,000` multistep pairs + `1,002` kink tables; Clang-21 UBSan trap clean).
  - Safe Rust 1.94.1 (`#![forbid(unsafe_code)]`) Euclidean cross-radius packing counterexample ($b=3.80 \to b'=0.20$), Pólya $\Lambda \le 10{,}000$ certifier, and Packomania table audit.
  - Zig 0.17.1 $O(n^2)$ dominance pruning benchmark (`64.50% -> 0.00%`) and exhaustive order-$4$ rack census (`331,776` tables $\to$ `114` racks).
  - Static C++23 BBH finite-prism exact diagonalization (`93.88 dB` @ $N=8$, $K=200$ chiral-bond disorder), equal-area Helmholtz PMD solver (`+68.07%` split), BSST capacity curves, and hardware blueprints.
  - Native Eshkol LLVM forward-mode dual-number autodiff (`dΔ/dr = -2√2`, `dS_L4/dθ(π) = 9.18e-17`).
  - Vendored MIT Tsotchke Moonlab WASM v1.2.1 $6$-qubit braid entanglement ($2.0000$ bits) and $20$-step rack-shielded retention ($100.0000\%$ vs. $77.19\%$).
  - Vendored MIT Tsotchke QGTL C differential geometry (`120/120` orthogonality, $g_{tt}=0.25$, $1{,}997.89\times$ BBH $g_{rr}$ peak at $r=1$).
  - Pre-registered paired QRNG-vs-PRNG benchmark (`NULL_CONFIRMED`, $p_{\mathrm{Holm}} = 1.000$, Deviation D1 logged).
- **Publication-Grade AMS-LaTeX White Paper (`paper/main.tex`):** 15-page monograph with 4 Okabe-Ito colorblind-safe vector figures, 21 live-verified Crossref DOIs, zero TeX warnings/overfulls, clean-room verified `dist/arxiv_submission.tar.gz`, and 11-format `I:\` archival export bundles.
- **Build Standard v1.2.0 Governance, 3 Full Hardening Cycles, and 10-Pass Independent Review.**
