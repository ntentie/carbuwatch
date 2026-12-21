import os
from typing import Literal

import psycopg
from fastapi import FastAPI, HTTPException, Query
from psycopg.rows import dict_row

app = FastAPI(title="CarbuWatch API", version="0.2.0")

Carburant = Literal["gazole", "sp95", "sp98", "e10", "e85", "gplc"]


def connexion():
    # Compte LECTURE SEULE : l'API ne doit jamais pouvoir écrire
    return psycopg.connect(
        host=os.environ["POSTGRES_HOST"],
        port=os.environ.get("POSTGRES_PORT", "5432"),
        dbname=os.environ["POSTGRES_DB"],
        user=os.environ["READONLY_DB_USER"],
        password=os.environ["READONLY_DB_PASSWORD"],
        connect_timeout=3,
        row_factory=dict_row,
    )


DERNIERS_PRIX = """
SELECT DISTINCT ON (station_id, carburant)
       station_id, carburant, prix, maj, code_departement
FROM releves
WHERE (%(carburant)s::text IS NULL OR carburant = %(carburant)s)
  AND (%(dep)s::text IS NULL OR code_departement = %(dep)s)
ORDER BY station_id, carburant, collecte_le DESC
LIMIT %(limite)s;
"""


@app.get("/prix/derniers")
def derniers_prix(
    carburant: Carburant | None = None,
    departement: str | None = Query(None, pattern=r"^(\d{2}|2A|2B|97\d)$"),
    limite: int = Query(100, ge=1, le=1000),
):
    with connexion() as cnx:
        lignes = cnx.execute(
            DERNIERS_PRIX,
            {"carburant": carburant, "dep": departement, "limite": limite},
        ).fetchall()
    return lignes


@app.get("/health")
def health():
    try:
        with connexion() as cnx:
            cnx.execute("SELECT 1")
    except Exception:
        raise HTTPException(status_code=503, detail="base indisponible")
    return {"status": "ok"}
