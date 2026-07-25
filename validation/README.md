# ZOOS Regression Validation

Stage 3 expands blocking validation across invocation inference, governed engine
metadata, evidence provenance and separation, canonical decision requirements,
development phases, Generic runtime independence, and the bounded GinzaAIpro
adapter. Existing Stage 2 categories remain blocking.

Run all blocking checks:

```powershell
.\validation\run_all.ps1
```

The runner executes category scripts, prints PASS/FAIL/WARN, exits non-zero on a
blocking failure, and writes a timestamped report under `reports/`. Fixtures are
isolated and must never enter evidence or calibration logs.
