# Controlled Evolution Layer

This layer implements the three controlled self-evolution levels:

1. Level 1 operational learning is recorded in evidence, calibration, knowledge,
   and evaluation artifacts without changing canonical meaning.
2. Level 2 proposals use `change_proposals/CHANGE_PROPOSAL_TEMPLATE.md`. A proposal
   has no canonical authority.
3. Level 3 amendments require the complete evidence gate, challenger review,
   downstream-impact analysis, versioned decision, regression results, explicit
   ratification, release notes, and migration instructions when applicable.

Only an amendment with an explicit accepted decision, decision date, version, and
authorized ratifier may be placed in `accepted_changes`. Only that ratified
amendment authorizes corresponding edits to `00_Canonical`. Rejected proposals and
all prior versions remain preserved for audit.
