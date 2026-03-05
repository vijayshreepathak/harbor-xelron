import json
from pathlib import Path

OUTPUT = Path("/app/output.json")
INPUT = Path("/app/input.json")


def load_json(p: Path):
    assert p.exists(), f"{p} not found"
    return json.loads(p.read_text(encoding="utf-8"))


def test_output_schema_and_values():
    out = load_json(OUTPUT)
    inp = load_json(INPUT)

    # same length
    assert isinstance(out, list), "output must be a list"
    assert len(out) == len(inp), "output length must match input length"

    # quick mapping from id -> computed fields
    by_id = {item["id"]: item for item in out}
    assert all(isinstance(item.get("id"), int) for item in out)

    # verify computed values match expected calculation
    for rec in inp:
        rid = rec["id"]
        transformed = by_id.get(rid)
        assert transformed is not None, f"missing id {rid} in output"
        # name title-case check
        expected_name = " ".join(p.capitalize() for p in rec.get("name", "").split())
        assert transformed["name"] == expected_name
        # total_spent
        purchases = rec.get("purchases", [])
        expected_total = sum(float(p.get("amount", 0)) for p in purchases)
        # allow small rounding tolerance
        assert abs(float(transformed["total_spent"]) - expected_total) < 1e-6
        # high_value flag
        assert transformed["high_value"] == (expected_total >= 100.0)
