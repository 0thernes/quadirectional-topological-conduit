#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
# Copyright (c) 2026 Alexander Stephen Donahue.
"""Verify that the verbatim `#print axioms` block embedded in README.md matches
`dist/AXIOMS.txt` byte-for-byte and contains zero forbidden axioms."""
from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def main() -> None:
    axioms_txt = (ROOT / "dist" / "AXIOMS.txt").read_text(encoding="utf-8").strip().replace("\r\n", "\n")
    readme = (ROOT / "README.md").read_text(encoding="utf-8").replace("\r\n", "\n")
    m = re.search(r"<!-- AXIOMS_START -->\n(.*?)\n<!-- AXIOMS_END -->", readme, flags=re.S)
    if not m:
        print("FAIL: Missing <!-- AXIOMS_START --> ... <!-- AXIOMS_END --> block in README.md")
        sys.exit(1)
    embedded = m.group(1).strip()
    if embedded != axioms_txt:
        print("FAIL: README.md axioms block diverges from dist/AXIOMS.txt!")
        sys.exit(1)
    for bad in ("sorryAx", "Classical.choice", "Lean.ofReduceBool", "Lean.trustCompiler"):
        if bad in axioms_txt:
            print(f"FAIL: Forbidden axiom token `{bad}` present in dist/AXIOMS.txt!")
            sys.exit(1)
    lines = [l for l in axioms_txt.splitlines() if l.strip()]
    zero_ax = sum(1 for l in lines if "does not depend on any axioms" in l)
    print(f"PASS: README.md matches dist/AXIOMS.txt verbatim ({len(lines)} audited theorems, {zero_ax} zero-axiom, 0 Classical.choice, 0 forbidden axioms).")


if __name__ == "__main__":
    main()
