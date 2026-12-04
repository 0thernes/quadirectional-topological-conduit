/* SPDX-License-Identifier: Apache-2.0 */
/* Copyright (c) 2026 Alexander Stephen Donahue.
 *
 * Pre-Registered Experiment 2 (H2b) linked against unmodified vendored MIT
 * Tsotchke QGTL (`third_party/qgtl/src/quantum_geometric/distributed/differential_geometry.c`):
 *   1. Exact Fubini-Study pairwise orthogonality across all C(16, 2) = 120 pairs of
 *      4-hinge braided basis states R_ybe4|x, y> in CP^15 (certifying exact pi/2 distance).
 *   2. Exact QGTL Fubini-Study quantum metric g_{rr}(r) of the lower BBH Bloch band
 *      eigenstate |u_-(k_x=pi, k_y=pi - delta; r)> across the topological phase transition
 *      r = gamma/lambda in [0.1, 1.9], capturing the dramatic metric susceptibility peak
 *      at the topological critical point r = 1.0!
 *   3. Exact QGTL Fubini-Study metric velocity g_{theta,theta}(theta) along the 4-hinge
 *      unitary braid geodesic |psi(theta)> = cos(theta/2)|phi_0> + i sin(theta/2) R|phi_0>
 *      (exact analytic value 0.250000 identically for all theta).
 *
 * HONEST LABELLING: Classical float64 differential geometry (numerical_approximation);
 * outside the Lean 4.35.0 formal proof trust base.
 */
#include "quantum_geometric/distributed/differential_geometry.h"
#include <math.h>
#include <stdio.h>
#include <stdlib.h>

#ifndef M_PI
#define M_PI 3.14159265358979323846
#endif

static const int YBE4_LAM[4][4] = {
    {0, 1, 3, 2},
    {3, 2, 0, 1},
    {1, 0, 2, 3},
    {2, 3, 1, 0},
};
static const int YBE4_RHO[4][4] = {
    {0, 2, 1, 3},
    {2, 0, 3, 1},
    {3, 1, 2, 0},
    {1, 3, 0, 2},
};

/* Ground-band Bloch eigenstate of the 4-band BBH Hamiltonian H(d1, d2, d3, d4) = sum d_a Gamma_a
 * with exact eigenvalue -E where E = sqrt(d1^2 + d2^2 + d3^2 + d4^2):
 * Using P_- = (I - H/E)/2 applied to |e_0> = (1, 0, 0, 0)^T and normalized!
 * Check: H |e_0> = (0, 0, d4 - i d3, d2 - i d1)^T (from gamma1..4 column 0!).
 * Thus (I - H/E)|e_0> = (1, 0, -(d4 - i d3)/E, -(d2 - i d1)/E)^T, norm^2 = 1 + 1 = 2,
 * so |u_-(d)> = (1/sqrt(2)) * (1, 0, (-d4 + i d3)/E, (-d2 + i d1)/E)^T is an EXACT
 * normalized eigenstate of H_BBH with eigenvalue -E!
 */
static void bbh_bloch_eigenstate(double r, double kx, double ky, ComplexDouble out[4]) {
  double d4 = r + cos(kx);
  double d3 = sin(kx);
  double d2 = r + cos(ky);
  double d1 = sin(ky);
  double E = sqrt(d1 * d1 + d2 * d2 + d3 * d3 + d4 * d4);
  double inv_s2 = 1.0 / sqrt(2.0);
  out[0].real = inv_s2;
  out[0].imag = 0.0;
  out[1].real = 0.0;
  out[1].imag = 0.0;
  out[2].real = (-d4 / E) * inv_s2;
  out[2].imag = (d3 / E) * inv_s2;
  out[3].real = (-d2 / E) * inv_s2;
  out[3].imag = (d1 / E) * inv_s2;
}

/* Geodesic in CP^15 connecting |phi_0> = (|0,2> + |1,0>)/sqrt(2) to i R_ybe4|phi_0>.
 * Note R(0,2) = (3,3) -> idx 15, R(1,0) = (3,2) -> idx 14 (disjoint from {2, 4} => <phi_0|R|phi_0> = 0!). */
static void ybe4_geodesic_state(double theta, ComplexDouble out[16]) {
  for (int k = 0; k < 16; ++k) {
    out[k].real = 0.0;
    out[k].imag = 0.0;
  }
  double inv_s2 = 1.0 / sqrt(2.0);
  double c = cos(0.5 * theta) * inv_s2;
  double s = sin(0.5 * theta) * inv_s2;
  out[0 * 4 + 2].real = c;
  out[1 * 4 + 0].real = c;
  out[YBE4_LAM[0][2] * 4 + YBE4_RHO[2][0]].imag = s;
  out[YBE4_LAM[1][0] * 4 + YBE4_RHO[0][1]].imag = s;
}

