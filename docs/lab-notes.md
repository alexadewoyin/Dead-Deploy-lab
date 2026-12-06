# Lab Notes: 1.6 Operation Dead Deploy

**Lab:** Mad Hat Labs Chapter 1 capstone, four stages, one flag each. Reader access, observe mode.
**Started:** 2026-12-06 (lab timer showed ~3h10m left at 02:17 local)

## Status
| Stage | Goal | Status |
|---|---|---|
| 1 Locate the offender | Find the one RG that breaks the naming convention | ✅ Cleared |
| 2 Inspect the payload | Read the resource's tags (`intern-flag`) | ✅ Cleared |
| 3 Trace the deployment | Find the ARM deployment that created it (RG → Deployments) | ✅ Done |
| 4 Why didn't policy stop it? | Naming policy assignment → Parameters → effect = Audit; flag in its description | ✅ Done |

## Screenshots to grab (for the write-up, not the flags)
- Stage 2: resource overview + Tags blade (pixelate flag value)
- Stage 3: Deployments list + one deployment's Overview/Inputs (pixelate deployment name if it is the flag)
- Stage 4: Policy Compliance (Non-compliant) + Assignment Parameters tab showing `Audit`

## Redact before publishing
- Operative ID (top-right account + `rg-operative-…`), tenant domain, subscription ID
- Every flag value, including the offending RG name, tag value, deployment name, policy description

## Raw notes
- Dae's summary (2026-12-06): found a resource group that wasn't named properly, usually a red flag. Further investigation showed it came from an intern who had been told to deploy something with specific instructions. The policies meant to keep everything compliant weren't enforcing. The naming convention policy was set to Audit instead of Deny, which let the deployment through.
- Effect was the parameter's **default value**: nobody chose Audit on this assignment, they just never changed it. Good interview detail.
- 4 of 228 policies non-compliant at RG scope, incl. Microsoft cloud security benchmark (not investigated).
