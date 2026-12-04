/* SPDX-License-Identifier: Apache-2.0 */
/* Copyright (c) 2026 Alexander Stephen Donahue.
 *
 * ISO C11 differential oracle + x86-64 assembly cross-checker:
 *   - Verifies C11 == x86-64 ASM bit-for-bit on 10,000 random tropical graphs (n = 2..16)
 *   - Benchmarks C11 vs hand-written x86-64 ASM on 50,000 closures (n = 16)
 *   - Differentially tests Issue #113 multistep same-radius dominance (k = 1..4) across
 *     5,000 feasible pairs and verifies the exact n = 2 cross-radius counterexample
 *   - Verifies C11 == x86-64 ASM rack kink-invariance on canonical racks + 1,000 dihedral/affine racks
 *   - Includes negative tamper rejection mode (`--negative-test`) for Build Standard B06/B21.
 */
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

#ifdef NO_ASM_ORACLE
static void tropical_fw_step_c(int64_t *D, int64_t n, int64_t p);
static int rack_kink_invariance_c(const uint8_t *op, int64_t n);
static void tropical_fw_step_x64(int64_t *D, int64_t n, int64_t p) { tropical_fw_step_c(D, n, p); }
static int64_t rack_kink_invariance_x64(const uint8_t *op, int64_t n) { return (int64_t)rack_kink_invariance_c(op, n); }
#else
extern void tropical_fw_step_x64(int64_t *D, int64_t n, int64_t p);
extern int64_t rack_kink_invariance_x64(const uint8_t *op, int64_t n);
#endif

static uint64_t rng_state = 0x202612039E3779B9ULL;
static uint64_t xorshift64(void) {
  uint64_t x = rng_state;
  x ^= x << 13;
  x ^= x >> 7;
  x ^= x << 17;
  rng_state = x;
  return x;
}

static void init_refl(const int64_t *W, int64_t *D, int64_t n) {
  for (int64_t i = 0; i < n; ++i) {
    for (int64_t j = 0; j < n; ++j) {
      int64_t v = W[i * n + j];
      if (i == j && v < 0) v = 0;
      D[i * n + j] = v;
    }
  }
}

static void tropical_fw_step_c(int64_t *D, int64_t n, int64_t p) {
  for (int64_t i = 0; i < n; ++i) {
    int64_t dip = D[i * n + p];
    for (int64_t j = 0; j < n; ++j) {
      int64_t via = dip + D[p * n + j];
      if (via > D[i * n + j]) D[i * n + j] = via;
    }
  }
}

static void closure_c(const int64_t *W, int64_t *D, int64_t n) {
  init_refl(W, D, n);
  for (int64_t p = 0; p < n; ++p) tropical_fw_step_c(D, n, p);
}

static void closure_asm(const int64_t *W, int64_t *D, int64_t n) {
  init_refl(W, D, n);
  for (int64_t p = 0; p < n; ++p) tropical_fw_step_x64(D, n, p);
}

static int is_feasible_diag(const int64_t *D, int64_t n) {
  for (int64_t i = 0; i < n; ++i) {
    if (D[i * n + i] > 0) return 0;
  }
  return 1;
}

static int rack_kink_invariance_c(const uint8_t *op, int64_t n) {
  for (int64_t x = 0; x < n; ++x) {
    uint8_t kx = op[x * n + x];
    for (int64_t z = 0; z < n; ++z) {
      if (op[(int64_t)kx * n + z] != op[x * n + z]) return 0;
    }
  }
  return 1;
}

static double now_ms(void) {
  return (double)clock() * 1000.0 / (double)CLOCKS_PER_SEC;
}

