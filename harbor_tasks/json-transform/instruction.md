# JSON Transform: normalize user records

You are given an input JSON file at `/app/input.json` containing an array of user records. Each record has fields like:

- `id` (integer)
- `name` (string, may be mixed case)
- `email` (string)
- `purchases` (array of objects with `amount` numbers)

Your task (agent) must:

1. Read `/app/input.json`.
2. Normalize each record:
   - Convert `name` to title case (e.g. "jane DOE" -> "Jane Doe").
   - Compute `total_spent` = sum of all `purchases[].amount` (0 if purchases empty).
   - Add a boolean `high_value` flag: `true` if `total_spent >= 100.0`, else `false`.
3. Write the transformed JSON array to `/app/output.json`.

Output schema example (for each user):
```json
{
  "id": 123,
  "name": "Jane Doe",
  "email": "jane@example.com",
  "total_spent": 135.5,
  "high_value": true
}
```

Constraints:

* Do computation in the container non-interactively.
* Use absolute paths (`/app/input.json`, `/app/output.json`).
* Task must be deterministic and reproducible.
