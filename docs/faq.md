# Frequently Asked Questions (`docs/faq.md`)

**Q1: Does this paper claim to solve Pólya's 1954 conjecture in general or prove optimal Euclidean circle packing at $n=21$?**  
**No.** We constructively prove Pólya's 1954 eigenvalue bound for the square waveguide (unit-cell containment & pairwise disjointness for all $\Lambda \in \mathbb{N}$, exact counting for $\Lambda \le 300$ in Lean 4.35.0 and $\Lambda \le 10{,}000$ in safe Rust) and sharply settle the **open multistep parent-state dominance question** of `555tery/quandle-orbit-series` Issue `#113` (positive for all $k \ge 1$ at fixed boundary radius $b$; refuted across radii $b' \neq b$). Both the general non-tiling Pólya conjecture and global optimality of $R_{21}$ remain open.

**Q2: Are the $\mathrm{Si}_3\mathrm{N}_4$/TFLN photonic BBH prism and $6\,\mathrm{GHz}$ cryogenic superconducting BBH bus physically built?**  
**Not yet.** Both are cleanroom-compatible, simulation-backed analytical design specifications (`design_spec`) built directly on published photonic and microwave BBH quadrupole platforms (Mittal et al. 2019, Peterson et al. 2018, Lustig et al. 2019), not yet fabricated or lab-measured.

**Q3: Did Tsotchke Moonlab WASM run on real quantum hardware?**  
**No.** Vendored MIT Moonlab WASM v1.2.1 executes deterministic IEEE-754 double-precision $6$-qubit statevector simulation on a classical CPU and is tagged `numerical_approximation`.

**Q4: Why does `README.md` embed `#print axioms` verbatim inside HTML comments?**  
`scripts/check_readme_axioms.py` and `tests/test_quad_conduit_suite.py` enforce byte-for-byte zero drift between `README.md` and `dist/AXIOMS.txt` across all 54 audited declarations (`10` zero-axiom, `44` strictly inside `[propext, Quot.sound]`, `0` `Classical.choice`).

**Q5: Why did Experiment 3 (QRNG vs. PRNG) log Deviation D1?**  
The strict pre-registered threshold ($E_{\mathrm{target}} = 20.6$) lay below the exact discrete global minimum ($E^* = 20.915385$), saturating hitting times at `0/40` in both arms even though every trial hit $E^*$ identically. Deviation D1 (`DEVIATIONS.md`) set $E_{\mathrm{target}} = 20.92$ for `40/40` non-saturated hits in both arms; both runs independently confirm `NULL_CONFIRMED` ($p_{\mathrm{Holm}} = 1.000$).
