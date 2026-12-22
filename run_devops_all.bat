@echo off
title Physiotherapy App - Docker + Ansible + GitHub Push
cd /d "C:\Physiotherapy app"

echo ============================================================
echo   Step 1/3: Pushing Docker + Ansible to GitHub (main & dev)
echo   This triggers all 3 live GitHub Actions pipelines!
echo ============================================================
git push origin main dev
if errorlevel 1 (
  echo.
  echo [WARN] git push failed or needs browser login. You can retry later.
)

echo.
echo ============================================================
echo   Step 2/3: Running Ansible Playbook via Docker (fast ~30s)
echo ============================================================
docker compose run --rm physio-ansible
if errorlevel 1 (
  echo.
  echo [ERROR] Docker Desktop might not be running yet.
  echo Please open Docker Desktop from Start Menu, wait for green status, and double-click this file again.
  pause
  exit /b 1
)

echo.
echo ============================================================
echo   Step 3/3: Ansible Audit Report Output
echo ============================================================
if exist "ansible\last_audit_report.txt" type "ansible\last_audit_report.txt"

echo.
echo ============================================================
echo   DONE! Ansible + GitHub Actions (Flutter + Docker + Ansible)
echo   are all live!
echo ============================================================
set /p RUNFLUTTER="Also build the large (~2.5 GB) Flutter Docker test container locally? (y/N): "
if /i "%RUNFLUTTER%"=="y" (
  docker compose run --rm physio-test
)

pause
