---
title: "ZOOS Canonical Freeze Policy"
version: "1.0"
status: "Operational Governance"
authority: "ZOOS Constitution and Controlled Self-Evolution"
baseline_commit: "d0162a3"
effective_date: "2026-07-23"
---

# ZOOS Canonical Freeze Policy v1.0

## Governing purpose

Protect the ratified Stage 1 specification family from silent semantic change while
allowing controlled implementation and correction.

## Protected canonical surface

The eight versioned specifications in `00_Constitution`, `01_Execution`,
`02_Engines`, `03_Council`, `04_Evidence`, `05_Invocation`, `06_Output`, and
`07_Knowledge`, plus accepted-change records and explicitly incorporated legacy
canon. Frozen baseline: `d0162a3`.

## Change classification

- **Correction:** Repairs spelling, link, or encoding without changing meaning.
- **Clarification:** Makes existing meaning explicit; requires impact review.
- **Amendment:** Changes canonical meaning; requires the full amendment process.
- **Extension:** Adds a governed concern without contradicting canon.
- **Implementation change:** Alters non-canonical behavior while preserving contracts.

Direct semantic edits are prohibited. Permissible non-semantic edits retain an audit
trail and pass regression validation. No change may be mislabeled to avoid review.

## Emergency correction

Document the defect and harm, constrain the patch, identify an accountable owner,
run available regression checks, obtain ratifier approval, record the exception,
and complete retrospective challenger review.

## Supersession and versioning

Never erase prior canon. A replacement names what it supersedes, increments the
appropriate version, supplies migration instructions, and preserves history.

## Evidence and accepted changes

Canonical change requires deficiency evidence, affected cases, alternatives,
challenger review, compatibility and downstream impact, falsification or reversal
conditions, regression results, ratifier, and effective date. Only an accepted-change
record authorizes implementation.

## Enforcement

`validation/run_all.ps1` checks canonical presence, metadata, authority, links,
terminology, and Stage 2 conformance. Blocking regression failures prevent acceptance.
