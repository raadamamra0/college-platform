"""Portail du collège : connexion, consultation des notes, sondes et métriques."""
import os
import time

from flask import Flask, g, redirect, render_template, request, session, url_for
from prometheus_client import Counter, Gauge, Histogram
from psycopg_pool import ConnectionPool
from werkzeug.security import check_password_hash

VERSION = os.environ.get("APP_VERSION", "dev")

REQUETES = Counter(
    "http_requests_total", "Requêtes HTTP traitées", ["method", "route", "status"]
)
DUREE = Histogram(
    "http_request_duration_seconds",
    "Durée des requêtes HTTP",
    ["route"],
    buckets=(0.01, 0.025, 0.05, 0.1, 0.25, 0.5, 1, 2, 5),
)
Gauge("college_app_info", "Version déployée", ["version"]).labels(VERSION).set(1)

SONDES = {"healthz", "readyz"}


def creer_app(database_url=None, secret_key=None):
    app = Flask(__name__)
    app.config.update(
        SECRET_KEY=secret_key or os.environ["SECRET_KEY"],
        SESSION_COOKIE_HTTPONLY=True,
        SESSION_COOKIE_SAMESITE="Lax",
        SESSION_COOKIE_SECURE=os.environ.get("COOKIE_SECURE", "true") == "true",
    )
    # check= retire du pool les connexions coupées lors d'une bascule PostgreSQL.
    pool = ConnectionPool(
        database_url or os.environ["DATABASE_URL"],
        min_size=1,
        max_size=5,
        timeout=3,
        check=ConnectionPool.check_connection,
        open=True,
    )
    app.extensions["pool"] = pool

    @app.before_request
    def debut():
        g.debut = time.perf_counter()

    @app.after_request
    def mesurer(reponse):
        route = request.endpoint or "inconnue"
        if route not in SONDES:
            REQUETES.labels(request.method, route, reponse.status_code).inc()
            DUREE.labels(route).observe(time.perf_counter() - g.debut)
        return reponse

    @app.context_processor
    def contexte():
        return {"version": VERSION, "pod": os.environ.get("HOSTNAME", "local")}

    @app.get("/healthz")
    def healthz():
        """Vivacité : le processus répond (ne dépend pas de la base)."""
        return {"statut": "ok", "version": VERSION}

    @app.get("/readyz")
    def readyz():
        """Disponibilité : la base répond, le pod peut recevoir du trafic."""
        try:
            with pool.connection() as cnx:
                cnx.execute("SELECT 1")
        except Exception:
            app.logger.exception("Base de données injoignable")
            return {"statut": "base indisponible"}, 503
        return {"statut": "pret"}

    @app.route("/", methods=["GET", "POST"])
    def connexion():
        erreur = None
        if request.method == "POST":
            identifiant = request.form.get("identifiant", "")
            with pool.connection() as cnx:
                ligne = cnx.execute(
                    "SELECT mot_de_passe, role, eleve_id FROM comptes"
                    " WHERE identifiant = %s",
                    (identifiant,),
                ).fetchone()
            if ligne and check_password_hash(
                ligne[0], request.form.get("mot_de_passe", "")
            ):
                session.clear()
                session.update(
                    identifiant=identifiant, role=ligne[1], eleve_id=ligne[2]
                )
                return redirect(url_for("notes"))
            erreur = "Identifiant ou mot de passe incorrect."
        code = 401 if erreur else 200
        return render_template("connexion.html", erreur=erreur), code

    @app.get("/notes")
    def notes():
        if "role" not in session:
            return redirect(url_for("connexion"))
        requete = (
            "SELECT e.nom, e.prenom, e.classe, n.matiere, n.note"
            " FROM notes n JOIN eleves e ON e.id = n.eleve_id"
        )
        parametres = ()
        # Moindre privilège : un élève ne voit que ses propres notes.
        if session["role"] != "personnel":
            requete += " WHERE e.id = %s"
            parametres = (session["eleve_id"],)
        requete += " ORDER BY e.nom, e.prenom, n.matiere"
        with pool.connection() as cnx:
            lignes = cnx.execute(requete, parametres).fetchall()
        return render_template("notes.html", lignes=lignes)

    @app.post("/deconnexion")
    def deconnexion():
        session.clear()
        return redirect(url_for("connexion"))

    return app
