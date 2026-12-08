# Guide de contribution — CarbuWatch

Ce guide décrit comment l'équipe travaille. Il s'applique à tout le monde, chef de projet technique compris.

## L'équipe

| Rôle | Qui | Responsabilités |
|---|---|---|
| Chef de projet technique | Diovani Ntentie | Planifie les sprints, trie les bugs, assigne les tickets, relit les PR, tranche les décisions techniques. Code aussi. |
| Référent sécurité | Rayan Kamhoua | A le dernier mot sur toute question de sécurité. Relit toute PR qui touche aux secrets, au réseau, aux accès ou aux images. Code aussi. |

Les deux membres font du DevOps. Les domaines tournent d'un sprint à l'autre pour que chacun touche à tout : la répartition est décidée à chaque planification et visible dans les tickets (champ *Assignees*).

## Les rituels

| Rituel | Quand | Durée | Contenu |
|---|---|---|---|
| Planification du sprint | Lundi | 30 min | Choisir les tickets de la semaine, les estimer, les assigner |
| Daily | Chaque jour | 5 min (écrit) | Hier, aujourd'hui, ce qui me bloque |
| Revue + rétro | Vendredi | 30 min | Démo de ce qui marche, puis : quoi garder, quoi changer |

**La routine quotidienne du chef de projet technique (10 min)**

1. Trier les nouveaux tickets : vrai bug ou pas, priorité, assignation.
2. Mettre à jour le tableau : aucun ticket ne reste « En cours » sans nouvelles.
3. Relire les pull requests en attente : aucune n'attend plus de 24 h.

Le suivi des tâches vit **uniquement dans GitHub** (milestones, issues, Projects). Le cahier des charges décrit le besoin, pas le planning.

## Les tickets

- Tout travail commence par une issue. Pas d'issue, pas de code.
- Utiliser les modèles : **🐛 Bug** ou **✨ Fonctionnalité ou tâche**.
- Labels de **type** : `type: feature`, `type: bug`, `type: chore`, `type: doc`.
- Labels de **priorité** (fixés par le chef de projet technique) : `P0` urgent, bloque tout ; `P1` à faire dans ce sprint ; `P2` plus tard.
- Colonnes du tableau : **À faire → En cours → En relecture → Terminé**.

## Les branches

Personne ne pousse directement sur `main`. Une branche par ticket, nommée ainsi :

```
<type>/<numéro-du-ticket>-<description-courte>
feature/12-etl-appel-api
fix/27-prix-negatifs
docs/3-readme
```

## Les commits

Format [Conventional Commits](https://www.conventionalcommits.org/fr/) : un préfixe, puis ce que fait le commit.

```
feat(etl): appelle l'API des carburants toutes les 30 minutes
fix(api): renvoie une erreur 404 si la station n'existe pas
docs: ajoute le schéma d'architecture au README
chore(ci): ajoute le scan Trivy
```

## Les pull requests

1. Ouvrir la PR en remplissant le modèle, avec `Closes #<numéro>` pour fermer le ticket à la fusion.
2. Demander la relecture de l'autre membre. Une PR ne doit pas attendre plus de 24 h.
3. La fusion n'est possible qu'avec **une approbation** et une **CI verte**.
4. Tout nouveau commit poussé après une approbation **annule** cette approbation : il faut une nouvelle relecture.

## Les fichiers sensibles

Certains fichiers peuvent ouvrir une faille même si le code de l'application est parfait. Ils sont listés dans `.github/CODEOWNERS`, et leur relecture est **obligatoire** :

| Fichiers | Pourquoi ils sont sensibles |
|---|---|
| `Dockerfile`, `.dockerignore` | Image de base, utilisateur root, fichiers secrets copiés dans l'image |
| `docker-compose*.yml` | Ports exposés, réseaux, volumes, variables d'environnement |
| `proxy/` (Nginx) | Seule porte d'entrée publique : HTTPS, en-têtes, routage |
| `requirements*.txt` | Une dépendance piégée entre dans toute l'application |
| `.env.example` | Doit contenir les noms des variables, jamais de vraies valeurs |
| `.github/` | Un pipeline modifié peut désactiver les scans ou voler des secrets |

Le référent sécurité a le dernier mot sur ces fichiers.

## La sécurité des comptes

- **GitHub** : double authentification (2FA) activée pour les deux membres.
- **AWS** :
  - MFA activé sur le compte **root** dès sa création ;
  - aucune clé d'accès sur le root ;
  - le root ne sert qu'aux tâches qui l'exigent (facturation, fermeture du compte) ;
  - chaque membre travaille avec **son propre utilisateur IAM nominatif**, lui aussi protégé par MFA ;
  - les identifiants ne sont jamais partagés, ni dans Git, ni par message.

## La définition de « Terminé »

Un ticket n'est terminé que si :

- [ ] le code est fusionné dans `main` via une PR relue et approuvée ;
- [ ] la CI est verte (tests, scans, build) ;
- [ ] la documentation est à jour ;
- [ ] `docker compose up` fonctionne sur la machine de l'autre membre ;
- [ ] aucun secret n'a été ajouté dans Git.

## Les versions

- Une release par sprint, avec un tag annoté au format [SemVer](https://semver.org/lang/fr/) : `v0.1.0`, `v0.2.0`… puis `v1.0.0` pour la version de production.
- Chaque release est décrite dans `CHANGELOG.md`.

## Les décisions d'architecture

Toute décision importante est écrite dans `docs/adr/`, un fichier par décision (contexte, décision, alternatives, conséquences).
