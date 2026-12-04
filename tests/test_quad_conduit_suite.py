# SPDX-License-Identifier: Apache-2.0
# Copyright (c) 2026 Alexander Stephen Donahue.
"""
Comprehensive Verification, Differential, Property-Based, and Regression Test Suite
for `quadirectional-topological-conduit` (v1.0.0).

Covers Build Standard for LLMs v1.2.0 test categories:
  - B05: Falsifiable behavioral tests (tropical dominance, Euclidean cross-radius CX,
         Polya square bound, BBH algebra, rack kink automorphism, braid orbit closure)
  - B06: Negative & error-path tests (tampered YBE rejection, infeasible positive cycle,
         naive rack fibre failure, forbidden legal/axiom token guards)
  - B07: Regression tests locking fixed bugs (QGTL geodesic non-fixed basis states,
         QGTL r=0.20 metric key hygiene, Deviation D1 non-saturated QRNG hitting times,
         Eshkol exact derivative accuracy)
  - B08: Golden exact artifact invariants (6/6 Lean kernels, 54 audited axioms == README.md,
         C11 == ASM differential, Zig order-4 114 racks, C++23 93.88 dB isolation, 21 DOIs)
  - B10/B14: Randomized property-based & metamorphic tests (tropical gauge-shift invariance,
             k-step same-radius dominance fuzzing, braid-word orbit shielding)
  - Schema & Hygiene: repo.yaml validates strictly against repo-standard.schema.json.
"""
from __future__ import annotations

import json
import math
import random
import re
from pathlib import Path

import jsonschema
import pytest
import yaml

ROOT = Path(__file__).resolve().parent.parent
DATA = ROOT / "data"
DIST = ROOT / "dist"
LEAN = ROOT / "lean"


def _fw_closure(W: list[list[int]]) -> list[list[int]]:
    n = len(W)
    D = [row[:] for row in W]
    for k in range(n):
        for i in range(n):
            for j in range(n):
                cand = D[i][k] + D[k][j]
                if cand > D[i][j]:
                    D[i][j] = cand
    return D


def _has_potential(W: list[list[int]]) -> bool:
    D = _fw_closure(W)
    return all(D[i][i] <= 0 for i in range(len(W)))


# -------------------- B08: Golden Formal & Governance Invariants --------------------


def test_b08_six_kernel_lean_verification_and_zero_classical_choice():
    report = json.loads((DIST / "six_kernel_report.json").read_text(encoding="utf-8"))
    assert report["all_passed"] is True
    assert report["independent_kernels_passed"] == 6
    assert report["static_scan"]["lean_file_count"] == 11
    assert report["static_scan"]["total_verified_theorems"] == 88
    assert report["static_scan"]["forbidden_token_violations"] == []
    assert report["static_scan"]["palomar_10k_line_cap_ok"] is True
    assert report["static_scan"]["palomar_module_headers_ok"] is True

    k = report["kernels"]
    assert k["kernel_1_lean_4_35_0"]["status"] == "PASS"
    assert k["kernel_2_leanchecker_Solution"]["status"] == "PASS"
    assert k["kernel_3_leanchecker_paranoid_Solution"]["status"] == "PASS"
    assert k["kernel_4_con_leche_verified"]["status"] == "PASS"
    assert k["kernel_5_con_ron_verified"]["status"] == "PASS"
    assert k["kernel_6_nanoda_bin"]["status"] == "PASS"
    assert k["axioms_audit"]["audited_count"] == 54
    assert k["axioms_audit"]["zero_axiom_count"] == 10
    assert k["axioms_audit"]["classical_choice_used"] is False
    assert k["negative_tamper_test"]["status"] == "PASS"
    assert k["negative_tamper_test"]["rejected_with_rc"] != 0
    assert k["challenge_typecheck"]["status"] == "PASS"


