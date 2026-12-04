# ADR 0004: Honest Epistemic Partition & Transparent Deviation D1 Logging

- **Status:** Accepted (2026-12-03)
- **Context:** Combining kernel-checked pure mathematics, floating-point tight-binding/quantum simulations, stochastic QRNG tests, and cleanroom hardware designs creates a risk of blurring verified theorems with unfabricated engineering projections or saturated null tests.
- **Decision:** Enforce an explicit seven-tier epistemic matrix (`CLAIMS.md`, `paper/main.tex` Table 1), pre-register stochastic/quantum protocols in `PREREGISTRATION.md` before execution, preserve the exact saturated strict run (`target = 20.6`) alongside calibrated Deviation D1 (`target = 20.92`) in `DEVIATIONS.md`, and label all hardware specifications explicitly as unfabricated `design_spec`.
- **Consequences:** Complete auditability by hostile external reviewers; zero overclaiming or post-hoc masking.
