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
1. **CI/CD Runs, Coverage & Artifacts:** Open your repo → **Actions** tab → click **Flutter CI/CD Pipeline** → check the **Flutter Test Coverage** summary, **DevSecOps Secret Scan (Gitleaks)**, and download **`physio-assistant-debug-apk`**.
2. **Automated Release:** Open your repo → **Releases** (right sidebar) → verify **Physio Assistant v0.3.0** with `app-debug.apk` attached.
3. **Dependabot:** Open **Insights → Dependency graph → Dependabot** to confirm weekly checks for `pub` and `github-actions`.

## 6. Docker Containerization Commands
Make sure **Docker Desktop** is open and running (green whale icon in the Windows system tray), then run:

```powershell
# Run static analysis + all 14 unit & SQLite tests inside a Docker container
docker compose run --rm physio-test

# Build the Android debug APK inside Docker (saved to ./docker-output/physio-assistant-debug.apk)
docker compose run --rm physio-build

# Run Ansible environment provisioning & compliance audit (works directly on Windows via Docker!)
docker compose run --rm physio-ansible

# Open an interactive Linux shell inside the Flutter container
docker compose run --rm physio-shell
```

## 7. Ansible Configuration Management & Automation
Ansible control nodes run natively on Linux (GitHub Actions `ubuntu-latest`) or cleanly on Windows through our lightweight `physio-ansible` Docker container (`ansible/Dockerfile.ansible`):

```powershell
# Run Ansible setup & DevOps compliance audit playbook (generates ansible/last_audit_report.txt)
docker compose run --rm physio-ansible

# Syntax-check both Ansible playbooks
docker compose run --rm physio-ansible ansible-playbook --syntax-check playbooks/setup_env.yml playbooks/deploy_pipeline.yml
```

## 8. Enable Branch Protection on `main` (Recommended, 1 Minute in GitHub UI)
1. Go to your repo → **Settings → Branches → Add branch protection rule** (or **Rules → Rulesets → New branch ruleset**).
2. Set branch name pattern to **`main`**.
3. Check **Require a pull request before merging** and **Require status checks to pass before merging** → select **`Analyze, Test, Coverage & Build APK`** and **`DevSecOps Secret Scan (Gitleaks)`**.
4. Click **Create / Save changes**.
