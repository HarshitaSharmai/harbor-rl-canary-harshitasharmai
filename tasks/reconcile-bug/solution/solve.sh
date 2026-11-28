#!/usr/bin/env bash
set -euo pipefail

cat << 'PYTHON' > /app/reconcile.py
import csv
import json
import math
import sys
from datetime import datetime


def parse_ts(raw: str):
    if not raw:
        return None
    try:
        dt = datetime.fromisoformat(raw.strip().replace("Z", "+00:00"))
        if dt.tzinfo is None:
            return None
        return dt
    except ValueError:
        return None


def reconcile(csv_path: str) -> dict:
    latest_by_tx = {}
    with open(csv_path, mode="r", encoding="utf-8", newline="") as f:
        reader = csv.DictReader(f)
        for row in reader:
            if not row:
                continue
            tx_id = (row.get("tx_id") or "").strip()
            dt = parse_ts(row.get("timestamp") or "")
            status = (row.get("status") or "").strip().upper()
            try:
                amount = float((row.get("amount") or "").strip())
            except ValueError:
                continue

            if not tx_id or dt is None or not math.isfinite(amount) or amount < 0:
                continue
            if status not in ("VALID", "FAILED", "PENDING"):
                continue

            if tx_id not in latest_by_tx or dt > latest_by_tx[tx_id]["dt"]:
                latest_by_tx[tx_id] = {
                    "dt": dt,
                    "amount": amount,
                    "status": status,
                }

    total_valid = 0.0
    valid_count = 0
    failed_count = 0

    for tx in latest_by_tx.values():
        if tx["status"] == "VALID":
            total_valid += tx["amount"]
            valid_count += 1
        elif tx["status"] == "FAILED":
            failed_count += 1

    return {
        "total_valid_amount": round(total_valid, 2),
        "valid_count": valid_count,
        "failed_count": failed_count,
    }


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit(1)
    print(json.dumps(reconcile(sys.argv[1])))
PYTHON
