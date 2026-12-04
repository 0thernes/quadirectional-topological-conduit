# Upgrading & Version Policy (`UPGRADING.md`)

`quadirectional-topological-conduit` follows Semantic Versioning (`MAJOR.MINOR.PATCH`) recorded in [`VERSION`](VERSION).

## Current Release (`v1.0.0`)
- Initial frozen research release (`2026-12-03`).
- Lean 4 toolchain pinned to `leanprover/lean4:v4.35.0` (`lean/lean-toolchain`), zero Mathlib.
- Rust dependencies pinned via `engines/rust_certifier/Cargo.lock`; Python environment pinned via `uv.lock`.

## Future Upgrade Guarantees
- **Patch (`1.0.x`):** Documentation clarifications, errata fixes, or CI/script maintenance that do not alter Lean theorem statements or published numerical tables.
- **Minor (`1.x.0`):** Backward-compatible theorem additions, extended numerical sweeps, or new verification targets (existing `Challenge.lean` statement signatures remain unchanged).
- **Major (`2.0.0+`):** Changes to Lean toolchain major release, breaking statement refactors, or schema changes to `data/*.json`.
