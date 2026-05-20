# Push this folder to GitHub

Target repository: **[https://github.com/niting541/HelpDeskApp](https://github.com/niting541/HelpDeskApp)** ([niting541/HelpDeskApp](https://github.com/niting541/HelpDeskApp)).

`gh` (GitHub CLI) is not required. Use either the **GitHub website** + **git**, or install [GitHub CLI](https://cli.github.com/).

---

## Option A — Remote already exists (empty repo on GitHub)

If [HelpDeskApp](https://github.com/niting541/HelpDeskApp) is created and empty, from **this folder**:

```powershell
cd "c:\Cursor Project\MySDSandbox\help-desk-salesforce"
git remote add origin https://github.com/niting541/HelpDeskApp.git
git branch -M main
git push -u origin main
```

SSH:

```powershell
git remote add origin git@github.com:niting541/HelpDeskApp.git
git branch -M main
git push -u origin main
```

If `origin` already exists with a wrong URL:

```powershell
git remote set-url origin https://github.com/niting541/HelpDeskApp.git
git push -u origin main
```

---

## Option B — Create a new repository first

On GitHub: **New repository** → choose name → **no** README / .gitignore / license if this folder already has them → **Create repository**. Then use **Option A** with your new URL.

---

## Option C — GitHub CLI

```powershell
winget install GitHub.cli
cd "c:\Cursor Project\MySDSandbox\help-desk-salesforce"
gh repo create niting541/HelpDeskApp --public --source=. --remote=origin --push
```

(Adjust if the repo already exists or you use a different visibility.)

---

## After the first push

1. On GitHub, open **About** → paste the short description from **[packages/help-desk/SETUP.md](packages/help-desk/SETUP.md)** (“Suggested GitHub About description”).
2. Add optional **Topics** (see SETUP.md).

---

## Repo contents

This directory is its own Git repo on branch **`main`** with Help Desk metadata, **`packages/help-desk`** (manifest + **SETUP.md**), and project files. See root **[README.md](README.md)** for the documentation map.
