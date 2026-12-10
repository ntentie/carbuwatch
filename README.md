<div align="center">
 
# ⛽ CarbuWatch
 
**Le prix des carburants en France, en temps réel et dans la durée — collecté, historisé et servi de façon sécurisée.**
 
![Statut](https://img.shields.io/badge/statut-en%20cours%20de%20mise%20en%20place-orange)
![Prochaine version](https://img.shields.io/badge/prochaine%20version-v0.1.0-blue)
![Docker](https://img.shields.io/badge/Docker-Compose-2496ED?logo=docker&logoColor=white)
![Python](https://img.shields.io/badge/Python-FastAPI-3776AB?logo=python&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-16-4169E1?logo=postgresql&logoColor=white)
![DevSecOps](https://img.shields.io/badge/approche-DevSecOps-success)
![Données](https://img.shields.io/badge/données-Licence%20Ouverte%20Etalab-lightgrey)
 
[À propos](#-à-propos) •
[Architecture](#-architecture) •
[Stack](#-stack-technique) •
[Sécurité](#-sécurité-by-design) •
[Équipe](#-équipe) •
[Feuille de route](#-feuille-de-route) •
[Lancer le projet](#-lancer-le-projet)
 
</div>
 
---
 
## 📌 À propos
 
Le prix de l'essence change plusieurs fois par jour, et d'une station à l'autre. Les données officielles existent (l'État les publie en open data), mais elles ne donnent **que l'instant présent** : impossible de savoir si le prix monte, baisse, ni où il est le plus bas sur une semaine.
 
**CarbuWatch** a pour objectif de résoudre ce problème. La plateforme va :
 
- 🔄 **Collecter** automatiquement les prix publiés par le gouvernement toutes les 30 minutes ;
- 🗄️ **Historiser** chaque relevé dans une base PostgreSQL, pour suivre l'évolution dans le temps ;
- 🔌 **Exposer** les données via une API REST en lecture seule ;
- 📊 **Visualiser** les tendances dans des tableaux de bord (Metabase) ;
- 🔐 **Sécuriser** l'ensemble selon une approche DevSecOps, du code jusqu'au déploiement.
 
---
 
## 🏗️ Architecture
 
*Architecture cible, construite sprint après sprint.*
 
```mermaid
flowchart LR
    U([👤 Utilisateur]) -->|HTTPS| P
 
    subgraph PUBLIC[Réseau public]
        P[🛡️ Nginx<br/>reverse proxy]
    end
 
    subgraph PRIVE[Réseau privé]
        A[⚡ API FastAPI<br/>lecture seule]
        M[📊 Metabase<br/>tableaux de bord]
        E[🔄 ETL Python<br/>toutes les 30 min]
        D[(🗄️ PostgreSQL<br/>historique)]
    end
 
    S[(🌐 API open data<br/>prix des carburants)]
 
    P --> A
    P --> M
    E -->|collecte| S
    E -->|écrit| D
    A -->|lit| D
    M -->|lit| D
```
 
**Les principes :**
 
| Principe | Ce qui est prévu |
|---|---|
| Une seule porte d'entrée | Seul Nginx est exposé sur Internet ; tout le reste vit dans un réseau privé |
| Moindre privilège | L'API et Metabase n'ont qu'un accès **en lecture** à la base ; seul l'ETL écrit |
| Données persistantes | PostgreSQL stocke ses données dans un volume Docker : un conteneur supprimé ne perd rien |
| Décisions tracées | Chaque choix d'architecture est expliqué dans [`docs/adr/`](docs/adr/) |
 
📄 Pourquoi un ETL + une base plutôt qu'un appel direct à l'API ? → [ADR 0001](docs/adr/0001-donnees-via-etl-et-api.md)
 
---
 
## 🧰 Stack technique
 
| Domaine | Outils |
|---|---|
| Conteneurisation | Docker, Docker Compose |
| Données | Python (ETL), PostgreSQL |
| API | FastAPI |
| Visualisation | Metabase |
| Proxy & HTTPS | Nginx |
| CI/CD | GitHub Actions |
| Sécurité | Hadolint, Gitleaks, Trivy, Dependabot, OWASP ZAP |
| Cloud | AWS EC2 |
| Organisation | GitHub Issues, Projects, Milestones, Conventional Commits |
 
---
 
## 🔐 Sécurité by design
 
La sécurité ne sera pas une étape finale : l'objectif est de la vérifier **à chaque pull request**, avec ces outils :
 
- 🔍 **Secrets** : Gitleaks bloque tout mot de passe ou clé poussé par erreur
- 🐳 **Images** : Trivy scanne les vulnérabilités des images Docker
- 📝 **Dockerfiles** : Hadolint vérifie les bonnes pratiques
- 📦 **Dépendances** : Dependabot propose les mises à jour de sécurité
- 🌐 **Application** : OWASP ZAP teste l'application déployée
- 🧱 **Conteneurs durcis** : utilisateur non-root, images multi-stage, système de fichiers en lecture seule, capacités Linux retirées
 
Dès aujourd'hui, toute tâche touchant à la sécurité est relue par le référent sécurité.
 
---
 
## 👥 Équipe
 
| | Rôle | Responsabilités |
|---|---|---|
| **[Diovani Ntentie](https://github.com/ntentie)** | Chef de projet technique, DevOps et data | Pilotage du projet, planification des sprints, attribution des tickets, gestion des bugs, revue de code |
| **[Rayan Kamhoua](https://github.com/WilfriedRayan)** | Référent sécurité, DevOps et cybersécurité | Revue sécurité, durcissement, outils de scan, réponse aux vulnérabilités |
 
Les deux membres interviennent sur **toutes** les briques (données, API, conteneurs, CI/CD, cloud) grâce à une rotation des tâches à chaque sprint.
 
---
 
## 🗺️ Feuille de route
 
| Sprint | Version | Objectif | Statut |
|---|---|---|---|
| 0 | — | Mise en place : dépôt, règles de travail, backlog | 🟡 En cours |
| 1 | `v0.1.0` | Base de données + ETL qui collecte les prix | 🔜 Prochain |
| 2 | `v0.2.0` | API REST + tableaux de bord Metabase | ⚪ À venir |
| 3 | `v0.3.0` | Docker Compose complet, reverse proxy, réseaux, sauvegardes | ⚪ À venir |
| 4 | `v0.4.0` | Pipeline CI/CD avec scans de sécurité | ⚪ À venir |
| 5 | `v1.0.0` | Déploiement sur AWS + test d'intrusion OWASP ZAP | ⚪ À venir |
 
Suivi détaillé : onglet [Issues](../../issues) et tableau [Projects](../../projects).
 
---
 
## 🚀 Lancer le projet
 
> 🚧 **À venir** — cette section sera complétée dès que la première version conteneurisée sera disponible (sprint 1).
 
---
 
## 🤝 Contribuer
 

---
 
## 📄 Données et licence
 
Les prix des carburants proviennent des données publiques publiées par l'État français, sous **Licence Ouverte / Open Licence Etalab**.
La licence du code sera ajoutée au sprint 2.
 