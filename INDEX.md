# Repository Index & Table of Contents (`INDEX.md`)

**Project:** `quadirectional-topological-conduit` (`v1.0.0`, December 3, 2026)  
**Author:** Alexander Stephen Donahue (`0_0@0thernes.art`, ORCID `0009-0006-8168-9648`)

## 1. Top-Level Governance & Epistemic Documents
- [README.md](README.md) — Executive overview, 4 visual figures, Quickstart, verbatim `#print axioms`, 6-kernel table
- [CLAIMS.md](CLAIMS.md) — Claim-by-claim epistemic classification matrix (`C01`–`C13`)
- [LIMITATIONS.md](LIMITATIONS.md) — Honest boundaries, unfabricated blueprint scope, strong-disorder cutoff, open problems
- [FALSIFIABILITY.md](FALSIFIABILITY.md) — Exact refutation tests for every claim
- [PREREGISTRATION.md](PREREGISTRATION.md) — Pre-registered hypotheses & statistical plans (committed at `f27ac8c` before runs)
- [DEVIATIONS.md](DEVIATIONS.md) — Pre-registration Deviation D1 (QRNG threshold calibration)
- [REPLICATION.md](REPLICATION.md) — Full clean-machine replication manual
- [CHANGELOG.md](CHANGELOG.md) · [ERRATA.md](ERRATA.md) · [ROADMAP.md](ROADMAP.md) · [VERSION](VERSION)
- [CONTRIBUTING.md](CONTRIBUTING.md) · [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md) · [SECURITY.md](SECURITY.md) · [SUPPORT.md](SUPPORT.md)
- [LICENSE](LICENSE) (Apache-2.0) · [LICENSE-DOCS](LICENSE-DOCS) (CC-BY-4.0) · [NOTICE](NOTICE) · [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) · [CITATION.cff](CITATION.cff) · [.zenodo.json](.zenodo.json) · [UPGRADING.md](UPGRADING.md) · [Dockerfile](Dockerfile)
- [repo.yaml](repo.yaml) · [repo-standard.schema.json](repo-standard.schema.json) · [formalization.yaml](formalization.yaml) · [MANIFEST.sha256](MANIFEST.sha256) · `data/MANIFEST.sha256.{tsr,ots}` · `dist/MANIFEST.sha256.{tsr,ots}`
- [AGENTS.md](AGENTS.md) · [CLAUDE.md](CLAUDE.md) · [GEMINI.md](GEMINI.md) · [llms.txt](llms.txt) · [llms-full.txt](llms-full.txt)

## 2. Lean 4.35.0 Formalization (`lean/`)
- [lean/QuadConduit/TropicalDominance.lean](lean/QuadConduit/TropicalDominance.lean) — Issue #113 multistep same-radius proof, cross-radius refutation, multi-radius dominance (`21` thms)
- [lean/QuadConduit/PackingAndPolya.lean](lean/QuadConduit/PackingAndPolya.lean) — Thue rational ceiling, Packomania deficits, Pólya square $\Lambda \le 300$, $3{:}2$ PMD lift, skin depth (`12` thms)
- [lean/QuadConduit/BBHQuadrupole.lean](lean/QuadConduit/BBHQuadrupole.lean) — $\ZZ[i]$ Clifford algebra, chiral zero mode, $N^2 < 4^{N-1}$, $S_{\mathrm{quad}}$ circulator (`12` thms)
- [lean/QuadConduit/RackKinkOrbit.lean](lean/QuadConduit/RackKinkOrbit.lean) — Universal kink automorphism, kink-orbit fibre subrack, zero braid leakage, BCNW sharpness, MPL separation (`18` thms)
- [lean/QuadConduit/SyntheticCapacity.lean](lean/QuadConduit/SyntheticCapacity.lean) — $512$-channel conduit density, Lovász $C_5$ superadditivity, BSST boost (`4` thms)
- [lean/QuadConduit/NonVacuity.lean](lean/QuadConduit/NonVacuity.lean) (`4` thms) · [lean/QuadConduit/AdversarialTests.lean](lean/QuadConduit/AdversarialTests.lean) (`6` thms)
- [lean/Challenge.lean](lean/Challenge.lean) · [lean/Solution.lean](lean/Solution.lean) (`11` thms) · [lean/VerifyAxioms.lean](lean/VerifyAxioms.lean) · [lean/comparator.json](lean/comparator.json) · [lean/STATEMENT_FIDELITY.md](lean/STATEMENT_FIDELITY.md)