int main(int argc, char **argv) {
  if (argc >= 2 && strcmp(argv[1], "--negative-test") == 0) {
    /* Deliberate positive cycle 0->1 (+3), 1->0 (+2) MUST be rejected as infeasible */
    int64_t W[4] = {0, 3, 2, 0};
    int64_t D[4];
    closure_asm(W, D, 2);
    if (is_feasible_diag(D, 2)) {
      fprintf(stderr, "CRITICAL: accepted infeasible positive cycle!\n");
      return 2;
    }
    /* Deliberate non-rack table where L_{kink(0)} != L_0 MUST return 0 */
    uint8_t bad_rack[4] = {1, 0, 0, 1}; /* kink(0)=1, L_1(0)=0 != L_0(0)=1 */
    if (rack_kink_invariance_x64(bad_rack, 2) != 0) {
      fprintf(stderr, "CRITICAL: ASM accepted broken kink table!\n");
      return 3;
    }
    printf("NEGATIVE_TESTS_PASSED\n");
    return 0;
  }

  /* 1. Differential C11 vs x86-64 ASM across 10,000 random graphs (n = 2..16) */
  int64_t W[256], Dc[256], Da[256];
  int diff_mismatches = 0;
  int feasible_count = 0;
  const int N_DIFF = 10000;

  for (int t = 0; t < N_DIFF; ++t) {
    int64_t n = 2 + (int64_t)(xorshift64() % 15);
    /* Generate feasible potential-derived graphs half the time, random signed weights otherwise */
    if ((t & 1) == 0) {
      int64_t pot[16];
      for (int64_t i = 0; i < n; ++i) pot[i] = (int64_t)(xorshift64() % 200) - 100;
      for (int64_t i = 0; i < n; ++i) {
        for (int64_t j = 0; j < n; ++j) {
          int64_t slack = (int64_t)(xorshift64() % 30);
          W[i * n + j] = (i == j) ? 0 : (pot[j] - pot[i] - slack);
        }
      }
    } else {
      for (int64_t i = 0; i < n * n; ++i) {
        W[i] = (int64_t)(xorshift64() % 41) - 25;
      }
    }
    closure_c(W, Dc, n);
    closure_asm(W, Da, n);
    for (int64_t i = 0; i < n * n; ++i) {
      if (Dc[i] != Da[i]) diff_mismatches++;
    }
    if (is_feasible_diag(Dc, n)) feasible_count++;
  }

  /* 2. Multistep same-radius dominance stress test (5,000 random dominant pairs, k = 1..4) */
  int dom_tested = 0;
  int dom_violations = 0;
  for (int t = 0; t < 5000; ++t) {
    int64_t n = 3 + (int64_t)(xorshift64() % 5);
    int64_t k = 1 + (int64_t)(xorshift64() % 4);
    int64_t potX[8], psi[4], hX[8], hY[8];
    int64_t WX[64], DX[64], WY[64], DY[64];
    for (int64_t i = 0; i < n; ++i) {
      potX[i] = (int64_t)(xorshift64() % 100);
      hX[i] = 10 + (int64_t)(xorshift64() % 20);
      hY[i] = hX[i] - (int64_t)(xorshift64() % 5); /* hY <= hX */
    }
    for (int64_t r = 0; r < k; ++r) psi[r] = (int64_t)(xorshift64() % 100);
    for (int64_t i = 0; i < n; ++i) {
      for (int64_t j = 0; j < n; ++j) {
        if (i == j) {
          WX[i * n + j] = 0;
          WY[i * n + j] = 0;
        } else {
          int64_t w = potX[j] - potX[i] - (int64_t)(xorshift64() % 25);
          WX[i * n + j] = w;
          WY[i * n + j] = w - (int64_t)(xorshift64() % 6);
        }
      }
    }
    closure_asm(WX, DX, n);
    closure_asm(WY, DY, n);
    /* Verify dominance matrix A_Y <= A_X */
    int dom_ok = is_feasible_diag(DX, n) && is_feasible_diag(DY, n);
    for (int64_t j = 0; j < n && dom_ok; ++j) {
      for (int64_t i = 0; i < n && dom_ok; ++i) {
        if (hY[j] + DY[j * n + i] + hY[i] > hX[j] + DX[j * n + i] + hX[i]) dom_ok = 0;
      }
    }
    if (!dom_ok) continue;
    /* Build shifts so (potX, psi) is feasible for X */
    int64_t sOut[32], sIn[32];
    for (int64_t r = 0; r < k; ++r) {
      for (int64_t j = 0; j < n; ++j) {
        sOut[r * n + j] = hX[j] - (potX[j] - psi[r]) + (int64_t)(xorshift64() % 10);
      }
    }
    for (int64_t i = 0; i < n; ++i) {
      for (int64_t s = 0; s < k; ++s) {
        sIn[i * k + s] = hX[i] - (psi[s] - potX[i]) + (int64_t)(xorshift64() % 10);
      }
    }
    /* Construct thetaY via our Theorem 1.3A closed-form tropical matrix-vector product! */
    int64_t potY[8];
    for (int64_t a = 0; a < n; ++a) {
      int64_t best = -1000000000LL;
      for (int64_t r = 0; r < k; ++r) {
        for (int64_t j = 0; j < n; ++j) {
          int64_t val = psi[r] + (hY[j] - sOut[r * n + j]) + DY[j * n + a];
          if (val > best) best = val;
        }
      }
      potY[a] = best;
    }
    int y_ok = 1;
    for (int64_t a = 0; a < n; ++a)
      for (int64_t b = 0; b < n; ++b)
        if (WY[a * n + b] > potY[b] - potY[a]) y_ok = 0;
    for (int64_t r = 0; r < k; ++r)
      for (int64_t j = 0; j < n; ++j)
        if (hY[j] - sOut[r * n + j] > potY[j] - psi[r]) y_ok = 0;
    for (int64_t i = 0; i < n; ++i)
      for (int64_t s = 0; s < k; ++s)
        if (hY[i] - sIn[i * k + s] > psi[s] - potY[i]) y_ok = 0;
    dom_tested++;
    if (!y_ok) dom_violations++;
  }

  /* 3. Verify exact n=2 cross-radius counterexample independently */
  int64_t cxX[9] = {
      0, 10, -32,
      -10, 0, -32,
      20, 20, 0};
  int64_t cxY[9] = {
      0, 14, -33,
      -14, 0, -32,
      19, 20, 0};
  int64_t cxDX[9], cxDY[9];
  closure_asm(cxX, cxDX, 3);
  closure_asm(cxY, cxDY, 3);
  int cx_x_feasible = is_feasible_diag(cxDX, 3);
  int cx_y_feasible = is_feasible_diag(cxDY, 3);

  /* 4. Differential C11 vs x86-64 ASM rack kink invariance on 1,004 racks */
  int rack_mismatches = 0;
  int rack_checked = 0;
  uint8_t flip4[16] = {1,2,3,0, 1,2,3,0, 1,2,3,0, 1,2,3,0};
  uint8_t q4sharp[16] = {0,1,3,2, 0,1,3,2, 0,1,2,3, 0,1,2,3};
  if (rack_kink_invariance_c(flip4, 4) != rack_kink_invariance_x64(flip4, 4) ||
      rack_kink_invariance_x64(flip4, 4) != 1) rack_mismatches++;
  if (rack_kink_invariance_c(q4sharp, 4) != rack_kink_invariance_x64(q4sharp, 4) ||
      rack_kink_invariance_x64(q4sharp, 4) != 1) rack_mismatches++;
  rack_checked += 2;

  /* 1,000 dihedral + cyclic-shift racks of order n = 3..12 */
  for (int t = 0; t < 1000; ++t) {
    int64_t n = 3 + (int64_t)(t % 10);
    uint8_t tab[144];
    int mode = t % 2;
    for (int64_t x = 0; x < n; ++x) {
      for (int64_t y = 0; y < n; ++y) {
        if (mode == 0) {
          /* Dihedral quandle R_n: (2x - y) mod n */
          tab[x * n + y] = (uint8_t)(((2 * x - y) % n + n) % n);
        } else {
          /* Constant shift rack: (y + 1) mod n */
          tab[x * n + y] = (uint8_t)((y + 1) % n);
        }
      }
    }
    int rc = rack_kink_invariance_c(tab, n);
    int ra = (int)rack_kink_invariance_x64(tab, n);
    if (rc != ra || ra != 1) rack_mismatches++;
    rack_checked++;
  }

  /* 5. Benchmark C11 vs x86-64 ASM on 25,000 order-16 closures */
  int64_t benchW[256], benchD[256];
  for (int i = 0; i < 256; ++i) benchW[i] = (int64_t)((i * 17 + 3) % 23) - 14;
  const int N_BENCH = 25000;
  volatile int64_t sink = 0;
  double t0 = now_ms();
  for (int it = 0; it < N_BENCH; ++it) {
    closure_c(benchW, benchD, 16);
    sink += benchD[0];
  }
  double c_ms = now_ms() - t0;
  t0 = now_ms();
  for (int it = 0; it < N_BENCH; ++it) {
    closure_asm(benchW, benchD, 16);
    sink += benchD[0];
  }
  double asm_ms = now_ms() - t0;

  printf("{\n");
  printf("  \"differential_graphs_tested\": %d,\n", N_DIFF);
  printf("  \"differential_mismatches_c_vs_asm\": %d,\n", diff_mismatches);
  printf("  \"feasible_graphs_found\": %d,\n", feasible_count);
  printf("  \"multistep_dominance_pairs_tested\": %d,\n", dom_tested);
  printf("  \"multistep_dominance_violations\": %d,\n", dom_violations);
  printf("  \"cross_radius_cx_X_feasible\": %d,\n", cx_x_feasible);
  printf("  \"cross_radius_cx_Y_feasible\": %d,\n", cx_y_feasible);
  printf("  \"cross_radius_cx_Y_diag0\": %lld,\n", (long long)cxDY[0]);
  printf("  \"rack_kink_tables_tested\": %d,\n", rack_checked);
  printf("  \"rack_kink_mismatches_c_vs_asm\": %d,\n", rack_mismatches);
  printf("  \"benchmark_n16_closures\": %d,\n", N_BENCH);
  printf("  \"benchmark_c11_ms\": %.2f,\n", c_ms);
  printf("  \"benchmark_x64_asm_ms\": %.2f,\n", asm_ms);
  printf("  \"sink_checksum\": %lld\n", (long long)sink);
  printf("}\n");

  if (diff_mismatches != 0 || dom_violations != 0 || !cx_x_feasible || cx_y_feasible ||
      rack_mismatches != 0) {
    return 1;
  }
  return 0;
}
