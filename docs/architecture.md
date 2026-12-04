# Architecture (`docs/architecture.md`)

`quadirectional-topological-conduit` is organized into four clean verification layers with strict trust-boundary separation:

```mermaid
flowchart LR
  subgraph L1["Layer 1: Formal Trust Base (Lean 4.35.0, 0 Mathlib, 0 Choice)"]
    TD["TropicalDominance.lean"]
    PP["PackingAndPolya.lean"]
    BBH["BBHQuadrupole.lean"]
    RK["RackKinkOrbit.lean"]
    SC["SyntheticCapacity.lean"]
    CH["Challenge.lean / Solution.lean"]
  end
  subgraph L2["Layer 2: 6 Independent Kernels"]
    K1["lean 4.35 + leanchecker + paranoid"]
    K2["con-leche + con-ron + nanoda_bin"]
  end
  subgraph L3["Layer 3: Polyglot Native & Quantum Engines"]
    CASM["C11 + x86-64 ASM Oracle"]
    RUST["Safe Rust 1.94.1 Certifier"]
    ZIG["Zig 0.17.1 Atlas & Census"]
    CPP["Static C++23 BBH / Helmholtz / BSST"]
    QSTACK["Eshkol + Moonlab WASM + QGTL + QRNG"]
  end
  subgraph L4["Layer 4: Publication & Archival Bundles"]
    TEX["AMS-LaTeX 15-Page Preprint (4 Vector Figs)"]
    ARC["11-Format I: SSD Bundles + SHA-256 Manifests"]
  end
  L1 --> L2
  L1 -. "cross-validated by" .-> L3
  L2 --> L4
  L3 --> L4
```

## Trust Boundary Separation
- **Kernel-Verified (`kernel_verified`):** Only Lean 4.35.0 modules checked by all 6 independent kernels and audited in `dist/AXIOMS.txt`. Zero `sorry`, zero `Classical.choice`, zero `native_decide`.
- **Differential & Certified Arithmetic (`diff_verified`, `cert_exact_float`):** ISO C11 vs. x86-64 assembly, safe Rust (`#![forbid(unsafe_code)]`), and exhaustive Zig scans.
- **Numerical Approximation (`numerical_approx`):** Static C++23 Jacobi ED & Helmholtz FD, vendored MIT Moonlab WASM v1.2.1 (CPU statevector), vendored MIT QGTL C differential geometry, native Eshkol LLVM dual numbers, and paired QRNG/PRNG benchmark (`empirical_null`). Never conflated with kernel proofs.
- **Design Specifications (`design_spec`):** Unfabricated $\mathrm{Si}_3\mathrm{N}_4$/TFLN photonic BBH prism and $6\,\mathrm{GHz}$ cryogenic superconducting BBH bus specifications.
