/-
Copyright (c) 2026 Alexander Stephen Donahue.
SPDX-License-Identifier: Apache-2.0
-/
module

public import QuadConduit
public import Solution

/-!
# Verbatim Axiom Audit (`VerifyAxioms.lean`)

Prints exact `#print axioms` for every headline theorem, Palomar contract theorem,
non-vacuity witness, and adversarial refutation. Every audited theorem MUST remain
strictly within `[propext, Quot.sound]` (ZERO `Classical.choice`, ZERO custom axioms,
ZERO native-reduction axioms).
-/

#print axioms QuadConduit.Tropical.tropical_feasibility_iff_diag_nonpos
#print axioms QuadConduit.Tropical.oneStep_insertion_feasible_iff
#print axioms QuadConduit.Tropical.multistep_same_radius_dominance_all_k
#print axioms QuadConduit.Tropical.cross_radius_dominance_refutation
#print axioms QuadConduit.Tropical.universal_multiradius_dominance
#print axioms QuadConduit.Tropical.gauge_shift_invariance

#print axioms QuadConduit.PackingPolya.thue_hexagonal_ceiling_rational_bound
#print axioms QuadConduit.PackingPolya.finite_circle_packing_deficits
#print axioms QuadConduit.PackingPolya.isqrt_spec
#print axioms QuadConduit.PackingPolya.polya_square_cell_inside_quarter_disk
#print axioms QuadConduit.PackingPolya.polya_unit_cells_disjoint
#print axioms QuadConduit.PackingPolya.polya_square_exact_all_up_to_300
#print axioms QuadConduit.PackingPolya.noncircular_rect_splits_pmd_degeneracy
#print axioms QuadConduit.PackingPolya.skin_depth_area_collapse
#print axioms QuadConduit.PackingPolya.skin_depth_ghz_dead_metal_bound

#print axioms QuadConduit.BBH.bbh_clifford_hermitian_and_anticomm
#print axioms QuadConduit.BBH.bbh_chiral_anticommutation
#print axioms QuadConduit.BBH.bbh_hamiltonian_sq_exact
#print axioms QuadConduit.BBH.bbh_bulk_gap_lower_bound
#print axioms QuadConduit.BBH.bbh_exact_corner_hinge_zero_mode
#print axioms QuadConduit.BBH.bbh_exponential_beats_algebraic_all_N
#print axioms QuadConduit.BBH.quadirectional_scattering_unitary_zero_backscatter

#print axioms QuadConduit.RackOrbit.rack_kink_left_translation_eq
#print axioms QuadConduit.RackOrbit.rack_kink_is_automorphism
#print axioms QuadConduit.RackOrbit.kink_orbit_fibre_is_subrack
#print axioms QuadConduit.RackOrbit.naive_rack_fibre_not_subrack
#print axioms QuadConduit.RackOrbit.braid_word_zero_interorbit_leakage
#print axioms QuadConduit.RackOrbit.bcnw_q57_sharpness_2_eq_1_plus_1
#print axioms QuadConduit.RackOrbit.derived_rack_depth_separates_from_mpl

#print axioms QuadConduit.Capacity.synthetic_conduit_beats_circular_cable
#print axioms QuadConduit.Capacity.lovasz_c5_zero_error_superadditivity
#print axioms QuadConduit.Capacity.bsst_depolarizing_quadratic_advantage
#print axioms QuadConduit.Capacity.bsst_quadirectional_and_4qubit_boosts

#print axioms QuadConduit.Challenge.tropical_feasibility_contract
#print axioms QuadConduit.Challenge.multistep_same_radius_dominance_contract
#print axioms QuadConduit.Challenge.cross_radius_dominance_refutation_contract
#print axioms QuadConduit.Challenge.polya_and_noncircular_pmd_contract
#print axioms QuadConduit.Challenge.bbh_clifford_and_gap_contract
#print axioms QuadConduit.Challenge.bbh_hinge_mode_and_isolation_contract
#print axioms QuadConduit.Challenge.quadirectional_scattering_contract
#print axioms QuadConduit.Challenge.rack_kink_orbit_fibre_contract
#print axioms QuadConduit.Challenge.braid_word_shielding_contract
#print axioms QuadConduit.Challenge.rack_sharpness_and_mpl_separation_contract
#print axioms QuadConduit.Challenge.zero_error_superadditivity_and_bsst_contract

#print axioms QuadConduit.NonVacuity.nv_tropical_multistep_dominance_k2
#print axioms QuadConduit.NonVacuity.nv_bbh_topological_phase_witness
#print axioms QuadConduit.NonVacuity.nv_braid_shielding_witness
#print axioms QuadConduit.NonVacuity.nv_kink_orbit_fibre_nonempty

#print axioms QuadConduit.Adversarial.adv_positive_cycle_infeasible
#print axioms QuadConduit.Adversarial.adv_bbh_gap_closes_at_critical_point
#print axioms QuadConduit.Adversarial.adv_square_waveguide_has_pmd_degeneracy
#print axioms QuadConduit.Adversarial.adv_squad_not_reciprocal
#print axioms QuadConduit.Adversarial.adv_c5_no_3_independent_symbols
#print axioms QuadConduit.Adversarial.adv_naive_rack_fibre_fails
