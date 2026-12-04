# Pre-Registration Deviations Log (`DEVIATIONS.md`)

**Project:** `quadirectional-topological-conduit` (`v1.0.0`)  
**Pre-Registration Anchor:** [`PREREGISTRATION.md`](PREREGISTRATION.md) (committed prior to running all empirical/quantum benchmarks at commit `f27ac8c`).

In strict compliance with Defensible Independent Research Playbook v1.3 and Build Standard v1.2.0 (`B32`), every departure from the pre-registered protocol is logged transparently below alongside both the unmodified pre-registered output and the calibrated run.

---

## Deviation D1 — Experiment 3 (QRNG vs. PRNG Packing Energy Target Threshold)

- **Date Logged:** December 3, 2026
- **Pre-Registered Specification (`PREREGISTRATION.md`):**
  - Benchmark: 13-disk repulsion energy landscape inside radius $R = 3.0$, $N = 40$ paired trials, budget $40{,}000$ Metropolis/annealing steps per trial, threshold $E_{\mathrm{target}} = 20.6$ for measuring steps-to-target.
- **What Happened Under the Strict Pre-Registered Threshold:**
  - Every single trial in both arms (`40/40` deterministic PRNG Arm A and `40/40` OS-CSPRNG/QRNG Arm B) converged identically to the exact discrete global minimum of the landscape: $E^* = 20.915384615384603$.
  - Because $E_{\mathrm{target}} = 20.6 < E^* = 20.915385$, the hitting-time endpoint saturated at `0/40` hits in both arms (`p_holm_both_endpoints = 1.0`, reported transparently under `strict_preregistered_target_20_6` in `data/qrng_benchmark_results.json`).
- **Calibrated Amendment (Deviation D1):**
  - Set $E_{\mathrm{target}} = 20.92$ (just above the true exact discrete minimum $E^* = 20.915385$) while keeping ALL other pre-registered parameters identical ($N = 40$ paired trials, identical Arm A / Arm B seed protocol, $40{,}000$ step budget, $10{,}000$-resample exact paired sign-flip permutation test, Holm–Bonferroni correction across raw and $\log(1+x)$ scales, bootstrap $95\%$ CIs, Cohen's $d$, Cliff's $\delta$).
- **Calibrated Outcome:**
  - `40/40` non-saturated hits in both arms: Arm A mean `1,069.45` steps (`log1p = 6.4911`) vs. Arm B mean `1,178.55` steps (`log1p = 6.6086`).
  - Raw steps: $p_{\mathrm{perm}} = 0.753$, $p_{\mathrm{Holm}} = 1.000$, Cohen's $d = 0.054$, Cliff's $\delta = 0.108$, $95\%$ CI $[-497.6, +736.3]$.
  - $\log(1+x)$ steps: $p_{\mathrm{perm}} = 0.587$, $p_{\mathrm{Holm}} = 1.000$, Cohen's $d = 0.087$, Cliff's $\delta = 0.108$, $95\%$ CI $[-0.300, +0.517]$.
- **Impact on Conclusion:** **Zero directional change.** Both the strict pre-registered run and the non-saturated Deviation D1 run independently confirm **`NULL_CONFIRMED`** ($p_{\mathrm{Holm}} = 1.000$).