def test_b08_readme_axioms_verbatim_match_and_zero_forbidden_axioms():
    axioms_txt = (DIST / "AXIOMS.txt").read_text(encoding="utf-8").strip().replace("\r\n", "\n")
    readme = (ROOT / "README.md").read_text(encoding="utf-8").replace("\r\n", "\n")
    m = re.search(r"<!-- AXIOMS_START -->\n(.*?)\n<!-- AXIOMS_END -->", readme, flags=re.S)
    assert m is not None, "Missing AXIOMS_START/AXIOMS_END block in README.md"
    assert m.group(1).strip() == axioms_txt
    for bad in ("sorryAx", "Classical.choice", "Lean.ofReduceBool", "Lean.trustCompiler"):
        assert bad not in axioms_txt
    lines = [l for l in axioms_txt.splitlines() if l.strip()]
    assert len(lines) == 54


def test_b08_repo_yaml_validates_strictly_against_schema():
    schema = json.loads((ROOT / "repo-standard.schema.json").read_text(encoding="utf-8"))
    manifest = yaml.safe_load((ROOT / "repo.yaml").read_text(encoding="utf-8"))
    jsonschema.validate(instance=manifest, schema=schema)
    assert manifest["standard"] == "1.2.0"
    assert manifest["owner"] == "Alexander Stephen Donahue"
    assert len(manifest["items"]) == 90


def test_b08_live_citations_21_of_21_verified_zero_retracted():
    cites = json.loads((DATA / "verified_citations.json").read_text(encoding="utf-8"))
    assert len(cites["verified"]) == 21
    assert cites["failed"] == []
    assert all(c["status"] == "VERIFIED" and c["retracted"] is False for c in cites["verified"])


# -------------------- B05: Independent Falsifiable Mathematical Checks --------------------


def test_b05_euclidean_cross_radius_counterexample_from_first_principles():
    """Independently re-verify the Rust Euclidean Issue #113 counterexample from raw geometry."""
    rust = json.loads((DATA / "rust_certificates.json").read_text(encoding="utf-8"))
    cx = rust["euclidean_cross_radius_counterexample"]
    b = cx["boundary_radius_b"]
    bp = cx["interior_radius_b_prime"]
    rx = cx["parent_X_radii"][0]
    ry = cx["parent_Y_radii"][0]
    assert b == pytest.approx(3.80)
    assert bp == pytest.approx(0.20)

    def sep(r1: float, r2: float) -> float:
        c = (r1 * r1 + r2 * r2 - 4.0) / (2.0 * r1 * r2)
        if c >= 1.0:
            return 0.0
        if c <= -1.0:
            return math.pi
        return math.acos(c)

    # At outer boundary b = 3.80, A_b(Y) must strictly dominate A_b(X) entrywise
    # Diagonal entries: 2*h(r, b) - 2*pi; off-diag: 2*h(r, b) + d_min(r, r) - 2*pi
    hx = sep(rx, b)
    hy = sep(ry, b)
    dx = sep(rx, rx)
    dy = sep(ry, ry)
    diag_diff = 2.0 * hy - 2.0 * hx
    off_diff = (2.0 * hy + dy) - (2.0 * hx + dx)
    assert max(diag_diff, off_diff) < -0.43
    assert max(diag_diff, off_diff) == pytest.approx(cx["max_AY_minus_AX_at_b_rad"], abs=1e-6)

    # At interior b' = 0.20, X is feasible (sep(2.40, 0.20) == 0!) while Y is infeasible:
    # 2*sep(1.82, 0.20) + sep(1.82, 1.82) > 2*pi!
    assert sep(rx, bp) == 0.0
    y_cycle_excess = 2.0 * sep(ry, bp) + dy - 2.0 * math.pi
    assert y_cycle_excess > 0.21
    assert y_cycle_excess == pytest.approx(cx["Y_angle_cycle_excess_rad"], abs=1e-6)
    assert cx["X_3disk_witness_min_center_dist"] >= 2.0


