# ADR 0003: Vendoring Unmodified MIT Moonlab WASM and QGTL C Sources

- **Status:** Accepted (2026-12-03)
- **Context:** Integrating Tsotchke Moonlab (`6`-qubit statevector simulation) and Tsotchke QGTL (Provost–Vallee quantum geometric tensor) could rely on live remote clones/downloads, breaking offline reproducibility and supply-chain determinism.
- **Decision:** Vendor unmodified MIT-licensed `third_party/moonlab/{moonlab.js, moonlab.wasm}` (v1.2.1) and `third_party/qgtl/{differential_geometry.h, differential_geometry.c}` (plus minimal Apache-2.0 `stub/cblas.h`), record full attribution in `THIRD_PARTY_NOTICES.md`, hash all vendored files in `MANIFEST.sha256`, and explicitly tag all outputs `numerical_approximation`.
- **Consequences:** Full offline deterministic execution of all quantum-geometric benchmarks with cryptographic integrity verification.
