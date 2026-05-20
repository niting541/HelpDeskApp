# Help Desk — deployable package (manifest)

This folder is a **metadata manifest package**: it lists every Help Desk component so you can deploy **only** that slice from the repo root, without pushing unrelated org metadata.

Source files still live under `force-app/main/default/` (single source of truth). This `package.xml` tells the CLI **which** members to include.

## Prerequisites

- [Salesforce CLI](https://developer.salesforce.com/tools/salesforcecli) (`sf`)
- Authenticated org: `sf org login web --alias YOUR_ALIAS`
- Deploy from the **repository root** (`MySDSandbox`), not from inside `packages/help-desk/`, so paths resolve to `force-app/`.

## Deploy (push) to an org

From the repo root:

```powershell
cd "c:\Cursor Project\MySDSandbox"
sf project deploy start --manifest packages/help-desk/package.xml --target-org YOUR_ALIAS --wait 30
```

Validate only (no save):

```powershell
sf project deploy start --manifest packages/help-desk/package.xml --target-org YOUR_ALIAS --dry-run --wait 30
```

Or run the helper script (Windows):

```powershell
.\packages\help-desk\deploy.ps1 -TargetOrg YOUR_ALIAS
```

## After deploy

1. **Setup → Permission Sets → Help Desk Agent → Manage Assignments** and assign it to users who need the app.
2. **App Launcher → Help Desk** to open the Lightning app.
3. **SLA fields** (`HD_SLA_Due__c`, `HD_SLA_Status__c`, etc.) are **not** auto-filled by a trigger in this repo. Call `CaseSLAService.applySla` from a **record-triggered Flow** (Apex action), another automation you own, or reintroduce a single Case trigger if you want the previous behavior.

## Updating the package list

When you add or remove Help Desk metadata, edit `packages/help-desk/package.xml` so `<members>` entries stay in sync (or add a second manifest for an “extensions” bundle).
