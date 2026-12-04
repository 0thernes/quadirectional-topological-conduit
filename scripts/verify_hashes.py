#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
# Copyright (c) 2026 Alexander Stephen Donahue.
"""Generate (`--write`) or verify (`--verify`, default) SHA-256 hashes in MANIFEST.sha256."""
from __future__ import annotations

import argparse
import hashlib
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MANIFEST = ROOT / "MANIFEST.sha256"
DATA_MANIFEST = ROOT / "data" / "MANIFEST.sha256"

INCLUDE_GLOBS = [
    "VERSION",
    "PREREGISTRATION.md",
    "DEVIATIONS.md",
    "CLAIMS.md",
    "LIMITATIONS.md",
    "FALSIFIABILITY.md",
    "REPLICATION.md",
    "CITATION.cff",
    "formalization.yaml",
    "repo.yaml",
    "lean/lean-toolchain",
    "lean/lakefile.toml",
    "lean/comparator.json",
    "lean/STATEMENT_FIDELITY.md",
    "lean/*.lean",
    "lean/QuadConduit/*.lean",
    "third_party/moonlab/*",
    "third_party/qgtl/*.h",
    "third_party/qgtl/*.c",
    "third_party/qgtl/stub/*.h",
    "data/*.json",
    "data/*.txt",
    "paper/main.tex",
    "paper/refs.bib",
    "paper/figures/*.pdf",
    "docs/media/*.png",
    "dist/AXIOMS.txt",
    "dist/six_kernel_report.json",
    "dist/Donahue_2026_quadirectional_topological_conduit.pdf",
    "dist/arxiv_submission.tar.gz",
]


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()


def collect_files() -> list[Path]:
    seen: dict[str, Path] = {}
    for pattern in INCLUDE_GLOBS:
        for p in sorted(ROOT.glob(pattern)):
            if p.is_file():
                rel = p.relative_to(ROOT).as_posix()
                seen[rel] = p
    return [seen[k] for k in sorted(seen)]


def write_manifest() -> None:
    files = collect_files()
    lines = [f"{sha256_file(p)}  {p.relative_to(ROOT).as_posix()}" for p in files]
    MANIFEST.write_bytes(("\n".join(lines) + "\n").encode("utf-8"))
    data_files = sorted(
        p for p in (ROOT / "data").iterdir()
        if p.is_file() and p.name not in ("MANIFEST.sha256", "MANIFEST.sha256.tsr", "MANIFEST.sha256.ots")
    )
    data_lines = [f"{sha256_file(p)}  {p.name}" for p in data_files]
    DATA_MANIFEST.write_bytes(("\n".join(data_lines) + "\n").encode("utf-8"))
    print(f"Wrote MANIFEST.sha256 ({len(lines)} artifacts, LF) and data/MANIFEST.sha256 ({len(data_lines)} datasets, LF).")


def verify_manifest() -> None:
    if not MANIFEST.exists() or not DATA_MANIFEST.exists():
        print("FAIL: MANIFEST.sha256 or data/MANIFEST.sha256 does not exist.")
        sys.exit(1)
    bad = 0
    for mf, base in ((MANIFEST, ROOT), (DATA_MANIFEST, ROOT / "data")):
        lines = [l.strip() for l in mf.read_text(encoding="utf-8").splitlines() if l.strip()]
        for line in lines:
            expected, rel = line.split("  ", 1)
            p = base / rel
            if not p.exists():
                print(f"FAIL: missing file {rel} (listed in {mf.relative_to(ROOT).as_posix()})")
                bad += 1
                continue
            actual = sha256_file(p)
            if actual != expected:
                print(f"FAIL: hash mismatch on {rel} (expected {expected[:12]}..., got {actual[:12]}...)")
                bad += 1
    if bad:
        sys.exit(1)
    n_root = len([l for l in MANIFEST.read_text(encoding="utf-8").splitlines() if l.strip()])
    n_data = len([l for l in DATA_MANIFEST.read_text(encoding="utf-8").splitlines() if l.strip()])
    print(f"PASS: Verified {n_root} digests in MANIFEST.sha256 and {n_data} digests in data/MANIFEST.sha256.")


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--write", action="store_true", help="Regenerate MANIFEST.sha256")
    args = ap.parse_args()
    if args.write:
        write_manifest()
    else:
        verify_manifest()


if __name__ == "__main__":
    main()
