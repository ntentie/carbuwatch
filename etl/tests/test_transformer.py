"""Tests de la fonction transformer() de l'ETL.

transformer() ne touche ni à Internet ni à la base : on lui donne de fausses
stations et on vérifie les lignes qu'elle renvoie.
"""

from datetime import datetime, timezone

from etl import transformer

# Une date de collecte fixe, pour que les tests donnent toujours le même résultat
COLLECTE = datetime(2026, 12, 17, 12, 0, tzinfo=timezone.utc)


def test_une_ligne_par_carburant():
    stations = [{
        "id": "1000001",
        "gazole_prix": 1.789, "gazole_maj": "2026-12-17T10:00:00+00:00",
        "sp98_prix": 1.919, "sp98_maj": "2026-12-17T09:00:00+00:00",
    }]

    lignes = transformer(stations, COLLECTE)

    assert lignes == [
        (1000001, "gazole", 1.789, "2026-12-17T10:00:00+00:00", COLLECTE),
        (1000001, "sp98", 1.919, "2026-12-17T09:00:00+00:00", COLLECTE),
    ]


def test_carburant_sans_prix_ignore():
    stations = [{"id": "1000001", "gazole_prix": 1.789, "e85_prix": None}]

    lignes = transformer(stations, COLLECTE)

    assert len(lignes) == 1
    assert lignes[0][1] == "gazole"


def test_station_sans_id_ignoree():
    stations = [{"gazole_prix": 1.789}]

    assert transformer(stations, COLLECTE) == []


def test_aucune_station():
    assert transformer([], COLLECTE) == []


def test_conversion_des_types():
    # L'API peut renvoyer l'identifiant et le prix sous forme de texte
    stations = [{"id": "75000123", "gazole_prix": "1.799"}]

    station_id, _, prix, _, _ = transformer(stations, COLLECTE)[0]

    assert station_id == 75000123 and isinstance(station_id, int)
    assert prix == 1.799 and isinstance(prix, float)


def test_meme_date_de_collecte_pour_toutes_les_lignes():
    stations = [
        {"id": "1", "gazole_prix": 1.7, "sp95_prix": 1.8},
        {"id": "2", "e10_prix": 1.75},
    ]

    lignes = transformer(stations, COLLECTE)

    assert len(lignes) == 3
    assert all(ligne[4] == COLLECTE for ligne in lignes)
