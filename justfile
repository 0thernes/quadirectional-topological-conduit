# justfile for quadirectional-topological-conduit v1.0.0
set windows-shell := ["pwsh.exe", "-NoLogo", "-Command"]

default:
    @just --list

demo:
    uv run python examples/quickstart_demo.py

axioms:
    uv run python scripts/check_readme_axioms.py

test:
    uv run --with pytest --with pyyaml --with jsonschema pytest -v

lint:
    cargo clippy --manifest-path engines/rust_certifier/Cargo.toml --all-targets -- -D warnings
    uv run python scripts/check_readme_axioms.py

sanitize:
    clang -std=c11 -O1 -g -fsanitize=undefined -fsanitize-trap=undefined -DNO_ASM_ORACLE engines/c_oracle/tropical_oracle.c -o engines/c_oracle/tropical_oracle_ubsan.exe
    ./engines/c_oracle/tropical_oracle_ubsan.exe

reproduce:
    uv run python scripts/verify_lean_six_kernels.py
    uv run python scripts/check_readme_axioms.py
    uv run --with matplotlib --with numpy python scripts/generate_figures.py
    Set-Location -LiteralPath paper; tectonic -X compile main.tex --outdir build --keep-intermediates --keep-logs
    uv run --with pytest --with pyyaml --with jsonschema pytest -v
    uv run python scripts/verify_hashes.py

mutants:
    uv run --with pytest --with pyyaml --with jsonschema pytest -v -k "test_b13_mutation"
    # Optional Rust mutant check when cargo-mutants is installed:
    # cargo mutants --manifest-path engines/rust_certifier/Cargo.toml

verify-lean:
    uv run python scripts/verify_lean_six_kernels.py

figures:
    uv run --with matplotlib --with numpy python scripts/generate_figures.py

paper:
    Set-Location -LiteralPath paper; tectonic -X compile main.tex --outdir build --keep-intermediates --keep-logs

hashes:
    uv run python scripts/verify_hashes.py

audit:
    pwsh -File scripts/Audit-Repo.ps1 -Path . -Json dist/repo_audit.json -Markdown dist/repo_audit.md
