# ZOOS Stage 3 Local Runtime Foundation

This deterministic PowerShell runtime implements the authorized Stage 3 foundation:
transparent invocation parsing, a governed engine registry, first-class evidence
bundles, canonical decision validation, and a bounded GinzaAIpro adapter.

```text
Invocation Input
â†’ Parse and Normalize Manifest
â†’ Load Governed Engine Registry
â†’ Select Minimum Sufficient Route
â†’ Build and Validate Evidence Bundle
â†’ Record Optional Council Requirement
â†’ Invoke Decision Engine
â†’ Emit Canonical JSON and Markdown
â†’ Transform Through an Optional Application Adapter
â†’ Prepare an Unappended Draft Calibration Record
```

Natural language remains primary:

```powershell
.\runtime\src\Invoke-ZOOS.ps1 -Request "Find practical AI opportunities for moving companies in Georgia."
```

File and validation-only modes remain available:

```powershell
.\runtime\src\Invoke-ZOOS.ps1 -InputPath .\runtime\examples\generic.yaml -ValidationOnly
.\runtime\tests\run_tests.ps1
.\runtime\adapters\GinzaAIpro\tests\run_tests.ps1
```

The runtime does not redefine canon, fetch external evidence, append calibration
logs, authorize BUILD or SCALE, execute client actions, or provide production
completion. All confidence and calibration states remain `UNCALIBRATED`. Empirical
validation belongs to gated Stage 4.