def test_b05_polya_square_bound_independent_spot_and_certificate():
    rust = json.loads((DATA / "rust_certificates.json").read_text(encoding="utf-8"))
    p = rust["polya_square_verification"]
    assert p["max_lambda_checked"] == 10000
    assert p["violations"] == 0
    assert p["max_N_over_Lambda"] < math.pi / 4.0

    # Independent Python exact recount for Lambda <= 500
    for lam in range(1, 501):
        cnt = 0
        m = 1
        while m * m < lam:
            rem = lam - m * m
            cnt += math.isqrt(rem)
            m += 1
        assert cnt <= (math.pi / 4.0) * lam


def test_b05_rack_kink_invariance_and_quadirectional_circulator_exact():
    # Verify exact 4x4 S_quad from BBHQuadrupole.lean: S_{01}=1, S_{12}=i, S_{23}=1, S_{30}=-i
    S = [[0j] * 4 for _ in range(4)]
    S[0][1] = 1
    S[1][2] = 1j
    S[2][3] = 1
    S[3][0] = -1j

    def matmul(A, B):
        return [[sum(A[i][k] * B[k][j] for k in range(4)) for j in range(4)] for i in range(4)]

    Sdag = [[S[j][i].conjugate() for j in range(4)] for i in range(4)]
    I4 = [[1.0 + 0j if i == j else 0j for j in range(4)] for i in range(4)]
    assert matmul(Sdag, S) == I4
    assert matmul(S, Sdag) == I4
    assert all(S[i][i] == 0 for i in range(4))
    S2 = matmul(S, S)
    S4 = matmul(S2, S2)
    assert S2 != I4
    assert S4 == I4
    # Non-reciprocal: S^T != S
    assert any(S[i][j] != S[j][i] for i in range(4) for j in range(4))
    # Regression lock: paper/main.tex must state the exact Lean entries S_{12}=i, S_{30}=-i
    tex = (ROOT / "paper" / "main.tex").read_text(encoding="utf-8")
    assert "$S_{01} = 1$, $S_{12} = i$, $S_{23} = 1$, $S_{30} = -i$" in tex


# -------------------- B10 & B14: Randomized Property & Metamorphic Tests --------------------


