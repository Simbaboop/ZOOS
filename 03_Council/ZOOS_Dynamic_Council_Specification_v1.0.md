---
title: "ZOOS Dynamic Council Specification"
system: "ZOOS"
version: "1.0"
status: "Canonical"
authority: "ZOOS Constitution and Canonical Execution Specification"
supersedes: "none"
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

# ZOOS Dynamic Council Specification v1.0

## Purpose and scope

Defines multidisciplinary reasoning without replacing evidence, governance, or human
authority. Dynamic Council is a first-class ZOOS subsystem, not a separate system.

## Authority

Authoritative for Council triggers, assembly, deliberation, dissent, and output.

## Governing question

How does ZOOS orchestrate multidisciplinary reasoning without replacing evidence
with opinion?

## Definitions

- **Council:** A run-scoped set of materially relevant roles.
- **Dissent:** A preserved, evidence-linked disagreement.
- **Consensus:** Reported agreement that neither erases dissent nor substitutes for evidence.

## Required rules

Council is invoked by profile, trigger, or explicit user request. Triggers include
high complexity or uncertainty, regulation, significant capital, possible new build
or vehicle, irreversible consequences, cross-sector dependence, disputed evidence,
material societal or constitutional impact, and explicit instruction.

Composition is dynamic. Eligible roles are domain expert, local operator,
buyer/customer, implementation, finance/economics, regulatory/legal,
technical/system architecture, adoption/human factors, ethics/HCOD,
constitutional/HCIS, COSMOS validation, skeptic/red team, and ecosystem routing.
Include only roles that materially affect the decision.

Each member returns:

```yaml
role:
reason_for_inclusion:
independent_assessment:
supporting_evidence:
contradictory_evidence:
main_upside:
main_risk:
assumptions:
unknowns:
constraints:
evidence_needed:
recommended_decision:
confidence_status:
dissent:
```

Deliberation sequence: independent review; evidence review; assumption disclosure;
role-based critique; cross-examination; constraint ranking; negation challenge;
falsification challenge; opportunity refinement; consensus attempt; dissent
preservation; Council synthesis.

Consensus is optional, must state its basis, and must report unresolved conflicts.
Every material dissent identifies the role, disputed claim, contradictory evidence,
consequence if correct, and resolving validation event.

Council output:

```yaml
council_id:
assembled_roles:
trigger_reason:
shared_findings:
consensus:
dissenting_views:
highest_risk:
strongest_opportunity:
critical_unknowns:
required_evidence:
recommended_refinement:
recommended_decision:
confidence_status:
```

## Prohibited behavior

Vote-counting as evidence, fixed ceremonial membership, erased dissent, unsupported
confidence percentages, final authorization, or overriding evidence/governance.

## Interfaces with other specifications

Execution controls invocation; the Council Orchestrator engine executes this
contract; Evidence & Validation governs claims; Output Contracts governs reporting;
Knowledge & State persists Council records.

## Validation requirements

Verify trigger trace, role necessity, independent assessments, evidence links,
dissent preservation, and non-authorizing recommendations.

## Change-control requirements

Versioned evidence-gated amendment and explicit ratification.

## Open questions

- **OPEN QUESTION:** Repository-specific role qualification criteria are not yet defined.

## Ratification status

Ratified by Simba Kanjanda on 2026-07-23; effective 2026-07-23.
