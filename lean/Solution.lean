/-
Copyright (c) 2026 Alexander Stephen Donahue.
SPDX-License-Identifier: Apache-2.0
-/
module

public import QuadConduit

/-!
# Palomar Verified Solution (`Solution.lean`)

Discharges every single theorem in `Challenge.lean` with ZERO `sorry`, ZERO `admit`,
ZERO `native_decide`, ZERO `Classical.choice`, and ZERO custom axioms!
-/

@[expose] public section

namespace QuadConduit.Challenge

open QuadConduit.Tropical
open QuadConduit.PackingPolya
open QuadConduit.BBH
open QuadConduit.RackOrbit
open QuadConduit.Capacity

theorem tropical_feasibility_contract {n : Nat} (W : Fin (n + 1) → Fin (n + 1) → Int) :
    (∃ θ : Fin (n + 1) → Int, IsFeasiblePotential W θ) ↔
    (∀ i : Fin (n + 1), computeClosure W i i ≤ 0) :=
  tropical_feasibility_iff_diag_nonpos W

theorem multistep_same_radius_dominance_contract {n k : Nat}
    {WX DX WY DY : Fin (n + 1) → Fin (n + 1) → Int}
    {hX hY : Fin (n + 1) → Int}
    (hCX : IsExactClosure WX DX)
    (hCY : IsMaxPlusClosure WY DY)
    (hDom : ∀ j i : Fin (n + 1), dominanceMatrix DY hY j i ≤ dominanceMatrix DX hX j i)
    (shiftOut : Fin (k + 1) → Fin (n + 1) → Int)
    (shiftIn : Fin (n + 1) → Fin (k + 1) → Int)
    (U : Fin (k + 1) → Fin (k + 1) → Int)
    (θX : Fin (n + 1) → Int) (ψ : Fin (k + 1) → Int)
    (hFeasX : IsKStepBoundaryFeasible WX hX shiftOut shiftIn U θX ψ) :
    ∃ θY : Fin (n + 1) → Int, IsKStepBoundaryFeasible WY hY shiftOut shiftIn U θY ψ :=
  multistep_same_radius_dominance_all_k hCX hCY hDom shiftOut shiftIn U θX ψ hFeasX

theorem cross_radius_dominance_refutation_contract :
    IsExactClosure cxWX cxWX ∧
    IsExactClosure cxWY cxWY ∧
    (∀ j i : Fin 2, dominanceMatrix cxWY cxHY_b j i ≤ dominanceMatrix cxWX cxHX_b j i) ∧
    (∃ (θ : Fin 2 → Int) (ψ : Int),
      IsFeasiblePotential cxWX θ ∧
      (∀ j, cxHX_b2 j - cxShiftOut j ≤ θ j - ψ) ∧
      (∀ i, cxHX_b2 i - cxShiftIn i ≤ ψ - θ i)) ∧
    ¬ (∃ (θ : Fin 2 → Int) (ψ : Int),
      IsFeasiblePotential cxWY θ ∧
      (∀ j, cxHY_b2 j - cxShiftOut j ≤ θ j - ψ) ∧
      (∀ i, cxHY_b2 i - cxShiftIn i ≤ ψ - θ i)) :=
  ⟨cross_radius_dominance_refutation.1,
   cross_radius_dominance_refutation.2.1,
   cross_radius_dominance_refutation.2.2.2.2.1,
   cross_radius_dominance_refutation.2.2.2.2.2.2.1,
   cross_radius_dominance_refutation.2.2.2.2.2.2.2⟩

theorem polya_and_noncircular_pmd_contract :
    (∀ Λ : Nat, Λ ≤ 300 → 10000 * squareDirichletCount Λ ≤ 7853 * Λ) ∧
    (rectEig 1 1 1 2 = rectEig 1 1 2 1) ∧
    (rectEig 2 3 1 1 = 13 ∧ rectEig 2 3 1 2 = 25 ∧ rectEig 2 3 2 1 = 40 ∧ rectEig 2 3 1 3 = 45) :=
  ⟨polya_square_exact_all_up_to_300,
   noncircular_rect_splits_pmd_degeneracy.1,
   ⟨noncircular_rect_splits_pmd_degeneracy.2.1,
    noncircular_rect_splits_pmd_degeneracy.2.2.1,
    noncircular_rect_splits_pmd_degeneracy.2.2.2.1,
    noncircular_rect_splits_pmd_degeneracy.2.2.2.2.1⟩⟩

theorem bbh_clifford_and_gap_contract (γ lam cx sx cy sy S : Int)
    (hγ : 0 ≤ γ) (hlam : 0 ≤ lam) (hS : 0 ≤ S)
    (hTx : cx * cx + sx * sx = S * S)
    (hTy : cy * cy + sy * sy = S * S) :
    (∀ a b : Fin 5, ∀ i j : Fin 4,
      antiComm (gammaMat a) (gammaMat b) i j =
      if a = b then matSmul 2 matId i j else matZero i j) ∧
    (2 * ((lam - γ) * (lam - γ) * (S * S)) ≤
      (lam * sy) * (lam * sy) + (γ * S + lam * cy) * (γ * S + lam * cy) +
      (lam * sx) * (lam * sx) + (γ * S + lam * cx) * (γ * S + lam * cx)) :=
  ⟨bbh_clifford_hermitian_and_anticomm.2,
   bbh_bulk_gap_lower_bound γ lam cx sx cy sy S hγ hlam hS hTx hTy⟩

