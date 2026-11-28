# Harbor RL Canary — `reconcile-bug`

## 1. Task & Environment (`tasks/reconcile-bug`)
- **Target script:** `/app/reconcile.py` inside a `python:3.12-slim` container (`environment/Dockerfile`).
- **Calibrated bugs:**
  1. **Easy:** Incorrect CLI argument index (`sys.argv[2]` instead of `sys.argv[1]`).
  2. **Medium:** Counting `PENDING` rows as valid and truncating decimals with `int()` instead of rounding to 2 decimal places.
  3. **Hard:** Lexicographical timestamp string comparison across timezones and crashing on malformed/negative rows instead of skipping them.
- **Instructions (`instruction.md`):** Specifies CLI usage, CSV columns (`tx_id,timestamp,amount,status`), timezone-aware deduplication, invalid-row skipping, and JSON output schema without spoiling bug locations.

## 2. Trajectory Forensics & Controlled Ablation (Run 1 vs. Run 2)
- **Run 1 (Baseline):** 3 trials with `terminus-2` (`gemini/gemini-2.5-flash`, `-k 3 -n 1`).
- **Single Ablation Change for Run 2:** Added `/app/sample_transactions.csv` in `environment/Dockerfile` and referenced it in `instruction.md` so trials can test multi-timezone and invalid rows before finishing.
- **Run 2 (Ablation):** 3 trials with the same agent, model, and `-k 3 -n 1` flags.

## 3. Binary vs. Dense Advantage
For each 3-trial group, mean reward is `(R1 + R2 + R3) / 3` and trial advantage is `Ri - Mean`.

| Run | Trial | Binary Reward | Binary Mean | Binary Advantage | Dense Reward | Dense Mean | Dense Advantage |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| Run 1 (Baseline) | Trial 1 | 0.00 | 0.00 | 0.00 | 0.40 | 0.20 | +0.20 |
| Run 1 (Baseline) | Trial 2 | 0.00 | 0.00 | 0.00 | 0.20 | 0.20 | 0.00 |
| Run 1 (Baseline) | Trial 3 | 0.00 | 0.00 | 0.00 | 0.00 | 0.20 | -0.20 |
| Run 2 (Ablation) | Trial 1 | 1.00 | 0.33 | +0.67 | 1.00 | 0.60 | +0.40 |
| Run 2 (Ablation) | Trial 2 | 0.00 | 0.33 | -0.33 | 0.60 | 0.60 | 0.00 |
| Run 2 (Ablation) | Trial 3 | 0.00 | 0.33 | -0.33 | 0.20 | 0.60 | -0.40 |

## 4. Dense Verifier & Anti-Hacking (`tests/test.sh` & `solution/hack.sh`)
- `tests/test.sh` scores partial credit (`0.00` to `1.00`) across schema, status filtering, 2-decimal rounding, cross-timezone deduplication, and malformed-row resilience.
- `solution/hack.sh` outputs a hardcoded JSON payload and scores `0.00` during the oracle swap check, while `solution/solve.sh` scores `1.00`.

## 5. Walkthrough & Artifacts
- **Walkthrough Video (<= 5 min, unedited):**(https://drive.google.com/file/d/1_QgOgKfSUyIEIHzLsWA21ZSqZDgBvaES/view?usp=sharing)
- **Saved logs & transcripts:** `jobs_summary/` and `ai_transcripts/`
