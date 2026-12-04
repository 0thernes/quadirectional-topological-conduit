/-
Copyright (c) 2026 Alexander Stephen Donahue.
SPDX-License-Identifier: Apache-2.0
-/
module

public import QuadConduit.TropicalDominance
public import QuadConduit.PackingAndPolya
public import QuadConduit.BBHQuadrupole
public import QuadConduit.RackKinkOrbit
public import QuadConduit.SyntheticCapacity

/-!
# Explicit Non-Vacuity Witnesses (`NonVacuity.lean`)
-/

@[expose] public section

namespace QuadConduit.NonVacuity

open QuadConduit.Tropical
open QuadConduit.BBH
open QuadConduit.RackOrbit

/-- NV1: Non-vacuity of `multistep_same_radius_dominance_all_k` on a concrete `n = 2`, `k = 2`
    two-step boundary insertion. -/
theorem nv_tropical_multistep_dominance_k2 :
    let shiftOut : Fin 2 → Fin 2 → Int := fun _ _ => 0
    let shiftIn : Fin 2 → Fin 2 → Int := fun _ _ => 100
    let U : Fin 2 → Fin 2 → Int := fun r s => if r = s then 0 else -10
    ∃ (θX : Fin 2 → Int) (ψ : Fin 2 → Int),
      IsExactClosure cxWX cxWX ∧
      IsMaxPlusClosure cxWY cxWY ∧
      (∀ j i, dominanceMatrix cxWY cxHY_b j i ≤ dominanceMatrix cxWX cxHX_b j i) ∧
      IsKStepBoundaryFeasible cxWX cxHX_b shiftOut shiftIn U θX ψ ∧
      ∃ θY : Fin 2 → Int, IsKStepBoundaryFeasible cxWY cxHY_b shiftOut shiftIn U θY ψ := by
  let shiftOut : Fin 2 → Fin 2 → Int := fun _ _ => 0
  let shiftIn : Fin 2 → Fin 2 → Int := fun _ _ => 100
  let U : Fin 2 → Fin 2 → Int := fun r s => if r = s then 0 else -10
  let θX : Fin 2 → Int := fun i => if i.val = 0 then 20 else 30
  let ψ : Fin 2 → Int := fun _ => 0
  have hFeasX : IsKStepBoundaryFeasible cxWX cxHX_b shiftOut shiftIn U θX ψ := by
    refine ⟨?_, by decide, by decide, by decide⟩
    unfold IsFeasiblePotential
    decide
  have hDom : ∀ j i : Fin 2, dominanceMatrix cxWY cxHY_b j i ≤ dominanceMatrix cxWX cxHX_b j i := by
    decide
  obtain ⟨θY, hFeasY⟩ := multistep_same_radius_dominance_all_k
    cxWX_exact_closure cxWY_exact_closure.1 hDom shiftOut shiftIn U θX ψ hFeasX
  exact ⟨θX, ψ, cxWX_exact_closure, cxWY_exact_closure.1, hDom, hFeasX, ⟨θY, hFeasY⟩⟩

/-- NV2: Non-vacuity of the BBH topological phase (`γ = 1, lam = 4, S = 5`). -/
theorem nv_bbh_topological_phase_witness :
    (cornerWave 1 4 6 0 0 = 4096) ∧
    (1 * cornerWave 1 4 6 2 1 + 4 * cornerWave 1 4 6 3 1 = 0) ∧
    (1 * cornerWave 1 4 6 2 1 + 4 * cornerWave 1 4 6 2 2 = 0) ∧
    (2 * ((4 - 1) * (4 - 1) * (5 * 5)) ≤
      (4 * 3) * (4 * 3) + (1 * 5 + 4 * (-4)) * (1 * 5 + 4 * (-4)) +
      (4 * 4) * (4 * 4) + (1 * 5 + 4 * 3) * (1 * 5 + 4 * 3)) := by
  decide

/-- NV3: Non-vacuity of `braid_word_zero_interorbit_leakage` on `q4Sharp` with shielded
    sub-bundle `S = {2, 3}` and 3-step braid word `[pos 0, pos 1, neg 0]`. -/
theorem nv_braid_shielding_witness :
    let S : Fin 4 → Prop := fun x => x.val ≥ 2
    let w : List (BraidGen 2) := [BraidGen.pos 0, BraidGen.pos 1, BraidGen.neg 0]
    let s0 : Fin 3 → Fin 4 := fun i => if i.val = 0 then 2 else 3
    OrbitClosed q4Sharp S ∧ (∀ i : Fin 3, S (applyBraidWord q4Sharp w s0 i)) := by
  have hS : OrbitClosed q4Sharp (fun x => x.val ≥ 2) := ⟨by decide, by decide⟩
  have hs0 : ∀ i : Fin 3, (if i.val = 0 then (2 : Fin 4) else 3).val ≥ 2 := by decide
  exact ⟨hS, braid_word_zero_interorbit_leakage q4Sharp hS
    [BraidGen.pos 0, BraidGen.pos 1, BraidGen.neg 0] _ hs0⟩

/-- NV4: Non-vacuity of `kink_orbit_fibre_is_subrack` on `mod2Hom : flipRack4 → flipRack2`. -/
theorem nv_kink_orbit_fibre_nonempty :
    InKinkOrbitFibre mod2Hom 0 (0 : Fin 4) ∧
    InKinkOrbitFibre mod2Hom 0 (flipRack4.op 0 0) := by
  have h0 : InKinkOrbitFibre mod2Hom 0 (0 : Fin 4) := ⟨0, rfl⟩
  exact ⟨h0, (kink_orbit_fibre_is_subrack mod2Hom 0).1 0 0 h0 h0⟩

end QuadConduit.NonVacuity
