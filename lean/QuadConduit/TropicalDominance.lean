/-
Copyright (c) 2026 Alexander Stephen Donahue.
SPDX-License-Identifier: Apache-2.0
-/
module

/-!
# Tropical Max-Plus Feasibility and the Multistep Dominance Dichotomy

Machine-checked zero-Mathlib, zero-`Classical.choice` resolution of the multistep
dominance question for equal-circle packing parent-state reduction (Pokulevskii,
`555tery/quandle-orbit-series` Issue #113).
-/

@[expose] public section

namespace QuadConduit.Tropical

/-- Maximum of a function `f : Fin (m + 1) → Int`, computable without `Classical.choice`. -/
def finMax : {m : Nat} → (Fin (m + 1) → Int) → Int
  | 0, f => f ⟨0, Nat.zero_lt_succ 0⟩
  | m + 1, f =>
      let prev := finMax (fun i : Fin (m + 1) => f ⟨i.val, Nat.lt_succ_of_lt i.isLt⟩)
      let last := f ⟨m + 1, Nat.lt_succ_self (m + 1)⟩
      if prev ≤ last then last else prev

theorem le_finMax : {m : Nat} → (f : Fin (m + 1) → Int) → (i : Fin (m + 1)) → f i ≤ finMax f
  | 0, f, ⟨0, _⟩ => Int.le_refl _
  | m + 1, f, ⟨v, hv⟩ => by
      simp only [finMax]
      by_cases hlast : v = m + 1
      · subst hlast
        split
        · exact Int.le_refl _
        · omega
      · have hlt : v < m + 1 := Nat.lt_of_le_of_ne (Nat.le_of_lt_succ hv) hlast
        have ih := le_finMax (fun i : Fin (m + 1) => f ⟨i.val, Nat.lt_succ_of_lt i.isLt⟩) ⟨v, hlt⟩
        split
        · exact Int.le_trans ih (by assumption)
        · exact ih

theorem finMax_le : {m : Nat} → {f : Fin (m + 1) → Int} → {B : Int} →
    (∀ i, f i ≤ B) → finMax f ≤ B
  | 0, f, B, h => h ⟨0, Nat.zero_lt_succ 0⟩
  | m + 1, f, B, h => by
      simp only [finMax]
      have ih := finMax_le (f := fun i : Fin (m + 1) => f ⟨i.val, Nat.lt_succ_of_lt i.isLt⟩)
        (B := B) (fun i => h ⟨i.val, Nat.lt_succ_of_lt i.isLt⟩)
      have hlast := h ⟨m + 1, Nat.lt_succ_self (m + 1)⟩
      split
      · exact hlast
      · exact ih

/-- Maximum over a nonempty product `Fin (k + 1) × Fin (n + 1)`. -/
def finMax2 {k n : Nat} (f : Fin (k + 1) → Fin (n + 1) → Int) : Int :=
  finMax (fun r : Fin (k + 1) => finMax (fun j : Fin (n + 1) => f r j))

theorem le_finMax2 {k n : Nat} (f : Fin (k + 1) → Fin (n + 1) → Int)
    (r : Fin (k + 1)) (j : Fin (n + 1)) : f r j ≤ finMax2 f := by
  unfold finMax2
  have h1 : f r j ≤ finMax (fun j' => f r j') := le_finMax (fun j' => f r j') j
  have h2 : finMax (fun j' => f r j') ≤ finMax (fun r' => finMax (fun j' => f r' j')) :=
    le_finMax (fun r' => finMax (fun j' => f r' j')) r
  exact Int.le_trans h1 h2

theorem finMax2_le {k n : Nat} {f : Fin (k + 1) → Fin (n + 1) → Int} {B : Int}
    (h : ∀ r j, f r j ≤ B) : finMax2 f ≤ B := by
  unfold finMax2
  exact finMax_le (fun r => finMax_le (fun j => h r j))

/-- A potential `θ : Fin n → Int` satisfies the difference constraints `W` iff
    `∀ i j, W i j ≤ θ j - θ i`. -/
