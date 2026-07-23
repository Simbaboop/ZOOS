---
title: "ZOOS Invocation Standard"
system: "ZOOS"
version: "1.0"
status: "Canonical"
authority: "Governing public invocation and intent-interpretation standard for ZOOS"
supersedes: "ZOOS Run Call Registry v1.0"
depends_on:
  - "00_Constitution/ZOOS_Constitution_v1.0.md"
  - "01_Execution/ZOOS_Canonical_Execution_Specification_v1.0.md"
owners:
  - "ZOOS Canonical Architecture"
last_ratified: "2026-07-23"
ratified_by:
  - "Simba Kanjanda"
effective_date: "2026-07-23"
change_policy: "Versioned amendment and explicit ratification required"
---

# ZOOS Invocation Standard v1.0

## Purpose and scope

Defines how natural-language user intent enters ZOOS and is normalized for governed
execution. It does not redefine L1–L5, execution profiles, engines, evidence rules,
Council triggers, or output behavior.

## Authority

This is the sole canonical public-interface specification. The Constitution governs
its principles; the Execution Specification governs normalized runs.

## Governing question

**How does a user communicate intent to ZOOS through a simple, natural-language interface while preserving the system's full capability?**

## Definitions

- **Invocation:** A natural-language expression of a decision, discovery need, or
  desired outcome.
- **Intent Interpretation:** Extraction of material run requirements from the user’s
  request and context.
- **Manifest Normalization:** Auditable mapping of interpreted intent into the
  canonical Run Manifest.
- **Minimum Sufficient Route:** The least complex governed execution route capable
  of satisfying the intent.
- **Advanced override:** An optional expert-supplied constraint, not required syntax.

## Required rules

### Canonical public interface

The sole default public form is:

```text
Run ZOOS

Request:
<Natural-language request>

Level:
L1–L5 (optional)
```

`Run ZOOS` is sufficient when the request already appears in the surrounding user
message. `Request` may contain a question, goal, decision, problem, organization,
geography, domain, opportunity, comparison, or validation need.

`Level` is the only standard visible control. When omitted, the Run Controller
selects the minimum sufficient level and records the inference. Internal execution
profiles, engine selection, evidence targets, Council policy, output contracts, stop
conditions, and reasoning depth are not required from a normal user.

### Intent Before Configuration

> Users express the decision, discovery need, or outcome they seek. ZOOS determines
> the minimum sufficient execution route required to satisfy that intent while
> preserving evidence integrity, governance, negation, falsification, calibration,
> and validation.

### Zero Interface Overload

> The Zero Opportunity Overload philosophy applies equally to the user interface.
> ZOOS shall expose only information that materially changes the decision outcome
> while preserving its full internal capability.

### Progressive Disclosure

> Advanced controls remain available but shall appear only when explicitly
> requested, operationally necessary, or justified by the execution context.
> Simplicity shall be achieved by reducing cognitive burden, not by removing
> capability.

### Natural Language First

> A valid ZOOS invocation shall not require a user to know engine names, execution
> profiles, evidence schemas, Council modes, output contracts, routing logic, or
> internal architecture.

### Inference Transparency

> Every inferred, defaulted, unresolved, or overridden manifest value shall be
> recorded in the run manifest and made auditable.

### Intent interpretation and normalization

```text
User Intent
→ Intent Interpretation
→ Manifest Normalization
→ Minimum Sufficient Route Selection
→ Run Controller
→ Governed Execution
```

The interpreter infers when possible:

```yaml
decision_requested:
objective:
focus:
domain:
geography:
entities:
constraints:
execution_level:
execution_profile:
reasoning_depth:
evidence_target:
council_policy:
output_contract:
stop_conditions:
```

Every value is labeled exactly one of `USER-SUPPLIED`, `INFERRED`, `DEFAULTED`,
`UNRESOLVED`, or `OVERRIDDEN`. Consequential constraints may not be silently
inferred.

### Advanced override rule

Advanced users may optionally provide Level, Region, Constraints, Decision requested,
Council requirement, Output requirement, Evidence boundary, or Time boundary. These
are overrides, not required syntax. The Run Controller resolves defaults, constructs
the route, and records every resolution.

### Invocation examples

```text
Run ZOOS

Find practical AI opportunities for moving companies in Georgia.
```

```text
Run ZOOS

Evaluate whether this business idea deserves a market test.

Level: L4
```

```text
Run ZOOS

Compare expanding Brian's trucking operation through direct shippers, government
contracting, or brokerage partnerships.
```

```text
Run ZOOS

Validate opportunity ZOOS-GAP-001 against new evidence.
```

These are non-exhaustive examples of natural-language intent, not separate call
families, selectors, or run types.

## Prohibited behavior

Mandatory selectors; mandatory run-type menus; required engine or profile selection;
exposing internal complexity without necessity; silently inferring consequential
constraints; treating examples as the only valid syntax; separate public call
families; or redefining execution behavior in this standard.

## Interfaces with other specifications

The Constitution owns Intent Before Configuration, Zero Interface Overload, and
Progressive Disclosure. The Invocation Standard interprets intent and submits a
normalized manifest. The Run Controller owns default resolution and Minimum
Sufficient Route construction. Execution owns L1–L5 and profiles. Council owns
Council triggers. Evidence & Validation owns evidence and confidence. Output
Contracts own returned deliverables.

## Validation requirements

Validate natural-language sufficiency, optional Level behavior, inference labels,
manifest mapping, Run Controller ownership, progressive disclosure, absence of
mandatory selectors, and preservation of internal capability.

## Change-control requirements

Changes require a versioned, evidence-gated amendment and explicit ratification.

## Open questions

- **PROVISIONAL:** Runtime-specific input channels may adapt this interface without
  adding mandatory public controls.

## Ratification status

Ratified by Simba Kanjanda on 2026-07-23; effective 2026-07-23.
