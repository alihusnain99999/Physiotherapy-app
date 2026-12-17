# Mobile DevOps Runbook (GitHub Actions)

Quick reference for pushing `main`, `dev`, and version tag `v0.3.0` to trigger CI/CD builds and automated APK releases.

## 1. One-Time Git & GitHub Remote Setup
Run these commands inside `C:\Physiotherapy app` (skip `git init` if already initialized):

```powershell
git init
git branch -M main
git remote add origin https://github.com/alihusnain99999/Physiotherapy-app.git
```

Verify that no secrets (`android/key.properties`, `*.jks`, `.env`) are tracked before committing:

```powershell
git status
```

## 2. Commit & Push `main` (Triggers CI + Debug APK Artifact)

```powershell
git add .
git commit -m "chore(devops): add GitHub Actions CI/CD pipeline and v0.3.0 app"
git push -u origin main
```

## 3. Create & Push the `dev` Branch (Triggers CI on `dev`)

```powershell
git checkout -b dev
git push -u origin dev
```

*(For future work, commit on `dev` and open a Pull Request into `main` so `.github/PULL_REQUEST_TEMPLATE.md` and CI checks run automatically before merging.)*

## 4. Tag & Push `v0.3.0` (Triggers Automated GitHub Release + APK Attachment)

```powershell
git checkout main
git tag -a v0.3.0 -m "Release v0.3.0 — SQLite, bilingual audio, body map, and CI/CD"
git push origin v0.3.0
```

## 5. Where to View Results on GitHub
1. **CI/CD Runs & Artifacts:** Open your repo → **Actions** tab → click **Flutter CI/CD Pipeline** → download **`physio-assistant-debug-apk`**.
2. **Automated Release:** Open your repo → **Releases** (right sidebar) → verify **Physio Assistant v0.3.0** with `app-debug.apk` attached.
3. **Dependabot:** Open **Insights → Dependency graph → Dependabot** to confirm weekly checks for `pub` and `github-actions`.