def IsFeasiblePotential {n : Nat} (W : Fin n → Fin n → Int) (θ : Fin n → Int) : Prop :=
  ∀ i j : Fin n, W i j ≤ θ j - θ i

/-- `D` is a reflexive max-plus closure of `W`. -/
structure IsMaxPlusClosure {n : Nat} (W D : Fin n → Fin n → Int) : Prop where
  refl : ∀ i : Fin n, 0 ≤ D i i
  ge_weight : ∀ i j : Fin n, W i j ≤ D i j
  tri : ∀ i j k : Fin n, D i j + D j k ≤ D i k

/-- Soundness of closure against any valid potential (least-closure property). -/
def IsExactClosure {n : Nat} (W D : Fin n → Fin n → Int) : Prop :=
  IsMaxPlusClosure W D ∧
  (∀ θ : Fin n → Int, IsFeasiblePotential W θ → IsFeasiblePotential D θ)

/-- Explicit constructive Floyd-Warshall step relaxing through intermediate vertex `p`. -/
def fwStep {n : Nat} (D : Fin n → Fin n → Int) (p : Fin n) : Fin n → Fin n → Int :=
  fun i j =>
    let via := D i p + D p j
    if D i j ≤ via then via else D i j

/-- Base reflexive matrix `max(0, W)` on diagonal and `W` off-diagonal. -/
def initRefl {n : Nat} (W : Fin n → Fin n → Int) : Fin n → Fin n → Int :=
  fun i j => if i = j then (if W i j ≤ 0 then 0 else W i j) else W i j

/-- Compute exact reflexive max-plus closure by iterating Floyd-Warshall over `0 .. n-1`. -/
def fwLoop {n : Nat} : Nat → (Fin n → Fin n → Int) → (Fin n → Fin n → Int)
  | 0, D => D
  | m + 1, D =>
      if h : m < n then
        fwStep (fwLoop m D) ⟨m, h⟩
      else
        fwLoop m D

def computeClosure {n : Nat} (W : Fin n → Fin n → Int) : Fin n → Fin n → Int :=
  fwLoop n (initRefl W)

theorem potential_preserved_initRefl {n : Nat} {W : Fin n → Fin n → Int} {θ : Fin n → Int}
    (hθ : IsFeasiblePotential W θ) : IsFeasiblePotential (initRefl W) θ := by
  intro i j
  unfold initRefl
  split
  · rename_i heq
    subst heq
    split
    · omega
    · exact hθ i i
  · exact hθ i j

theorem potential_preserved_fwStep {n : Nat} {D : Fin n → Fin n → Int} {p : Fin n}
    {θ : Fin n → Int} (hθ : IsFeasiblePotential D θ) :
    IsFeasiblePotential (fwStep D p) θ := by
  intro i j
  unfold fwStep
  dsimp only
  split
  · have h1 := hθ i p
    have h2 := hθ p j
    omega
  · exact hθ i j

theorem potential_preserved_fwLoop {n : Nat} {D : Fin n → Fin n → Int} {θ : Fin n → Int} :
    ∀ m : Nat, IsFeasiblePotential D θ → IsFeasiblePotential (fwLoop m D) θ
  | 0, h => h
  | m + 1, h => by
      simp only [fwLoop]
      split
      · exact potential_preserved_fwStep (potential_preserved_fwLoop m h)
      · exact potential_preserved_fwLoop m h

theorem fwStep_ge_self {n : Nat} (D : Fin n → Fin n → Int) (p i j : Fin n) :
    D i j ≤ fwStep D p i j := by
  unfold fwStep
  dsimp only
  split
  · assumption
  · exact Int.le_refl _

theorem fwStep_ge_via {n : Nat} (D : Fin n → Fin n → Int) (p i j : Fin n) :
    D i p + D p j ≤ fwStep D p i j := by
  unfold fwStep
  dsimp only
  split
  · exact Int.le_refl _
  · omega

