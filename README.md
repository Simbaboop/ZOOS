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
- `MONITOR`
- `SCALE`
- `PARTNER`
- `BUILD`
- `ARCHIVE`

`BUILD`, `SCALE`, and external execution remain subject to human authorization.

Calibration reviews return:

- `CALIBRATED`
- `OPERATIONAL UPDATE`
- `CANONICAL CHANGE PROPOSAL`

## Repository layers

1. `00_Canonical` — protected definitions, protocols, rules, and run calls.
2. `01_Applications` — applied ZOOS work, beginning with GinzaAIpro.
3. `02_Evidence` — sources, observations, interviews, experiments, and outcomes.
4. `03_Calibration` — prediction, decision, ranking, and process calibration.
5. `04_Knowledge` — operational patterns and learned knowledge.
6. `05_Evolution` — evidence-gated change proposals and ratified amendments.
7. `06_Prompts` — model-facing prompts, schemas, and adapters.
8. `07_Evaluations` — benchmark, regression, and model-comparison tests.

## Canonical specification family

| Order | Canonical Specification | Governing Question | Status |
|---:|---|---|---|
| 1 | [ZOOS Constitution v1.0](00_Constitution/ZOOS_Constitution_v1.0.md) | Why does ZOOS exist and what may it never violate? | Canonical |
| 2 | [Canonical Execution Specification v1.0](01_Execution/ZOOS_Canonical_Execution_Specification_v1.0.md) | How must a run execute? | Canonical |
| 3 | [Dynamic Council Specification v1.0](03_Council/ZOOS_Dynamic_Council_Specification_v1.0.md) | How is complex reasoning orchestrated? | Canonical |
| 4 | [Engine Specification v1.0](02_Engines/ZOOS_Engine_Specification_v1.0.md) | What engine contracts govern intelligence production? | Canonical |
| 5 | [Evidence & Validation Specification v1.0](04_Evidence/ZOOS_Evidence_and_Validation_Specification_v1.0.md) | What evidence justifies changing a decision? | Canonical |
| 6 | [Knowledge & State Specification v1.0](07_Knowledge/ZOOS_Knowledge_and_State_Specification_v1.0.md) | How does ZOOS preserve state and learn? | Canonical |
| 7 | [Invocation Standard v1.0](05_Invocation/ZOOS_Invocation_Standard_v1.0.md) | How does a user communicate intent simply while retaining access to full capability? | Canonical |
| 8 | [Output Contracts v1.0](06_Output/ZOOS_Output_Contracts_v1.0.md) | What must each run return? | Canonical |

Dependency map:

```text
Constitution
    ├── Invocation Standard
    │       ↓
    └── Execution Specification
            ├── Engines
            ├── Dynamic Council
            ├── Evidence & Validation
            ├── Knowledge & State
            └── Output Contracts
```

The legacy `00_Canonical` files remain preserved. See
[Migration from Legacy Canon](MIGRATION_FROM_LEGACY_CANON.md) for supersession scope.

## Stage 2 — Operational validation

Stage 1 is frozen at baseline commit `d0162a3`. Stage 2 adds controlled operational
infrastructure around that canon:

- [Governance](08_Governance/README.md)
- [Regression validation](validation/README.md)
- [Reference implementations](09_Reference_Implementations/README.md)
- [Calibration engine](10_Calibration/README.md)
- [Local runtime MVP](runtime/README.md)

GinzaAIpro remains the primary active reference application. Stage 2 artifacts
validate and implement the canonical specifications; they do not replace them.

## Development phases

ZOOS maturity is governed by the
[Canonical Development Phases roadmap](08_Governance/ZOOS_Canonical_Development_Phases_v1.0.md).
Stage 1 is ratified and frozen, Stage 2 infrastructure is implemented, and Stage 3
is authorized as a production-oriented runtime foundation. Stages 4 and 5 remain
gated; software maturity is not empirical maturity.

Stage 3 runtime scope and local examples are documented in the
[runtime guide](runtime/README.md). The foundation remains local, deterministic,
human-governed, and `UNCALIBRATED`; it is not a production-completion claim.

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
