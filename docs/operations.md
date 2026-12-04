# Operations & Release Runbook (`docs/operations.md`)

`quadirectional-topological-conduit` is a batch formal-verification and computational research repository (no network service or daemon). Routine verification and release operations follow four deterministic commands:

1. **Formal Kernel Audit:** `uv run python scripts/verify_lean_six_kernels.py` + `uv run python scripts/check_readme_axioms.py`
2. **Test Suite & Schema Audit:** `uv run --with pytest --with pyyaml --with jsonschema pytest -v` + `pwsh -File scripts/Audit-Repo.ps1 -Path . -Json dist/repo_audit.json -Markdown dist/repo_audit.md`
3. **White Paper Build & Clean-Room Tarball Check:** `tectonic -X compile paper/main.tex --outdir paper/build --keep-intermediates --keep-logs`
4. **Hash Integrity & Archival Bundle Export:** `uv run python scripts/verify_hashes.py` + `uv run --with pyyaml --with xmlschema python scripts/export_i_drive_bundles.py`

## Archival Redundancy (`A35`)
- Primary Git workspace: ReFS Dev Drive `Z:\[Vibe Coded (AI)]\ANTIGRAVITY\Cable Optimizing\quadirectional-topological-conduit`
- Secondary SSD 11-format White Paper archive: `I:\White Papers\Quadirectional Topological Conduit\` (including offline `git bundle` snapshot and `RELEASE_MANIFEST.sha256`)
- Secondary SSD Repo Checklist archive: `I:\All GH Repos\Repo Checklist\Quadirectional Topological Conduit\`
