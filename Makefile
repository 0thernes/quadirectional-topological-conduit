.PHONY: test lint axioms verify-lean figures paper audit hashes demo

demo:
	uv run python examples/quickstart_demo.py

axioms:
	uv run python scripts/check_readme_axioms.py

test:
	uv run --with pytest --with pyyaml --with jsonschema pytest -v

lint:
	cargo clippy --manifest-path engines/rust_certifier/Cargo.toml --all-targets -- -D warnings
	uv run python scripts/check_readme_axioms.py

verify-lean:
	uv run python scripts/verify_lean_six_kernels.py

figures:
	uv run --with matplotlib --with numpy python scripts/generate_figures.py

paper:
	cd paper && tectonic -X compile main.tex --outdir build --keep-intermediates --keep-logs

hashes:
	uv run python scripts/verify_hashes.py

audit:
	pwsh -File scripts/Audit-Repo.ps1 -Path . -Json dist/repo_audit.json -Markdown dist/repo_audit.md