theorem fwLoop_step_monotone {n : Nat} (D : Fin n → Fin n → Int) (m : Nat) (i j : Fin n) :
    fwLoop m D i j ≤ fwLoop (m + 1) D i j := by
  change fwLoop m D i j ≤ (if h : m < n then fwStep (fwLoop m D) ⟨m, h⟩ else fwLoop m D) i j
  split
  · exact fwStep_ge_self (fwLoop m D) ⟨m, by assumption⟩ i j
  · exact Int.le_refl _

theorem fwLoop_monotone {n : Nat} (D : Fin n → Fin n → Int) (i j : Fin n) :
    ∀ m : Nat, D i j ≤ fwLoop m D i j
  | 0 => Int.le_refl _
  | m + 1 => Int.le_trans (fwLoop_monotone D i j m) (fwLoop_step_monotone D m i j)

theorem fwStep_preserves_tri {n : Nat} {D : Fin n → Fin n → Int} {p : Fin n}
    (hp : D p p ≤ 0)
    (htri : ∀ q : Fin n, q.val < p.val → ∀ i j : Fin n, D i q + D q j ≤ D i j) :
    ∀ q : Fin n, q.val < p.val + 1 → ∀ i j : Fin n,
      fwStep D p i q + fwStep D p q j ≤ fwStep D p i j := by
  intro q hq i j
  have hDip : fwStep D p i p = D i p := by
    unfold fwStep; dsimp only; split <;> omega
  have hDpj : fwStep D p p j = D p j := by
    unfold fwStep; dsimp only; split <;> omega
  by_cases hqp : q.val = p.val
  · have hqeq : q = p := Fin.ext hqp
    rw [hqeq, hDip, hDpj]
    exact fwStep_ge_via D p i j
  · have hqlt : q.val < p.val := Nat.lt_of_le_of_ne (Nat.le_of_lt_succ hq) hqp
    have h1 := fwStep_ge_self D p i j
    have h2 := fwStep_ge_via D p i j
    have ht_ij := htri q hqlt i j
    have ht_ip := htri q hqlt i p
    have ht_pj := htri q hqlt p j
    have ht_pp := htri q hqlt p p
    unfold fwStep
    dsimp only
    split <;> split <;> omega

theorem fwLoop_tri_when_diag_nonpos {n : Nat} (W : Fin n → Fin n → Int) :
    ∀ m : Nat, m ≤ n →
      (∀ r : Fin n, r.val < m → fwLoop m (initRefl W) r r ≤ 0) →
      ∀ q : Fin n, q.val < m → ∀ i j : Fin n,
        fwLoop m (initRefl W) i q + fwLoop m (initRefl W) q j ≤ fwLoop m (initRefl W) i j
  | 0, _, _, q, hq, _, _ => absurd hq (Nat.not_lt_zero _)
  | m + 1, hm, hdiag, q, hq, i, j => by
      have hmlt : m < n := Nat.lt_of_succ_le hm
      have hprev_diag : ∀ r : Fin n, r.val < m → fwLoop m (initRefl W) r r ≤ 0 := by
        intro r hr
        have hstep := fwLoop_step_monotone (initRefl W) m r r
        have hd := hdiag r (Nat.lt_succ_of_lt hr)
        omega
      have ih := fwLoop_tri_when_diag_nonpos W m (Nat.le_of_lt hmlt) hprev_diag
      have hm_diag : fwLoop m (initRefl W) ⟨m, hmlt⟩ ⟨m, hmlt⟩ ≤ 0 := by
        have hstep := fwLoop_step_monotone (initRefl W) m ⟨m, hmlt⟩ ⟨m, hmlt⟩
        have hd := hdiag ⟨m, hmlt⟩ (Nat.lt_succ_self m)
        omega
      have hstep_eq : fwLoop (m + 1) (initRefl W) = fwStep (fwLoop m (initRefl W)) ⟨m, hmlt⟩ := by
        simp only [fwLoop, hmlt, dite_true]
      rw [hstep_eq]
      exact fwStep_preserves_tri hm_diag ih q hq i j

