# ZOOS Regression Validation

Run all blocking checks:

```powershell
.\validation\run_all.ps1
```

The runner executes category scripts, prints PASS/FAIL/WARN, exits non-zero on a
blocking failure, and writes a timestamped report under `reports/`. Fixtures are
isolated and must never enter evidence or calibration logs.
