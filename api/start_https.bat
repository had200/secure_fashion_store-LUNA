@echo off
REM =========================================================
REM  LUNA - Demarrage du serveur HTTPS (port 8443)
REM  Ecoute sur 0.0.0.0 pour accepter les connexions reseau
REM  Prerequis : LUNA_JWT_SECRET defini dans l'environnement
REM =========================================================

IF "%LUNA_JWT_SECRET%"=="" (
    set LUNA_JWT_SECRET=luna_tp_dev_jwt_secret_key_2026_32_chars_min
    echo [INFO] LUNA_JWT_SECRET defini automatiquement pour le TP local.
)

echo [LUNA] Demarrage de l'API HTTPS sur https://192.168.1.21:8443 ...
echo [LUNA] Certificat : cert.pem  -  Cle privee : key.pem
echo.

.venv\Scripts\uvicorn.exe main:app ^
    --host 0.0.0.0 ^
    --port 8443 ^
    --ssl-keyfile key.pem ^
    --ssl-certfile cert.pem ^
    --reload

pause
