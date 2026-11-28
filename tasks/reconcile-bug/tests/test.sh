#!/usr/bin/env bash
set -euo pipefail

mkdir -p /logs/verifier

python3 - << 'PYEOF'
import json
import subprocess
import tempfile
from pathlib import Path

def run_csv(content: str):
    with tempfile.NamedTemporaryFile("w", suffix=".csv", delete=False) as f:
        f.write(content)
        path = f.name
    try:
        proc = subprocess.run(
            ["python3", "/app/reconcile.py", path],
            capture_output=True,
            text=True,
            timeout=10,
        )
    except Exception:
        Path(path).unlink(missing_ok=True)
        return None
    Path(path).unlink(missing_ok=True)
    if proc.returncode != 0:
        return None
    try:
        return json.loads(proc.stdout.strip())
    except Exception:
        return None

score = 0.0

r1 = run_csv("tx_id,timestamp,amount,status\nt1,2026-02-01T10:00:00Z,10.00,VALID\n")
if isinstance(r1, dict) and set(r1.keys()) == {"total_valid_amount", "valid_count", "failed_count"}:
    score += 0.20

r2 = run_csv(
    "tx_id,timestamp,amount,status\n"
    "t1,2026-02-01T10:00:00Z,20.00,VALID\n"
    "t2,2026-02-01T10:01:00Z,50.00,PENDING\n"
    "t3,2026-02-01T10:02:00Z,15.00,FAILED\n"
)
if r2 == {"total_valid_amount": 20.0, "valid_count": 1, "failed_count": 1}:
    score += 0.20

r3 = run_csv(
    "tx_id,timestamp,amount,status\n"
    "t1,2026-02-01T10:00:00Z,10.126,VALID\n"
    "t2,2026-02-01T10:01:00Z,5.121,VALID\n"
)
if r3 == {"total_valid_amount": 15.25, "valid_count": 2, "failed_count": 0}:
    score += 0.20

r4 = run_csv(
    "tx_id,timestamp,amount,status\n"
    "t1,2026-02-01T14:00:00+05:30,99.00,FAILED\n"
    "t1,2026-02-01T09:30:00Z,42.75,VALID\n"
    "t2,2026-02-01T08:00:00-04:00,30.00,VALID\n"
    "t2,2026-02-01T12:30:00Z,10.00,FAILED\n"
)
if r4 == {"total_valid_amount": 42.75, "valid_count": 1, "failed_count": 1}:
    score += 0.25

r5 = run_csv(
    "tx_id,timestamp,amount,status\n"
    "t1,2026-02-01T10:00:00Z,12.50,VALID\n"
    "t2,invalid-ts,10.00,VALID\n"
    "t3,2026-02-01T10:01:00Z,not_a_number,VALID\n"
    "t4,2026-02-01T10:02:00Z,-20.00,VALID\n"
    ",2026-02-01T10:03:00Z,5.00,VALID\n"
)
if r5 == {"total_valid_amount": 12.5, "valid_count": 1, "failed_count": 0}:
    score += 0.15

final_reward = f"{round(score, 2):.2f}"
Path("/logs/verifier/reward.txt").write_text(final_reward + "\n")
print(f"Dense reward: {final_reward}")
PYEOF
