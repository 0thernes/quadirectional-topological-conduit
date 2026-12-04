#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
# Copyright (c) 2026 Alexander Stephen Donahue.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

TASK="${1:-check}"
case "$TASK" in
  demo)   uv run python examples/quickstart_demo.py ;;
  test)   uv run --with pytest --with pyyaml --with jsonschema pytest -v ;;
  hashes) uv run python scripts/verify_hashes.py ;;
  audit)  bash scripts/audit-repo.sh . ;;
  check|all)
    uv run python scripts/check_readme_axioms.py
    uv run --with pytest --with pyyaml --with jsonschema pytest -v
    uv run python scripts/verify_hashes.py
    ;;
  *)
    echo "Usage: $0 {check|demo|test|hashes|audit|all}" >&2
    exit 2
    ;;
esac