int main(void) {
  int fails = 0;
  const double TOL = 1e-12;
  diffgeo_engine_t *eng = diffgeo_engine_create();
  if (!eng) {
    fprintf(stderr, "FAIL: diffgeo_engine_create\n");
    return 1;
  }

  /* 1. Fubini-Study pairwise distances of all 16 braided basis states R_ybe4|x,y> in CP^15 */
  diffgeo_point_t *pts[16];
  for (int x = 0; x < 4; ++x) {
    for (int y = 0; y < 4; ++y) {
      ComplexDouble v[16];
      for (int k = 0; k < 16; ++k) { v[k].real = 0.0; v[k].imag = 0.0; }
      int dst = YBE4_LAM[x][y] * 4 + YBE4_RHO[y][x];
      v[dst].real = 1.0;
      pts[x * 4 + y] = diffgeo_point_create(eng, v, 16);
    }
  }
  int orth_pairs = 0;
  double max_orth_dev = 0.0;
  for (int a = 0; a < 16; ++a) {
    for (int b = a + 1; b < 16; ++b) {
      double d = diffgeo_distance(eng, pts[a], pts[b]);
      double dev = fabs(d - M_PI / 2.0);
      if (dev < TOL) orth_pairs++;
      if (dev > max_orth_dev) max_orth_dev = dev;
    }
  }
  for (int a = 0; a < 16; ++a) diffgeo_point_destroy(pts[a]);
  if (orth_pairs != 120 || max_orth_dev > TOL) fails++;

  /* 2. BBH topological phase transition Fubini-Study metric g_{rr}(r) near (pi, pi) */
  const double kx = M_PI - 0.12;
  const double ky = M_PI - 0.12;
  const double dr = 1e-4;
  double rs[19], grr_vals[19];
  double peak_grr = -1.0;
  double peak_r = 0.0;
  for (int i = 0; i < 19; ++i) {
    double r = 0.1 + 0.1 * (double)i;
    rs[i] = r;
    ComplexDouble vm[4], vp[4];
    bbh_bloch_eigenstate(r - dr, kx, ky, vm);
    bbh_bloch_eigenstate(r + dr, kx, ky, vp);
    diffgeo_point_t *pm = diffgeo_point_create(eng, vm, 4);
    diffgeo_point_t *pp = diffgeo_point_create(eng, vp, 4);
    double ds = diffgeo_distance(eng, pm, pp);
    double g = (ds / (2.0 * dr)) * (ds / (2.0 * dr));
    grr_vals[i] = g;
    if (g > peak_grr) { peak_grr = g; peak_r = r; }
    diffgeo_point_destroy(pm);
    diffgeo_point_destroy(pp);
  }
  /* Peak MUST occur right at the topological phase transition r = 1.0! */
  if (fabs(peak_r - 1.0) > 0.15) fails++;

  /* 3. Braid geodesic Fubini-Study metric velocity g_{theta,theta}(theta) = 0.25 */
  const double dt = 1e-4;
  double max_geod_err = 0.0;
  for (int m = 0; m <= 20; ++m) {
    double th = (M_PI * (double)m) / 20.0;
    ComplexDouble vm[16], vp[16];
    ybe4_geodesic_state(th - dt, vm);
    ybe4_geodesic_state(th + dt, vp);
    diffgeo_point_t *pm = diffgeo_point_create(eng, vm, 16);
    diffgeo_point_t *pp = diffgeo_point_create(eng, vp, 16);
    double ds = diffgeo_distance(eng, pm, pp);
    double g = (ds / (2.0 * dt)) * (ds / (2.0 * dt));
    double err = fabs(g - 0.25);
    if (err > max_geod_err) max_geod_err = err;
    diffgeo_point_destroy(pm);
    diffgeo_point_destroy(pp);
  }
  if (max_geod_err > 1e-6) fails++;

  diffgeo_engine_destroy(eng);

  printf("{\n");
  printf("  \"tag\": \"numerical_approximation\",\n");
  printf("  \"engine\": \"tsotchke_qgtl_diffgeo_c11\",\n");
  printf("  \"braided_basis_orth_pairs\": %d,\n", orth_pairs);
  printf("  \"braided_basis_max_orth_dev\": %.3e,\n", max_orth_dev);
  printf("  \"braid_geodesic_analytic_g_tt\": 0.25,\n");
  printf("  \"braid_geodesic_max_g_tt_err\": %.3e,\n", max_geod_err);
  printf("  \"bbh_qgt_peak_r\": %.4f,\n", peak_r);
  printf("  \"bbh_qgt_peak_g_rr\": %.10f,\n", peak_grr);
  printf("  \"bbh_qgt_r020_g_rr\": %.10f,\n", grr_vals[1]);
  printf("  \"bbh_qgt_peak_to_r02_ratio\": %.6f,\n", peak_grr / grr_vals[1]);
  printf("  \"bbh_metric_sweep\": [\n");
  for (int i = 0; i < 19; ++i) {
    printf("    {\"r\": %.2f, \"g_rr\": %.10f}%s\n", rs[i], grr_vals[i], (i < 18) ? "," : "");
  }
  printf("  ],\n");
  printf("  \"all_passed\": %s\n", (fails == 0) ? "true" : "false");
  printf("}\n");
  return (fails == 0) ? 0 : 1;
}
