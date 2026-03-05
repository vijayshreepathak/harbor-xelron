#!/usr/bin/env bash
set -euo pipefail

# Install uvx (uv) tool quickly and run pytest inside the container.
# We use uvx to run pytest as recommended; do not install pytest in Dockerfile.
# The tests assume /app/output.json is present after agent/solution runs.

# Install uv (astral) if not present
if ! command -v uvx >/dev/null 2>&1; then
  curl -LsSf https://astral.sh/uv/install.sh | sh
  # load uv environment
  # The official installer writes $HOME/.local/bin/env which sets PATH for uvx
  if [ -f "$HOME/.local/bin/env" ]; then
    # shellcheck source=/dev/null
    source "$HOME/.local/bin/env"
  fi
fi

# Run pytest on our test file
uvx --python 3.12 --with pytest==8.4.1 pytest /tests/test_outputs.py

if [ $? -eq 0 ]; then
  echo 1 > /logs/verifier/reward.txt
else
  echo 0 > /logs/verifier/reward.txt
fi
