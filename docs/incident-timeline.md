# Incident Timeline

Portal times are shown as displayed (time zone not confirmed). Flag: 🔴 key finding · 🟡 notable · ⚪ context

| Timestamp | Host/User | Event | Evidence | ATT&CK | Flag |
|---|---|---|---|---|---|
| before deployment | Intern | Granted temporary Contributor on the subscription | lab briefing (IAM blade not captured) | n/a (access) | 🟡 |
| 2026-05-24 14:42:25 (Fri, per brief) | Intern | ARM deployment starts: non-compliant RG + storage account | Fig. 04 | T1578 Modify Cloud Compute Infrastructure (candidate) | 🔴 |
| 2026-05-24 14:42:45 | Intern | Deployment Succeeded (~20 s) | Fig. 05 | n/a | 🔴 |
| at evaluation | Azure Policy | Naming Convention evaluates RG Non-compliant; effect Audit, so no block | Fig. 06, 07 | n/a (control gap) | 🔴 |
| 2026-12-05 11:20 | Azure Policy | Latest compliance evaluation: still Non-compliant | Fig. 06 | n/a | ⚪ |
| 2026-12-06 ~10:15 UTC | Operative (Reader) | Subscription RG review finds the naming violation | Fig. 01, 02 | n/a (detection) | ⚪ |
| 2026-12-06 ~10:40 UTC | Operative (Reader) | Tags, deployment and policy assignment reviewed; root cause = Audit effect | Fig. 03–08 | n/a | ⚪ |
