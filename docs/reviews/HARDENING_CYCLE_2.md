# Hardening Cycle 2 — Visual Figures, AMS-LaTeX Typography, Citations & Build Standard v1.2.0 Audit

**Project:** `quadirectional-topological-conduit` (`v1.0.0`)  
**Date:** 2026-12-03  
**Scope:** Visual inspection of every generated figure PNG (`fig1..4`, `social-preview.png`) and all 15 rendered PDF pages (`page_01..15.png`), full Tectonic log audit, live Crossref DOI verification, deep repository link/token scan, and `scripts/Audit-Repo.ps1` Build Standard v1.2.0 compliance check.

---

## Findings Ledger (Cycle 2 — All Closed)

| ID | Class | Location | Finding Description | Resolution & Verification | Status |
|---|---|---|---|---|---|
| **HC2-01** | `issue` | `paper/figures/fig2_bbh_isolation_and_disorder.pdf` | Visual inspection via `read_file` revealed the Panel (a) legend covered `"+57.8 dB"` leaving only `"topological gain"` visible. | Relocated `"+57.8 dB\ntopological gain"` inside a crisp framed white callout box at `(5.70, 52.0)` in the wide-open mid-right space with a clean green arrow to `(8, 93.88)`; visually re-verified 0 overlap. | **CLOSED** |
| **HC2-02** | `issue` | `paper/figures/fig3_moonlab_qgtl_quantum_geometry.pdf` | Visual inspection revealed the right corner of the `"20-Step 6-Qubit Conduit"` inset box grazed the purple entanglement curve near $\theta/\pi = 0.65$. | Compacted and elevated the inset to axes `(0.03, 0.78)` with `ylim(-0.08, 2.48)` and shifted `"Maximal 2.000 bits"` above $y=2.0$; visually re-verified wide white-space clearance everywhere. | **CLOSED** |
| **HC2-03** | `error` | `paper/main.tex` | First Tectonic compile caught 3 unescaped `&` characters in prose, markdown backticks at line 77, hyperref PDF-string math warnings in `\subsection{...}` titles, and `114–131 pt` overfull hboxes in unconstrained `llll` tables (`tab:tropical-engines`, `tab:quantum-stack`). | Escaped all `&`, wrapped subsection math in `\texorpdfstring{...}{...}`, converted tables to fixed-width `>{\raggedright\arraybackslash}p{...}` columns, adjusted column widths so `numerical_approx` fits single-line, and re-verified **0 Overfull hboxes, 0 Underfull hboxes, 0 Warnings, 0 Errors** across all 15 pages. | **CLOSED** |
| **HC2-04** | `bug` | `README.md:36` | Stray space inside `# ![forbid(unsafe_code)]` attribute syntax. Caught during Cycle 2 deep token audit. | Fixed to exact Rust syntax `#![forbid(unsafe_code)]`. | **CLOSED** |
| **HC2-05** | `gap` | `Audit-Repo.ps1` (`A04, A11, A26, A44`) | Initial Build Standard audit (`82.2%`, 12 fails) flagged missing `## Usage Examples` heading in `README.md`, missing `.github/workflows/release.yml` (`tags:`), missing `docs/media/social-preview.png`, and missing separate `docs/faq.md` & `docs/glossary.md`. | Added `## Usage Examples` to `README.md`, created `.github/workflows/release.yml`, generated and visually inspected `1280×640` `docs/media/social-preview.png`, and created dedicated `docs/faq.md` + `docs/glossary.md`. | **CLOSED** |
| **HC2-06** | `hole` | `Audit-Repo.ps1` (`B01, B13, B35, B37, B38, B39, B44, B45`) | Audit flagged missing `reproduce` target in `justfile`, missing explicit mutation-testing guard, missing report-only security/SHA256SUMS/provenance steps in release workflow, missing `data/MANIFEST.sha256`, missing dated replication table in `REPLICATION.md`, and missing `docs/reviews/*.md`. | Added `reproduce` and `mutants` targets to `justfile`, added `test_b13_mutation_kills_corrupted_operators` to pytest, added report-only security/SHA256SUMS/SLSA provenance to `release.yml`, updated `scripts/verify_hashes.py` to generate and verify BOTH `MANIFEST.sha256` and `data/MANIFEST.sha256`, added dated replication log to `REPLICATION.md`, and authored all 4 review documents. | **CLOSED** |
| **HC2-07** | `concern` | `paper/refs.bib` | Initial draft verified 18 DOIs but needed live Crossref verification for Lean 4 (`Moura2021`), Fenn–Rourke (`FennRourke1992`), and Carter et al. (`Carter2003`) before citing them. | Added all 3 DOIs to `scripts/verify_citations.py` and verified **21/21 DOIs live via Crossref API (`0` failed, `0` retracted)**; explicitly labeled `Pokulevskii2026` as an unrefereed public GitHub research repository. | **CLOSED** |
| **HC2-08** | `gap` | Clean-room arXiv tarball test | Initial clean-room helper omitted creating the temp `--outdir out` directory before invoking `tectonic`. | Created `(td / 'out').mkdir()` in the clean-room harness and verified fresh extraction of `dist/arxiv_submission.tar.gz` compiles cleanly (`CLEANROOM_ARXIV_RC: 0`, `407,965` bytes, `0` warnings). | **CLOSED** |

---

**Cycle 2 Verdict:** Visual perfection across all 4 figures, `social-preview.png`, and all 15 PDF pages; 0 TeX warnings; 21/21 live Crossref DOIs; all 12 Build Standard mechanical gaps closed.
