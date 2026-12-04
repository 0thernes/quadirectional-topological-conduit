# ADR 0001: Zero-Mathlib, Zero-`Classical.choice` Lean 4.35.0 Formalization

- **Status:** Accepted (2026-12-03)
- **Context:** Formalizing tropical dominance, Pólya's square bound, BBH quadrupole Clifford algebra, rack kink-orbit fibres, and capacity theorems in Lean 4 could import Mathlib (~1.5M lines, heavy dependency on `Classical.choice`), which slows independent kernel replay and obscures the minimal constructive trust base.
- **Decision:** Build the entire `QuadConduit` formalization (`11` modules, `2,143` lines, `88` theorems) with **zero Mathlib dependency**, `autoImplicit = false`, `relaxedAutoImplicit = false`, Palomar `module` headers, and **zero `Classical.choice`** across all `54` audited declarations (strictly within `[propext, Quot.sound]`, with `10` zero-axiom theorems).
- **Consequences:** All six independent Lean kernels (`lean`, `leanchecker`, `leanchecker-paranoid`, `con-leche --verified`, `con-ron --verified`, `nanoda_bin`) replay the entire project in minutes on standard hardware with minimal TCB (`58,465` declarations). Continuum physics/geometry steps that require real analysis stay explicitly outside Lean in verified Rust/C++23/QGTL/Moonlab engines.
