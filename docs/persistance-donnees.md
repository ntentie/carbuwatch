# Vérifier la persistance des données PostgreSQL

Les données de la base sont dans le volume nommé `carbuwatch_pgdata`.
Supprimer le conteneur ne supprime pas le volume.

## Procédure

1. Écrire une donnée de test :
   `docker compose exec -T db psql -U <utilisateur> -d carbuwatch -c "CREATE TABLE test_persistance (prix numeric); INSERT INTO test_persistance VALUES (1.89);"`
2. Supprimer le conteneur : `docker compose down`
3. Vérifier que le volume existe toujours : `docker volume ls`
4. Recréer le conteneur : `docker compose up -d`
5. Relire : `... -c "SELECT * FROM test_persistance;"` → `1.89`
6. Nettoyer : `... -c "DROP TABLE test_persistance;"`

## Attention

`docker compose down -v` supprime aussi le volume : toutes les données sont perdues.
Vérifié le 22 décembre 2026 : après `down -v`, la table n'existe plus.