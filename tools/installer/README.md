# ZOOS Installation & Assurance Package v1.0.2

## Overview

This package installs and assures the ZOOS repository on supported Windows
development systems. It is local, evidence-producing, resumable, rollback-aware,
and governed by an explicit final approval gate.

Version 1.0.2 adds primitive-safe JSON serialization, explicit persisted
rollback-plan validation, target-state revalidation immediately before
promotion, verified same-run replacement backups, and receipt-bound rollback
for new installations. It preserves the 1.0.1 process-architecture,
verification-scope, approval, failure-evidence, and Markdown corrections.

The installer does not change canonical ZOOS behavior. It does not modify parser,
normalizer, routing, Council, evidence, decision, engine, contract, schema, or
registry semantics.

Generated state is external to the repository. The default state root is:

```text
C:\SimbaDev\ZOOS-Install-State
```

Override it with `-StatePath`.

## Placement rationale

The repository has a general `tools` area but no installation framework.
`tools/installer` is therefore the minimum coherent tracked location. The
existing `tools/orchestration/stage4` scaffold concerns a separately governed
canonical development stage and is not repurposed.

## Architecture

```text
Install-ZOOS.ps1
    |
    +-- package and source integrity
    +-- environment and prerequisite assessment
    +-- benchmark and validation runner
    +-- external run journal and integrity-protected state
    +-- safe-repair allowlist
    +-- isolated staging
    +-- approval packet
    +-- explicit approval verification
    +-- atomic promotion
    +-- post-promotion validation
    `-- rollback and knowledge record
```

Every invocation ends in exactly one state:

- `ASSESSED`
- `READY_FOR_FINAL_APPROVAL`
- `READY_WITH_WARNINGS`
- `BLOCKED`
- `PROMOTED`
- `VERIFIED`
- `ROLLED_BACK`
- `FAILED_SAFE`

A stop-level governance condition returns `BLOCKED` with
`CONFERENCE_REQUIRED`.

## Mode reference

| Mode | Purpose |
|---|---|
| `Assess` | Inspect source, package, host, prerequisites, and current validation |
| `Full` | Assess, snapshot, stage, validate, benchmark, and produce approval evidence |
| `Resume` | Continue an integrity-verified run using its stable run ID |
| `Repair` | Apply only allowlisted installer-owned repairs |
| `Verify` | Revalidate the isolated staged installation |
| `Approve` | Record an explicit authority decision for an exact run and package |
| `Promote` | Verify approval, promote staging, validate, and roll back on failure |
| `Rollback` | Restore the verified prior target state and create a receipt |
| `Report` | Return the persisted run state and approval-packet location |

All modes support explicit source, target, state, and run paths. The entry point
also supports offline, noninteractive, structured-output, verbose, `WhatIf`, and
policy-bounded `Force` parameters.

## Normal installation workflow

```powershell
.\tools\installer\Install-ZOOS.ps1 -Mode Assess `
  -SourcePath C:\SimbaDev\ZOOS `
  -TargetPath C:\SimbaDev\ZOOS-Installed `
  -StatePath C:\SimbaDev\ZOOS-Install-State

.\tools\installer\Install-ZOOS.ps1 -Mode Full `
  -SourcePath C:\SimbaDev\ZOOS `
  -TargetPath C:\SimbaDev\ZOOS-Installed `
  -StatePath C:\SimbaDev\ZOOS-Install-State `
  -RunId <RUN_ID>
```

`Full` always stops before promotion. It returns
`READY_FOR_FINAL_APPROVAL`, `READY_WITH_WARNINGS`, or a safe blocking state.

## Repair workflow

Repairs are controlled by `installer.policy.json`. Each repair records its
finding, allowlist basis, rollback status, immediate verification, and retained
or rolled-back result.

Limits:

- maximum repair passes: 3;
- maximum retries per transient operation: 3;
- bounded delays: 1, 2, and 4 seconds;
- no infinite loops.

Allowlisted categories are installer-owned directory creation, installer report
regeneration, same-run staging restoration, verified stale-lock removal, writable
user staging selection, and bounded transient retry.

## Resume workflow

Use the original run ID:

```powershell
.\tools\installer\Install-ZOOS.ps1 -Mode Resume -RunId <RUN_ID> `
  -SourcePath C:\SimbaDev\ZOOS `
  -TargetPath C:\SimbaDev\ZOOS-Installed `
  -StatePath C:\SimbaDev\ZOOS-Install-State
