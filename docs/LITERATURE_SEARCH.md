# Literature Search & Novelty Audit Log (`docs/LITERATURE_SEARCH.md`)

**Date Conducted:** 2026-12-03  
**Scope:** Playbook v1.3 Gold Standard Checklist Item #15 (dated queries across primary literature databases to verify novelty boundaries and prevent rediscovery).

| # | Database / Primary Source | Query / Thread Examined | Date | Verified Finding / Positioning |
|---|---|---|---|---|
| 1 | GitHub (`555tery/quandle-orbit-series`) | Issues `#5`, `#13`, `#14`, `#93`, `#113` | 2026-12-03 | Issue `#113` explicitly left multistep parent-state dominance open; Issue `#5` Tasks 2–4 & 6 and Issue `#13` posed rack kink-orbit fibre subrack closure, naive-fibre counterexample, BCNW Q5.7 sharpness, and Soloviev derived-rack vs. `mpl` separation. All addressed and machine-checked here. |
| 2 | Crossref API (live) | Equal-circle packing in a circle (`Graham1998`, `10.1016/S0012-365X(97)00050-2`) | 2026-12-03 | Verified benchmark radii/densities ($n=2\text{--}30$, $R_{21}$ remains open globally); explicitly preserved global Euclidean $R_{21}$ optimality as open. |
| 3 | Crossref API (live) | Pólya's eigenvalue conjecture (`Polya1961`, `Filonov2023`, `10.1007/s00222-023-01198-1`) | 2026-12-03 | Confirmed proved for tiling domains (Pólya 1961) and Euclidean balls (Filonov et al. 2023), while general non-tiling domains remain open. Our Lean proof strictly targets the square waveguide ($\Lambda \le 300$, Rust $\Lambda \le 10{,}000$). |
| 4 | Crossref API (live) | Higher-order quadrupole topological insulators (`Benalcazar2017`, `Peterson2018`, `SerraGarcia2018`, `Mittal2019`) | 2026-12-03 | Verified exact BBH Clifford model and experimental microwave/phononic/photonic realizations; anchored our unfabricated blueprints directly on published physical platforms. |
| 5 | Crossref API (live) | Racks, quandles, YBE & orbit series (`FennRourke1992`, `Soloviev2000`, `Carter2003`, `Rump2005`, `Bonatto2021`) | 2026-12-03 | Confirmed algebraic definitions and BCNW orbit-series framework; zero-axiom constructive Lean 4.35.0 proofs of universal rack kink automorphism and arbitrary braid-word shielding are novel formalizations. |
| 6 | Crossref API (live) | Synthetic dimensions & quantum capacity (`Rechtsman2013`, `Poletti2014`, `Yuan2018`, `Lustig2019`, `Shannon1956`, `Lovasz1979`, `Bennett2002`, `Provost1980`) | 2026-12-03 | All 21 DOIs live-verified via `scripts/verify_citations.py` (`data/verified_citations.json`, `0` failed, `0` retracted). |
