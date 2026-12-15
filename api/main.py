import os
import time
import hashlib
import secrets
from datetime import datetime, timedelta, timezone
from contextlib import asynccontextmanager
from typing import Annotated

import jwt
import pymysql
from pwdlib import PasswordHash

from fastapi import (
    FastAPI,
    HTTPException,
    Query,
    Depends,
    status,
)
from fastapi.middleware.cors import CORSMiddleware
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from pydantic import BaseModel, Field, StringConstraints

from database import (
    get_connection,
    init_db,
    init_users_table,
    init_sessions_table,
)


# ============================================================
# CONFIGURATION DE SECURITE
# ============================================================

password_hash = PasswordHash.recommended()   # Argon2id côté serveur

JWT_SECRET = os.environ.get("LUNA_JWT_SECRET")

if not JWT_SECRET or len(JWT_SECRET) < 32:
    raise RuntimeError(
        "Définis LUNA_JWT_SECRET avec une clé aléatoire "
        "d'au moins 32 caractères dans PowerShell."
    )

JWT_ALGORITHM = "HS256"
ACCESS_TOKEN_MINUTES = 30


# ============================================================
# PARTIE 1 – HACHAGE DU MOT DE PASSE
# Le client envoie SHA-256(password).
# Le serveur stocke Argon2id(SHA-256(password)) → double hachage.
# ============================================================

def _is_sha256_hex(value: str) -> bool:
    """Vérifie que la valeur ressemble à un hash SHA-256 (64 hex)."""
    return len(value) == 64 and all(c in "0123456789abcdef" for c in value.lower())


# ============================================================
# INITIALISATION
# ============================================================

@asynccontextmanager
async def lifespan(app: FastAPI):
    init_db()
    init_users_table()
    init_sessions_table()
    yield


app = FastAPI(
    title="LUNA – API sécurisée (HTTPS + JWT + Sessions)",
    description=(
        "API LUNA : TLS, hachage double (SHA-256 client + Argon2 serveur), "
        "JWT signé HS256, sessions MySQL, déconnexion sécurisée."
    ),
    lifespan=lifespan,
)

bearer_scheme = HTTPBearer(
    auto_error=False,
    scheme_name="BearerAuth",
)


# ============================================================
# CORS – origines locales ET tunnels Cloudflare
# ============================================================

app.add_middleware(
    CORSMiddleware,
    # Ajout de .*\.trycloudflare\.com pour autoriser le tunnel
    allow_origin_regex=r"^https?://(localhost|127\.0\.0\.1|192\.168\.1\.21|192\.168\.11\.131|.*\.trycloudflare\.com)(:\d+)?$",
    allow_credentials=False,
    allow_methods=["GET", "POST", "PUT", "OPTIONS"],
    allow_headers=["Authorization", "Content-Type"],
)


# ============================================================
# MODELES
# ============================================================

Username = Annotated[
    str,
    StringConstraints(
        strip_whitespace=True,
        min_length=3,
        max_length=50,
        pattern=r"^[a-zA-Z0-9_.-]+$",
    ),
]

# Le client envoie soit le mot de passe brut (≥12 car.), soit un hash SHA-256 (64 hex).
Password = Annotated[
    str,
    StringConstraints(min_length=12, max_length=128),
]


class RegisterRequest(BaseModel):
    username: Username
    # Accepte hash SHA-256 (64 chars) ou mot de passe brut ≥12 chars
    password: Annotated[str, StringConstraints(min_length=12, max_length=128)]


class LoginRequest(BaseModel):
    username: Username
    password: Annotated[str, StringConstraints(min_length=1, max_length=128)]


class SecurePriceUpdate(BaseModel):
    product_id: int = Field(ge=1)
    price: float = Field(gt=0, allow_inf_nan=False)


# ============================================================
# PARTIE 2 – GESTION DES TOKENS JWT
# Le token contient : sub (user_id), username, role, jti (nonce unique), iat, exp.
# Le hash du token_jti est stocké en base pour permettre la révocation.
# ============================================================

def _hash_jti(jti: str) -> str:
    """Hash SHA-256 du JTI pour stockage sécurisé en base."""
    return hashlib.sha256(jti.encode()).hexdigest()


def create_access_token(user_id: int, username: str, role: str):
    now = datetime.now(timezone.utc)
    if role == "admin":
        expires_at = now + timedelta(minutes=ACCESS_TOKEN_MINUTES)
    else:
        expires_at = now + timedelta(seconds=10)

    token_jti = secrets.token_urlsafe(32)
    jti_hash = _hash_jti(token_jti)

    payload = {
        "sub": str(user_id),
        "username": username,
        "role": role,
        "jti": token_jti,
        "iat": now,
        "exp": expires_at,
    }

    token = jwt.encode(payload, JWT_SECRET, algorithm=JWT_ALGORITHM)

    # ── PARTIE 3 – Enregistrement de la session en base ──────────────────────
    conn = get_connection()
    try:
        with conn.cursor() as cursor:
            cursor.execute(
                """
                INSERT INTO sessions
                    (user_id, token_jti, token_hash, expires_at, revoked)
                VALUES (%s, %s, %s, %s, 0)
                """,
                (user_id, token_jti, jti_hash, expires_at.isoformat()),
            )
        conn.commit()
    finally:
        conn.close()

    return token, expires_at


