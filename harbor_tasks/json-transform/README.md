# JSON Transform — Harbor Task

A Harbor task that transforms user records JSON: normalizes names to title case, computes `total_spent`, and sets a `high_value` flag.

**Repository:** [github.com/vijayshreepathak/harbor-xelron](https://github.com/vijayshreepathak/harbor-xelron)

---

## Run Instructions (Quick Start)

Ensure **Docker** is installed and running. From the repo root:

**1. Build the image:**
```powershell
cd harbor_tasks/json-transform/environment
docker build -t json-transform-env .
```

**2. Run solution + tests:**
```powershell
# Run from repo root (e.g. C:\Users\You\harbor-xelron or F:\Xel-New)
$repoRoot = (Get-Location).Path
docker run --rm `
  -v "${repoRoot}/harbor_tasks/json-transform/solution:/solution:ro" `
  -v "${repoRoot}/harbor_tasks/json-transform/tests:/tests:ro" `
  json-transform-env `
  sh -c "/solution/solve.sh && mkdir -p /logs/verifier && /tests/test.sh"
```

**Expected output:** `Solution written to /app/output.json` and `1 passed` from pytest.

---

## Table of Contents

- [Overview](#overview)
- [Architecture](#architecture)
- [Directory Structure](#directory-structure)
- [Data Flow](#data-flow)
- [Prerequisites](#prerequisites)
- [Quick Start (Docker)](#quick-start-docker)
- [Harbor Validation](#harbor-validation)
- [Expected Output](#expected-output)

---

## Overview

**Task:** Read `/app/input.json`, transform each user record, and write `/app/output.json`.

**Transform rules:**
| Field | Transformation |
|-------|----------------|
| `name` | Title case (e.g. "jane DOE" → "Jane Doe") |
| `total_spent` | Sum of all `purchases[].amount` (0 if empty) |
| `high_value` | `true` if `total_spent >= 100.0`, else `false` |

---

## Architecture

### High-Level Flow

```mermaid
flowchart TB
    subgraph Host["Host Machine"]
        HARBOR[Harbor CLI]
    end

    subgraph DOCKER["Docker Container"]
        subgraph ENV["Environment (/app)"]
            INPUT["📄 input.json"]
            OUTPUT["📄 output.json"]
        end

        subgraph SOLUTION["Solution (Oracle)"]
            SOLVE["solve.sh"]
        end

        subgraph VERIFIER["Verifier"]
            TEST["test.sh"]
            PYTEST["pytest"]
            REWARD["/logs/verifier/reward.txt"]
        end

        INPUT -->|reads| SOLVE
        SOLVE -->|writes| OUTPUT
        OUTPUT -->|validates| PYTEST
        TEST --> PYTEST
        PYTEST -->|writes 1 or 0| REWARD
    end

    HARBOR -->|orchestrates| DOCKER
```

### Component Architecture

```mermaid
flowchart LR
    subgraph BUILD["Build Phase"]
        DF[Dockerfile]
        IJ[input.json]
        DF --> IMG[🐳 Docker Image]
        IJ --> IMG
    end

    subgraph RUNTIME["Runtime Phase"]
        IMG --> CTN[Container]
        SOL[solution/]
        TST[tests/]
        SOL --> CTN
        TST --> CTN
    end

    subgraph PATHS["Container Paths"]
        direction TB
        P1["/app/input.json (baked in)"]
        P2["/app/output.json (agent writes)"]
        P3["/solution/solve.sh (mounted)"]
        P4["/tests/test.sh (mounted)"]
        P5["/logs/verifier/reward.txt (verifier writes)"]
    end
```

### Harbor Agent Modes

```mermaid
flowchart TB
    subgraph ORACLE["Oracle Agent"]
        O1[Copy solution/ to /solution]
        O2[Execute solve.sh]
        O3[Run test.sh]
        O4[Reward: 1.0 ✓]
        O1 --> O2 --> O3 --> O4
    end

    subgraph NOP["NOP Agent"]
        N1[Do nothing]
        N2[Run test.sh]
        N3[No output.json → FAIL]
        N4[Reward: 0.0 ✗]
        N1 --> N2 --> N3 --> N4
    end
```

---

## Directory Structure

```
harbor_tasks/json-transform/
├── README.md                 # This file
├── task.toml                  # Task metadata (memory_mb, storage_mb, timeouts)
├── instruction.md            # Agent instructions
├── environment/
│   ├── Dockerfile             # Container: Python 3.12, curl, jq, input.json
│   └── input.json             # Sample input data
├── solution/
│   └── solve.sh               # Reference solution (Python inline)
└── tests/
    ├── test.sh                # Runs pytest, writes reward.txt
    └── test_outputs.py        # Validates output schema and values
```

---

## Data Flow

```mermaid
sequenceDiagram
    participant Agent
    participant Input
    participant Solve
    participant Output
    participant Pytest
    participant Reward

    Note over Input,Reward: Oracle / Agent Run
    Agent->>Solve: Execute solve.sh
    Solve->>Input: Read /app/input.json
    Solve->>Output: Write /app/output.json
    Agent->>Pytest: Execute test.sh → pytest
    Pytest->>Input: Read input (expected values)
    Pytest->>Output: Read output (actual values)
    Pytest->>Reward: Write 1 or 0 to reward.txt
```

---

## Prerequisites

| Tool | Purpose | Install |
|------|---------|---------|
| **Docker** | Run container | [docker.com](https://docker.com) |
| **Python 3.12+** | (Optional) Local run | Included in image |
| **uv** | Harbor CLI deps | `irm https://astral.sh/uv/install.ps1 \| iex` |

---

## Quick Start (Docker)

### 1. Build the environment image

```bash
cd harbor_tasks/json-transform/environment
docker build -t json-transform-env .
```

### 2. Run the solution and tests

From the **task root** (`harbor_tasks/json-transform/`):

```bash
docker run --rm \
  -v "$(pwd)/solution:/solution:ro" \
  -v "$(pwd)/tests:/tests:ro" \
  json-transform-env \
  sh -c "/solution/solve.sh && mkdir -p /logs/verifier && /tests/test.sh"
```

**Windows PowerShell:**

```powershell
docker run --rm `
  -v "f:\Xel-New\harbor_tasks\json-transform\solution:/solution:ro" `
  -v "f:\Xel-New\harbor_tasks\json-transform\tests:/tests:ro" `
  json-transform-env `
  sh -c "/solution/solve.sh && mkdir -p /logs/verifier && /tests/test.sh"
```

### 3. Inspect output (optional)

```bash
docker run --rm -v "$(pwd)/solution:/solution:ro" json-transform-env /solution/solve.sh
docker run --rm json-transform-env cat /app/output.json
```

---

## Harbor Validation

From the **Harbor repo root**:

```bash
# Install dependencies
uv sync

# Oracle: runs solution → expected reward 1.0
uv run harbor run --agent oracle --path harbor_tasks/json-transform --job-name test-oracle

# NOP: does not run solution → expected reward 0.0
uv run harbor run --agent nop --path harbor_tasks/json-transform --job-name test-nop

# Lint
uvx ruff check harbor_tasks/json-transform
```

---

## Expected Output

**Input** (`environment/input.json`):

```json
[
  {"id": 1, "name": "alice johnson", "email": "alice@example.com", "purchases": [{"amount": 25.0}, {"amount": 80.0}]},
  {"id": 2, "name": "BOB smith", "email": "bob@example.com", "purchases": []},
  {"id": 3, "name": "charlie", "email": "charlie@example.com", "purchases": [{"amount": 40.0}, {"amount": 70.0}, {"amount": 5.5}]}
]
```

**Output** (`/app/output.json`):

```json
[
  {"id": 1, "name": "Alice Johnson", "email": "alice@example.com", "total_spent": 105.0, "high_value": true},
  {"id": 2, "name": "Bob Smith", "email": "bob@example.com", "total_spent": 0.0, "high_value": false},
  {"id": 3, "name": "Charlie", "email": "charlie@example.com", "total_spent": 115.5, "high_value": true}
]
```

---

## Notes

- **Absolute paths:** Use `/app/input.json` and `/app/output.json` (Harbor convention).
- **No hardcoding:** `solve.sh` computes from input; no `echo` of fixed output.
- **Dockerfile:** Does not copy `tests/` or `solution/`; Harbor mounts them at runtime.
- **Line endings:** Shell scripts use LF (`.gitattributes` enforces this).
