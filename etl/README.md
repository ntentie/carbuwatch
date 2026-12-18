# ETL CarbuWatch

Récupère les prix des carburants (flux instantané v2) et les enregistre dans PostgreSQL.

## Lancer les tests

Depuis le dossier `etl/`, avec l'environnement virtuel activé :

```bash
pip install -r requirements-dev.txt
python -m pytest
```

Tous les tests doivent afficher `passed`.
