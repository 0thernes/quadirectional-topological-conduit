# Security Policy (`SECURITY.md`)

## Supported Versions

| Version | Supported |
|---|---|
| `1.0.x` (`main`) | Yes |

## Scope & Threat Surface

`quadirectional-topological-conduit` is a standalone, offline mathematical formalization and computational verification repository. It runs no network daemons, stores no personal data, and requires no credentials.

Relevant security and integrity surfaces include:
- **Proof Trust-Base Integrity:** Unauthorized axioms (`sorryAx`, `Classical.choice`, `Lean.trustCompiler`), kernel mismatches, or drift between `README.md` and `dist/AXIOMS.txt`.
- **Native Engine Memory Safety:** C11 / x86-64 assembly / C++23 / Zig / QGTL parsers or buffer handling (mitigated via `-Wall -Wextra -Werror`, LLVM-21 Clang UBSan trap checks, Rust `#![forbid(unsafe_code)]`, and bounded deterministic inputs).
- **Vendored Third-Party Integrity:** Unmodified MIT `third_party/moonlab/` and `third_party/qgtl/` snapshots hashed in `MANIFEST.sha256`.

See [`docs/threat-model.md`](docs/threat-model.md) for the complete STRIDE threat model.

## Reporting a Vulnerability or Integrity Defect

Please report security vulnerabilities or formal-soundness defects privately to **Alexander Stephen Donahue** at `0_0@0thernes.art`. We aim to acknowledge reports within 72 hours and publish verified fixes and errata in `ERRATA.md`.
