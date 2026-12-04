# Contributing (`CONTRIBUTING.md`)

Thank you for your interest in auditing, replicating, or extending `quadirectional-topological-conduit`.

## How to Contribute

1. **Formal Proof Audits & Extensions (`lean/`):**
   - All Lean 4 modules must target `leanprover/lean4:v4.35.0` with **zero Mathlib**, `autoImplicit = false`, `relaxedAutoImplicit = false`, Palomar `module` headers, and zero forbidden tokens (`sorry`, `admit`, `axiom`, `native_decide`, `unsafe`, `partial`, `implemented_by`, `extern`, `Classical.choice` on headline theorems).
   - Run `uv run python scripts/verify_lean_six_kernels.py` and `uv run python scripts/check_readme_axioms.py` after any proof edit.
2. **Native Engine & Physics Verification (`engines/`):**
   - C11 / C++23 code must compile cleanly under `-Wall -Wextra -Werror` and pass Clang `-fsanitize=undefined -fsanitize-trap=undefined`.
   - Rust code must preserve `#![forbid(unsafe_code)]` and pass `cargo clippy --all-targets -- -D warnings`.
   - Any numerical simulator output must be tagged `"tag": "numerical_approximation"` and stay strictly outside the Lean kernel trust base.
3. **Finding Reports & Independent Refutations:**
   - Classify all findings using the 10-class taxonomy in `.github/labels.tsv` (`bug`, `error`, `issue`, `problem`, `concern`, `dilemma`, `conflict`, `gap`, `hole`, `blindspot`) and file them via `.github/ISSUE_TEMPLATE/`.
4. **Testing & Style:**
   - Run `uv run --with pytest --with pyyaml --with jsonschema pytest -v` and `pwsh -File scripts/Audit-Repo.ps1 -Path .` before committing.
   - Commit straight to `main` (per Build Standard v1.2.0 Rule R1, no mandatory PR hoops or commit signing barriers).

## Licensing

By contributing, you agree that code and Lean proofs are licensed under Apache-2.0 (`LICENSE`) and documentation/figures under CC-BY-4.0 (`LICENSE-DOCS`).
