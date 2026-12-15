# ===========================================================
# LUNA - Demarrage du serveur HTTPS (PowerShell)
# Ecoute sur 0.0.0.0 pour accepter les connexions reseau
# ===========================================================

if (-not $env:LUNA_JWT_SECRET -or $env:LUNA_JWT_SECRET.Length -lt 32) {
    $env:LUNA_JWT_SECRET = "luna_tp_dev_jwt_secret_key_2026_32_chars_min"
    Write-Host "[INFO] LUNA_JWT_SECRET defini automatiquement pour le TP local." -ForegroundColor Yellow
}

$adbPath = "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe"
if (Test-Path $adbPath) {
    & $adbPath reverse tcp:8443 tcp:8443 2>$null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "[LUNA] Tunnel USB adb reverse tcp:8443 -> tcp:8443 actif" -ForegroundColor Green
    }
}

Write-Host "[LUNA] Demarrage HTTPS sur https://127.0.0.1:8443 (USB) et https://0.0.0.0:8443" -ForegroundColor Green
Write-Host "[LUNA] cert.pem + key.pem (OpenSSL auto-signe)" -ForegroundColor Cyan

Set-Location $PSScriptRoot
.\.venv\Scripts\uvicorn.exe main:app `
    --host 0.0.0.0 `
    --port 8443 `
    --ssl-keyfile key.pem `
    --ssl-certfile cert.pem `
    --reload