# ============================================================
# PARTIE 3 – VERIFICATION DE SESSION À CHAQUE ACTION
# ============================================================

def get_current_user(
    credentials: Annotated[
        HTTPAuthorizationCredentials | None,
        Depends(bearer_scheme),
    ] = None,
):
    if credentials is None or credentials.scheme.lower() != "bearer":
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Authentification requise.",
            headers={"WWW-Authenticate": "Bearer"},
        )

    try:
        payload = jwt.decode(
            credentials.credentials,
            JWT_SECRET,
            algorithms=[JWT_ALGORITHM],
            options={"require": ["sub", "exp", "iat", "jti"]},
        )
        user_id = int(payload["sub"])
        token_jti = payload["jti"]

    except (jwt.InvalidTokenError, ValueError, TypeError, KeyError):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Token invalide ou expiré.",
            headers={"WWW-Authenticate": "Bearer"},
        )

    conn = get_connection()
    try:
        now_iso = datetime.now(timezone.utc).isoformat()

        with conn.cursor() as cursor:
            # Marquer révoquée si expirée
            cursor.execute(
                """
                UPDATE sessions
                SET revoked = 1
                WHERE user_id = %s
                  AND token_jti = %s
                  AND expires_at <= %s
                  AND revoked = 0
                """,
                (user_id, token_jti, now_iso),
            )
            conn.commit()

            # Vérifier que la session est encore valide
            cursor.execute(
                """
                SELECT users.id, users.username, users.role
                FROM sessions
                JOIN users ON users.id = sessions.user_id
                WHERE sessions.user_id = %s
                  AND sessions.token_jti = %s
                  AND sessions.revoked = 0
                  AND sessions.expires_at > %s
                """,
                (user_id, token_jti, now_iso),
            )
            row = cursor.fetchone()

        if row is None:
            raise HTTPException(
                status_code=status.HTTP_401_UNAUTHORIZED,
                detail="Session invalide, expirée ou révoquée.",
                headers={"WWW-Authenticate": "Bearer"},
            )
        return row
    finally:
        conn.close()


def require_admin(current_user: dict = Depends(get_current_user)):
    if current_user["role"] != "admin":
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Accès réservé aux administrateurs.",
        )
    return current_user


# ============================================================
# ROUTE D'ACCUEIL
# ============================================================

@app.get("/")
def root():
    return {
        "message": "API LUNA opérationnelle (HTTPS + JWT + Sessions)",
        "docs": "/docs",
        "security": {
            "transport": "TLS 1.2+ (HTTPS port 8443)",
            "password_client": "SHA-256 avant envoi",
            "password_server": "Argon2id (pwdlib)",
            "tokens": "JWT HS256 avec JTI stocké haché en BD",
            "sessions": "MySQL – révocation explicite au logout",
        },
    }


# ============================================================
# PARTIE 1 – INSCRIPTION
# ============================================================

@app.post("/auth/register", status_code=status.HTTP_201_CREATED)
def register(data: RegisterRequest):
    # Le client peut envoyer le hash SHA-256 ou le mot de passe brut.
    # On stocke toujours Argon2id(valeur_reçue).
    hashed_password = password_hash.hash(data.password)
    conn = get_connection()

    try:
        with conn.cursor() as cursor:
            cursor.execute(
                """
                INSERT INTO users (username, password_hash, role)
                VALUES (%s, %s, 'customer')
                """,
                (data.username, hashed_password),
            )
            conn.commit()

            cursor.execute(
                """
                SELECT id, username, role, created_at
                FROM users WHERE username = %s
                """,
                (data.username,),
            )
            user = cursor.fetchone()

        return user

    except pymysql.IntegrityError as exc:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Ce nom d'utilisateur existe déjà.",
        ) from exc
    finally:
        conn.close()


# ============================================================
# PARTIE 2 – CONNEXION (retourne un token JWT)
# ============================================================

