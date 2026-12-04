#!/usr/bin/env pwsh
# SPDX-License-Identifier: Apache-2.0
# Copyright (c) 2026 Alexander Stephen Donahue.
<#
.SYNOPSIS
  Single-command developer verification helper (Windows PowerShell, bracket-safe).
#>
param(
    [ValidateSet("check", "demo", "test", "audit", "hashes", "all")]
    [string]$Task = "check"
)
$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path -Parent $PSScriptRoot
Set-Location -LiteralPath $RepoRoot

switch ($Task) {
    "demo"   { uv run python examples/quickstart_demo.py }
    "test"   { uv run --with pytest --with pyyaml --with jsonschema pytest -v }
    "audit"  { pwsh -File scripts/Audit-Repo.ps1 -Path . -Json dist/repo_audit.json -Markdown dist/repo_audit.md }
    "hashes" { uv run python scripts/verify_hashes.py }
    "check"  {
        uv run python scripts/check_readme_axioms.py
        uv run --with pytest --with pyyaml --with jsonschema pytest -v
        uv run python scripts/verify_hashes.py
    }
    "all"    {
        uv run python scripts/check_readme_axioms.py
        uv run --with pytest --with pyyaml --with jsonschema pytest -v
        uv run python scripts/verify_hashes.py
        pwsh -File scripts/Audit-Repo.ps1 -Path . -Json dist/repo_audit.json -Markdown dist/repo_audit.md
    }
}
