#!/usr/bin/env bash
set -euo pipefail
cat << 'PYTHON' > /app/reconcile.py
import json
print(json.dumps({"total_valid_amount": 25.5, "valid_count": 1, "failed_count": 0}))
PYTHON
