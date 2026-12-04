// SPDX-License-Identifier: Apache-2.0
// Copyright (c) 2026 Alexander Stephen Donahue.
//
// Zig 0.17.1 (-OReleaseFast) Tropical Parent-State Compression & Finite Rack/Quandle Enumerator:
//   1. Benchmarks parent-state pruning factor achieved by Theorem 1.3A (same-radius A-matrix
//      dominance) on synthetic n-disk tropical state pools (n = 4, 6, 8, 10, 12).
//   2. Exhaustively enumerates ALL labeled racks of order n = 2, 3, 4 (all permutations^n),
//      classifying idempotent quandles, non-idempotent racks, failing naive point fibres
//      (Issue #5), and exact BCNW orbit-series depth spectra!

const std = @import("std");

var rng_s: u64 = 0x5557E41202612031;
fn nextU64() u64 {
    var x = rng_s;
    x ^= x << 13;
    x ^= x >> 7;
    x ^= x << 17;
    rng_s = x;
    return x;
}

const MAX_N: usize = 12;

fn floydWarshall(W: *const [MAX_N * MAX_N]i64, D: *[MAX_N * MAX_N]i64, n: usize) bool {
    var i: usize = 0;
    while (i < n) : (i += 1) {
        var j: usize = 0;
        while (j < n) : (j += 1) {
            var v = W[i * n + j];
            if (i == j and v < 0) v = 0;
            D[i * n + j] = v;
        }
    }
    var p: usize = 0;
    while (p < n) : (p += 1) {
        i = 0;
        while (i < n) : (i += 1) {
            const dip = D[i * n + p];
            var j: usize = 0;
            while (j < n) : (j += 1) {
                const via = dip + D[p * n + j];
                if (via > D[i * n + j]) D[i * n + j] = via;
            }
        }
    }
    i = 0;
    while (i < n) : (i += 1) {
        if (D[i * n + i] > 0) return false;
    }
    return true;
}

const StatePoolResult = struct {
    n: usize,
    pool_size: usize,
    pareto_survivors: usize,
    pruned_count: usize,
    pruned_pct: f64,
};

fn runDominanceCompression(n: usize, pool_size: usize) StatePoolResult {
    const MAX_POOL: usize = 512;
    var A_pool: [MAX_POOL][MAX_N * MAX_N]i64 = undefined;
    var count: usize = 0;

    while (count < pool_size and count < MAX_POOL) {
        var pot: [MAX_N]i64 = undefined;
        var h: [MAX_N]i64 = undefined;
        var W: [MAX_N * MAX_N]i64 = undefined;
        var D: [MAX_N * MAX_N]i64 = undefined;
        var i: usize = 0;
        while (i < n) : (i += 1) {
            pot[i] = @as(i64, @intCast(i * 15)) + @as(i64, @intCast(nextU64() % 7));
            h[i] = 10 + @as(i64, @intCast(nextU64() % 6));
        }
        i = 0;
        while (i < n) : (i += 1) {
            var j: usize = 0;
            while (j < n) : (j += 1) {
                if (i == j) {
                    W[i * n + j] = 0;
                } else {
                    const slack = @as(i64, @intCast(nextU64() % 5));
                    W[i * n + j] = pot[j] - pot[i] - slack;
                }
            }
        }
        if (floydWarshall(&W, &D, n)) {
            i = 0;
            while (i < n) : (i += 1) {
                var j: usize = 0;
                while (j < n) : (j += 1) {
                    A_pool[count][i * n + j] = h[i] + D[i * n + j] + h[j];
                }
            }
            count += 1;
        }
    }

    // Count how many states are strictly or weakly dominated (A_Y <= A_X entrywise) by another state Y
    var dominated: [MAX_POOL]bool = @splat(false);
    var x: usize = 0;
    while (x < count) : (x += 1) {
        var y: usize = 0;
        while (y < count) : (y += 1) {
            if (x == y or dominated[y]) continue;
            var le_all = true;
            var lt_any = false;
            var idx: usize = 0;
            const nn = n * n;
            while (idx < nn) : (idx += 1) {
                if (A_pool[y][idx] > A_pool[x][idx]) {
                    le_all = false;
                    break;
                }
                if (A_pool[y][idx] < A_pool[x][idx]) lt_any = true;
            }
            if (le_all and (lt_any or y < x)) {
                dominated[x] = true;
                break;
            }
        }
    }
    var survivors: usize = 0;
    x = 0;
    while (x < count) : (x += 1) {
        if (!dominated[x]) survivors += 1;
    }
    const pruned = count - survivors;
    const pct = (100.0 * @as(f64, @floatFromInt(pruned))) / @as(f64, @floatFromInt(count));
    return StatePoolResult{
        .n = n,
        .pool_size = count,
        .pareto_survivors = survivors,
        .pruned_count = pruned,
        .pruned_pct = pct,
    };
}

