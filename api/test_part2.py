
import sqlite3
from pathlib import Path

DB_PATH = Path(__file__).parent / "lab_products_part2.db"


def show_products():
    conn = sqlite3.connect(DB_PATH)
    try:
        rows = conn.execute(
            "SELECT id, name, price FROM products ORDER BY id"
        ).fetchall()

        print("\nÉtat actuel des produits :")
        for row in rows:
            print(f"ID={row[0]} | Nom={row[1]} | Prix={row[2]} DA")
    finally:
        conn.close()


if __name__ == "__main__":
    if not DB_PATH.exists():
        raise FileNotFoundError(
            f"Base de test introuvable : {DB_PATH}"
        )

    show_products()

