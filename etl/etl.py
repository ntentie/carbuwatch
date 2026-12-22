"""ETL CarbuWatch : récupère les prix des carburants et les enregistre dans PostgreSQL.

Étapes :
  1. EXTRACT   : télécharger le flux instantané v2 (toutes les stations de France)
  2. TRANSFORM : transformer chaque station en une ligne par carburant
  3. LOAD      : insérer les lignes dans la table `releves`, avec la date de collecte

En cas d'erreur, l'ETL écrit l'erreur dans ses logs et s'arrête avec le code 1.
"""

import logging
import os
import sys
from datetime import datetime, timezone

import psycopg
import requests

# Adresse publique de l'API (pas un secret). Peut être remplacée par la variable SOURCE_API_URL.
URL_PAR_DEFAUT = (
    "https://data.economie.gouv.fr/api/explore/v2.1/catalog/datasets/"
    "prix-des-carburants-en-france-flux-instantane-v2/exports/json"
)

# Les carburants publiés par le flux v2 : chaque station a les colonnes <carburant>_prix et <carburant>_maj
CARBURANTS = ["gazole", "sp95", "sp98", "e10", "e85", "gplc"]

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s %(levelname)s %(message)s",
)
log = logging.getLogger("etl")


# ---------------------------------------------------------------- 1. EXTRACT
def extraire(url: str) -> list[dict]:
    """Télécharge la liste des stations. Lève une exception si l'API ne répond pas correctement."""
    log.info("Appel de l'API : %s", url)
    reponse = requests.get(url, timeout=120)
    reponse.raise_for_status()  # erreur si le code HTTP n'est pas 2xx (404, 500...)
    stations = reponse.json()
    if not isinstance(stations, list):
        raise ValueError("Réponse inattendue : une liste de stations était attendue")
    log.info("%d stations reçues", len(stations))
    return stations


# -------------------------------------------------------------- 2. TRANSFORM
def transformer(stations: list[dict], collecte_le: datetime) -> list[tuple]:
    """Une station avec 3 carburants devient 3 lignes :
    (station, carburant, prix, maj, collecte_le, code_departement).

    Les carburants sans prix sont ignorés. Fonction pure : facile à tester avec pytest (ticket #14).
    """
    lignes = []
    for station in stations:
        station_id = station.get("id")
        if station_id is None:
            continue
        departement = station.get("code_departement")
        for carburant in CARBURANTS:
            prix = station.get(f"{carburant}_prix")
            if prix is None:
                continue
            maj = station.get(f"{carburant}_maj")
            lignes.append(
                (int(station_id), carburant, float(prix), maj, collecte_le, departement)
            )
    return lignes


# ------------------------------------------------------------------- 3. LOAD
CREATION_TABLE = """
CREATE TABLE IF NOT EXISTS releves (
    id           BIGSERIAL PRIMARY KEY,
    station_id   BIGINT        NOT NULL,
    carburant    TEXT          NOT NULL,
    prix         NUMERIC(6,3)  NOT NULL,
    maj          TIMESTAMPTZ,
    collecte_le  TIMESTAMPTZ   NOT NULL
);
"""

# La table existe déjà chez nous : CREATE TABLE IF NOT EXISTS ne l'ajouterait pas
AJOUT_DEPARTEMENT = """
ALTER TABLE releves ADD COLUMN IF NOT EXISTS code_departement TEXT;
"""

INSERTION = """
INSERT INTO releves (station_id, carburant, prix, maj, collecte_le, code_departement)
VALUES (%s, %s, %s, %s, %s, %s);
"""


def charger(lignes: list[tuple]) -> None:
    """Insère toutes les lignes en une seule transaction : tout ou rien."""
    connexion = psycopg.connect(
        host=os.environ["POSTGRES_HOST"],
        port=os.environ.get("POSTGRES_PORT", "5432"),
        dbname=os.environ["POSTGRES_DB"],
        user=os.environ["ETL_DB_USER"],
        password=os.environ["ETL_DB_PASSWORD"],
    )
    with connexion:  # valide (commit) si tout va bien, annule (rollback) en cas d'erreur
        with connexion.cursor() as curseur:
            curseur.execute(CREATION_TABLE)
            curseur.execute(AJOUT_DEPARTEMENT)
            curseur.executemany(INSERTION, lignes)
    connexion.close()
    log.info("%d relevés enregistrés", len(lignes))


# ------------------------------------------------------------------- LANCEMENT
def main() -> int:
    url = os.environ.get("SOURCE_API_URL", URL_PAR_DEFAUT)
    collecte_le = datetime.now(timezone.utc)
    try:
        stations = extraire(url)
        lignes = transformer(stations, collecte_le)
        charger(lignes)
    except Exception:
        log.exception("Échec de l'ETL, arrêt")  # écrit l'erreur complète dans les logs
        return 1
    log.info("ETL terminé avec succès")
    return 0


if __name__ == "__main__":
    sys.exit(main ())
