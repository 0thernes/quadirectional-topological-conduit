# Configuration & Environment Guide (`docs/configuration.md`)

## Environment Variables & Paths

| Variable / Setting | Default / Reference Value | Purpose |
|---|---|---|
| `LEAN_TOOLCHAIN` | `leanprover/lean4:v4.35.0` (pinned in `lean/lean-toolchain`) | Exact Lean 4 compiler & kernel suite |
| `SSL_CERT_FILE` | System CA bundle (used by `scripts/verify_citations.py` when querying Crossref API) | TLS verification without disabling certificate validation |
| `PATH` (Eshkol on Windows) | Include `Z:\Tools\cuda-12.9-redist\bin` (for `cudart64_12.dll`) | Required by local `eshkol-run.exe` LLVM runtime |
| `RUSTFLAGS` | None required (`#![forbid(unsafe_code)]` enforced in source) | Zero-unsafe Rust certification |

## Windows PowerShell Bracket-Safety
Because the canonical development path (`Z:\[Vibe Coded (AI)]\ANTIGRAVITY\...`) contains square brackets `[...]`, PowerShell cmdlets interpret `[...]` as wildcard character classes unless `-LiteralPath` is passed. All PowerShell scripts in this repository (`scripts/Audit-Repo.ps1`, `scripts/dev.ps1`) use `-LiteralPath` or `.NET`/`python` `pathlib` safely.

## Non-Secret Design
This repository requires **zero** API keys, tokens, credentials, or `.env` secrets. All builds, Lean proofs, native engines, quantum simulations, figures, and PDF compilation run 100% offline (except optional live Crossref DOI re-verification via `scripts/verify_citations.py`).
