# Threat Model (`docs/threat-model.md`)

**System:** `quadirectional-topological-conduit` (offline formal-proof, polyglot computation, and academic publication pipeline).

| STRIDE / Integrity Threat | Attack / Failure Vector | Concrete Mitigation in Repo |
|---|---|---|
| **Spoofing / Provenance Tampering** | Forging author attribution, fake DOIs, or silently modifying frozen PDFs/data after verification. | `MANIFEST.sha256` + `scripts/verify_hashes.py`, live Crossref verification (`21/21` DOIs in `data/verified_citations.json`), `CITATION.cff`, no fabricated credentials. |
| **Tampering (Formal Trust Base)** | Injecting `sorry`, `admit`, `axiom`, `native_decide`, `Classical.choice`, or compiler plugins into Lean proofs; silently diverging `README.md` from `dist/AXIOMS.txt`. | `scripts/verify_lean_six_kernels.py` static token scan + 6 independent kernels (`lean`, `leanchecker`, `leanchecker-paranoid`, `con-leche --verified`, `con-ron --verified`, `nanoda_bin`) + live negative tamper test (`0 = 1 := rfl`) + `scripts/check_readme_axioms.py` byte-for-byte drift check. |
| **Repudiation (HARKing / P-Hacking)** | Post-hoc cherry-picking of disorder or QRNG thresholds after seeing experimental outcomes. | `PREREGISTRATION.md` committed at `f27ac8c` strictly BEFORE running experiments; Deviation D1 logged transparently in `DEVIATIONS.md` alongside unmodified strict output; honest `NULL_CONFIRMED` reporting. |
| **Information Disclosure** | Accidental inclusion of API keys, user PII, or proxy certificates inside git history or release bundles. | Zero secrets/PII needed (`flags.personal_data: false`), `.gitignore` excludes caches and temporary exports, `Audit-Repo.ps1` + secret regex scan across tracked files. |
| **Denial of Service / Memory Corruption** | Integer overflow, UB, or OOB buffer writes in C11 / x86-64 ASM / C++23 / QGTL native engines. | GCC `-Wall -Wextra -Werror`, LLVM-21 Clang `-fsanitize=undefined -fsanitize-trap=undefined` clean pass, Rust `#![forbid(unsafe_code)]`, bounded deterministic loop bounds. |
| **Elevation / Supply-Chain Risk** | Unpinned external library updates silently altering Moonlab/QGTL behavior. | Zero-Mathlib Lean core (`lean-toolchain` pinned to `v4.35.0`), vendored unmodified MIT `third_party/moonlab/` and `third_party/qgtl/` checksummed in `MANIFEST.sha256`, `Cargo.lock` pinned. |