/-- **Theorem 1.1 (Constructive Tropical Max-Plus Feasibility Equivalence):**
    `W` admits a potential `θ` iff `computeClosure W` has non-positive diagonal. -/
theorem tropical_feasibility_iff_diag_nonpos {n : Nat} (W : Fin (n + 1) → Fin (n + 1) → Int) :
    (∃ θ : Fin (n + 1) → Int, IsFeasiblePotential W θ) ↔
    (∀ i : Fin (n + 1), computeClosure W i i ≤ 0) := by
  constructor
  · rintro ⟨θ, hθ⟩ i
    have hc : IsFeasiblePotential (computeClosure W) θ :=
      potential_preserved_fwLoop (n + 1) (potential_preserved_initRefl hθ)
    have hii := hc i i
    omega
  · intro hdiag
    let D := computeClosure W
    have htri : ∀ i j k : Fin (n + 1), D i j + D j k ≤ D i k := fun i j k =>
      fwLoop_tri_when_diag_nonpos W (n + 1) (Nat.le_refl _) (fun r _ => hdiag r) j j.isLt i k
    have hgeW : ∀ i j : Fin (n + 1), W i j ≤ D i j := by
      intro i j
      have h1 : W i j ≤ initRefl W i j := by
        unfold initRefl
        split
        · split <;> omega
        · exact Int.le_refl _
      exact Int.le_trans h1 (fwLoop_monotone (initRefl W) i j (n + 1))
    refine ⟨fun j => finMax (fun k => D k j), ?_⟩
    intro i j
    dsimp only
    have hbound : ∀ k : Fin (n + 1), D k i + W i j ≤ finMax (fun k' => D k' j) := by
      intro k
      have hstep1 : D k i + W i j ≤ D k i + D i j := by
        have := hgeW i j; omega
      have hstep2 : D k i + D i j ≤ D k j := htri k i j
      have hstep3 : D k j ≤ finMax (fun k' => D k' j) := le_finMax (fun k' => D k' j) k
      omega
    have hmax : finMax (fun k => D k i) ≤ finMax (fun k' => D k' j) - W i j :=
      finMax_le (fun k => by have := hbound k; omega)
    omega

/-- **Theorem 1.2 (Exact One-Step Boundary Insertion Criterion):**
    Inserting a single vertex with outgoing `wOut` and incoming `wIn` into an exact closure
    `(W, D)` is feasible iff `∀ j i, wOut j + D j i + wIn i ≤ 0`. -/
