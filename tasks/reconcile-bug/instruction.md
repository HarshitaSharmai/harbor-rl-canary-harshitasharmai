Fix `/app/reconcile.py` so it reconciles payment transaction CSV files and prints a JSON summary to stdout.

### CLI Usage
Invoke the script as:
`python3 /app/reconcile.py <path_to_transactions.csv>`

### Input CSV Format
The input CSV has a header row with columns:
`tx_id,timestamp,amount,status`

### Rules
1. **Deduplication:** If multiple rows have the same `tx_id`, keep only the single row with the latest chronological `timestamp` (ISO-8601 timestamps may use timezone offsets such as `Z`, `+00:00`, or `+05:30`).
2. **Invalid Rows:** Skip rows where `tx_id` is empty, `timestamp` is not a valid ISO-8601 datetime with timezone info, `amount` is not a valid non-negative number, or `status` is not `VALID`, `FAILED`, or `PENDING`.
3. **Totals:** After deduplication and filtering:
   - `VALID`: add `amount` to `total_valid_amount` and increment `valid_count`.
   - `FAILED`: increment `failed_count`.
   - `PENDING`: ignore for both counts and total amount.
4. **Output:** Print one JSON object to stdout with keys `total_valid_amount` (float rounded to 2 decimal places), `valid_count` (int), and `failed_count` (int).

### Sample Data
A sample file is provided at `/app/sample_transactions.csv`.
