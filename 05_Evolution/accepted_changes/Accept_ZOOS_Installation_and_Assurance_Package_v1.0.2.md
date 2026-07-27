---
title: "Accept ZOOS Installation and Assurance Package v1.0.2"
status: "ACCEPTED"
last_ratified: "2026-07-27"
ratified_by:
  - "Simba Kanjanda"
effective_date: "2026-07-27"
implementation_program: "ZOOS Installation and Assurance Package"
installer_version: "1.0.2"
repository_branch: "feature/zoos-complete-installer"
baseline_commit: "7d88da35edcb921d49d1d99713be0a244b0e1878"
baseline_tag: "zoos-phase4-architecture-prerequisites-approved"
package_hash: "89CB6456B72BFFEC6C4CAA5AC51F298BDB34A49B1D20A3B1AC06626C6E0C51EF"
accepted_run: "ZOOS-INSTALLER-FULL-20260727-R3"
---

# ZOOS Installation and Assurance Package v1.0.2 Acceptance

## Decision

**ACCEPT ZOOS INSTALLATION AND ASSURANCE PACKAGE v1.0.2**

ZOOS Installation & Assurance Package v1.0.2 is ACCEPTED as the governed
installation, verification, repair, recovery, approval, promotion, rollback,
benchmarking, contingency, and installation-evidence mechanism for this ZOOS
repository.

The real R3 installation at `C:\SimbaDev\ZOOS-Installed` is ACCEPTED as
successfully promoted and post-promotion verified.

## Governing baseline and authority

This acceptance is based on:

- repository `C:\SimbaDev\ZOOS`;
- branch `feature/zoos-complete-installer`;
- baseline commit `7d88da35edcb921d49d1d99713be0a244b0e1878`;
- baseline tag `zoos-phase4-architecture-prerequisites-approved`;
- tracked installer location `tools/installer/`;
- external state root `C:\SimbaDev\ZOOS-Install-State`;
- accepted package hash
  `89CB6456B72BFFEC6C4CAA5AC51F298BDB34A49B1D20A3B1AC06626C6E0C51EF`;
- successful run `ZOOS-INSTALLER-FULL-20260727-R3`;
- the Installation Governance Layer and higher ZOOS canonical authority.

Repository evidence and higher canonical authority retain veto power over
assumptions, implementation convenience, and silent policy expansion.

## Accepted installation evidence

Authoritative R3 evidence is retained at:

`C:\SimbaDev\ZOOS-Install-State\runs\ZOOS-INSTALLER-FULL-20260727-R3`

The human-readable approval packet is:

`C:\SimbaDev\ZOOS-Install-State\runs\ZOOS-INSTALLER-FULL-20260727-R3\final_approval_packet.md`

The accepted lifecycle evidence records:

- Assess: `ASSESSED`;
- Full: `READY_WITH_WARNINGS`;
- pre-promotion Verify: `VERIFIED`;
- pre-promotion verification scope: `PRE_PROMOTION_STAGING`;
- approval: explicitly recorded by Simba Kanjanda;
- promotion: `PROMOTED`;
- post-promotion Verify: `VERIFIED`;
- post-promotion verification scope: `POST_PROMOTION_TARGET`;
- durable Report lifecycle state: `PROMOTED`;
- blocking findings: zero;
- governance flags: zero;
- real target exists after promotion;
- installation receipt generated;
- no Force override used.

The expected nonblocking warning was:

`INSTALLER_DEVELOPMENT_WORKTREE`

It recorded that only installer-owned implementation files differed from the
accepted Phase 4 baseline because committing was explicitly prohibited until
successful installation and final review. The warning did not become canonical
policy and did not conceal a blocker.

## Isolated lifecycle evidence

The isolated lifecycle run was:

`ZOOS-INSTALLER-SIM-20260727-R1`

Its sandbox root is:

`C:\SimbaDev\ZOOS-Installer-Sandbox-20260727-R1`

The simulation proved:

- clean assessment;
- full staging;
- `PRE_PROMOTION_STAGING` verification;
- explicit approval;
- successful promotion;
- `POST_PROMOTION_TARGET` verification;
- successful rollback;
- removal of the promoted simulation target after rollback;
- creation of a rollback receipt;
- preservation of the real installation target;
- preservation of R3 staging during the simulation.

## Controlled corrective history

### Installer 1.0.0

- failed during Verify under Windows PowerShell 5.1;
- relied directly on unavailable process-architecture behavior;
- preserved generated failure evidence;
- remained `FAILED_SAFE`;
- was not promoted.

### Installer 1.0.1

- corrected PowerShell architecture discovery, verification scopes, approval
  idempotency, failure evidence, Markdown generation, and unresolved-flag
  structure;
