# Evidence Log

Naming: `NN-short-description.png` in `evidence/screenshots/` (redacted). Unredacted originals in `_originals_unredacted/` (gitignored). Redaction is a solid black box drawn by script, not a blur.

| # | File | Caption: what it proves | Redacted |
|---|---|---|---|
| 01 | `01-subscription-resource-groups.png` | 16 RGs; exactly one breaks the `rg-` naming convention. | account, tenant domain, operative RG, offending RG name (flag) |
| 02 | `02-offending-rg-overview.png` | Offending RG holds one storage account; 1 deployment Succeeded. | account, tenant domain, RG name, operative RG, subscription ID |
| 03 | `03-resource-tags.png` | Tags: owner intern, environment unknown, cost center unspecified. | account, RG name in breadcrumb, `intern-flag` value (flag) |
| 04 | `04-deployment-overview.png` | ARM deployment complete; start time anchors the timeline. | account, deployment name (flag), RG name, correlation ID |
| 05 | `05-rg-deployments-blade.png` | One deployment, Succeeded, ~20 s. | account, RG name, deployment name (flag) |
| 06 | `06-naming-policy-compliance-audit.png` | Naming Convention: RG Non-compliant, effect type Audit. | account, RG name, description (flag), assignment ID |
| 07 | `07-assignment-parameters-effect-audit.png` | `effect = "Audit"` (default value): the root cause. | account, RG name, description (flag), assignment ID, assigned-by UPN |
| 08 | `08-rg-policy-compliance-overview.png` | RG scope 0% compliant, 4 non-compliant policies. | account, RG name |

Re-run redaction: `python3 -I /home/user/scripts/redact.py` (container scratch; boxes are hardcoded per image).
