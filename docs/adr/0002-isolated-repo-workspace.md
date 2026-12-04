# ADR 0002: Workspace Isolation inside Subdirectory `quadirectional-topological-conduit`

- **Status:** Accepted (2026-12-03)
- **Context:** During initial workspace inspection of `Z:\[Vibe Coded (AI)]\ANTIGRAVITY\Cable Optimizing`, a concurrent external agent session (`QuadBus`) was observed writing files into the parent directory root.
- **Decision:** Isolate our entire self-contained Git repository, Lean workspace, native engines, data, paper, and build outputs inside `Z:\[Vibe Coded (AI)]\ANTIGRAVITY\Cable Optimizing\quadirectional-topological-conduit` with its own clean `.git` repository on `main`, without touching or colliding with any parent-root files.
- **Consequences:** 100% deterministic git history (including strict pre-registration commit `f27ac8c`), zero cross-session merge conflicts, and clean standalone archival export.