theorem bbh_hinge_mode_and_isolation_contract :
    (∀ (γ lam : Int) (M x y : Nat), x + y + 1 ≤ M →
      γ * cornerWave γ lam M x y + lam * cornerWave γ lam M (x + 1) y = 0 ∧
      γ * cornerWave γ lam M x y + lam * cornerWave γ lam M x (y + 1) = 0) ∧
    (∀ N : Nat, 3 ≤ N → N * N < 4 ^ (N - 1)) :=
  ⟨fun γ lam M x y h => bbh_exact_corner_hinge_zero_mode γ lam M x y h,
   bbh_exponential_beats_algebraic_all_N⟩

theorem quadirectional_scattering_contract :
    (∀ i j : Fin 4, matMul (matDag sQuad) sQuad i j = matId i j) ∧
    (∀ j : Fin 4, sQuad j j = GInt.zero) ∧
    (∀ i j : Fin 4, matMul (matMul sQuad sQuad) (matMul sQuad sQuad) i j = matId i j) ∧
    (∃ i j : Fin 4, matTrans sQuad i j ≠ sQuad i j) :=
  ⟨quadirectional_scattering_unitary_zero_backscatter.1,
   quadirectional_scattering_unitary_zero_backscatter.2.2.1,
   quadirectional_scattering_unitary_zero_backscatter.2.2.2.1,
   quadirectional_scattering_unitary_zero_backscatter.2.2.2.2.2⟩

theorem rack_kink_orbit_fibre_contract {α β : Type} {R : Rack α} {S : Rack β}
    (π : RackHom R S) (b : β) :
    (∀ x y : α, kink R (R.op x y) = R.op (kink R x) (kink R y)) ∧
    (∀ x y : α, InKinkOrbitFibre π b x → InKinkOrbitFibre π b y →
      InKinkOrbitFibre π b (R.op x y) ∧ InKinkOrbitFibre π b (R.invOp x y)) :=
  ⟨(rack_kink_is_automorphism R).1,
   fun x y hx hy => ⟨(kink_orbit_fibre_is_subrack π b).1 x y hx hy,
                     (kink_orbit_fibre_is_subrack π b).2 x y hx hy⟩⟩

theorem braid_word_shielding_contract {α : Type} {m : Nat} (R : Rack α)
    {S : α → Prop} (hS : OrbitClosed R S)
    (w : List (BraidGen m)) (s : Fin (m + 1) → α) (hs : ∀ i, S (s i)) :
    ∀ i, S (applyBraidWord R w s i) :=
  braid_word_zero_interorbit_leakage R hS w s hs

theorem rack_sharpness_and_mpl_separation_contract :
    (orbitDepth q4Sharp 2 = orbitDepth triv2 (q4Proj.fn 2) + orbitDepth triv2 0) ∧
    (∀ a b c : Fin 4,
      let t1 := ybe4L12 a b c
      let t2 := ybe4R23 t1.1 t1.2.1 t1.2.2
      let lhs := ybe4L12 t2.1 t2.2.1 t2.2.2
      let s1 := ybe4R23 a b c
      let s2 := ybe4L12 s1.1 s1.2.1 s1.2.2
      let rhs := ybe4R23 s2.1 s2.2.1 s2.2.2
      lhs = rhs) ∧
    (∀ x y : Fin 4, (∀ z : Fin 4, ybe4Lambda x z = ybe4Lambda y z) →
      (∀ z : Fin 4, ybe4Rho x z = ybe4Rho y z) → x = y) ∧
    (∀ x y : Fin 4, solovievJ (ybe4R (solovievJInv (x, y))) = (y, x)) :=
  ⟨bcnw_q57_sharpness_2_eq_1_plus_1.2.2.2.2.2,
   derived_rack_depth_separates_from_mpl.1,
   derived_rack_depth_separates_from_mpl.2.2.2.2.1,
   derived_rack_depth_separates_from_mpl.2.2.2.2.2⟩

theorem zero_error_superadditivity_and_bsst_contract :
    (∀ a b c : Fin 5, a ≠ b → b ≠ c → a ≠ c →
      c5Confusable a b = true ∨ c5Confusable b c = true ∨ c5Confusable a c = true) ∧
    (∀ i j : Fin 5, i ≠ j →
      c5ProdCodeword i ≠ c5ProdCodeword j ∧
      c5ProdConfusable (c5ProdCodeword i) (c5ProdCodeword j) = false) ∧
    (∀ d : Nat, 1 ≤ d → (d + 1) * (d - 1) = d * d - 1) :=
  ⟨lovasz_c5_zero_error_superadditivity.1,
   lovasz_c5_zero_error_superadditivity.2.2.1,
   bsst_depolarizing_quadratic_advantage⟩

end QuadConduit.Challenge
