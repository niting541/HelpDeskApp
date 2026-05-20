# Help Desk — setup guide

**Public repository:** [https://github.com/niting541/HelpDeskApp](https://github.com/niting541/HelpDeskApp)

Use this file as the main "help" reference for cloning, deploying, and using the Help Desk package.

---

## What this is

A **Salesforce Lightning** help desk built on **Case**: custom fields (`HD_*`), **SLA** rules in **Custom Metadata** (`HD_SLA_Policy__mdt`), **LWC** pages (home KPIs, ticket console, intake form), **Apex** APIs, a **Help Desk** Lightning app, and a **Help Desk Agent** permission set.

**SLA note:** There is **no Case Apex trigger** in this package. `CaseSLAService` contains the SLA calculation logic. To populate `HD_SLA_Due__c` / `HD_SLA_Status__c` automatically, call that service from a **record-triggered Flow** (invocable Apex), your own trigger, or similar automation.

---

## Suggested GitHub "About" description

Paste into the repository **About → Description** on GitHub (keep under ~350 characters if the UI limits you):

```text
Salesforce Help Desk on Case: LWC home & console & intake, HD_* SLA fields, Custom Metadata policies, Apex, Lightning app. Deploy: sf project deploy start --manifest packages/help-desk/package.xml
```

**Website (optional):** your docs or demo URL.

**Topics (optional):** `salesforce`, `salesforce-dx`, `lwc`, `apex`, `help-desk`, `case-management`

---

## Prerequisites

1. **Git** — to clone [HelpDeskApp](https://github.com/niting541/HelpDeskApp).
2. **Salesforce CLI** (`sf`) — [Install Salesforce CLI](https://developer.salesforce.com/tools/salesforcecli).
3. A **Salesforce org** where you can deploy metadata and assign permission sets.

---

## Step 1 — Clone the repository

```bash
git clone https://github.com/niting541/HelpDeskApp.git
cd HelpDeskApp
```

SSH:

```bash
git clone git@github.com:niting541/HelpDeskApp.git
cd HelpDeskApp
```

---

## Step 2 — Log in to your org

```bash
sf org login web --alias helpdesk-dev
```

(Optional) Default org:

```bash
sf config set target-org helpdesk-dev
```

---

## Step 3 — Deploy metadata

From the **repository root** (where `sfdx-project.json` and `force-app/` live):

```bash
sf project deploy start --manifest packages/help-desk/package.xml --target-org helpdesk-dev --wait 30
```

**Validate only:**

```bash
sf project deploy start --manifest packages/help-desk/package.xml --target-org helpdesk-dev --dry-run --wait 30
```

**Windows:**

```powershell
.\packages\help-desk\deploy.ps1 -TargetOrg helpdesk-dev
```

---

## Step 4 — Assign access

1. **Setup** → **Permission Sets** → **Help Desk Agent** (`HelpDeskAgent`).
2. **Manage Assignments** → add users → **Assign**.

---

## Step 5 — Open the app

**App Launcher** → **Help Desk** → use **Help Desk Home**, **Help Desk Console**, **Help Desk Intake**, and **Cases**.

---

## Step 6 — Run tests (optional)

```bash
sf apex run test --tests HelpDeskSuiteTest --target-org helpdesk-dev --result-format human --synchronous --wait 10
```

---

## Manifest layout

| Path | Role |
|------|------|
| `packages/help-desk/package.xml` | Scoped deploy manifest. |
| `packages/help-desk/deploy.ps1` | Runs deploy from repo root (Windows). |
| `packages/help-desk/README.md` | Short command reference. |
| `packages/help-desk/SETUP.md` | **Full guide** (this file): steps, GitHub About text, troubleshooting. |
| `force-app/main/default/` | Source metadata. |

Update **`package.xml`** when you add or remove Help Desk components.

---

## Troubleshooting

| Issue | What to try |
|--------|-------------|
| Case **Status** / **Origin** errors | Align picklist values with your org (e.g. `New`, `Web`, `Closed`). |
| No tickets visible | Check Case sharing and permission set field access. |
| SLA fields empty | Wire `CaseSLAService.applySla` via Flow or trigger (see top). |

---

## Links

- [Salesforce DX Developer Guide](https://developer.salesforce.com/docs/atlas.en-us.sfdx_dev.meta/sfdx_dev/sfdx_dev_intro.htm)
- **Repository:** [https://github.com/niting541/HelpDeskApp](https://github.com/niting541/HelpDeskApp)
