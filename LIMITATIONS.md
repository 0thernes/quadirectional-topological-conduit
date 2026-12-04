# Limitations and Honest Epistemic Boundaries (`LIMITATIONS.md`)

**Project:** `quadirectional-topological-conduit` (`v1.0.0`)

This document states explicitly what our formal proofs, polyglot engines, and hardware blueprints **do not** prove or achieve.

1. **Discrete Tight-Binding vs. Full 3D Continuum Maxwell / FDTD Physics:**
   - Our Lean 4.35.0 proofs verify exact discrete $\ZZ[i]$ tight-binding BBH Hamiltonians, exact algebraic rack braid-group invariance, exact integer tropical feasibility, and exact rational geometric/modal bounds.
   - Full 3D dispersive electromagnetic Maxwell/FDTD propagation, waveguide bending radiation loss, nonlinear Kerr/Raman cross-phase modulation in $\mathrm{Si}_3\mathrm{N}_4$/TFLN rings, electro-optic drive power, and cryogenic heat-load budgets are **not** formalized in Lean and must be simulated with full-wave solvers prior to foundry tape-out.
2. **Unfabricated Hardware Blueprints:**
   - Blueprint A ($32\,\mu\mathrm{m}$ $\mathrm{Si}_3\mathrm{N}_4$/TFLN BBH prism, $512$ channels, $12.8\,\mathrm{Tbps}$) and Blueprint B ($6\,\mathrm{GHz}$ cryogenic superconducting BBH bus, $93.88\,\mathrm{dB}$ isolation) combine published foundry/cryo platform parameters with our verified tight-binding and Helmholtz calculations, but **have not yet been fabricated or experimentally measured in a laboratory**.
3. **Strong-Disorder & Chiral-Breaking Boundaries:**
   - BBH hinge modes enjoy topological protection only while chiral symmetry $\{\Gamma_5, H\} = 0$ holds and bond disorder remains below the bulk gap. In our pre-registered $K=200$ disorder sweep ($N=6, r=0.25$), protection holds on `200/200` trials for $W \le 0.2\lambda$, declines to `196/200` at $W = 0.4\lambda$, and declines to `168/200` at $W = 0.6\lambda$ as the bulk gap closes toward $0.130\lambda$. On-site diagonal disorder breaks chiral symmetry directly and shifts hinge frequencies out of mid-gap unless trimmed.
4. **Open Mathematical Problems Remain Open:**
   - **Pólya's 1954 Conjecture:** Proved here for the square waveguide (disjoint unit-cell containment for all $\Lambda$, exact rational counting for $\Lambda \le 300$ in Lean and $\Lambda \le 10{,}000$ in safe Rust); the general conjecture for arbitrary non-tiling domains remains **open**.
   - **Optimal Euclidean Circle Packing $R_{21}$:** While Issue `#113` multistep parent-state dominance is sharply settled (positive for all $k \ge 1$ at fixed $b$, refuted across radii $b' \neq b$), certifying global Euclidean optimality of $R_{21}$ remains **open**.
   - **External Mega-Atlases:** `0 / 1,900` grand open problems from external mega-atlases are claimed retired.
5. **Floating-Point Simulators Outside the Lean Kernel Trust Base:**
   - C++23 Jacobi exact diagonalization, finite-difference Helmholtz spectra, vendored MIT Tsotchke Moonlab WASM v1.2.1 (classical CPU statevector simulator, **not** physical quantum hardware), vendored MIT Tsotchke QGTL finite-difference metrics, Eshkol dual numbers, and the QRNG benchmark all use IEEE-754 float64 arithmetic and are explicitly tagged `numerical_approximation`.
6. **Pre-Registered QRNG Null Result & Deviation D1:**
   - Hardware OS-CSPRNG/QRNG seeding conferred zero statistically significant advantage over deterministic PRNG seeding ($p_{\mathrm{Holm}} = 1.000$ under both strict pre-registered target $20.6$ and calibrated Deviation D1 target $20.92$; see [DEVIATIONS.md](DEVIATIONS.md)).
7. **Local Toolchain Scope Notes:**
   - Prebuilt `lean4lean.exe` in local Lean `v4.35.0` reports an incompatible `.olean` header on the toolchain's own `Std.olean`, so six other independent kernels (`lean`, `leanchecker`, `leanchecker-paranoid`, `con-leche --verified`, `con-ron --verified`, `nanoda_bin`) provide full 6-kernel independent verification.
   - Because `leanexport` exports `Init.Classical` when building `Solution.export`, `nanoda_bin.exe` permits `["propext", "Classical.choice", "Quot.sound"]` at the environment level while `VerifyAxioms.lean` and `lean/comparator.json` enforce strictly `["propext", "Quot.sound"]` (**zero `Classical.choice`**) on every single one of our 54 audited project theorems.
