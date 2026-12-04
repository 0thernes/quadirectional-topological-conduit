# AGENTS.md — Canonical Agent Entry Point (`quadirectional-topological-conduit`)

This repository is governed by **Build Standard for LLMs v1.2.0** (`docs/build-standard.md`, `repo.yaml`) and **Defensible Independent AI Research Playbook v1.3**.

## Hard Rules (`R1`–`R8`)
- **R1–R3 (Zero-Friction Velocity):** Commit and push straight to `main`. Never add branch protection, commit/tag signing, git hooks, or blocking coverage/SAST/SBOM gates. CI is strictly informational.
- **R4:** No Dependabot/Renovate auto-PRs, no PR templates, no `.github/copilot-instructions.md`, no `FUNDING.yml`.
- **R6 (Zero Fabrication):** Every theorem count, kernel verdict, timing, benchmark number, and citation must come from a real run of the current code. Label float64 simulations explicitly as `numerical_approximation`.
- **R7 (10-Class Finding Taxonomy):** Classify every audit finding as exactly one of: `bug`, `error`, `issue`, `problem`, `concern`, `dilemma`, `conflict`, `gap`, `hole`, `blindspot`.
- **Legal Hygiene (Playbook v1.3 Finding 1):** Author and copyright holder is **Alexander Stephen Donahue** (`Independent Researcher, Spokane, WA, USA`; ORCID `0009-0006-8168-9648`; `0_0@0thernes.art`). Use `0thernes` strictly as the research lab / GitHub brand handle; never assert `"0thernes LLC"`.

## Canonical One-Word Task Commands
- Windows PowerShell: `pwsh scripts/dev.ps1 <build|test|verify|engines|quantum|figures|paper|audit|demo|verify-hashes>`
- POSIX / Bash: `bash scripts/dev.sh <build|test|verify|engines|quantum|figures|paper|audit|demo|verify-hashes>`
- Make / Just: `make <target>` / `just <target>`

## Verification Trust Base
1. **Zero-Mathlib, Zero-`Classical.choice` Lean 4.35.0 proofs (`lean/`):** Independently replayed across **6 distinct Lean kernels** (`lean`, `leanchecker --fresh`, `leanchecker-paranoid --fresh`, `con-leche --verified`, `con-ron --verified`, `nanoda_bin`) + live negative tamper rejection (`scripts/verify_lean_six_kernels.py`).
2. **Polyglot Differential Oracles (`engines/`):** Zig `0.17.1`, safe Rust `1.94.1` (`#![forbid(unsafe_code)]`), ISO C11 (`-Wall -Wextra -Werror` + UBSan), hand-written x86-64 GNU assembly (`as`), static C++23, and native Eshkol LLVM compiler/runner.
3. **Quantum-Geometric & Statistical Simulations (`engines/quantum_*`):** Vendored MIT Tsotchke Moonlab WASM (`third_party/moonlab/`), vendored MIT Tsotchke QGTL C library (`third_party/qgtl/`), and pre-registered paired QRNG/OS-CSPRNG vs. deterministic PRNG benchmark (`PREREGISTRATION.md`), all explicitly tagged `numerical_approximation`.

## Windows Path Note
The development workspace path `Z:\[Vibe Coded (AI)]\ANTIGRAVITY\Cable Optimizing` contains literal brackets `[...]`. Always pass `-LiteralPath` to PowerShell file cmdlets.
