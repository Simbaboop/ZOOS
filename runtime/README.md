# ZOOS Local Runtime MVP

This local-only PowerShell reference implements the smallest canonical pipeline:

```text
Natural-language request → normalization → manifest → minimum sufficient route
→ engine selection → optional Council flag → evidence/assumption separation
→ decision → output contract → draft calibration record
```

It has no external API, database, web service, UI, autonomous execution, or
real-world action. It does not redefine canon.

Run an example:

```powershell
.\runtime\src\Invoke-ZOOS.ps1 -InputPath .\runtime\examples\ginzaaipro.yaml
```

Run tests:

```powershell
.\runtime\tests\run_tests.ps1
```
