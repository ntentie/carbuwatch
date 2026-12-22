from pathlib import Path

import yaml

# On lit docker-compose.yml, qui est un dossier au-dessus de tests/
RACINE = Path(__file__).resolve().parent.parent
COMPOSE = yaml.safe_load((RACINE / "docker-compose.yml").read_text(encoding="utf-8"))
DB = COMPOSE["services"]["db"]


def test_image_postgres_avec_version_precise():
    # "postgres:16.11" est découpé en "postgres" et "16.11"
    nom, _, version = DB["image"].partition(":")
    assert nom == "postgres"
    assert version not in ("", "latest")
    assert version[0].isdigit()


def test_donnees_dans_un_volume_nomme():
    assert "pgdata:/var/lib/postgresql/data" in DB["volumes"]
    assert "pgdata" in COMPOSE["volumes"]


def test_mot_de_passe_lu_depuis_env():
    # Le mot de passe doit venir du .env, jamais écrit en clair ici
    assert DB["environment"]["POSTGRES_PASSWORD"] == "${POSTGRES_PASSWORD}"


def test_base_non_exposee():
    assert "ports" not in DB