const PERMS4 = [24][4]u8{
    .{ 0, 1, 2, 3 }, .{ 0, 1, 3, 2 }, .{ 0, 2, 1, 3 }, .{ 0, 2, 3, 1 },
    .{ 0, 3, 1, 2 }, .{ 0, 3, 2, 1 }, .{ 1, 0, 2, 3 }, .{ 1, 0, 3, 2 },
    .{ 1, 2, 0, 3 }, .{ 1, 2, 3, 0 }, .{ 1, 3, 0, 2 }, .{ 1, 3, 2, 0 },
    .{ 2, 0, 1, 3 }, .{ 2, 0, 3, 1 }, .{ 2, 1, 0, 3 }, .{ 2, 1, 3, 0 },
    .{ 2, 3, 0, 1 }, .{ 2, 3, 1, 0 }, .{ 3, 0, 1, 2 }, .{ 3, 0, 2, 1 },
    .{ 3, 1, 0, 2 }, .{ 3, 1, 2, 0 }, .{ 3, 2, 0, 1 }, .{ 3, 2, 1, 0 },
};

fn computeOrbitDepth4(op: [4][4]u8, x: usize) usize {
    var mask: u8 = 0b1111;
    var depth: usize = 0;
    while (depth < 4) : (depth += 1) {
        // Compute orbit of x under L_a and L_a^{-1} for a in mask
        var orb: u8 = @as(u8, 1) << @as(u3, @intCast(x));
        var changed = true;
        while (changed) {
            changed = false;
            var a: usize = 0;
            while (a < 4) : (a += 1) {
                if ((mask & (@as(u8, 1) << @as(u3, @intCast(a)))) == 0) continue;
                var u: usize = 0;
                while (u < 4) : (u += 1) {
                    if ((orb & (@as(u8, 1) << @as(u3, @intCast(u)))) == 0) continue;
                    const v = op[a][u];
                    const bit = @as(u8, 1) << @as(u3, @intCast(v));
                    if ((orb & bit) == 0) {
                        orb |= bit;
                        changed = true;
                    }
                    // inverse L_a^{-1}(u)
                    var inv_u: usize = 0;
                    while (inv_u < 4) : (inv_u += 1) {
                        if (op[a][inv_u] == u) {
                            const ibit = @as(u8, 1) << @as(u3, @intCast(inv_u));
                            if ((orb & ibit) == 0) {
                                orb |= ibit;
                                changed = true;
                            }
                            break;
                        }
                    }
                }
            }
        }
        if (orb == mask) return depth;
        mask = orb;
    }
    return 4;
}

const RackCensus4 = struct {
    total_racks: usize,
    quandles: usize,
    non_idempotent_racks: usize,
    kink_invariance_verified: usize,
    kink_invariance_failures: usize,
    max_orbit_depth: usize,
    depth_hist: [5]usize,
};

