# Roadmap (`ROADMAP.md`)

**Current Release:** `v1.0.0` (December 3, 2026) — complete formalization, 6-kernel verification, polyglot engine verification, 15-page AMS-LaTeX preprint, and 11-format archival export.

## Planned Future Work (`v1.1.x` and Beyond)

1. **Full-Wave 3D Photonic & Microwave EM Verification:**
   - Couple the verified discrete BBH prism (`N = 6, 8`, `r = 0.25`) to open-source 3D FDTD (Meep) and finite-element microwave solvers to quantify realistic bending loss, surface-roughness scattering, and Kerr cross-phase modulation in $\mathrm{Si}_3\mathrm{N}_4$/TFLN.
2. **Higher-Order Rack Census (`n = 5` & `n = 6`):**
   - Extend the Zig exhaustive order-$4$ rack census (`114` racks) to order-$5$ and order-$6$ racks via symmetry-broken SAT/constraint solvers to map higher-depth BCNW orbit-series obstructions.
3. **Lean 4 Extension of Euclidean Geometry Bridge:**
   - Formalize exact interval-arithmetic verification of the safe-Rust Euclidean cross-radius counterexample ($b=3.80 \to b'=0.20$) directly inside zero-Mathlib Lean 4 using rational Taylor enclosures for $\arccos$.
4. **External Peer Review & Archival DOI Deposit:**
   - Submit the frozen preprint (`dist/Donahue_2026_quadirectional_topological_conduit.pdf`) for external mathematical and applied-physics peer review, arXiv posting, and Zenodo/Software Heritage archival registration.
