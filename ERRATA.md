# Errata (`ERRATA.md`)

**Project:** `quadirectional-topological-conduit` (`v1.0.0`)

No post-release errata have been issued for `v1.0.0` (released December 3, 2026).

All pre-release bugs, compiler diagnostics, metric-naming fixes, figure overlaps, and LaTeX layout findings identified and resolved during our 3 pre-release hardening cycles are documented in full inside:
- [`docs/reviews/HARDENING_CYCLE_1.md`](docs/reviews/HARDENING_CYCLE_1.md)
- [`docs/reviews/HARDENING_CYCLE_2.md`](docs/reviews/HARDENING_CYCLE_2.md)
- [`docs/reviews/HARDENING_CYCLE_3.md`](docs/reviews/HARDENING_CYCLE_3.md)
- [`docs/reviews/TEN_PASS_REVIEW.md`](docs/reviews/TEN_PASS_REVIEW.md)

To report a mathematical error, proof gap, or reproduction issue, please open a bug report using [`.github/ISSUE_TEMPLATE/bug.yml`](.github/ISSUE_TEMPLATE/bug.yml) or email `0_0@0thernes.art`.

## Corrections & Withdrawal Policy (Playbook v1.3 Item #39)

- **Post-Release Corrections:** Any verified mathematical or empirical defect discovered after `v1.0.0` is logged immediately in this file with exact commit SHA, affected theorem/table, and severity class (`bug`, `error`, `issue`, etc.), followed by a versioned patch/minor release (`v1.0.1` / `v1.1.0`) updating `VERSION`, `CHANGELOG.md`, `paper/main.tex`, and `MANIFEST.sha256`.
- **Withdrawal Plan:** If a fatal unrecoverable flaw were ever discovered in a headline claim, a prominent retraction/withdrawal notice would be posted at the top of `README.md`, `ERRATA.md`, and the GitHub Release notes, and formal withdrawal notices would be filed on any linked preprint archive (note: archives such as OSF Preprints, HAL, and `ai.viXra.org` record public withdrawals rather than silent deletion, preserving the historical scholarly record).
