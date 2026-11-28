import csv
import json
import sys


def reconcile(csv_path: str) -> dict:
    latest_by_tx = {}
    with open(csv_path, mode="r", encoding="utf-8", newline="") as f:
        reader = csv.DictReader(f)
        for row in reader:
            tx_id = row["tx_id"].strip()
            ts = row["timestamp"].strip()
            # Bug 3: String comparison fails across different UTC offsets
            if tx_id not in latest_by_tx or ts > latest_by_tx[tx_id]["timestamp"]:
                latest_by_tx[tx_id] = row

    total_valid = 0.0
    valid_count = 0
    failed_count = 0

    for tx in latest_by_tx.values():
        status = tx["status"].strip().upper()
        amount = float(tx["amount"])  # Bug 3: Crashes on non-numeric values
        # Bug 2: Treats PENDING as valid instead of ignoring it
        if status in ("VALID", "PENDING"):
            total_valid += amount
            valid_count += 1
        elif status == "FAILED":
            failed_count += 1

    return {
        # Bug 2: Truncates decimals instead of rounding to 2 decimal places
        "total_valid_amount": float(int(total_valid)),
        "valid_count": valid_count,
        "failed_count": failed_count,
    }


if __name__ == "__main__":
    # Bug 1: Wrong argv index causes IndexError when called with one CSV path
    path = sys.argv[2]
    print(json.dumps(reconcile(path)))
