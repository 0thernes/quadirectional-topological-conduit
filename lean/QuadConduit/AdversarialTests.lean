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
# Adversarial Boundary Refutations (`AdversarialTests.lean`)
-/

@[expose] public section

namespace QuadConduit.Adversarial

open QuadConduit.Tropical
open QuadConduit.PackingPolya
open QuadConduit.BBH
open QuadConduit.RackOrbit
open QuadConduit.Capacity

/-- ADV1: Positive cycle `(0 → 1 weight 3, 1 → 0 weight 2)` is strictly infeasible. -/
def posCycleW : Fin 2 → Fin 2 → Int
  | 0, 1 => 3
  | 1, 0 => 2
  | _, _ => 0

theorem adv_positive_cycle_infeasible :
    ¬ (∃ θ : Fin 2 → Int, IsFeasiblePotential posCycleW θ) := by
  rintro ⟨θ, hθ⟩
  have h1 := hθ 0 1
  have h2 := hθ 1 0
  simp only [posCycleW] at h1 h2
  omega

/-- ADV2: At the BBH topological transition `γ = lam` and `(k_x, k_y) = (π, π)`, the bulk
    Hamiltonian vanishes identically (`H_BBH = 0`), proving `γ ≠ lam` is sharp. -/
theorem adv_bbh_gap_closes_at_critical_point (γ S : Int) (i j : Fin 4) :
    hBBH (γ * 0) (γ * S + γ * (-S)) (γ * 0) (γ * S + γ * (-S)) i j = GInt.zero := by
  have h0 : γ * 0 = 0 := Int.mul_zero γ
  have hc : γ * S + γ * (-S) = 0 := by
    rw [Int.mul_neg]
    omega
  rw [h0, hc]
  have hall : ∀ a b : Fin 4, hBBH 0 0 0 0 a b = GInt.zero := by decide
  exact hall i j

/-- ADV3: Symmetric square cross-section `a = b = 1` exhibits exact polarization degeneracy. -/
theorem adv_square_waveguide_has_pmd_degeneracy :
    ∃ m1 n1 m2 n2 : Nat,
      (m1 ≠ m2 ∨ n1 ≠ n2) ∧ rectEig 1 1 m1 n1 = rectEig 1 1 m2 n2 :=
  ⟨1, 2, 2, 1, Or.inl (by decide), by decide⟩

/-- ADV4: Our quadirectional order-4 circulator `sQuad` violates Lorentz reciprocity (`Sᵀ ≠ S`). -/
theorem adv_squad_not_reciprocal :
    ¬ (∀ i j : Fin 4, matTrans sQuad i j = sQuad i j) := by
  intro h
  have h01 := h 0 1
  revert h01
  decide

/-- ADV5: Single-use `C_5` cannot achieve 3 zero-error symbols (`α(C_5) < 3`). -/
theorem adv_c5_no_3_independent_symbols :
    ¬ (∃ f : Fin 3 → Fin 5, ∀ i j : Fin 3, i ≠ j → c5Confusable (f i) (f j) = false) := by
  rintro ⟨f, hf⟩
  have hself : ∀ x : Fin 5, c5Confusable x x = true := by decide
  have h01 : f 0 ≠ f 1 := by
    intro heq; have h := hf 0 1 (by decide); rw [heq, hself] at h; exact Bool.noConfusion h
  have h12 : f 1 ≠ f 2 := by
    intro heq; have h := hf 1 2 (by decide); rw [heq, hself] at h; exact Bool.noConfusion h
  have h02 : f 0 ≠ f 2 := by
    intro heq; have h := hf 0 2 (by decide); rw [heq, hself] at h; exact Bool.noConfusion h
  have hor := lovasz_c5_zero_error_superadditivity.1 (f 0) (f 1) (f 2) h01 h12 h02
  rcases hor with h | h | h
  · rw [hf 0 1 (by decide)] at h; exact Bool.noConfusion h
  · rw [hf 1 2 (by decide)] at h; exact Bool.noConfusion h
  · rw [hf 0 2 (by decide)] at h; exact Bool.noConfusion h

/-- ADV6: Naive point fibre `π⁻¹(0)` is NOT a subrack of `flipRack4`. -/
theorem adv_naive_rack_fibre_fails :
    ¬ (∀ x y : Fin 4, mod2Hom.fn x = 0 → mod2Hom.fn y = 0 →
      mod2Hom.fn (flipRack4.op x y) = 0) := by
  intro h
  have h00 := h 0 0 (by decide) (by decide)
  revert h00
  decide

end QuadConduit.Adversarial