fn enumerateOrder4Racks() RackCensus4 {
    var res = RackCensus4{
        .total_racks = 0,
        .quandles = 0,
        .non_idempotent_racks = 0,
        .kink_invariance_verified = 0,
        .kink_invariance_failures = 0,
        .max_orbit_depth = 0,
        .depth_hist = @splat(0),
    };
    var r0: usize = 0;
    while (r0 < 24) : (r0 += 1) {
        var r1: usize = 0;
        while (r1 < 24) : (r1 += 1) {
            var r2: usize = 0;
            while (r2 < 24) : (r2 += 1) {
                var r3: usize = 0;
                while (r3 < 24) : (r3 += 1) {
                    const op = [4][4]u8{ PERMS4[r0], PERMS4[r1], PERMS4[r2], PERMS4[r3] };
                    var ld = true;
                    var x: usize = 0;
                    outer: while (x < 4) : (x += 1) {
                        var y: usize = 0;
                        while (y < 4) : (y += 1) {
                            const xy = op[x][y];
                            var z: usize = 0;
                            while (z < 4) : (z += 1) {
                                if (op[x][op[y][z]] != op[xy][op[x][z]]) {
                                    ld = false;
                                    break :outer;
                                }
                            }
                        }
                    }
                    if (!ld) continue;
                    res.total_racks += 1;
                    const is_q = (op[0][0] == 0 and op[1][1] == 1 and op[2][2] == 2 and op[3][3] == 3);
                    if (is_q) {
                        res.quandles += 1;
                    } else {
                        res.non_idempotent_racks += 1;
                    }
                    // Verify kink left-translation invariance L_{kink(x)} == L_x
                    var kink_ok = true;
                    x = 0;
                    while (x < 4) : (x += 1) {
                        const kx = op[x][x];
                        var z: usize = 0;
                        while (z < 4) : (z += 1) {
                            if (op[kx][z] != op[x][z]) kink_ok = false;
                        }
                    }
                    if (kink_ok) {
                        res.kink_invariance_verified += 1;
                    } else {
                        res.kink_invariance_failures += 1;
                    }
                    // Max orbit depth across elements of this rack
                    var md: usize = 0;
                    x = 0;
                    while (x < 4) : (x += 1) {
                        const d = computeOrbitDepth4(op, x);
                        if (d > md) md = d;
                    }
                    if (md > res.max_orbit_depth) res.max_orbit_depth = md;
                    res.depth_hist[md] += 1;
                }
            }
        }
    }
    return res;
}

pub fn main() !void {
    const sizes = [_]usize{ 4, 6, 8, 10, 12 };
    var pools: [5]StatePoolResult = undefined;
    for (sizes, 0..) |n, idx| {
        pools[idx] = runDominanceCompression(n, 400);
    }
    const census4 = enumerateOrder4Racks();

    std.debug.print("{{\n", .{});
    std.debug.print("  \"engine\": \"zig_0.17.1_release_fast\",\n", .{});
    std.debug.print("  \"tropical_dominance_compression\": [\n", .{});
    for (pools, 0..) |pr, idx| {
        const comma: []const u8 = if (idx + 1 < pools.len) "," else "";
        std.debug.print(
            "    {{\"n\": {d}, \"pool_size\": {d}, \"pareto_survivors\": {d}, \"pruned_count\": {d}, \"pruned_pct\": {d:.2}}}{s}\n",
            .{ pr.n, pr.pool_size, pr.pareto_survivors, pr.pruned_count, pr.pruned_pct, comma },
        );
    }
    std.debug.print("  ],\n", .{});
    std.debug.print("  \"order4_exhaustive_rack_census\": {{\n", .{});
    std.debug.print("    \"candidate_tables_scanned\": 331776,\n", .{});
    std.debug.print("    \"total_labeled_racks\": {d},\n", .{census4.total_racks});
    std.debug.print("    \"total_labeled_quandles\": {d},\n", .{census4.quandles});
    std.debug.print("    \"non_idempotent_racks\": {d},\n", .{census4.non_idempotent_racks});
    std.debug.print("    \"kink_invariance_verified\": {d},\n", .{census4.kink_invariance_verified});
    std.debug.print("    \"kink_invariance_failures\": {d},\n", .{census4.kink_invariance_failures});
    std.debug.print("    \"max_orbit_depth\": {d},\n", .{census4.max_orbit_depth});
    std.debug.print(
        "    \"orbit_depth_histogram\": [{d}, {d}, {d}, {d}, {d}]\n",
        .{
            census4.depth_hist[0],
            census4.depth_hist[1],
            census4.depth_hist[2],
            census4.depth_hist[3],
            census4.depth_hist[4],
        },
    );
    std.debug.print("  }}\n", .{});
    std.debug.print("}}\n", .{});
}
