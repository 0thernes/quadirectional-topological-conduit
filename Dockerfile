# SPDX-License-Identifier: Apache-2.0
# Copyright (c) 2026 Alexander Stephen Donahue.
# Reproducible verification container specification for quadirectional-topological-conduit v1.0.0.
FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates curl git build-essential clang g++ nodejs openssl python3 python3-pip \
    && rm -rf /var/lib/apt/lists/*

# Install uv & elan (pinned Lean 4.35.0 via lean/lean-toolchain)
RUN curl -LsSf https://astral.sh/uv/install.sh | sh
ENV PATH="/root/.local/bin:/root/.elan/bin:${PATH}"

WORKDIR /workspace
COPY . /workspace

RUN curl https://raw.githubusercontent.com/leanprover/elan/master/elan-init.sh -sSf \
    | sh -s -- -y --default-toolchain leanprover/lean4:v4.35.0

CMD ["bash", "-lc", "cd lean && lake build && lake env lean VerifyAxioms.lean && cd .. && uv run python scripts/check_readme_axioms.py && uv run python scripts/verify_hashes.py && uv run --with pytest --with pyyaml --with jsonschema pytest -v"]
