# Salesforce Help Desk (Case + LWC + Apex)

**Repository:** [https://github.com/niting541/HelpDeskApp](https://github.com/niting541/HelpDeskApp)

Lightning-first internal help desk on **Case**: `HD_*` fields, **SLA** Custom Metadata (`HD_SLA_Policy__mdt`), **LWC** home / console / intake, **Apex** controllers, **Help Desk** Lightning app, **Help Desk Agent** permission set.

---

## Documentation

| Document | Purpose |
|----------|---------|
| **[packages/help-desk/SETUP.md](packages/help-desk/SETUP.md)** | **Start here:** clone URL, prerequisites, deploy steps, permission set, app launcher, tests, troubleshooting, **GitHub About** blurb to paste. |
| [packages/help-desk/README.md](packages/help-desk/README.md) | Short deploy command reference. |
| [PUSH_TO_GITHUB.md](PUSH_TO_GITHUB.md) | How to add `origin` and push updates. |

---

## Quick start

```bash
git clone https://github.com/niting541/HelpDeskApp.git
cd HelpDeskApp
sf org login web --alias myorg
sf project deploy start --manifest packages/help-desk/package.xml --target-org myorg --wait 30
```

Then assign **Help Desk Agent** and open the **Help Desk** app. Details: **SETUP.md** (link above).

---

## Contents

| Path | Description |
|------|-------------|
| `force-app/main/default/` | Case fields, CMDT, Apex, LWCs, app, tabs, flexipages, permission set |
| `packages/help-desk/` | `package.xml`, `deploy.ps1`, **SETUP.md**, README |
| `config/project-scratch-def.json` | Optional scratch org definition |
| `sfdx-project.json` | Salesforce DX project (API 65.0) |

## SLA automation

No Case **trigger** is included. Use **Flow** or your own trigger to call **`CaseSLAService.applySla`** if you want `HD_SLA_Due__c` / `HD_SLA_Status__c` maintained automatically.

## Tests

```bash
sf apex run test --tests HelpDeskSuiteTest --target-org myorg --result-format human --synchronous --wait 10
```

## License

Use and modify for your org or portfolio as you see fit.