```

Resume validates the persisted state hash before continuing. Changed
environmental and source assumptions are rechecked.

## Approval and promotion workflow

Review:

```text
<STATE_PATH>\runs\<RUN_ID>\final_approval_packet.md
```

Record explicit approval:

```powershell
.\tools\installer\Install-ZOOS.ps1 -Mode Approve -RunId <RUN_ID> `
  -SourcePath C:\SimbaDev\ZOOS `
  -TargetPath C:\SimbaDev\ZOOS-Installed `
  -StatePath C:\SimbaDev\ZOOS-Install-State `
  -ApprovingAuthority "Simba Kanjanda" `
  -ApprovalDecision APPROVE
```

Promote only after approval:

```powershell
.\tools\installer\Install-ZOOS.ps1 -Mode Promote -RunId <RUN_ID> `
  -SourcePath C:\SimbaDev\ZOOS `
  -TargetPath C:\SimbaDev\ZOOS-Installed `
  -StatePath C:\SimbaDev\ZOOS-Install-State
```

The approval record must match the run ID, source commit, package hash, and target
path. Promotion revalidates the target and automatically rolls back on blocking
failure.

## Rollback workflow

```powershell
.\tools\installer\Install-ZOOS.ps1 -Mode Rollback -RunId <RUN_ID> `
  -SourcePath C:\SimbaDev\ZOOS `
  -TargetPath C:\SimbaDev\ZOOS-Installed `
  -StatePath C:\SimbaDev\ZOOS-Install-State
```

Backups are retained after successful rollback.

## Offline workflow

Add `-Offline`. The installer does not require network access for repository
validation. If a future required payload is unavailable offline, readiness is
not claimed and the missing item is reported precisely.

## Safety model

The installer:

- validates source identity and package hashes;
- refuses unrelated dirty-source changes;
- uses isolated staging;
- verifies target ownership;
- requires a rollback plan before target modification;
- requires explicit matching approval;
- never weakens security controls;
- never installs system-wide software;
- never rewrites Git history;
- never suppresses failed validation;
- redacts secret-like fields from structured evidence.

## Prohibited actions

The authoritative prohibited-action list is in `installer.policy.json`. It
includes canonical changes, accepted-change changes, registry semantics,
contracts, runtime behavior, parser or normalizer behavior, routing, execution
policy, history rewriting, unknown file deletion, security weakening, secret
exposure, unvalidated promotion, and validation suppression.

## Contingency matrix

| Condition | Behavior |
|---|---|
| No network or proxy/DNS failure | Continue only when all required payloads are local; otherwise report unavailable material |
| Missing/unsupported Git or PowerShell | `BLOCKED` and `CONFERENCE_REQUIRED` |
| No administrator rights | Continue only for user-owned writable paths |
| Insufficient disk or permissions | `BLOCKED` |
| Wrong branch, commit, or tag | `BLOCKED` and `CONFERENCE_REQUIRED` |
| Unrelated dirty source | `BLOCKED` without discarding changes |
| Checksum failure | `BLOCKED` and `CONFERENCE_REQUIRED` |
| Interrupted run | Resume only after state-integrity verification |
| Stale lock | Remove only after proving no active process |
| Active lock | `BLOCKED` |
| Unknown target installation | `BLOCKED` and `CONFERENCE_REQUIRED` |
| Staging validation failure | `FAILED_SAFE` |
| Approval mismatch | `BLOCKED` |
| Post-promotion failure | Automatic rollback |
| Rollback failure | `BLOCKED` and `CONFERENCE_REQUIRED` |

## Evidence and logs

Each run stores journals, environment evidence, benchmarks, validation results,
correction records, rollback plan, source-integrity evidence, proposed inventory,
approval packets, approval record, and receipts under:

```text
<STATE_PATH>\runs\<RUN_ID>\
```

The external knowledge base is:

```text
<STATE_PATH>\knowledge\installer_knowledge.jsonl
```

Knowledge classifications are `OBSERVED`, `INFERRED_UNCALIBRATED`, `VALIDATED`,
`FALSIFIED`, and `DEFERRED`. Knowledge never changes canonical policy.

## Troubleshooting

1. Read `run_state.json` and `unresolved_flags.json`.
2. Review `journal.jsonl`.
3. Confirm branch, commit, and accepted tag.
4. Run `Report` with the same run ID.
5. Do not delete locks unless the recorded process is confirmed inactive.
6. Do not bypass checksum, validation, approval, backup, or rollback failures.
7. Use a governance conference for `CONFERENCE_REQUIRED`.

The installer does not claim capabilities beyond those implemented and exercised
by `tests/run_tests.ps1` and the non-promoting self-assessment.
