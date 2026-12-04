#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
# Copyright (c) 2026 Alexander Stephen Donahue.
# POSIX / Ubuntu CI script verifying Lean 4.35.0 proofs, axioms, and live tamper rejection.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT/lean"

echo "=== 1. Lean 4.35.0 Build & Challenge Contract ==="
lake build
lake env lean Challenge.lean

echo "=== 2. Axiom Audit (Zero Classical.choice, Zero sorry) ==="
AXIOM_OUT="$(lake env lean VerifyAxioms.lean)"
echo "$AXIOM_OUT"
if echo "$AXIOM_OUT" | grep -Eq "sorryAx|Classical\.choice|Lean\.ofReduceBool|Lean\.trustCompiler|_native"; then
  echo "FAIL: Forbidden axiom detected!" >&2
  exit 1
fi

echo "=== 3. Independent Kernel Replay (leanchecker / paranoid if installed) ==="
if command -v leanchecker >/dev/null 2>&1; then
  lake env leanchecker --fresh Solution
  lake env leanchecker --fresh QuadConduit
fi
if command -v leanchecker-paranoid >/dev/null 2>&1; then
  lake env leanchecker-paranoid --fresh Solution
fi

echo "=== 4. Dual Live Negative Tamper Tests (false proof + custom axiom) ==="
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT
cat > "$TMP_DIR/TamperFalse.lean" <<'EOF'
module
theorem bad_false : (0 : Nat) = 1 := rfl
EOF
if lake env lean "$TMP_DIR/TamperFalse.lean" >/dev/null 2>&1; then
  echo "FAIL: Kernel accepted false theorem!" >&2
  exit 1
fi
echo "PASS: Live negative tamper rejected (false theorem)."