- failed before filesystem mutation during promotion;
- exposed primitive scalar corruption in JSON normalization;
- converted Boolean false and path strings into accidental PowerShell property
  objects;
- preserved staged content;
- left the target absent;
- remained `FAILED_SAFE`;
- was not promoted.

### Installer 1.0.2

- introduced primitive-first JSON-safe conversion;
- preserved strings, paths, Booleans, numbers, nulls, timestamps, GUIDs,
  versions, arrays, dictionaries, and governed objects;
- added redaction without type mutation;
- added rollback-plan schema and semantic validation;
- added Boolean-safe control flow;
- added promotion preflight and target-state drift detection;
- added unknown-target protection;
- added receipt-owned rollback;
- rejected approval and resume across package-version changes;
- successfully completed R3 and the isolated lifecycle test.

## Validation evidence

Accepted validation results:

- installer tests: PASS — 120 assertions across 32 governed scenarios;
- Normalization Registry validation: PASS;
- Normalization Registry fixtures: PASS — 11 fixtures;
- runtime contracts: PASS — seven contracts;
- runtime contract fixtures: PASS — 38 cases;
- invocation validation: PASS;
- Phase 3 runtime tests: PASS;
- repository-wide validation: PASS;
- all 15 blocking categories: PASS;
- `git diff --check`: PASS.

Protected-path diffs remained empty for:

- `runtime/src`;
- `runtime/contracts`;
- `runtime/schemas`;
- `runtime/registry`.

## Scope and boundaries

The accepted installer:

- is an operational deployment and assurance layer;
- is not a ZOOS reasoning engine;
- is not part of the Phase 4 resolution engine;
- does not modify canonical decision policy;
- does not modify registries, contracts, runtime schemas, parsing,
  normalization, routing, Dynamic Council, evidence, or execution semantics;
- maintains generated state outside the canonical repository;
- may inspect and repair only allowlisted, local, reversible, installer-owned
  conditions;
- must fail closed on canonical drift, security-sensitive action, destructive
  ambiguity, identity mismatch, unknown targets, or unverifiable rollback;
- requires explicit approval before promotion;
- may not silently promote warnings into canonical policy.

## Accepted operating modes

- `Assess`
- `Full`
- `Resume`
- `Repair`
- `Verify`
- `Approve`
- `Promote`
- `Rollback`
- `Report`

## Accepted states

- `ASSESSED`
- `READY_FOR_FINAL_APPROVAL`
- `READY_WITH_WARNINGS`
- `BLOCKED`
- `PROMOTED`
- `VERIFIED`
- `ROLLED_BACK`
- `FAILED_SAFE`

## Knowledge capture

1. Primitive values must be classified before recursive PowerShell object
   traversal.
2. Persisted control values require schema validation and explicit Boolean
   comparison.
3. Pre-promotion staging verification and post-promotion target verification
   are different assurance scopes.
4. Approval is bound to exact run ID, source commit, package hash, and target.
5. Changed installer content invalidates previous approvals.
6. Failed runs remain preserved as evidence and must not be silently rewritten.
7. Promotion preflight must compare assessed target state with current target
   state.
8. A new installation and a replacement installation require different
   rollback methods.
9. Human-readable evidence is part of the governed contract and must be
   validated.
10. Failure-safe behavior is successful protection, but does not itself prove
    operational correctness.

## Historical evidence

The failed R1 and R2 runs remain historical evidence and are not accepted
installation candidates.

Their approval records, where present, are not valid for installer v1.0.2 and
must not be reused.

## Phase 4 relationship

- Phase 4 registry-driven resolution implementation remained paused during
  installer development.
- No Phase 4 runtime behavior was implemented.
- Completion of installer acceptance permits return to the separately governed
  Phase 4 branch and P4-P1 sequence.
- Installer acceptance does not automatically authorize P4-P1 implementation.

## Acceptance status

- Installer architecture: **ACCEPTED**
- Installer implementation: **ACCEPTED**
- Installer tests: **ACCEPTED**
- Isolated promotion lifecycle: **ACCEPTED**
- Real R3 promotion: **ACCEPTED**
- Post-promotion verification: **ACCEPTED**
- Canonical runtime changes: **NONE**
- Phase 4 runtime changes: **NONE**

## Next authorized governance action

After review of this acceptance record:

1. commit the eight installer files and this acceptance record;
2. create an annotated installer acceptance tag;
3. push the installer branch and tag;
4. preserve R1, R2, R3, and simulation evidence externally;
5. return to the Phase 4 implementation track through a separately authorized
   action.

This record does not itself perform or authorize an implicit commit, tag, push,
or Phase 4 implementation.

## Acceptance result

**ZOOS Installation & Assurance Package v1.0.2: ACCEPTED**
