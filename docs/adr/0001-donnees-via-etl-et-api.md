# ADR 0001 : ETL + base plutôt qu'un appel direct à l'API

- **Date** : 2026-12-12
- **Statut** : proposé
- **Auteur** : Diovani Ntentie
- **Relecteur** : Rayan Kamhoua

## Contexte

- La source est le jeu de données public « Prix des carburants en France – Flux instantané – v2 » (data.gouv.fr), mis à jour toutes les 10 minutes. Il ne donne que les prix à l'instant présent.
- CarbuWatch veut montrer l'évolution des prix, une carte des stations et une comparaison par région. L'évolution demande un historique que la source ne garde pas : sans stockage, les prix d'hier sont perdus.
- Appeler la source à chaque visite rendrait CarbuWatch entièrement dépendant d'elle : si elle tombe ou ralentit, tout s'arrête. Sa disponibilité n'est pas parfaite (transport.data.gouv.fr mesure certains jours moins de 90 %).
- CarbuWatch n'a pas besoin du temps réel : des prix vieux de quelques dizaines de minutes suffisent.

## Décision

Un ETL appelle la source toutes les 30 minutes et enregistre chaque relevé, avec sa date de collecte, dans PostgreSQL. L'API et Metabase lisent uniquement la base, jamais la source.

## Alternatives étudiées

| Alternative | Pourquoi on ne la retient pas |
| --- | --- |
| Appeler la source à chaque visite d'un utilisateur | Aucun historique, et CarbuWatch tombe dès que la source tombe |
| Importer les fichiers CSV publiés (par exemple le flux quotidien, qui donne les prix de la veille) | Simple, mais des données d'un jour en retard ; l'idée reste utile pour remplir l'historique passé au démarrage |

## Conséquences

| Ce qu'on gagne | Ce que ça coûte |
| --- | --- |
| Un historique, donc les graphiques d'évolution | Deux composants de plus à construire et à maintenir : l'ETL et la base |
| CarbuWatch continue de répondre si la source tombe | Il faut surveiller que l'ETL tourne bien toutes les 30 minutes |
| Des réponses rapides : on lit notre base, pas Internet | Les prix affichés ont jusqu'à 30 minutes de retard |
| Moindre privilège : seul l'ETL écrit dans la base | La base grossit avec le temps : une politique de conservation sera nécessaire |

## Sources

- [Flux instantané – v2](https://www.data.gouv.fr/datasets/6407d088d4e23dc662022e2c)
- [Flux quotidien](https://www.data.gouv.fr/es/datasets/62a89480810a1bc9d39973c2/)
- [Disponibilité mesurée](https://transport.data.gouv.fr/resources/81736?locale=en)