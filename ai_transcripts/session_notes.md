# Harbor RL Canary Session Notes
- Task: tasks/reconcile-bug (3-bug Python CLI: CLI arg index, PENDING/rounding, cross-timezone timestamp & invalid-row handling)
- Runs: Run 1 (baseline) and Run 2 (ablation with /app/sample_transactions.csv) using terminus-2 and gemini/gemini-2.5-flash (-k 3 -n 1)
- Verifier & Anti-Hacking: Dense test.sh (0.00 to 1.00) verified against oracle (1.00) and hack.sh (0.00)
