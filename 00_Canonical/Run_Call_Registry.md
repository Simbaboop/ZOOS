# Run Call Registry

> **SUPERSEDED:** This historical Run Call Registry is retained for migration and
> traceability. The authoritative public interface is
> `../05_Invocation/ZOOS_Invocation_Standard_v1.0.md`. Run-call families and
> selectors are no longer the canonical user model. Examples below are historical
> internal execution templates, not required public syntax.

## Standard ZOOS decision call

```text
Run ZOOS.

Vehicle: GinzaAIpro
Decision required: [specific decision]
Opportunity or problem: [description]
Geography: [location]
Time horizon: [days/months/years]
Known evidence: [evidence]
Constraints: [constraints]

Apply:
- evidence separation;
- opportunity qualification;
- routing rules;
- anti-sprawl laws;
- failure taxonomy where relevant;
- explicit uncertainty;
- falsifiable validation.

Return:
REJECT, ROUTE, or TEST.

End with:
owner, next action, deadline, evidence required, success condition,
falsification condition, and stop condition.
```

## Calibration call

```text
Run ZOOS Calibration Cycle.

Vehicle: GinzaAIpro
Decision under review: [decision]
Original prediction: [prediction]
Original confidence: [0-1]
Evidence available at decision time: [evidence]
Action taken: [action]
Execution minimum: [minimum]
Observed outcome: [outcome]
Measurement quality: [assessment]
Relevant timing conditions: [conditions]

Determine:
1. whether the original decision was correct;
2. whether confidence was calibrated;
3. whether failure came from:
   - Opportunity failure;
   - Market-test design failure;
   - Execution failure;
   - Measurement failure;
   - Timing failure;
4. what operational knowledge should be retained;
5. whether a canonical change should be proposed.

Do not modify canon directly.

Return:
CALIBRATED, OPERATIONAL UPDATE, or CANONICAL CHANGE PROPOSAL.
```