## 3. Polyglot Engines (`engines/`) & Vendored MIT Libraries (`third_party/`)
- [engines/c_oracle/tropical_oracle.c](engines/c_oracle/tropical_oracle.c) + [engines/asm_x64/tropical_rack_x64.s](engines/asm_x64/tropical_rack_x64.s) — C11 vs x86-64 ASM differential oracle
- [engines/rust_certifier/src/main.rs](engines/rust_certifier/src/main.rs) — Safe Rust Euclidean cross-radius & Pólya $\Lambda \le 10^4$ certifier
- [engines/zig_tropical/src/main.zig](engines/zig_tropical/src/main.zig) — Zig $O(n^2)$ pruning decay & exhaustive order-$4$ rack census
- [engines/cpp_physics/bbh_conduit_sim.cpp](engines/cpp_physics/bbh_conduit_sim.cpp) — Static C++23 BBH ED, disorder sweep, Helmholtz PMD, BSST curves
- [engines/eshkol/conduit_autodiff.esk](engines/eshkol/conduit_autodiff.esk) — Native Eshkol LLVM forward-mode dual-number autodiff
- [engines/quantum_moonlab/conduit_moonlab.cjs](engines/quantum_moonlab/conduit_moonlab.cjs) — Vendored MIT Moonlab WASM $6$-qubit braid & shielding simulator
- [engines/quantum_qgtl/conduit_qgtl.c](engines/quantum_qgtl/conduit_qgtl.c) — Vendored MIT QGTL differential geometry driver
- [engines/quantum_qrng/qrng_conduit_benchmark.py](engines/quantum_qrng/qrng_conduit_benchmark.py) — Pre-registered paired QRNG vs PRNG benchmark
- `third_party/moonlab/` & `third_party/qgtl/` — Unmodified MIT vendored libraries

## 4. Paper, Blueprint, Data, Verification Scripts & Audits
- [paper/main.tex](paper/main.tex) · [paper/refs.bib](paper/refs.bib) · `paper/figures/fig1..4.pdf` · [dist/Donahue_2026_quadirectional_topological_conduit.pdf](dist/Donahue_2026_quadirectional_topological_conduit.pdf) · [dist/arxiv_submission.tar.gz](dist/arxiv_submission.tar.gz)
- `blueprint/src/content.tex` · `blueprint/src/web.tex` · `blueprint/README.md`
- `data/*.json` & `data/eshkol_autodiff.txt` · `dist/AXIOMS.txt` · `dist/six_kernel_report.json` · `dist/repo_audit.{json,md}`
- `scripts/`: `verify_lean_six_kernels.py`, `check_readme_axioms.py`, `verify_citations.py`, `generate_figures.py`, `verify_hashes.py`, `export_i_drive_bundles.py`, `Audit-Repo.ps1`, `audit-repo.sh`, `dev.ps1`, `dev.sh`
- [tests/test_quad_conduit_suite.py](tests/test_quad_conduit_suite.py) · [examples/quickstart_demo.py](examples/quickstart_demo.py)
- `docs/`: `architecture.md`, `benchmarks.md`, `build-standard.md`, `configuration.md`, `faq.md`, `glossary.md`, `faq-glossary.md`, `operations.md`, `run-log.md`, `threat-model.md`, `LITERATURE_SEARCH.md`, `EXPORT_CONTROL_SCREEN.md`, `PROVENANCE_LOG.md`, `VENUE_DISCLOSURES.md`, `adr/0001..0004.md`, `reviews/HARDENING_CYCLE_1..3.md`, `reviews/TEN_PASS_REVIEW.md`
- `site/`: `index.html`, `blueprint/index.html` (GitHub Pages Observatory & Blueprint)
