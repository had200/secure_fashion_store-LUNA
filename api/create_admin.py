
import getpass
import hashlib
from pwdlib import PasswordHash

from database import get_connection, init_users_table

password_hash = PasswordHash.recommended()

username = input("Nom du compte admin : ").strip()
password = getpass.getpass("Mot de passe admin (12 caractères minimum) : ")

if len(username) < 3 or len(username) > 50:
    raise SystemExit("Nom invalide : utilise entre 3 et 50 caractères.")

if len(password) < 12 or len(password) > 128:
    raise SystemExit("Mot de passe invalide : utilise entre 12 et 128 caractères.")

init_users_table()
conn = get_connection()

try:
    with conn.cursor() as cursor:
        cursor.execute(
            "SELECT id, role FROM users WHERE username = %s",
            (username,),
        )
        existing = cursor.fetchone()

        if existing:
            if existing["role"] == "admin":
                print("Ce compte est déjà administrateur.")
            else:
                print("Ce nom existe déjà comme compte client.")
                print("Choisis un autre nom pour le compte admin.")
        else:
            # Double hachage identique à Flutter : Argon2id(SHA-256(password))
            client_sha256 = hashlib.sha256(password.encode()).hexdigest()
            hashed_password = password_hash.hash(client_sha256)

            cursor.execute(
                """
                INSERT INTO users (username, password_hash, role)
                VALUES (%s, %s, 'admin')
                """,
                (username, hashed_password),
            )
            conn.commit()
            print("Compte administrateur MySQL créé avec succès.")

finally:
    conn.close()

