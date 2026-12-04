# Venue-Specific AI-Disclosure & Submission Readiness (`docs/VENUE_DISCLOSURES.md`)

**Project:** `quadirectional-topological-conduit` (`v1.0.0`)  
**Playbook Reference:** Defensible Independent AI Research Playbook v1.3, Checklist Items #40 & #43.

## Ordered Publication Sequence (Playbook v1.3)
1. **GitHub Public Release + SLSA Attestation + Software Heritage SWHID** (`https://github.com/0thernes/quadirectional-topological-conduit`, plain unsigned tag `v1.0.0`).
2. **GitHub Pages Observatory & Blueprint** (`https://0thernes.github.io/quadirectional-topological-conduit/`).
3. **Palomar Registry (`submit.palomar-registry.org`):** All 11 Lean files use `module` headers (`max 484 <= 10,000` lines), `Challenge.lean` is `144` lines / `6.7 KiB` (`<= 1,000` lines & `<= 100 KiB`), `comparator.json` and `formalization.yaml` included, `6/6` independent kernels pass with `0` `Classical.choice`. Submit full 40-character release commit SHA (human submission).
4. **DOI Minting (OSF Preprints / Zenodo eligibility check):**
   - **Zenodo Policy Note (Apr 2026):** Zenodo requires human-conducted research where AI is used as a tool rather than the sole source of research. Confirm human eligibility before enabling Zenodo auto-minting; **OSF Preprints** serves as the moderated fallback DOI venue.
   - **No AI authors** are listed in `.zenodo.json`, `CITATION.cff`, or `paper/main.tex`.
5. **Lean Community Outreach (Zulip / Mathlib):** All Zulip messages and any upstream Mathlib PR descriptions must be **written directly by the human author** (Mathlib bans LLM-written Zulip/PR prose and requires explicit `LLM-generated` labeling on AI-assisted PRs).
6. **Peer-Reviewed Venues (e.g., *Quantum*, JFR, ITP/CPP, JOSS, arXiv with endorser):**
   - **JOSS Disclosure:** Tools/versions (`Lean 4.35.0`, `Antigravity/Gemini`), scope (proof drafting, engine implementation, typesetting), human core design decisions and full deterministic verification across 6 independent kernels; all editor/reviewer correspondence written solely by the human author.
7. **`ai.viXra.org` (Strictly Last — Discoverability Copy Only):** Never primary venue or citation of record; upload only final frozen PDF linking primary DOI, ORCID `0009-0006-8168-9648`, GitHub repo, and Blueprint URL.
