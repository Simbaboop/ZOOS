---
title: "ZOOS Regression Policy"
version: "1.0"
status: "Operational Governance"
authority: "ZOOS Canonical Freeze Policy"
effective_date: "2026-07-23"
---

# ZOOS Regression Policy v1.0

Validation is mandatory before canonical amendment acceptance, after canonical or
contract implementation, before Stage 2 commits, and after changes to invocation,
ontology, engines, decisions, evidence, outputs, governance, references,
calibration, or runtime mapping.

Blocking failures include missing canon, invalid ratification metadata, broken
authoritative links, duplicate public invocation authority, unknown engine
acceptance, invalid decisions, fabricated evidence, unsupported calibrated
confidence, output-contract violations, and runtime behaviors absent from canon.
Warnings include incomplete optional examples and provisional `TBD` thresholds.

The change owner owns remediation. Reports, fixtures, command output, and baseline
snapshots are retained in `validation/reports` or the decision record. Exceptions
require scope, rationale, risk, owner, expiration or review trigger, and ratifier.

Pre-commit validation requires `git diff --check` and `validation/run_all.ps1`.
Future CI should run the same entry point without changing policy semantics.
