# Add `json-transform` Harbor task — normalize user records

**Summary**

Adds an easy Harbor task `harbor_tasks/json-transform` that reads `/app/input.json`, normalizes names, computes `total_spent`, and sets `high_value` boolean. Includes environment image, solution, and tests that produce the verifier reward.

**Validation**

- **Oracle run (expected):** `uv run harbor run --agent oracle --path harbor_tasks/json-transform --job-name test-oracle`
  - Result file: `harbor_tasks/json-transform/oracle_output.txt`
  - Expected reward: `1.0`
  - *Note: Full Oracle run was blocked by disk space during `uv sync`. Manual Docker verification confirmed solution + tests pass.*

- **NOP run (expected):** `uv run harbor run --agent nop --path harbor_tasks/json-transform --job-name test-nop`
  - Result file: `harbor_tasks/json-transform/nop_output.txt`
  - Expected reward: `0.0`

**Lint**

- `uvx ruff check harbor_tasks/json-transform` output: `harbor_tasks/json-transform/ruff_output.txt`
- Result: All checks passed!

**Notes**

- Solution uses `/app/input.json` and writes `/app/output.json`.
- Dockerfile does not copy `tests/` or `solution/` and does not install pytest (tests install pytest via `uvx` inside `tests/test.sh`).
- `memory_mb` and `storage_mb` are provided in `task.toml`.

**Artifacts**

- `oracle_output.txt` — Oracle run logs / manual verification notes
- `nop_output.txt` — NOP run logs / expected behavior
- `ruff_output.txt` — lint logs
- screenshots (if any) in `harbor_tasks/json-transform/*.png`
