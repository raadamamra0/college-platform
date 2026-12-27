"""Crée le schéma et les comptes de démonstration. Rejouable sans effet de bord."""
import os
import pathlib

import psycopg
from werkzeug.security import generate_password_hash

COMPTES = [("vie.scolaire", "personnel", None), ("jean.dupont", "eleve", 1)]


def initialiser(database_url, mot_de_passe):
    schema = pathlib.Path(__file__).with_name("schema.sql").read_text(encoding="utf-8")
    with psycopg.connect(database_url) as cnx:
        # Verrou : une seule réplique initialise la base à la fois.
        cnx.execute("SELECT pg_advisory_xact_lock(4242)")
        cnx.execute(schema)
        for identifiant, role, eleve_id in COMPTES:
            cnx.execute(
                "INSERT INTO comptes VALUES (%s, %s, %s, %s) ON CONFLICT DO NOTHING",
                (identifiant, generate_password_hash(mot_de_passe), role, eleve_id),
            )


if __name__ == "__main__":
    initialiser(os.environ["DATABASE_URL"], os.environ["DEMO_PASSWORD"])
    print("Base initialisée")
