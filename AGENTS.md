# Codex Instructions for ZOOS

## Repository authority

- `00_Canonical` contains protected canonical truth.
- `01_Applications` contains applied work.
- `02_Evidence` contains source and outcome evidence.
- `03_Calibration` contains calibration records.
- `04_Knowledge` contains operational learning.
- `05_Evolution` contains proposed and accepted changes.
- `06_Prompts` contains model-facing instructions.
- `07_Evaluations` contains benchmarks and regression tests.

## Mandatory rule

Experience may update operational memory automatically.
Experience may only change canon through an explicit evidence-gated amendment.

## Codex behavior

1. Do not edit `00_Canonical` unless the task explicitly references an accepted Level 3 amendment.
2. Put proposed canonical changes in `05_Evolution/change_proposals`.
3. Preserve existing evidence and historical records.
4. Never rewrite prior decisions without retaining an audit trail.
5. Distinguish:
   - Opportunity failure
   - Market-test design failure
   - Execution failure
   - Measurement failure
   - Timing failure
6. Keep GinzaAIpro as the primary active application.
7. Prefer extending existing schemas and run calls over creating duplicate structures.
8. Run regression checks before implementing accepted canonical changes.
