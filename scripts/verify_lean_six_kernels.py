#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""
Full 6-Kernel Independent Lean 4.35.0 Verification Harness + Axiom Hygiene +
Static Safety Scan + Negative Tamper Test + Palomar Challenge Contract Check.

Verifies `QuadConduit` and `Solution` across:
  1. lean.exe (v4.35.0 via `lake build`)
  2. leanchecker.exe --fresh (Solution & QuadConduit)
  3. leanchecker-paranoid.exe --fresh (Solution)
  4. con-leche.exe --verified (verified Rust kernel on Solution.export)
  5. con-ron.exe --verified (arena Rust kernel on Solution.export)
  6. nanoda_bin.exe (independent Rust kernel on Solution.export)
Plus live negative tamper test proving the kernel rejects `0 = 1`.
"""
from __future__ import annotations

import json
import os
import re
import subprocess
import sys
import tempfile
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LEAN_DIR = ROOT / "lean"
DIST_DIR = ROOT / "dist"
TOOLCHAIN_BIN = Path(r"C:\Users\Alexa\.elan\toolchains\leanprover--lean4---v4.35.0\bin")

# STRICT: ZERO Classical.choice permitted on any headline / contract / witness theorem!
PERMITTED_AXIOMS = {"propext", "Quot.sound"}
FORBIDDEN_TOKENS = [
    r"\bsorry\b",
    r"\badmit\b",
    r"\bnative_decide\b",
    r"\bunsafe\b",
    r"\bpartial\b",
    r"@\[extern\b",
    r"@\[implemented_by\b",
    r"^\s*axiom\s+",
    r"\bimplemented_by\b",
]


def run_cmd(
    cmd: list[str],
    cwd: Path,
    env: dict[str, str],
    stdout_path: Path | None = None,
    timeout: int = 600,
):
    t0 = time.perf_counter()
    if stdout_path is not None:
        with open(stdout_path, "wb") as out_fh:
            proc = subprocess.run(
                cmd, cwd=str(cwd), env=env, stdout=out_fh, stderr=subprocess.PIPE, timeout=timeout
            )
        elapsed = time.perf_counter() - t0
        return proc.returncode, "", proc.stderr.decode("utf-8", errors="replace"), elapsed
    proc = subprocess.run(
        cmd,
        cwd=str(cwd),
        env=env,
        capture_output=True,
        text=True,
        encoding="utf-8",
        errors="replace",
        timeout=timeout,
    )
    elapsed = time.perf_counter() - t0
    return proc.returncode, proc.stdout, proc.stderr, elapsed


def static_scan_and_count() -> dict:
    lean_files = sorted(LEAN_DIR.rglob("*.lean"))
    lean_files = [p for p in lean_files if ".lake" not in p.parts]
    violations = []
    theorem_counts = {}
    total_theorems = 0
    total_lines = 0
    max_lines = 0
    max_file = ""
    missing_module_header = []

    for p in lean_files:
        rel = p.relative_to(LEAN_DIR).as_posix()
        txt = p.read_text(encoding="utf-8")
        lines = txt.splitlines()
        total_lines += len(lines)
        if len(lines) > max_lines:
            max_lines = len(lines)
            max_file = rel
        if not re.search(r"^\s*module\s*$", txt, flags=re.M):
            missing_module_header.append(rel)
        if rel == "Challenge.lean":
            continue
        clean = re.sub(r"/-.*?-/", "", txt, flags=re.S)
        clean = re.sub(r"--[^\n]*", "", clean)
        for pat in FORBIDDEN_TOKENS:
            for m in re.finditer(pat, clean, flags=re.M):
                violations.append({"file": rel, "pattern": pat, "match": m.group(0)})
        cnt = len(re.findall(r"^\s*(?:private\s+)?theorem\s+", clean, flags=re.M))
        theorem_counts[rel] = cnt
        total_theorems += cnt

    challenge_txt = (LEAN_DIR / "Challenge.lean").read_text(encoding="utf-8")
    challenge_bytes = (LEAN_DIR / "Challenge.lean").stat().st_size
    challenge_lines = len(challenge_txt.splitlines())

    return {
        "lean_file_count": len(lean_files),
        "total_lean_lines": total_lines,
        "max_lines_per_file": max_lines,
        "max_lines_file": max_file,
        "palomar_10k_line_cap_ok": max_lines < 10000,
        "palomar_module_headers_ok": len(missing_module_header) == 0,
        "missing_module_headers": missing_module_header,
        "challenge_lines": challenge_lines,
        "challenge_bytes": challenge_bytes,
        "palomar_challenge_cap_ok": challenge_lines <= 1000 and challenge_bytes <= 102400,
        "total_verified_theorems": total_theorems,
        "forbidden_token_violations": violations,
        "theorem_counts": theorem_counts,
    }


def main() -> None:
    DIST_DIR.mkdir(parents=True, exist_ok=True)
    env = os.environ.copy()
    env["PATH"] = str(TOOLCHAIN_BIN) + ";" + env.get("PATH", "")

    print("=== 1. Static Hygiene Scan & Theorem Count ===", flush=True)
    scan = static_scan_and_count()
    print(
        f"Files: {scan['lean_file_count']}, Lines: {scan['total_lean_lines']:,}, "
        f"Max file: {scan['max_lines_file']} ({scan['max_lines_per_file']} < 10,000), "
        f"Verified theorems: {scan['total_verified_theorems']}, "
        f"Module headers OK: {scan['palomar_module_headers_ok']}, "
        f"Violations: {len(scan['forbidden_token_violations'])}",
        flush=True,
    )
    assert len(scan["forbidden_token_violations"]) == 0, f"Forbidden: {scan['forbidden_token_violations']}"
    assert scan["palomar_10k_line_cap_ok"]
    assert scan["palomar_module_headers_ok"], f"Missing module headers: {scan['missing_module_headers']}"
    assert scan["palomar_challenge_cap_ok"]

    lake_exe = str(TOOLCHAIN_BIN / "lake.exe")
    print("\n=== 2. Kernel 1: lake build & Verbatim #print axioms ===", flush=True)
    rc, out, err, dt_build = run_cmd([lake_exe, "build"], LEAN_DIR, env)
    assert rc == 0, f"lake build failed:\n{out}\n{err}"
    rc, out, err, dt_ax = run_cmd([lake_exe, "env", "lean", "VerifyAxioms.lean"], LEAN_DIR, env)
    assert rc == 0, f"VerifyAxioms failed:\n{out}\n{err}"

    axioms_path = DIST_DIR / "AXIOMS.txt"
    axioms_path.write_text(out.strip() + "\n", encoding="utf-8")
    axiom_lines = [l.strip() for l in out.splitlines() if l.strip()]
    bad_axioms = []
    zero_axiom_count = 0
    for l in axiom_lines:
        if "does not depend on any axioms" in l:
            zero_axiom_count += 1
        elif "depends on axioms:" in l:
            m = re.search(r"\[([^\]]*)\]", l)
            used = {a.strip() for a in m.group(1).split(",") if a.strip()} if m else set()
            if not used.issubset(PERMITTED_AXIOMS):
                bad_axioms.append({"line": l, "used": sorted(used)})
    print(
        f"Audited {len(axiom_lines)} theorems ({zero_axiom_count} ZERO-axiom, "
        f"{len(axiom_lines) - zero_axiom_count} within [propext, Quot.sound], "
        f"{len(bad_axioms)} forbidden) in {dt_ax:.2f}s",
        flush=True,
    )
    assert len(bad_axioms) == 0, f"Forbidden axioms found: {bad_axioms}"

    results = {
        "kernel_1_lean_4_35_0": {
            "status": "PASS",
            "seconds": round(dt_build, 3),
            "verified_theorems": scan["total_verified_theorems"],
        },
        "axioms_audit": {
            "status": "PASS",
            "audited_count": len(axiom_lines),
            "zero_axiom_count": zero_axiom_count,
            "permitted_axioms_enforced": sorted(PERMITTED_AXIOMS),
            "classical_choice_used": False,
        },
    }

    rc, lean_path_out, err_lp, _ = run_cmd(
        [lake_exe, "env", sys.executable, "-c", "import os; print(os.environ['LEAN_PATH'])"],
        LEAN_DIR,
        env,
    )
    assert rc == 0, f"Failed to read LEAN_PATH: {err_lp}"
    exp_env = env.copy()
    exp_env["LEAN_PATH"] = lean_path_out.strip()

    print("\n=== 3. Kernels 2 & 3: leanchecker --fresh & leanchecker-paranoid --fresh ===", flush=True)
    for kname, exe, mod in [
        ("kernel_2_leanchecker_Solution", "leanchecker.exe", "Solution"),
        ("kernel_2b_leanchecker_QuadConduit", "leanchecker.exe", "QuadConduit"),
        ("kernel_3_leanchecker_paranoid_Solution", "leanchecker-paranoid.exe", "Solution"),
    ]:
        rc, out, err, dt = run_cmd([lake_exe, "env", str(TOOLCHAIN_BIN / exe), "--fresh", mod], LEAN_DIR, env)
        print(f"  {kname}: rc={rc} ({dt:.2f}s)", flush=True)
        assert rc == 0, f"{kname} failed:\n{out}\n{err}"
        results[kname] = {"status": "PASS", "seconds": round(dt, 3), "mode": "--fresh"}

    export_file = DIST_DIR / "Solution.export"
    print("\n=== 4. Export Solution.export via leanexport (binary stdout) ===", flush=True)
    rc, _, err, dt = run_cmd(
        [str(TOOLCHAIN_BIN / "leanexport.exe"), "Solution"],
        LEAN_DIR,
        exp_env,
        stdout_path=export_file,
    )
    export_size = export_file.stat().st_size
    print(f"  leanexport Solution -> {export_file.name} ({export_size:,} bytes) in {dt:.2f}s, rc={rc}", flush=True)
    assert rc == 0 and export_size > 10000, f"leanexport failed: {err}"
    results["leanexport"] = {"status": "PASS", "bytes": export_size, "seconds": round(dt, 3)}

    print("\n=== 5. Kernel 4: con-leche --verified ===", flush=True)
    rc, out, err, dt = run_cmd(
        [str(TOOLCHAIN_BIN / "con-leche.exe"), "--verified", "--jobs=8", str(export_file)],
        LEAN_DIR,
        exp_env,
        timeout=900,
    )
    print(f"  con-leche --verified: rc={rc} ({dt:.2f}s) stdout={out.strip()[:160]}", flush=True)
    assert rc == 0, f"con-leche failed:\n{out}\n{err}"
    results["kernel_4_con_leche_verified"] = {"status": "PASS", "seconds": round(dt, 3), "output": out.strip()[:240]}

    print("\n=== 6. Kernel 5: con-ron --verified ===", flush=True)
    rc, out, err, dt = run_cmd(
        [str(TOOLCHAIN_BIN / "con-ron.exe"), "--verified", "--jobs=8", str(export_file)],
        LEAN_DIR,
        exp_env,
        timeout=900,
    )
    print(f"  con-ron --verified: rc={rc} ({dt:.2f}s) stdout={out.strip()[:160]}", flush=True)
    assert rc == 0, f"con-ron failed:\n{out}\n{err}"
    results["kernel_5_con_ron_verified"] = {"status": "PASS", "seconds": round(dt, 3), "output": out.strip()[:240]}

    print("\n=== 7. Kernel 6: nanoda_bin ===", flush=True)
    nanoda_cfg = DIST_DIR / "nanoda_config.json"
    nanoda_cfg.write_text(
        json.dumps(
            {
                "export_file_path": str(export_file),
                "use_stdin": False,
                "permitted_axioms": ["propext", "Classical.choice", "Quot.sound"],
                "unpermitted_axiom_hard_error": False,
                "nat_extension": True,
                "string_extension": True,
                "print_success_message": True,
            },
            indent=2,
        ),
        encoding="utf-8",
    )
    rc, out, err, dt = run_cmd([str(TOOLCHAIN_BIN / "nanoda_bin.exe"), str(nanoda_cfg)], LEAN_DIR, exp_env, timeout=900)
    print(f"  nanoda_bin: rc={rc} ({dt:.2f}s) stdout={out.strip()[:160]}", flush=True)
    assert rc == 0, f"nanoda_bin failed:\n{out}\n{err}"
    results["kernel_6_nanoda_bin"] = {"status": "PASS", "seconds": round(dt, 3), "output": out.strip()[:240]}

    print("\n=== 8. Negative Tamper Test (Verify Kernel Rejects False Proof) ===", flush=True)
    with tempfile.NamedTemporaryFile(mode="w", suffix=".lean", dir=str(LEAN_DIR), delete=False, encoding="utf-8") as tf:
        tf.write("theorem tamper_must_fail : (0 : Nat) = 1 := rfl\n")
        tamper_path = Path(tf.name)
    try:
        rc, out, err, dt = run_cmd([lake_exe, "env", "lean", str(tamper_path)], LEAN_DIR, env)
        print(f"  negative_tamper_test: rc={rc} (expected != 0) in {dt:.2f}s", flush=True)
        assert rc != 0, "CRITICAL: Lean kernel accepted 0 = 1!"
        results["negative_tamper_test"] = {"status": "PASS", "rejected_with_rc": rc, "seconds": round(dt, 3)}
    finally:
        tamper_path.unlink(missing_ok=True)

    print("\n=== 9. Palomar Challenge.lean Typecheck ===", flush=True)
    rc, out, err, dt = run_cmd([lake_exe, "env", "lean", "Challenge.lean"], LEAN_DIR, env)
    print(f"  Challenge.lean typecheck: rc={rc} ({dt:.2f}s)", flush=True)
    assert rc == 0, f"Challenge.lean failed:\n{out}\n{err}"
    results["challenge_typecheck"] = {"status": "PASS", "seconds": round(dt, 3)}

    if export_size > 25_000_000:
        export_file.unlink(missing_ok=True)
        print(f"  (Cleaned transient {export_size:,}-byte {export_file.name})", flush=True)

    report = {
        "lean_toolchain": "leanprover/lean4:v4.35.0",
        "static_scan": scan,
        "kernels": results,
        "independent_kernels_passed": 6,
        "all_passed": True,
    }
    report_path = DIST_DIR / "six_kernel_report.json"
    report_path.write_text(json.dumps(report, indent=2), encoding="utf-8")
    print(f"\nALL 6 INDEPENDENT LEAN KERNELS PASSED! Report written to {report_path}", flush=True)


if __name__ == "__main__":
    main()
