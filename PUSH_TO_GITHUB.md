# Push this folder to GitHub

`gh` (GitHub CLI) is not required. Use either the **GitHub website** + **git**, or install [GitHub CLI](https://cli.github.com/).

## 1. Create an empty repository on GitHub

On GitHub: **New repository** → name it (e.g. `salesforce-help-desk`) → **no** README / .gitignore / license (this folder already has them) → **Create repository**.

Copy the repository URL, e.g. `https://github.com/YOUR_USER/salesforce-help-desk.git`

## 2. Add remote and push (from this folder)

```powershell
cd "c:\Cursor Project\MySDSandbox\help-desk-salesforce"
git remote add origin https://github.com/YOUR_USER/YOUR_REPO.git
git push -u origin main
```

If GitHub shows **SSH**:

```powershell
git remote add origin git@github.com:YOUR_USER/YOUR_REPO.git
git push -u origin main
```

## 3. Optional: GitHub CLI

```powershell
winget install GitHub.cli
cd "c:\Cursor Project\MySDSandbox\help-desk-salesforce"
gh repo create YOUR_USER/salesforce-help-desk --private --source=. --remote=origin --push
```

(Adjust visibility and repo name.)

## Already committed

This directory is its own Git repo with branch **`main`** and one commit containing only Help Desk metadata + `packages/help-desk` + project files.