theorem oneStep_insertion_feasible_iff {n : Nat}
    {W D : Fin (n + 1) → Fin (n + 1) → Int}
    (hC : IsExactClosure W D)
    (wOut wIn : Fin (n + 1) → Int) :
    (∃ (θ : Fin (n + 1) → Int) (ψ : Int),
      IsFeasiblePotential W θ ∧
      (∀ j, wOut j ≤ θ j - ψ) ∧
      (∀ i, wIn i ≤ ψ - θ i)) ↔
    (∀ j i : Fin (n + 1), wOut j + D j i + wIn i ≤ 0) := by
  constructor
  · rintro ⟨θ, ψ, hW, hOut, hIn⟩ j i
    have hD := hC.2 θ hW j i
    have h1 := hOut j
    have h2 := hIn i
    omega
  · intro hA
    refine ⟨fun a => finMax (fun j => wOut j + D j a), 0, ?_, ?_, ?_⟩
    · intro a b
      dsimp only
      have hbound : ∀ j : Fin (n + 1), (wOut j + D j a) + W a b ≤ finMax (fun j' => wOut j' + D j' b) := by
        intro j
        have h1 : W a b ≤ D a b := hC.1.ge_weight a b
        have h2 : D j a + D a b ≤ D j b := hC.1.tri j a b
        have h3 : wOut j + D j b ≤ finMax (fun j' => wOut j' + D j' b) :=
          le_finMax (fun j' => wOut j' + D j' b) j
        omega
      have hmax : finMax (fun j => wOut j + D j a) ≤ finMax (fun j' => wOut j' + D j' b) - W a b :=
        finMax_le (fun j => by have := hbound j; omega)
      omega
    · intro j
      dsimp only
      have hrefl : 0 ≤ D j j := hC.1.refl j
      have hle : wOut j + D j j ≤ finMax (fun j' => wOut j' + D j' j) :=
        le_finMax (fun j' => wOut j' + D j' j) j
      omega
    · intro i
      dsimp only
      have hmax : finMax (fun j => wOut j + D j i) ≤ -wIn i :=
        finMax_le (fun j => by have := hA j i; omega)
      omega

/-- Pokulevskii's one-step dominance matrix `A(j, i) = h j + D j i + h i` at fixed radius `b`. -/
def dominanceMatrix {n : Nat} (D : Fin n → Fin n → Int) (h : Fin n → Int)
    (j i : Fin n) : Int :=
  h j + D j i + h i

/-- A `k`-step same-radius boundary extension feasibility predicate. -/
def IsKStepBoundaryFeasible {n k : Nat}
    (W : Fin n → Fin n → Int) (h : Fin n → Int)
    (shiftOut : Fin k → Fin n → Int) (shiftIn : Fin n → Fin k → Int)
    (U : Fin k → Fin k → Int)
    (θ : Fin n → Int) (ψ : Fin k → Int) : Prop :=
  IsFeasiblePotential W θ ∧
  (∀ r j, h j - shiftOut r j ≤ θ j - ψ r) ∧
  (∀ i s, h i - shiftIn i s ≤ ψ s - θ i) ∧
  (∀ r s, U r s ≤ ψ s - ψ r)

/-- **Theorem 1.3A (Positive Half of Issue #113 Open Question — Exact `k`-Step Same-Radius
    Multistep Dominance for ALL `k ≥ 1`):** -/
theorem multistep_same_radius_dominance_all_k {n k : Nat}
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
    ∃ θY : Fin (n + 1) → Int, IsKStepBoundaryFeasible WY hY shiftOut shiftIn U θY ψ := by
  have hPsiBridge : ∀ (r s : Fin (k + 1)) (j i : Fin (n + 1)),
      (hY j - shiftOut r j) + DY j i + (hY i - shiftIn i s) ≤ ψ s - ψ r := by
    intro r s j i
    have h1 : hX j - shiftOut r j ≤ θX j - ψ r := hFeasX.2.1 r j
    have h2 : DX j i ≤ θX i - θX j := hCX.2 θX hFeasX.1 j i
    have h3 : hX i - shiftIn i s ≤ ψ s - θX i := hFeasX.2.2.1 i s
    have h4 : hY j + DY j i + hY i ≤ hX j + DX j i + hX i := hDom j i
    omega
  refine ⟨fun a => finMax2 (fun r j => ψ r + (hY j - shiftOut r j) + DY j a),
    ?_, ?_, ?_, hFeasX.2.2.2⟩
  · intro a b
    dsimp only
    have hbound : ∀ (r : Fin (k + 1)) (j : Fin (n + 1)),
        (ψ r + (hY j - shiftOut r j) + DY j a) + WY a b ≤
        finMax2 (fun r' j' => ψ r' + (hY j' - shiftOut r' j') + DY j' b) := by
      intro r j
      have h1 : WY a b ≤ DY a b := hCY.ge_weight a b
      have h2 : DY j a + DY a b ≤ DY j b := hCY.tri j a b
      have h3 := le_finMax2 (fun r' j' => ψ r' + (hY j' - shiftOut r' j') + DY j' b) r j
      omega
    have hmax : finMax2 (fun r j => ψ r + (hY j - shiftOut r j) + DY j a) ≤
        finMax2 (fun r' j' => ψ r' + (hY j' - shiftOut r' j') + DY j' b) - WY a b :=
      finMax2_le (fun r j => by have := hbound r j; omega)
    omega
  · intro r a
    dsimp only
    have hrefl : 0 ≤ DY a a := hCY.refl a
    have hle := le_finMax2 (fun r' j' => ψ r' + (hY j' - shiftOut r' j') + DY j' a) r a
    omega
  · intro i s
    dsimp only
    have hmax : finMax2 (fun r j => ψ r + (hY j - shiftOut r j) + DY j i) ≤ ψ s - (hY i - shiftIn i s) :=
      finMax2_le (fun r j => by have := hPsiBridge r s j i; omega)
    omega

/-- **Theorem 1.3B (Negative Half of Issue #113 Open Question — Exact Cross-Radius /
    Interior-Insertion Failure of `A_b`-Dominance):** -/
def cxWX : Fin 2 → Fin 2 → Int
  | ⟨0, _⟩, ⟨1, _⟩ => 10
  | ⟨1, _⟩, ⟨0, _⟩ => -10
  | _, _ => 0

def cxWY : Fin 2 → Fin 2 → Int
  | ⟨0, _⟩, ⟨1, _⟩ => 14
  | ⟨1, _⟩, ⟨0, _⟩ => -14
  | _, _ => 0

def cxHX_b : Fin 2 → Int := fun _ => 20
def cxHY_b : Fin 2 → Int
  | ⟨0, _⟩ => 15
  | ⟨1, _⟩ => 20

def cxHX_b2 : Fin 2 → Int := fun _ => 20
def cxHY_b2 : Fin 2 → Int
  | ⟨0, _⟩ => 19
  | ⟨1, _⟩ => 20

def cxShiftOut : Fin 2 → Int := fun _ => 0
def cxShiftIn : Fin 2 → Int := fun _ => 52

theorem cxWX_exact_closure : IsExactClosure cxWX cxWX :=
  ⟨⟨by decide, fun _ _ => Int.le_refl _, by decide⟩, fun _ hθ => hθ⟩

theorem cxWY_exact_closure : IsExactClosure cxWY cxWY :=
  ⟨⟨by decide, fun _ _ => Int.le_refl _, by decide⟩, fun _ hθ => hθ⟩

theorem cross_radius_dominance_refutation :
    IsExactClosure cxWX cxWX ∧
    IsExactClosure cxWY cxWY ∧
    (∀ i, cxWX i i ≤ 0) ∧
    (∀ i, cxWY i i ≤ 0) ∧
    (∀ j i : Fin 2, dominanceMatrix cxWY cxHY_b j i ≤ dominanceMatrix cxWX cxHX_b j i) ∧
    (∀ i : Fin 2, cxHY_b2 i ≤ cxHX_b2 i) ∧
    (∃ (θ : Fin 2 → Int) (ψ : Int),
      IsFeasiblePotential cxWX θ ∧
      (∀ j, cxHX_b2 j - cxShiftOut j ≤ θ j - ψ) ∧
      (∀ i, cxHX_b2 i - cxShiftIn i ≤ ψ - θ i)) ∧
    ¬ (∃ (θ : Fin 2 → Int) (ψ : Int),
      IsFeasiblePotential cxWY θ ∧
      (∀ j, cxHY_b2 j - cxShiftOut j ≤ θ j - ψ) ∧
      (∀ i, cxHY_b2 i - cxShiftIn i ≤ ψ - θ i)) := by
  refine ⟨cxWX_exact_closure, cxWY_exact_closure, by decide, by decide, by decide, by decide, ?_, ?_⟩
  · refine ⟨fun i => if i.val = 0 then 20 else 30, 0, ?_, by decide, by decide⟩
    unfold IsFeasiblePotential
    decide
  · rintro ⟨θ, ψ, hW, hOut, hIn⟩
    have h1 := hOut ⟨0, by decide⟩
    have h2 := hW ⟨0, by decide⟩ ⟨1, by decide⟩
    have h3 := hIn ⟨1, by decide⟩
    simp only [cxHY_b2, cxShiftOut, cxShiftIn, cxWY] at h1 h2 h3
    omega

/-- **Theorem 1.3C (Universal Mixed-Radius Multistep Dominance):** -/
theorem universal_multiradius_dominance {n k : Nat}
    {WX DX WY DY : Fin (n + 1) → Fin (n + 1) → Int}
    (hCX : IsExactClosure WX DX)
    (hCY : IsMaxPlusClosure WY DY)
    (hD : ∀ j i : Fin (n + 1), DY j i ≤ DX j i)
    (wXOut wYOut : Fin (k + 1) → Fin (n + 1) → Int)
    (wXIn wYIn : Fin (n + 1) → Fin (k + 1) → Int)
    (hOutDom : ∀ r j, wYOut r j ≤ wXOut r j)
    (hInDom : ∀ i s, wYIn i s ≤ wXIn i s)
    (U : Fin (k + 1) → Fin (k + 1) → Int)
    (θX : Fin (n + 1) → Int) (ψ : Fin (k + 1) → Int)
    (hWX : IsFeasiblePotential WX θX)
    (hXOut : ∀ r j, wXOut r j ≤ θX j - ψ r)
    (hXIn : ∀ i s, wXIn i s ≤ ψ s - θX i)
    (hU : ∀ r s, U r s ≤ ψ s - ψ r) :
    ∃ θY : Fin (n + 1) → Int,
      IsFeasiblePotential WY θY ∧
      (∀ r j, wYOut r j ≤ θY j - ψ r) ∧
      (∀ i s, wYIn i s ≤ ψ s - θY i) ∧
      (∀ r s, U r s ≤ ψ s - ψ r) := by
  have hBridge : ∀ (r s : Fin (k + 1)) (j i : Fin (n + 1)),
      wYOut r j + DY j i + wYIn i s ≤ ψ s - ψ r := by
    intro r s j i
    have h1 := hXOut r j
    have h2 := hCX.2 θX hWX j i
    have h3 := hXIn i s
    have h4 := hOutDom r j
    have h5 := hD j i
    have h6 := hInDom i s
    omega
  refine ⟨fun a => finMax2 (fun r j => ψ r + wYOut r j + DY j a), ?_, ?_, ?_, hU⟩
  · intro a b
    dsimp only
    have hbound : ∀ (r : Fin (k + 1)) (j : Fin (n + 1)),
        (ψ r + wYOut r j + DY j a) + WY a b ≤
        finMax2 (fun r' j' => ψ r' + wYOut r' j' + DY j' b) := by
      intro r j
      have h1 := hCY.ge_weight a b
      have h2 := hCY.tri j a b
      have h3 := le_finMax2 (fun r' j' => ψ r' + wYOut r' j' + DY j' b) r j
      omega
    have hmax : finMax2 (fun r j => ψ r + wYOut r j + DY j a) ≤
        finMax2 (fun r' j' => ψ r' + wYOut r' j' + DY j' b) - WY a b :=
      finMax2_le (fun r j => by have := hbound r j; omega)
    omega
  · intro r a
    dsimp only
    have hrefl := hCY.refl a
    have hle := le_finMax2 (fun r' j' => ψ r' + wYOut r' j' + DY j' a) r a
    omega
  · intro i s
    dsimp only
    have hmax : finMax2 (fun r j => ψ r + wYOut r j + DY j i) ≤ ψ s - wYIn i s :=
      finMax2_le (fun r j => by have := hBridge r s j i; omega)
    omega

/-- **Theorem 1.4 (Tropical Projective Gauge Invariance):** -/
theorem gauge_shift_invariance {n : Nat}
    (D : Fin n → Fin n → Int) (hOut hIn φ : Fin n → Int) (j i : Fin n) :
    (hOut j + φ j) + (D j i + φ i - φ j) + (hIn i - φ i) = hOut j + D j i + hIn i := by
  omega

end QuadConduit.Tropical