def test_b10_randomized_tropical_multistep_dominance_and_gauge_invariance():
    rng = random.Random(20261203)
    verified_nonempty = 0
    for _ in range(250):
        n = rng.randint(2, 6)
        # Construct guaranteed-feasible reflexive parent potentials (D[i][i] == 0)
        tX = [rng.randint(-15, 15) for _ in range(n)]
        tY = [rng.randint(-15, 15) for _ in range(n)]
        WX = [[0 if i == j else tX[j] - tX[i] - rng.randint(0, 6) for j in range(n)] for i in range(n)]
        WY = [[0 if i == j else tY[j] - tY[i] - rng.randint(0, 6) for j in range(n)] for i in range(n)]
        DX = _fw_closure(WX)
        DY = _fw_closure(WY)
        assert all(DX[i][i] == 0 and DY[i][i] == 0 for i in range(n))

        # Metamorphic B14: Gauge shift W'_{ij} = W_{ij} + g_j - g_i preserves feasibility
        g = [rng.randint(-20, 20) for _ in range(n)]
        WX_shift = [[WX[i][j] + g[j] - g[i] for j in range(n)] for i in range(n)]
        assert _has_potential(WX_shift) is True

        # Construct same-radius hX, hY so dominanceMatrix(DY, hY) <= dominanceMatrix(DX, hX)
        # where dominanceMatrix(D, h, j, i) = h[j] + D[j][i] + h[i] (exact TropicalDominance.lean def)
        hX = [rng.randint(10, 25) for _ in range(n)]
        shift_delta = max(0, max((DY[j][i] - DX[j][i] + 1) // 2 + 1 for j in range(n) for i in range(n)))
        hY = [hX[j] - shift_delta - rng.randint(0, 2) for j in range(n)]
        for j in range(n):
            for i in range(n):
                assert hY[j] + DY[j][i] + hY[i] <= hX[j] + DX[j][i] + hX[i]

        # Generate a feasible k=3 boundary extension for X matching TropicalDominance.lean exactly:
        #   hX[j] - shiftOut[r][j] <= tX[j] - psi[r]
        #   hX[i] - shiftIn[i][s]  <= psi[s] - tX[i]
        k = 3
        psi = [rng.randint(-10, 10) for _ in range(k)]
        shiftOut = [[hX[j] - (tX[j] - psi[r]) + rng.randint(0, 5) for j in range(n)] for r in range(k)]
        shiftIn = [[hX[i] - (psi[s] - tX[i]) + rng.randint(0, 5) for s in range(k)] for i in range(n)]

        # Constructive witness from multistep_same_radius_dominance_all_k:
        #   theta_Y(u) = max_{r, j} (psi[r] + (hY[j] - shiftOut[r][j]) + DY[j][u])
        theta_Y = [
            max(psi[r] + (hY[j] - shiftOut[r][j]) + DY[j][u] for r in range(k) for j in range(n))
            for u in range(n)
        ]
        for a in range(n):
            for b in range(n):
                assert theta_Y[b] - theta_Y[a] >= WY[a][b]
        for r in range(k):
            for j in range(n):
                assert theta_Y[j] - psi[r] >= hY[j] - shiftOut[r][j]
        for i in range(n):
            for s in range(k):
                assert psi[s] - theta_Y[i] >= hY[i] - shiftIn[i][s]
        verified_nonempty += 1
    assert verified_nonempty == 250


def test_b10_braid_word_zero_leakage_random_words_q4sharp():
    # q4Sharp table from RackKinkOrbit.lean
    tbl = [
        [1, 0, 2, 3],
        [1, 0, 2, 3],
        [0, 1, 3, 2],
        [0, 1, 3, 2],
    ]
    # Verify rack axioms & kink invariance
    for x in range(4):
        assert len(set(tbl[x])) == 4
        kx = tbl[x][x]
        assert tbl[kx] == tbl[x]
        for y in range(4):
            for z in range(4):
                assert tbl[x][tbl[y][z]] == tbl[tbl[x][y]][tbl[x][z]]

    # Orbit-closed subset S = {2, 3} under 500 random 4-strand braid words of length 30
    S = {2, 3}
    rng = random.Random(42)
    inv_tbl = [[tbl[x].index(y) for y in range(4)] for x in range(4)]
    for _ in range(500):
        vec = [rng.choice([2, 3]) for _ in range(4)]
        for _step in range(30):
            pos = rng.randint(0, 2)
            sign = rng.choice([1, -1])
            a, b = vec[pos], vec[pos + 1]
            if sign == 1:
                vec[pos], vec[pos + 1] = b, tbl[a][b]
            else:
                vec[pos], vec[pos + 1] = inv_tbl[a][b], a
            assert set(vec).issubset(S)


# -------------------- B11/B12 & B07: Polyglot Differential & Regression Tests --------------------


def test_b11_c11_asm_zig_cpp_moonlab_qgtl_eshkol_consistency():
    casm = json.loads((DATA / "c_asm_differential.json").read_text(encoding="utf-8"))
    assert casm["differential_graphs_tested"] == 10000
    assert casm["differential_mismatches_c_vs_asm"] == 0
    assert casm["multistep_dominance_pairs_tested"] == 5000
    assert casm["multistep_dominance_violations"] == 0
    assert casm["cross_radius_cx_X_feasible"] == 1
    assert casm["cross_radius_cx_Y_feasible"] == 0
    assert casm["rack_kink_tables_tested"] == 1002
    assert casm["rack_kink_mismatches_c_vs_asm"] == 0

    zig = json.loads((DATA / "zig_tropical_atlas.json").read_text(encoding="utf-8"))
    cen = zig["order4_exhaustive_rack_census"]
    assert cen["candidate_tables_scanned"] == 331776
    assert cen["total_labeled_racks"] == 114
    assert cen["total_labeled_quandles"] == 36
    assert cen["non_idempotent_racks"] == 78
    assert cen["kink_invariance_failures"] == 0
    assert cen["orbit_depth_histogram"] == [8, 65, 41, 0, 0]

    cpp = json.loads((DATA / "cpp_physics_results.json").read_text(encoding="utf-8"))
    assert cpp["tag"] == "numerical_approximation"
    n8 = [r for r in cpp["bbh_clean_scaling"] if r["N"] == 8][0]
    assert n8["hinge_isolation_dB"] > 93.8
    assert n8["hinge_isolation_dB"] - n8["classical_1_over_N2_dB"] > 57.7
    cavs = {c["shape"]: c for c in cpp["equal_area_helmholtz_cavities"]}
    assert cavs["circular_disk"]["pmd_split_e3_e2_pct"] == pytest.approx(0.0, abs=1e-9)
    assert cavs["noncircular_rect_3_2"]["pmd_split_e3_e2_pct"] > 68.0

    moon = json.loads((DATA / "moonlab_conduit_results.json").read_text(encoding="utf-8"))
    assert moon["tag"] == "numerical_approximation"
    assert moon["all_passed"] is True
    assert moon["ybe4_max_braid_err"] == 0.0
    assert moon["q4sharp_max_braid_err"] == 0.0
    assert moon["tampered_control_max_err"] > 0.5
    assert moon["ybe4_max_bipartite_entropy_bits"] == pytest.approx(2.0, abs=1e-12)
    assert moon["shielded_20step_leakage"] < 1e-14
    assert moon["unshielded_circular_crosstalk_leakage"] > 0.20


def test_b07_regression_qgtl_geodesic_and_key_hygiene():
    """Regression test locking fixes for QGTL non-fixed geodesic basis & r=0.20 key name."""
    qgtl = json.loads((DATA / "qgtl_geometry_results.json").read_text(encoding="utf-8"))
    assert qgtl["tag"] == "numerical_approximation"
    assert qgtl["all_passed"] is True
    assert qgtl["braided_basis_orth_pairs"] == 120
    assert qgtl["braided_basis_max_orth_dev"] == 0.0
    assert qgtl["braid_geodesic_max_g_tt_err"] < 1e-7
    assert "bbh_qgt_r020_g_rr" in qgtl
    assert "bbh_qgt_r025_g_rr" not in qgtl
    assert qgtl["bbh_qgt_peak_r"] == pytest.approx(1.0)
    assert qgtl["bbh_qgt_peak_to_r02_ratio"] > 1900.0


def test_b07_regression_eshkol_autodiff_and_qrng_deviation_d1():
    """Regression test locking Eshkol exact derivatives and non-saturated QRNG Deviation D1."""
    eshkol_txt = (DATA / "eshkol_autodiff.txt").read_text(encoding="utf-8")
    assert "ESHKOL_BBH_QUADRANT_ZERO_MODE_OK=1" in eshkol_txt
    assert "DGAP=-2.8284271247461903" in eshkol_txt
    assert "THETA=pi SL4=0.5 DSL4=9.18485099360515e-17" in eshkol_txt

    qrng = json.loads((DATA / "qrng_benchmark_results.json").read_text(encoding="utf-8"))
    assert qrng["preregistered"] is True
    assert qrng["N_paired"] == 40
    assert qrng["arm_A_deterministic"]["hit_target_count"] == 40
    assert qrng["arm_B_os_csprng"]["hit_target_count"] == 40
    assert qrng["statistics"]["verdict"] == "NULL_CONFIRMED"
    assert qrng["statistics"]["raw_steps"]["p_holm"] == pytest.approx(1.0)
    assert qrng["statistics"]["log1p_steps"]["p_holm"] == pytest.approx(1.0)


# -------------------- B06: Negative & Legal/Integrity Hygiene Guards --------------------


def test_b06_positive_cycle_infeasible_and_no_forbidden_legal_entity_strings():
    # Positive cycle must be rejected by _has_potential
    assert _has_potential([[0, 2], [-1, 0]]) is False
    # Zero occurrences of unverified corporate entity string in public headers/manuscript/metadata
    check_paths = [
        ROOT / "README.md",
        ROOT / "LICENSE",
        ROOT / "LICENSE-DOCS",
        ROOT / "CITATION.cff",
        ROOT / ".zenodo.json",
        ROOT / "NOTICE",
        ROOT / "formalization.yaml",
        ROOT / "repo.yaml",
        ROOT / "CLAIMS.md",
        ROOT / "paper" / "main.tex",
    ]
    for p in check_paths:
        txt = p.read_text(encoding="utf-8")
        assert "0thernes LLC" not in txt, f"Forbidden legal-entity string found in {p.name}"


# -------------------- B13: Mutation Testing (Real Mutant Kill Verification) --------------------


def test_b13_mutation_kills_corrupted_operators():
    """Verify real mutations of S_quad, tropical weights, and rack tables are reliably killed."""
    # Mutant 1: Flip S_quad[3][0] from -i to +i (exact historical paper typo caught in Cycle 1!)
    def matmul4(A, B):
        return [[sum(A[i][k] * B[k][j] for k in range(4)) for j in range(4)] for i in range(4)]

    I4 = [[1.0 + 0j if i == j else 0j for j in range(4)] for i in range(4)]
    S_mut = [[0j] * 4 for _ in range(4)]
    S_mut[0][1], S_mut[1][2], S_mut[2][3], S_mut[3][0] = 1, 1, 1, 1j
    S_mut4 = matmul4(matmul4(S_mut, S_mut), matmul4(S_mut, S_mut))
    assert S_mut4 != I4, "Mutant 1 (corrupted S_quad phase) MUST be killed by S^4 == I_4 check!"

    # Mutant 2: Corrupt a single diagonal entry of feasible tropical matrix from 0 to +1
    W_mut = [[0, 10], [-10, 1]]
    assert _has_potential(W_mut) is False, "Mutant 2 (positive self-loop) MUST be killed!"

    # Mutant 3: Corrupt one entry of q4Sharp rack table and verify self-distributivity detects it
    tbl_mut = [
        [1, 0, 2, 3],
        [1, 0, 2, 3],
        [0, 1, 3, 2],
        [0, 1, 2, 3],  # corrupted row 3 (swapped 3,2 -> 2,3)
    ]
    ld_holds = all(
        tbl_mut[x][tbl_mut[y][z]] == tbl_mut[tbl_mut[x][y]][tbl_mut[x][z]]
        for x in range(4) for y in range(4) for z in range(4)
    )
    assert ld_holds is False, "Mutant 3 (corrupted rack table) MUST be killed by left self-distributivity!"


def test_b08_rfc3161_and_bitcoin_ots_timestamps_verified():
    """Verify DigiCert RFC 3161 (.tsr) and 3-calendar Bitcoin OTS (.ots) proofs + 1-byte tamper rejection."""
    import subprocess, sys
    proc = subprocess.run(
        [sys.executable, str(ROOT / "scripts" / "stamp_timestamps.py"), "--verify", "--negative-test"],
        cwd=str(ROOT),
        capture_output=True,
        text=True,
        check=False,
    )
    assert proc.returncode == 0, f"Timestamp verification failed: {proc.stdout}\n{proc.stderr}"
    assert "NEGATIVE_TAMPER_PASS" in proc.stdout


