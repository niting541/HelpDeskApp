# Salesforce Help Desk (Case + LWC + Apex)

Lightning-first internal help desk: **Case** extensions, **SLA** policies (Custom Metadata), **LWC** home/console/intake, **Apex** controllers, and the **Help Desk** Lightning app.

This repository is intentionally **small**: only Help Desk metadata lives here so you can version and deploy it independently.

## Contents

| Path | Description |
|------|-------------|
| `force-app/main/default/` | Case custom fields (`HD_*`), CMDT `HD_SLA_Policy__mdt`, Apex, LWCs, app, tabs, flexipages, permission set |
| `packages/help-desk/` | `package.xml` manifest + `deploy.ps1` + README for scoped deploys |
| `config/project-scratch-def.json` | Optional scratch org shape |
| `sfdx-project.json` | Salesforce DX project (API 65.0) |

## SLA automation

There is **no Case Apex trigger** in this package. `CaseSLAService` holds the SLA logic; call it from **record-triggered Flow**, your own trigger, or invocable Apex if you want automatic `HD_SLA_Due__c` / `HD_SLA_Status__c` updates.

## Deploy

From this repository root:

```bash
sf org login web --alias myorg
sf project deploy start --manifest packages/help-desk/package.xml --target-org myorg --wait 30
```

Windows:

```powershell
.\packages\help-desk\deploy.ps1 -TargetOrg myorg
```

## After deploy

1. Assign permission set **Help Desk Agent** (`HelpDeskAgent`) to users.  
2. Open the **Help Desk** app from the App Launcher.

## Tests

```bash
sf apex run test --tests HelpDeskSuiteTest --target-org myorg --result-format human --synchronous --wait 10
```

## License

Use and modify for your org or portfolio as you see fit.
