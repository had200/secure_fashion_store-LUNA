import pymysql
import pymysql.cursors

DB_CONFIG = {
    "host": "127.0.0.1",
    "port": 3306,
    "user": "root",
    "password": "",
    "database": "fashion_db",
    "charset": "utf8mb4",
    "cursorclass": pymysql.cursors.DictCursor,
    "autocommit": False,
}


def get_connection():
    """Ouvre une connexion à la base de données MySQL (phpMyAdmin)."""
    return pymysql.connect(**DB_CONFIG)


def init_db():
    """Crée et initialise la table des produits si elle n'existe pas."""
    conn = get_connection()
    try:
        with conn.cursor() as cursor:
            cursor.execute("""
                CREATE TABLE IF NOT EXISTS products (
                    id INT AUTO_INCREMENT PRIMARY KEY,
                    name VARCHAR(100) NOT NULL,
                    price DECIMAL(10,2) NOT NULL,
                    supplier_cost DECIMAL(10,2) NOT NULL DEFAULT 0.00
                ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
            """)

            cursor.execute("SELECT COUNT(*) AS total FROM products;")
            row = cursor.fetchone()
            if row and row["total"] == 0:
                cursor.executemany(
                    """
                    INSERT INTO products (id, name, price, supplier_cost)
                    VALUES (%s, %s, %s, %s)
                    """,
                    [
                        (1, "T-shirt Essential", 1800, 900),
                        (2, "Veste Casual", 5500, 3100),
                        (3, "Sneakers Urban", 6200, 3700),
                        (4, "Sac Minimal", 3200, 1500),
                    ],
                )
        conn.commit()
    finally:
        conn.close()


def init_users_table():
    """Crée la table des utilisateurs."""
    conn = get_connection()
    try:
        with conn.cursor() as cursor:
            cursor.execute("""
                CREATE TABLE IF NOT EXISTS users (
                    id INT AUTO_INCREMENT PRIMARY KEY,
                    username VARCHAR(50) NOT NULL UNIQUE,
                    password_hash VARCHAR(255) NOT NULL,
                    role ENUM('customer', 'admin') NOT NULL DEFAULT 'customer',
                    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
                ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
            """)
        conn.commit()
    finally:
        conn.close()


def init_sessions_table():
    """Crée la table des sessions d'authentification."""
    conn = get_connection()
    try:
        with conn.cursor() as cursor:
            cursor.execute("""
                CREATE TABLE IF NOT EXISTS sessions (
                    id INT AUTO_INCREMENT PRIMARY KEY,
                    user_id INT NOT NULL,
                    token_jti VARCHAR(100) NOT NULL UNIQUE,
                    token_hash TEXT,
                    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                    expires_at VARCHAR(50) NOT NULL,
                    revoked TINYINT(1) NOT NULL DEFAULT 0,
                    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
                ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
            """)
        conn.commit()
    finally:
        conn.close()


if __name__ == "__main__":
    init_db()
    init_users_table()
    init_sessions_table()
    print("Connexion réussie à MySQL phpMyAdmin (fashion_db).")
