# Formalization Blueprint (`blueprint/`)

This Leanblueprint-compatible dependency graph maps every headline theorem in `paper/main.tex` to its exact verified Lean 4.35.0 declaration in `lean/QuadConduit/`.

- `src/content.tex` — Dependency graph (`\lean{...}`, `\leanok`, `\uses{...}`) across all 5 core modules + Palomar `Challenge.lean` contract.
- `src/web.tex` — Standalone plasTeX / Leanblueprint driver wrapper.
- Every node marked `\leanok` is verified by all 6 independent kernels (`dist/six_kernel_report.json`) with `0` `sorry` and `0` `Classical.choice` (`dist/AXIOMS.txt`).
