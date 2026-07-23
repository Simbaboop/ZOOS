# ZOOS Local Knowledge and Calibration Repository

ZOOS is an LLM-applied opportunity intelligence system.

This repository preserves:

- canonical rules;
- structured opportunity records;
- evidence;
- outcomes;
- calibration data;
- operational knowledge;
- benchmark evaluations;
- controlled evolution proposals.

## Governing rule

> Experience may update operational memory automatically.  
> Experience may only change canon through an explicit evidence-gated amendment.

## Current priority

ZOOS is applied primarily to GinzaAIpro decisions.

ZOOS supports the following terminal decisions:

- `REJECT`
- `ROUTE`
- `TEST`

Calibration reviews return:

- `CALIBRATED`
- `OPERATIONAL UPDATE`
- `CANONICAL CHANGE PROPOSAL`

## Repository layers

1. `00_Canonical` â€” protected definitions, protocols, rules, and run calls.
2. `01_Applications` â€” applied ZOOS work, beginning with GinzaAIpro.
3. `02_Evidence` â€” sources, observations, interviews, experiments, and outcomes.
4. `03_Calibration` â€” prediction, decision, ranking, and process calibration.
5. `04_Knowledge` â€” operational patterns and learned knowledge.
6. `05_Evolution` â€” evidence-gated change proposals and ratified amendments.
7. `06_Prompts` â€” model-facing prompts, schemas, and adapters.
8. `07_Evaluations` â€” benchmark, regression, and model-comparison tests.

## Change discipline

Operational memory may grow continuously.

Canonical files must not be changed casually. Canonical change requires:

1. a documented deficiency;
2. supporting evidence;
3. a challenger review;
4. downstream-impact analysis;
5. a versioned decision record;
6. regression testing;
7. explicit ratification.
