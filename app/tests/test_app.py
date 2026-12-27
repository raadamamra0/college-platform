"""Tests d'intégration : ils utilisent une vraie base PostgreSQL (TEST_DATABASE_URL)."""
import os

import psycopg
import pytest

from app import creer_app
from init_db import initialiser

URL = os.environ["TEST_DATABASE_URL"]
MDP = "mot-de-passe-de-test"


@pytest.fixture(scope="session")
def app():
    initialiser(URL, MDP)
    application = creer_app(URL, "cle-de-test")
    application.config.update(TESTING=True, SESSION_COOKIE_SECURE=False)
    yield application
    application.extensions["pool"].close()


@pytest.fixture
def client(app):
    return app.test_client()


def se_connecter(client, identifiant, mdp=MDP):
    return client.post("/", data={"identifiant": identifiant, "mot_de_passe": mdp})


def test_sondes(client):
    assert client.get("/healthz").status_code == 200
    assert client.get("/readyz").status_code == 200


def test_notes_refusees_sans_connexion(client):
    assert client.get("/notes").status_code == 302


def test_mauvais_mot_de_passe(client):
    assert se_connecter(client, "vie.scolaire", "faux").status_code == 401


def test_injection_sql_sans_effet(client):
    assert se_connecter(client, "' OR '1'='1").status_code == 401


def test_personnel_voit_toutes_les_notes(client):
    assert se_connecter(client, "vie.scolaire").status_code == 302
    page = client.get("/notes").get_data(as_text=True)
    assert "Dupont" in page and "Bernard" in page


def test_eleve_ne_voit_que_ses_notes(client):
    se_connecter(client, "jean.dupont")
    page = client.get("/notes").get_data(as_text=True)
    assert "Dupont" in page and "Bernard" not in page


def test_initialisation_rejouable():
    initialiser(URL, MDP)
    with psycopg.connect(URL) as cnx:
        assert cnx.execute("SELECT count(*) FROM notes").fetchone()[0] == 5
