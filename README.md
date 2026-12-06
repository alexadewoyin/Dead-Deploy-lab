# Operation Dead Deploy: Tracing a Shadow-IT Deployment and the Azure Policy That Didn't Stop It

> I investigated an unauthorized Azure deployment left by a temporary Contributor, traced it from a misnamed resource group to its ARM deployment record, and proved that the naming policy meant to block it was set to **Audit** instead of **Deny**.

**Tags:** `Azure` `Azure Policy` `Azure RBAC` `ARM Deployments` `Resource Tags` `Governance` `Cloud Forensics` `Least Privilege`

<!-- STATUS: all 4 stages done 2026-12-06. Remaining [brackets] are Dae's reflections. NEVER put flag values here. -->

## Scenario
A junior intern was granted temporary Contributor access to stand up a "test environment" in the company subscription. They skipped the governance standards, deployed on a Friday, and left. On Monday, as the on-call Azure engineer with Reader access, I had to assess what was deployed, reconstruct how, and explain why governance failed to stop it.

## Environment
- **Platform:** Mad Hat Labs training subscription in Microsoft Azure (Chapter 1 capstone, lab 1.6)
- **Access level:** Reader (observe mode, no changes)
- **Tools:** Azure portal: Resource groups, Tags blade, Deployments blade, Policy (Compliance + Assignments)
- **Honest framing:** shared training tenant, not a production environment

## Investigation
1. **Scanned the subscription for naming violations.** 16 resource groups. Every one followed the `rg-<workload>-<env>-<region>-<instance>` pattern except one: no `rg-` prefix, no environment, no region. Misnamed resources are a classic shadow-IT signal, so that's where I started. *(Fig. 1, 2)*
2. **Read the tags before anything else.** The RG held exactly one resource, a storage account. Its tags told the story: `owner = intern-jenkins`, `environment = unknown`, `cost-center = unspecified`. The intern did follow the instruction to tag test resources, but nobody owns the cost and nobody knows what environment this is. *(Fig. 3)*
3. **Traced the deployment.** The RG's Deployments blade showed a single ARM deployment, `Succeeded` in about 20 seconds. Its name pointed straight at the intern, and the start time put it on a Friday afternoon. That timestamp is the anchor for the rest of the timeline. *(Fig. 4, 5)*
4. **Checked policy compliance on the RG.** The RG's Policy view showed 0% compliance, with four non-compliant policies at this scope. One was the subscription's **Naming Convention** policy, which listed the resource group as `Non-compliant`. So the policy *saw* the violation. *(Fig. 6, 8)*
5. **Found why it didn't stop it.** The Naming Convention assignment had one parameter, `effect`, set to `"Audit"` (the default value), with enforcement mode `Default`. Audit records the violation and lets the request through. `Deny` would have rejected the deployment at request time. *(Fig. 7)*

### Visual Evidence
| Fig | Screenshot | What it shows |
|---|---|---|
| 1 | ![](evidence/screenshots/01-subscription-resource-groups.png) | All 16 resource groups in the subscription; one breaks the naming convention. |
| 2 | ![](evidence/screenshots/02-offending-rg-overview.png) | The offending RG: one resource (a storage account), one successful deployment. |
| 3 | ![](evidence/screenshots/03-resource-tags.png) | Tags on the intern's storage account: owner is the intern, environment unknown, cost center unspecified. |
| 4 | ![](evidence/screenshots/04-deployment-overview.png) | The ARM deployment that created it: complete, with start time and correlation ID. |
| 5 | ![](evidence/screenshots/05-rg-deployments-blade.png) | Deployments blade: one deployment, Succeeded, ~20 seconds. |
| 6 | ![](evidence/screenshots/06-naming-policy-compliance-audit.png) | Naming Convention policy: RG evaluated Non-compliant, effect type Audit. |
| 7 | ![](evidence/screenshots/07-assignment-parameters-effect-audit.png) | The assignment's Parameters tab: `effect = "Audit"` (default value). The root cause. |
| 8 | ![](evidence/screenshots/08-rg-policy-compliance-overview.png) | RG-scope compliance: 0%, four non-compliant policies including Naming Convention. |

_Redacted in every image: operative account, tenant domain, subscription and assignment IDs, assigner account, correlation ID, and all lab flag values._

## What broke / what surprised me
- **Deny was never turned on.** Either nobody switched the naming policy to Deny, or it was left at its default value of Audit. The Parameters tab showed the effect as a *default value*, which points to the second: nobody made a decision, so the guardrail never had teeth.
- The policy "worked": it detected the violation. It just wasn't allowed to do anything about it. Detection without enforcement is a governance gap, not a policy bug.

## Findings and recommendations
**Findings:** A temporary Contributor created a non-compliant resource group and a storage account via a single ARM deployment on a Friday afternoon. The subscription's Naming Convention policy evaluated the RG as Non-compliant but, with `effect = Audit` left at its default value, allowed the deployment. The resource has no accountable cost center or environment. Three other policies (including the Microsoft cloud security benchmark) were also non-compliant at this scope.

**Recommendations to the system owner:**
1. **Move the naming policy from Audit to Deny** after reviewing existing non-compliant resources, so new violations are blocked at request time.
2. **Replace standing Contributor with PIM-eligible, time-bound access** scoped to a single sandbox RG, with approval and justification. "Temporary" access should expire on its own.
3. **Require tags by policy** (owner, cost center, expiry) with `Deny` or `Modify`, and alert on deployments outside approved pipelines.
4. **Run an access review** on everyone holding Contributor or above on the subscription, and remove the intern's role.
5. **Answer the postmortem question:** why was the policy in Audit mode, and who decided that?

## What I learned
- **Technical:** Audit logs a violation; Deny blocks it. Compliance status tells you a policy *saw* something, the effect tells you whether it could *stop* it.
- **Technical:** Every ARM resource has a creation record in the Deployments blade. Tags first, deployment record second, that's the investigation order.
- **Identity angle:** the root cause wasn't the intern, it was standing Contributor with no expiry and no guardrail that enforced. That's an IAM design problem.
- **What I'd do differently:** for every policy I assign, I'd test what actually happens when someone tries to break it, by attempting a non-compliant deployment in a sandbox, instead of trusting the assignment name or the compliance dashboard.

---

### Skills Demonstrated
| Skill | Mapping |
|---|---|
| Azure resource hierarchy & naming governance | AZ-900/AZ-104: governance; Microsoft CAF naming convention |
| Azure Policy effects (Audit vs Deny) | NIST 800-53 CM-2, CM-7 |
| Deployment audit trail review | NIST 800-53 AU-6 Audit Record Review |
| Least privilege / time-bound access | SC-300: PIM for Azure resources; NIST 800-53 AC-6, AC-2 |
| Unauthorized provisioning detection | MITRE ATT&CK T1578 Modify Cloud Compute Infrastructure (candidate) |

### Repo structure
```
.
├── README.md
├── docs/
│   ├── lab-notes.md
│   ├── evidence-log.md
│   └── incident-timeline.md
├── evidence/screenshots/
└── scripts/read-only-evidence.ps1
```