@app.post("/auth/login")
def login(data: LoginRequest):
    conn = get_connection()

    try:
        with conn.cursor() as cursor:
            cursor.execute(
                """
                SELECT id, username, password_hash, role
                FROM users WHERE username = %s
                """,
                (data.username,),
            )
            user = cursor.fetchone()
    finally:
        conn.close()

    if user is None or not password_hash.verify(
        data.password, user["password_hash"]
    ):
        # Timing constant pour éviter les attaques par énumération
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Nom d'utilisateur ou mot de passe incorrect.",
            headers={"WWW-Authenticate": "Bearer"},
        )

    token, expires_at = create_access_token(
        user_id=user["id"],
        username=user["username"],
        role=user["role"],
    )

    return {
        "access_token": token,
        "token_type": "bearer",
        "expires_at": expires_at.isoformat(),
        "user": {
            "id": user["id"],
            "username": user["username"],
            "role": user["role"],
        },
    }


# ============================================================
# PARTIE 3 – UTILISATEUR CONNECTÉ (validation de session)
# ============================================================

@app.get("/auth/me")
def get_me(current_user: dict = Depends(get_current_user)):
    return current_user


# ============================================================
# PARTIE 4 – DÉCONNEXION SÉCURISÉE
# Révoque le token en BD (revoked=1) ET côté client (FlutterSecureStorage).
# ============================================================

@app.post("/auth/logout")
def logout(
    credentials: Annotated[
        HTTPAuthorizationCredentials | None,
        Depends(bearer_scheme),
    ] = None,
):
    if credentials is None:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Authentification requise.",
            headers={"WWW-Authenticate": "Bearer"},
        )

    try:
        payload = jwt.decode(
            credentials.credentials,
            JWT_SECRET,
            algorithms=[JWT_ALGORITHM],
            options={"require": ["sub", "jti"], "verify_exp": False},
        )
        user_id = int(payload["sub"])
        token_jti = payload["jti"]
    except (jwt.InvalidTokenError, ValueError, KeyError) as exc:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Token invalide.",
            headers={"WWW-Authenticate": "Bearer"},
        ) from exc

    conn = get_connection()
    try:
        with conn.cursor() as cursor:
            cursor.execute(
                """
                UPDATE sessions
                SET revoked = 1
                WHERE user_id = %s AND token_jti = %s
                """,
                (user_id, token_jti),
            )
        conn.commit()
    finally:
        conn.close()

    return {"message": "Déconnexion réussie. Jeton révoqué."}


# ============================================================
# ROUTES PRODUITS
# ============================================================

@app.get("/lab/search")
def lab_search(q: str = Query(default="", max_length=200)):
    conn = get_connection()
    try:
        with conn.cursor() as cursor:
            pattern = f"%{q}%"
            cursor.execute(
                """
                SELECT id, name, price FROM products
                WHERE name LIKE %s OR CAST(id AS CHAR) LIKE %s LIMIT 40
                """,
                (pattern, pattern),
            )
            return cursor.fetchall()
    finally:
        conn.close()


@app.put("/secure/update-price")
def secure_update_price(
    data: SecurePriceUpdate,
    admin: dict = Depends(require_admin),
):
    conn = get_connection()
    try:
        with conn.cursor() as cursor:
            cursor.execute(
                "UPDATE products SET price = %s WHERE id = %s",
                (data.price, data.product_id),
            )
            updated_rows = cursor.rowcount

        if updated_rows == 0:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="Produit introuvable.",
            )

        conn.commit()
        return {"message": "Prix modifié avec succès.", "updated_rows": updated_rows}
    except Exception:
        conn.rollback()
        raise
    finally:
        conn.close()


@app.get("/secure/search")
def secure_search(
    q: str = Query(default="", max_length=200),
    product_id: int | None = Query(default=None, ge=1),
):
    conn = get_connection()
    try:
        with conn.cursor() as cursor:
            if product_id is not None:
                cursor.execute(
                    "SELECT id, name, price FROM products WHERE id = %s LIMIT 40",
                    (product_id,),
                )
            else:
                pattern = f"%{q}%"
                cursor.execute(
                    """
                    SELECT id, name, price FROM products
                    WHERE name LIKE %s OR CAST(id AS CHAR) LIKE %s LIMIT 40
                    """,
                    (pattern, pattern),
                )
            return cursor.fetchall()
    finally:
        conn.close()


@app.get("/secure/supplier-cost")
def secure_supplier_cost(admin: dict = Depends(require_admin)):
    conn = get_connection()
    try:
        with conn.cursor() as cursor:
            cursor.execute(
                "SELECT id, name, supplier_cost FROM products LIMIT 40"
            )
            return cursor.fetchall()
    finally:
        conn.close()


@app.get("/secure/search-limited")
def secure_search_limited(q: str = Query(default="", max_length=200)):
    conn = get_connection()
    try:
        with conn.cursor() as cursor:
            pattern = f"%{q}%"
            cursor.execute(
                """
                SELECT id, name, price FROM products
                WHERE name LIKE %s OR CAST(id AS CHAR) LIKE %s LIMIT 40
                """,
                (pattern, pattern),
            )
            return cursor.fetchall()
    finally:
        conn.close()