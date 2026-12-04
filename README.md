# Beyond Circles in Circles: Quadirectional Topological Hinge Conduits

[![Standard](https://img.shields.io/badge/Build_Standard-v1.2.0-0072B2.svg)](docs/build-standard.md)
[![Lean 4](https://img.shields.io/badge/Lean-v4.35.0_(0_Mathlib,_0_choice)-009E73.svg)](lean/lakefile.toml)
[![Kernels](https://img.shields.io/badge/Independent_Kernels-6%2F6_PASS-009E73.svg)](dist/six_kernel_report.json)
[![Version](https://img.shields.io/badge/Version-1.0.0-1F2937.svg)](VERSION)
[![License: Code](https://img.shields.io/badge/Code_License-Apache--2.0-blue.svg)](LICENSE)
[![License: Docs](https://img.shields.io/badge/Docs_License-CC--BY--4.0-lightgrey.svg)](LICENSE-DOCS)
[![Peer Review](https://img.shields.io/badge/Peer_Review-Not_Peer_Reviewed-D55E00.svg)](CLAIMS.md)

**Author:** Alexander Stephen Donahue (Independent Researcher, Spokane, WA, USA · ORCID [0009-0006-8168-9648](https://orcid.org/0009-0006-8168-9648) · `0_0@0thernes.art`)  
**Status:** Preprint (`v1.0.0`, December 3, 2026) — **Not peer reviewed**.

> **Executive Summary.** Multi-wire circular cables ("Circles in Circles") are geometrically and physically boxed in by the Thue hexagonal packing ceiling ($\eta < 90.69\%$; $76.12\%$ at $n=21$), $O(n^2)$ combinatorial pruning collapse, GHz copper skin-depth dead metal ($99.74\%\text{--}99.92\%$ wasted cross-section at $10\text{--}100\,\mathrm{GHz}$), circular polarization-mode degeneracy (PMD), and $1/N^2$ crosstalk. This repository formalizes and verifies an end-to-end mathematical and engineering replacement paradigm: a monolithic, non-circular **Quadirectional Topological Hinge Conduit** combining Benalcazar–Bernevig–Hughes (BBH) second-order quadrupole hinge transport, rack/quandle kink-orbit braid shielding, and electro-optic synthetic frequency-comb multiplexing.

---

## Visual Overview

| Figure 1: Packing Deficits, Issue #113 Slope Flip & Zig Pruning | Figure 2: BBH Isolation ($93.9\,\mathrm{dB}$), Disorder & PMD Lift |
| :---: | :---: |
| ![Packing Deficits and Tropical Dominance](docs/media/fig1_packing_vs_topological_conduit.png) | ![BBH Isolation, Disorder, and Helmholtz PMD](docs/media/fig2_bbh_isolation_and_disorder.png) |

| Figure 3: QGTL Critical Peak, Moonlab Braiding & BSST Boost | Figure 4: Conduit Architecture & Six-Kernel Pipeline |
| :---: | :---: |
| ![QGTL Metric, Moonlab Braiding, and BSST](docs/media/fig3_moonlab_qgtl_quantum_geometry.png) | ![Architecture and Six-Kernel Lean Pipeline](docs/media/fig4_architecture_and_six_kernel_pipeline.png) |

---

## Connected Chain of Verified Results

Anchored on Danil Pokulevskii's open research threads in [`555tery/quandle-orbit-series`](https://github.com/555tery/quandle-orbit-series) (Issues `#5`, `#13`, `#14`, `#93`, `#113`), all algebraic, combinatorial, and topological foundations are proved constructively in **zero-Mathlib, zero-`Classical.choice` Lean 4.35.0** (`11` files, `2,143` lines, **`88` verified theorems**, **`54` audited in `dist/AXIOMS.txt`**, **`10` zero-axiom theorems**, **`0` `sorry`**, **`0` custom axioms**) and independently accepted by **6 distinct kernel checkers**:

1. **Sharp Resolution of Issue `#113` Multistep Tropical Dominance (`QuadConduit/TropicalDominance.lean`):**
   - **Positive half (`multistep_same_radius_dominance_all_k`):** Entrywise dominance $A_b(Y) \le A_b(X)$ implies exact $k$-step dominance for **all** $k \ge 1$ at fixed boundary radius $b$, constructively reusing the exact same boundary potentials $\psi$.
   - **Negative half (`cross_radius_dominance_refutation`):** Same-radius dominance fails at a second radius $b' \neq b$ — proved via a minimal $n=2$ tropical Lean witness and certified geometrically in safe Rust (`#![forbid(unsafe_code)]`) for Euclidean unit disks at $b = 3.80 \to b' = 0.20$ ($\max(A_Y - A_X) = -0.4364\,\mathrm{rad}$, $X$ feasible with margin $+5.42\,\mathrm{rad}$, $Y$ infeasible with excess $+0.2146\,\mathrm{rad}$).
   - **Polyglot confirmation:** C11 vs. x86-64 ASM differential oracle (`10,000` graphs, `5,000` multistep pairs, `0` mismatches, Clang-21 UBSan trap pass) and Zig `0.17.1` $O(n^2)$ pruning collapse (`64.50%` at $n=4 \to 0.00\%$ at $n=12$).
2. **Breaking Circular Geometry (`QuadConduit/PackingAndPolya.lean`):**
   - Thue rational bound $\pi/(2\sqrt{3}) < 907/1000 < 1$, finite Packomania deficits ($n=2\text{--}30$), Pólya's 1954 square-waveguide conjecture (unit-cell containment & disjointness for all $\Lambda$, exact counting bound for $\Lambda \le 300$ in Lean and $\Lambda \le 10{,}000$ in safe Rust with max ratio $0.776518 < \pi/4$; general non-tiling Pólya conjecture remains **open**), non-circular $3{:}2$ PMD degeneracy splitting ($13 < 25 < 40 < 45$ in Lean; $+68.07\%$ split vs. $0.00\%$ for circular disks in C++23 Helmholtz), and copper skin-depth collapse ($0.652\,\mu\mathrm{m}$ @ $10\,\mathrm{GHz}$ = $99.74\%$ dead metal).
3. **Quadirectional BBH Topological Hinge Conduits (`QuadConduit/BBHQuadrupole.lean`):**
   - Exact $\ZZ[i]$ Clifford algebra $\{\Gamma_a,\Gamma_b\} = 2\delta_{ab}I_4$, chiral symmetry $\{\Gamma_5, H\} = 0$, bulk gap $E^2 \ge 2(\lambda-\gamma)^2 S^2$, exact quadrant zero-energy corner/hinge eigenstate $\psi_A(x,y) = (-\gamma)^{x+y}\lambda^{M-x-y}$, $N^2 < 4^{N-1}$ for all $N \ge 3$, and exact $4\times 4$ non-reciprocal zero-backscattering circulator $S_{\mathrm{quad}}$ ($S^\dagger S = I_4$, $S_{ii} = 0$, $S^4 = I_4$, $S^\top \neq S$).
   - **C++23 ED (`numerical_approximation`):** Inter-hinge isolation climbs $45.71 \to 69.80 \to 93.88\,\mathrm{dB}$ ($N = 4, 6, 8$, $r=0.25$; $+57.76\,\mathrm{dB}$ over $1/N^2$), pre-registered $K=200$ chiral-bond disorder keeps $200/200$ protected ($<10^{-2}\lambda$) for $W \le 0.2\lambda$ ($196/200$ at $0.4\lambda$, $168/200$ at $0.6\lambda$); **Eshkol LLVM** exact dual-number derivatives ($d\Delta/dr = -2\sqrt{2}$); **Tsotchke QGTL** Fubini–Study metric $1{,}997.89\times$ critical peak at $r = 1.0000$.
4. **Quandle/Rack Kink-Orbit Shielding (`QuadConduit/RackKinkOrbit.lean`):**
   - Directly settles Issues `#5` and `#13` of `555tery/quandle-orbit-series`: universal kink automorphism $\kappa(x) = x \op x$ ($0$ axioms, all arbitrary racks), universal kink-orbit fibre subrack closure vs. explicit $\mathrm{Fin}\, 4 \to \mathrm{Fin}\, 2$ naive-fibre refutation, zero inter-orbit leakage under arbitrary braid words $w \in B_m$ ($0$ axioms), BCNW Q5.7 depth sharpness $2 = 1 + 1$, and Soloviev derived-rack separation from $\mathrm{mpl} = \infty$.
   - **Zig `0.17.1` census:** Exhaustive $331{,}776$-table scan of order-$4$ racks ($114$ labeled racks: $36$ quandles, $78$ non-idempotent racks; $114/114$ kink invariance; depth histogram `[8, 65, 41]`).
   - **Tsotchke Moonlab WASM v1.2.1 (`numerical_approximation`):** $200$ $6$-qubit states ($0.000$ YBE error vs. $0.7913$ tampered control), $\dim Z^2_{\YB}(\mathrm{ybe4R}) = 6$, maximal $2.0000$-bit entanglement at $\theta=\pi$, and $20$-step $6$-qubit rack-shielded retention **$100.0000\%$** ($1.11\times 10^{-16}$ leakage) vs. **$77.19\%$** unshielded circular crosstalk.
5. **Synthetic-Dimension Capacity, Fabricable Blueprints, and Pre-Registered QRNG Null (`QuadConduit/SyntheticCapacity.lean`):**
   - $4 \times 64 \times 2 = 512$ channels inside a $32\,\mu\mathrm{m}$ $\mathrm{Si}_3\mathrm{N}_4$/TFLN BBH prism ($12.8\,\mathrm{Tbps}$ unfabricated analytical specification), Lovász $C_5$ zero-error superadditivity ($\alpha(C_5)=2, \alpha(C_5 \boxtimes C_5) \ge 5$), BSST depolarizing capacity boost ($d+1$: $3\times, 5\times, 17\times$), and pre-registered paired QRNG-vs-PRNG benchmark (`N=40`, `PREREGISTRATION.md` + Deviation D1 in `DEVIATIONS.md`) confirming **`NULL_CONFIRMED`** ($p_{\mathrm{Holm}} = 1.000$).

---

## Quickstart & 60-Second Verification

```powershell
# 1. Inspect the frozen white paper PDF
# dist/Donahue_2026_quadirectional_topological_conduit.pdf

# 2. Run the 5-second interactive summary demo
uv run python examples/quickstart_demo.py

# 3. Verify zero-drift README axioms against dist/AXIOMS.txt
uv run python scripts/check_readme_axioms.py

# 4. Run the full verification & differential pytest suite
uv run --with pytest --with pyyaml --with jsonschema pytest -v

# 5. Audit Build Standard v1.2.0 compliance
pwsh -File scripts/Audit-Repo.ps1 -Path .
```

Full clean-machine replication instructions across all 6 Lean kernels and all polyglot engines live in [REPLICATION.md](REPLICATION.md).

## Usage Examples

```powershell
# Re-run the safe-Rust Euclidean cross-radius counterexample & Polya certifier
cargo run --manifest-path engines/rust_certifier/Cargo.toml --release -- data/rust_certificates.json

# Re-run the C11 vs. x86-64 Assembly differential oracle (10,000 graphs + 5,000 multistep pairs)
./engines/c_oracle/tropical_oracle.exe data/c_asm_differential.json

# Re-run the Zig 0.17.1 O(n^2) pruning decay & exhaustive order-4 rack census (331,776 tables)
./engines/zig_tropical/zig_tropical.exe data/zig_tropical_atlas.json

# Re-run the Tsotchke Moonlab WASM 6-qubit braid & 20-step orbit-shielding simulator
node engines/quantum_moonlab/conduit_moonlab.cjs

# Re-verify all 6 independent Lean 4.35.0 kernels from scratch
uv run python scripts/verify_lean_six_kernels.py
```

---

## Six-Kernel Independent Lean 4.35.0 Verification

| # | Independent Kernel / Audit | Scope / Mode | Result | Wall Time |
|---:|---|---|---|---:|
| 1 | `lean.exe` (`v4.35.0`) | Full `lake build` (`11` files, `88` theorems) | **PASS** | `0.2s` (incr.) |
| 2 | `leanchecker.exe` | `--fresh Solution` / `QuadConduit` | **PASS** | `44.1s` / `42.0s` |
| 3 | `leanchecker-paranoid.exe` | `--fresh Solution` | **PASS** | `51.2s` |
| 4 | `con-leche.exe` (verified Rust) | `--verified` (`58,465` declarations) | **PASS** | `18.6s` |
| 5 | `con-ron.exe` (arena Rust) | `--verified` (`58,465` declarations) | **PASS** | `11.2s` |
| 6 | `nanoda_bin.exe` (independent Rust) | `59,905` declarations, `0` TC errors | **PASS** | `40.6s` |
| — | `VerifyAxioms.lean` | `54` audited theorems (`10` zero-axiom) | **PASS (`0` `Classical.choice`)** | `0.9s` |
| — | Live Negative Tamper Test | Rejects `0 = 1 := rfl` | **PASS (`rc = 1`)** | `0.8s` |
| — | Palomar `Challenge.lean` Contract | `11` statement-only targets | **PASS (`rc = 0`)** | `0.8s` |

### Verbatim `#print axioms` Output (`dist/AXIOMS.txt`)

Verified byte-for-byte against `dist/AXIOMS.txt` by `scripts/check_readme_axioms.py`:

```text
<!-- AXIOMS_START -->
'QuadConduit.Tropical.tropical_feasibility_iff_diag_nonpos' depends on axioms: [propext, Quot.sound]
'QuadConduit.Tropical.oneStep_insertion_feasible_iff' depends on axioms: [propext, Quot.sound]
'QuadConduit.Tropical.multistep_same_radius_dominance_all_k' depends on axioms: [propext, Quot.sound]
'QuadConduit.Tropical.cross_radius_dominance_refutation' depends on axioms: [propext, Quot.sound]
'QuadConduit.Tropical.universal_multiradius_dominance' depends on axioms: [propext, Quot.sound]
'QuadConduit.Tropical.gauge_shift_invariance' depends on axioms: [propext, Quot.sound]
'QuadConduit.PackingPolya.thue_hexagonal_ceiling_rational_bound' does not depend on any axioms
'QuadConduit.PackingPolya.finite_circle_packing_deficits' does not depend on any axioms
'QuadConduit.PackingPolya.isqrt_spec' depends on axioms: [propext, Quot.sound]
'QuadConduit.PackingPolya.polya_square_cell_inside_quarter_disk' depends on axioms: [propext]
'QuadConduit.PackingPolya.polya_unit_cells_disjoint' depends on axioms: [propext, Quot.sound]
'QuadConduit.PackingPolya.polya_square_exact_all_up_to_300' depends on axioms: [propext, Quot.sound]
'QuadConduit.PackingPolya.noncircular_rect_splits_pmd_degeneracy' depends on axioms: [propext, Quot.sound]
'QuadConduit.PackingPolya.skin_depth_area_collapse' depends on axioms: [propext, Quot.sound]
'QuadConduit.PackingPolya.skin_depth_ghz_dead_metal_bound' depends on axioms: [propext, Quot.sound]
'QuadConduit.BBH.bbh_clifford_hermitian_and_anticomm' depends on axioms: [propext]
'QuadConduit.BBH.bbh_chiral_anticommutation' depends on axioms: [propext, Quot.sound]
'QuadConduit.BBH.bbh_hamiltonian_sq_exact' depends on axioms: [propext, Quot.sound]
'QuadConduit.BBH.bbh_bulk_gap_lower_bound' depends on axioms: [propext, Quot.sound]
'QuadConduit.BBH.bbh_exact_corner_hinge_zero_mode' depends on axioms: [propext, Quot.sound]
'QuadConduit.BBH.bbh_exponential_beats_algebraic_all_N' depends on axioms: [propext, Quot.sound]
'QuadConduit.BBH.quadirectional_scattering_unitary_zero_backscatter' depends on axioms: [propext]
'QuadConduit.RackOrbit.rack_kink_left_translation_eq' does not depend on any axioms
'QuadConduit.RackOrbit.rack_kink_is_automorphism' does not depend on any axioms
'QuadConduit.RackOrbit.kink_orbit_fibre_is_subrack' depends on axioms: [propext, Quot.sound]
'QuadConduit.RackOrbit.naive_rack_fibre_not_subrack' depends on axioms: [propext]
'QuadConduit.RackOrbit.braid_word_zero_interorbit_leakage' does not depend on any axioms
'QuadConduit.RackOrbit.bcnw_q57_sharpness_2_eq_1_plus_1' depends on axioms: [propext]
'QuadConduit.RackOrbit.derived_rack_depth_separates_from_mpl' depends on axioms: [propext]
'QuadConduit.Capacity.synthetic_conduit_beats_circular_cable' does not depend on any axioms
'QuadConduit.Capacity.lovasz_c5_zero_error_superadditivity' depends on axioms: [propext]
'QuadConduit.Capacity.bsst_depolarizing_quadratic_advantage' depends on axioms: [propext, Quot.sound]
'QuadConduit.Capacity.bsst_quadirectional_and_4qubit_boosts' does not depend on any axioms
'QuadConduit.Challenge.tropical_feasibility_contract' depends on axioms: [propext, Quot.sound]
'QuadConduit.Challenge.multistep_same_radius_dominance_contract' depends on axioms: [propext, Quot.sound]
'QuadConduit.Challenge.cross_radius_dominance_refutation_contract' depends on axioms: [propext, Quot.sound]
'QuadConduit.Challenge.polya_and_noncircular_pmd_contract' depends on axioms: [propext, Quot.sound]
'QuadConduit.Challenge.bbh_clifford_and_gap_contract' depends on axioms: [propext, Quot.sound]
'QuadConduit.Challenge.bbh_hinge_mode_and_isolation_contract' depends on axioms: [propext, Quot.sound]
'QuadConduit.Challenge.quadirectional_scattering_contract' depends on axioms: [propext]
'QuadConduit.Challenge.rack_kink_orbit_fibre_contract' depends on axioms: [propext, Quot.sound]
'QuadConduit.Challenge.braid_word_shielding_contract' does not depend on any axioms
'QuadConduit.Challenge.rack_sharpness_and_mpl_separation_contract' depends on axioms: [propext]
'QuadConduit.Challenge.zero_error_superadditivity_and_bsst_contract' depends on axioms: [propext, Quot.sound]
'QuadConduit.NonVacuity.nv_tropical_multistep_dominance_k2' depends on axioms: [propext, Quot.sound]
'QuadConduit.NonVacuity.nv_bbh_topological_phase_witness' does not depend on any axioms
'QuadConduit.NonVacuity.nv_braid_shielding_witness' depends on axioms: [propext]
'QuadConduit.NonVacuity.nv_kink_orbit_fibre_nonempty' depends on axioms: [propext, Quot.sound]
'QuadConduit.Adversarial.adv_positive_cycle_infeasible' depends on axioms: [propext, Quot.sound]
'QuadConduit.Adversarial.adv_bbh_gap_closes_at_critical_point' depends on axioms: [propext, Quot.sound]
'QuadConduit.Adversarial.adv_square_waveguide_has_pmd_degeneracy' does not depend on any axioms
'QuadConduit.Adversarial.adv_squad_not_reciprocal' depends on axioms: [propext]
'QuadConduit.Adversarial.adv_c5_no_3_independent_symbols' depends on axioms: [propext]
'QuadConduit.Adversarial.adv_naive_rack_fibre_fails' depends on axioms: [propext]
<!-- AXIOMS_END -->
```

---

## Epistemic Boundaries & Maintenance Status

- **Peer Review Status:** Preprint — **Not peer reviewed**. `0 / 1,900` grand external mega-atlas problems are claimed retired.
- **Explicit Separation of Trust Tiers:** See [CLAIMS.md](CLAIMS.md), [LIMITATIONS.md](LIMITATIONS.md), [FALSIFIABILITY.md](FALSIFIABILITY.md), and [DEVIATIONS.md](DEVIATIONS.md). All float64 C++23, Moonlab WASM, QGTL, Eshkol, and QRNG results are explicitly labeled `numerical_approximation`, and both hardware blueprints are analytical/simulation-backed unfabricated specifications.
- **Maintenance Status:** Actively maintained archival research release (`v1.0.0`). Reproducibility bug reports, independent refutations, and formal proof audits are welcome via [GitHub Issues](.github/ISSUE_TEMPLATE/config.yml) or `0_0@0thernes.art`.
- **Licenses:** Code and Lean 4 proofs under [Apache-2.0](LICENSE); manuscript, documentation, and figures under [CC-BY-4.0](LICENSE-DOCS); vendored MIT snapshots documented in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
