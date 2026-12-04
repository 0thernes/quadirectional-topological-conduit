# FAQ & Glossary (`docs/faq-glossary.md`)

## Frequently Asked Questions

**Q: Does this paper claim to solve Pólya's 1954 conjecture in general or prove optimal Euclidean packing at $n=21$?**  
**No.** We prove Pólya's conjecture constructively for the square waveguide (unit-cell containment for all $\Lambda$, exact counting for $\Lambda \le 300$ in Lean and $\Lambda \le 10{,}000$ in safe Rust) and resolve the **open multistep parent-state dominance question** of `555tery/quandle-orbit-series` Issue `#113` (positive for all $k \ge 1$ at fixed radius $b$; refuted across radii $b' \neq b$). Both the general non-tiling Pólya conjecture and global optimality of $R_{21}$ remain explicitly open.

**Q: Are the photonic $\mathrm{Si}_3\mathrm{N}_4$/TFLN prism and cryogenic $6\,\mathrm{GHz}$ BBH bus physically built?**  
**Not yet.** Both are analytical, simulation-backed, cleanroom-compatible engineering specifications (`design_spec`) built on experimentally demonstrated BBH photonic/microwave platforms (Mittal et al. 2019, Peterson et al. 2018, Lustig et al. 2019), but not yet fabricated or lab-measured.

**Q: Did Moonlab WASM run on real quantum hardware?**  
**No.** Vendored MIT Tsotchke Moonlab WASM v1.2.1 executes exact IEEE-754 double-precision $6$-qubit state-vector simulation on a classical CPU and is explicitly tagged `numerical_approximation`.

**Q: Why did the pre-registered QRNG benchmark log Deviation D1?**  
The pre-registered threshold $E_{\mathrm{target}} = 20.6$ lay below the true discrete global minimum $E^* = 20.915385$, causing $0/40$ threshold crossings in both arms (every trial hit $E^*$ identically). Deviation D1 (`DEVIATIONS.md`) calibrated $E_{\mathrm{target}} = 20.92$ for non-saturated `40/40` hitting times in both arms; both runs independently confirm `NULL_CONFIRMED` ($p_{\mathrm{Holm}} = 1.000$).

---

## Glossary

- **BBH Quadrupole Insulator:** Second-order topological insulator introduced by Benalcazar, Bernevig, and Hughes (*Science* 2017) with quantized bulk quadrupole moment and exponentially localized zero-energy corner/hinge modes protected by chiral symmetry.
- **BCNW Orbit Series Depth:** Length of the canonical orbit-series filtration of a finite rack/quandle (Bonatto–Crans–Nasybullov–Whitney, *J. Algebra* 2021).
- **BSST Theorem:** Bennett–Shor–Smolin–Thapliyal theorem giving the exact entanglement-assisted classical capacity $C_{\mathrm{EA}}$ of a noisy quantum channel, exceeding Holevo capacity $C_{\mathrm{H}}$ by up to $d+1$ for $d$-dimensional depolarizing channels.
- **Kink Map ($\kappa$) & Kink-Orbit Fibre ($F_b^*$):** In any rack $(X,\op)$, $\kappa(x) = x \op x$ is a canonical automorphism with $L_{\kappa(x)} = L_x$. Unlike naive point fibres $f^{-1}(b)$, the kink-orbit fibre $F_b^* = \{x \mid \exists k \in \ZZ,\, f(x) = \kappa^k(b)\}$ is always a subrack.
- **Max-Plus Tropical Closure ($W^*$):** All-pairs longest-path matrix $D$ in the $(\max, +)$ semiring computed by Floyd–Warshall; finite potentials satisfy $\theta_j - \theta_i \ge W_{ij}$ iff $\forall i,\, D_{ii} \le 0$.
- **PMD (Polarization-Mode Degeneracy):** Exact eigenvalue degeneracy ($\lambda_2 = \lambda_3$) of orthogonal modes in symmetric circular or square waveguides, broken ($+68.07\%$) by non-circular $3{:}2$ prisms.
- **QGTL / Fubini–Study Metric ($g_{\mu\nu}$):** Real symmetric part of the Provost–Vallee Quantum Geometric Tensor; peaks sharply ($1{,}997.89\times$) at the BBH topological transition $r = 1$.
- **Quadirectional Circulator ($S_{\mathrm{quad}}$):** $4\times 4$ unitary, strictly zero-backscattering ($S_{ii}=0$), order-$4$ ($S^4 = I_4$), non-reciprocal ($S^\top \neq S$) routing matrix coupling four topological hinges.
