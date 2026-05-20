# Help Desk — deployable package (manifest)

**GitHub:** [https://github.com/niting541/HelpDeskApp](https://github.com/niting541/HelpDeskApp)

**Full setup guide:** see **[SETUP.md](./SETUP.md)** in this folder (clone, deploy, permission set, app launcher, tests, troubleshooting, and a **suggested GitHub About description** you can paste on the repo).

---

This folder is a **metadata manifest package**: `package.xml` lists every Help Desk component so you can deploy **only** that slice from the repo root.

Source metadata lives under `force-app/main/default/`.

## Prerequisites

- [Salesforce CLI](https://developer.salesforce.com/tools/salesforcecli) (`sf`)
- Authenticated org: `sf org login web --alias YOUR_ALIAS`
- Deploy from the **repository root** (where `force-app/` exists), not from inside `packages/help-desk/`.

## Deploy to an org

```powershell
sf project deploy start --manifest packages/help-desk/package.xml --target-org YOUR_ALIAS --wait 30
```

Validate only:

```powershell
sf project deploy start --manifest packages/help-desk/package.xml --target-org YOUR_ALIAS --dry-run --wait 30
```

Windows helper:

```powershell
.\packages\help-desk\deploy.ps1 -TargetOrg YOUR_ALIAS
```

## After deploy

1. **Setup → Permission Sets → Help Desk Agent** → **Manage Assignments**.
2. **App Launcher → Help Desk**.
3. **SLA fields** are not auto-filled without automation — see **SETUP.md** and call `CaseSLAService` from Flow or your own trigger if needed.

## Updating the package list

When you add or remove Help Desk metadata, edit `packages/help-desk/package.xml` so `<members>` stays in sync.
