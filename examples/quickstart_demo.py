#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
# Copyright (c) 2026 Alexander Stephen Donahue.
"""5-second interactive summary demo of verified results in quadirectional-topological-conduit."""
from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def main() -> None:
    sixk = json.loads((ROOT / "dist" / "six_kernel_report.json").read_text(encoding="utf-8"))
    rust = json.loads((ROOT / "data" / "rust_certificates.json").read_text(encoding="utf-8"))
    zig = json.loads((ROOT / "data" / "zig_tropical_atlas.json").read_text(encoding="utf-8"))
    cpp = json.loads((ROOT / "data" / "cpp_physics_results.json").read_text(encoding="utf-8"))
    moon = json.loads((ROOT / "data" / "moonlab_conduit_results.json").read_text(encoding="utf-8"))
    qgtl = json.loads((ROOT / "data" / "qgtl_geometry_results.json").read_text(encoding="utf-8"))
    qrng = json.loads((ROOT / "data" / "qrng_benchmark_results.json").read_text(encoding="utf-8"))

    print("=== Quadirectional Topological Conduit v1.0.0 — Verified Snapshot ===")
    print(f"1. Lean 4.35.0: {sixk['static_scan']['total_verified_theorems']} theorems, "
          f"{sixk['independent_kernels_passed']}/6 independent kernels PASS, "
          f"Classical.choice={sixk['kernels']['axioms_audit']['classical_choice_used']}")
    cx = rust["euclidean_cross_radius_counterexample"]
    print(f"2. Issue #113 Euclidean Cross-Radius CX: b={cx['boundary_radius_b']} -> b'={cx['interior_radius_b_prime']}, "
          f"max(A_Y-A_X)={cx['max_AY_minus_AX_at_b_rad']:.4f} rad, Y excess=+{cx['Y_angle_cycle_excess_rad']:.4f} rad")
    print(f"3. Zig Order-4 Rack Census: {zig['order4_exhaustive_rack_census']['total_labeled_racks']} racks "
          f"({zig['order4_exhaustive_rack_census']['total_labeled_quandles']} quandles), "
          f"kink failures={zig['order4_exhaustive_rack_census']['kink_invariance_failures']}")
    n8 = [r for r in cpp["bbh_clean_scaling"] if r["N"] == 8][0]
    print(f"4. BBH Prism (N=8, r=0.25): {n8['hinge_isolation_dB']:.2f} dB isolation "
          f"(+{n8['hinge_isolation_dB'] - n8['classical_1_over_N2_dB']:.2f} dB over 1/N^2)")
    print(f"5. Moonlab 6-Qubit 20-Step Shielding: {moon['shielded_20step_orbit_retention']*100:.4f}% shielded "
          f"vs {moon['unshielded_circular_crosstalk_retention']*100:.2f}% circular crosstalk")
    print(f"6. QGTL Critical Metric Peak at r={qgtl['bbh_qgt_peak_r']:.2f}: "
          f"g_rr={qgtl['bbh_qgt_peak_g_rr']:.2f} ({qgtl['bbh_qgt_peak_to_r02_ratio']:.1f}x over r=0.20)")
    print(f"7. Pre-Registered QRNG Benchmark: {qrng['statistics']['verdict']} "
          f"(p_Holm={qrng['statistics']['log1p_steps']['p_holm']:.3f})")


if __name__ == "__main__":
    main()
