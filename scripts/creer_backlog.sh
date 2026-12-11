#!/usr/bin/env bash
# =============================================================================
# creer_backlog.sh : crée le backlog de CarbuWatch sur GitHub
#
#   - 13 labels : type (4), priorité (3), domaine (6)
#   - 6 milestones : un par sprint, plus « Version 2 »
#   - les issues de chaque sprint, avec responsable, relecteur et critères de fin
#
# Prérequis :
#   1. GitHub CLI installé et connecté :  gh auth login
#   2. Le dépôt créé sur GitHub et cloné sur ta machine
#   3. Rayan a accepté l'invitation de collaborateur (sinon l'assignation échoue)
#   4. Lancer depuis la racine du dépôt cloné, dans Git Bash :
#        bash scripts/creer_backlog.sh
#
# À lancer UNE SEULE FOIS : relancé, il recréerait les issues en double.
# =============================================================================
set -euo pipefail   # arrête le script à la première erreur

# --- À REMPLIR : vos identifiants GitHub (pas vos noms) ----------------------
DIOVANI_GH="ntentie"   # ex. : diovani-ntentie
RAYAN_GH="WilfriedRayan"     # ex. : rayan-kamhoua
# Laissés vides, les issues sont créées sans assignation (à faire à la main).

# --- Fonctions ---------------------------------------------------------------
label() { gh label create "$1" --color "$2" --description "$3" --force; }

milestone() {
  gh api "repos/{owner}/{repo}/milestones" -f title="$1" -f description="$2" >/dev/null \
    && echo "Milestone créé : $1" || echo "Milestone déjà présent : $1"
}

# issue "titre" "labels" "milestone" "D|R|E" "corps"
#   D = Diovani responsable, Rayan relit
#   R = Rayan responsable, Diovani relit
#   E = ensemble
issue() {
  local title="$1" labels="$2" ms="$3" who="$4" body="$5"
  local resp relect args=()
  case "$who" in
    D) resp="Diovani"; relect="Rayan"
       [[ -n "$DIOVANI_GH" ]] && args+=(--assignee "$DIOVANI_GH") ;;
    R) resp="Rayan"; relect="Diovani"
       [[ -n "$RAYAN_GH" ]] && args+=(--assignee "$RAYAN_GH") ;;
    E) resp="Diovani et Rayan"; relect="l'un relit l'autre"
       [[ -n "$DIOVANI_GH" ]] && args+=(--assignee "$DIOVANI_GH")
       [[ -n "$RAYAN_GH" ]] && args+=(--assignee "$RAYAN_GH") ;;
  esac
  local secu=""
  if [[ "$labels" == *securite* && "$who" != "R" ]]; then
    secu=$'\n**Relecture obligatoire du référent sécurité (Rayan).**'
  fi
  gh issue create --title "$title" --label "$labels" --milestone "$ms" ${args[@]+"${args[@]}"} \
    --body "**Responsable :** $resp · **Relecteur :** $relect$secu

$body"
}

# --- 1. Labels ---------------------------------------------------------------
label "type: feature" "A2EEEF" "Nouvelle fonctionnalité ou tâche technique"
label "type: bug"     "D73A4A" "Quelque chose ne fonctionne pas"
label "type: chore"   "EDEDED" "Maintenance, configuration, release"
label "type: doc"     "0075CA" "Documentation"
label "P0" "B60205" "Urgent : bloque tout, à traiter immédiatement"
label "P1" "D93F0B" "À faire dans le sprint en cours"
label "P2" "FBCA04" "Plus tard"
label "data"     "1D76DB" "Base de données, ETL, tableau de bord"
label "devops"   "0E8A16" "Docker, Compose, automatisation"
label "securite" "5C0011" "Durcissement, secrets, scans, réseau"
label "api"      "5319E7" "API FastAPI"
label "ci-cd"    "C2E0C6" "Pipeline GitHub Actions"
label "cloud"    "F9D0C4" "Déploiement AWS"

# --- 2. Milestones -----------------------------------------------------------
S1="Sprint 1 - Cadrage et données (v0.1.0)"
S2="Sprint 2 - API et tableau de bord (v0.2.0)"
S3="Sprint 3 - Assemblage et sécurité (v0.3.0)"
S4="Sprint 4 - CI/CD (v0.4.0)"
S5="Sprint 5 - Déploiement AWS (v1.0.0)"
V2="Version 2"
milestone "$S1" "Dépôt, règles d'équipe, PostgreSQL, ETL qui appelle l'API"
milestone "$S2" "API en lecture seule, Metabase, moindre privilège"
milestone "$S3" "Compose, réseaux, HTTPS, durcissement, sauvegardes, environnements"
milestone "$S4" "Tests, scans, build et publication automatiques"
milestone "$S5" "EC2, HTTPS public, test d'intrusion, version 1.0"
milestone "$V2" "Améliorations après la version 1"

# =============================================================================
# SPRINT 1 — Diovani : base et volume · Rayan : ETL
# =============================================================================
issue "Configurer le dépôt : collaborateurs et protection de main" "type: chore,P1,devops,securite" "$S1" E \
"**Critères de fin**
- [ ] Les deux membres sont collaborateurs
- [ ] Double authentification (2FA) GitHub activée par les deux membres
- [ ] main est protégée : PR obligatoire, 1 approbation, pas de push direct
- [ ] Revue des CODEOWNERS obligatoire (.github/CODEOWNERS)
- [ ] Un nouveau push annule les approbations précédentes"

issue "Mettre en place le tableau GitHub Projects" "type: chore,P1" "$S1" D \
"**Critères de fin**
- [ ] Colonnes : À faire, En cours, En relecture, Terminé
- [ ] Champ « Sprint » (itération d'une semaine)
- [ ] Toutes les issues sont sur le tableau"

issue "Ajouter le kit d'équipe : README, CONTRIBUTING, modèles, CHANGELOG" "type: doc,P1" "$S1" D \
"**Critères de fin**
- [ ] Fichiers du kit de démarrage ajoutés par une PR
- [ ] Les deux membres ont lu et accepté le CONTRIBUTING"

issue "Structure du dépôt, .gitignore et .env.example" "type: chore,P1,devops,securite" "$S1" R \
"**Critères de fin**
- [ ] Dossiers : etl/, api/, proxy/, docs/, scripts/
- [ ] .gitignore qui exclut .env et les fichiers de données
- [ ] .env.example avec toutes les variables, SANS aucune vraie valeur"

issue "Rédiger l'ADR 0001 : ETL + base plutôt qu'un appel direct à l'API" "type: doc,P1" "$S1" D \
"Partir de docs/adr/modele.md.

**Critères de fin**
- [ ] Contexte : ce que l'API de l'État fournit, et ce qui lui manque
- [ ] Décision et au moins 2 alternatives étudiées
- [ ] Conséquences, y compris les inconvénients
- [ ] Relu et approuvé par Rayan
- [ ] Lien ajouté dans le README"

issue "Rédiger le README initial" "type: doc,P1" "$S1" D \
"**Critères de fin**
- [ ] Objectif de CarbuWatch en 3 lignes
- [ ] Schéma d'architecture
- [ ] Équipe, rôles, lien vers le tableau et le CONTRIBUTING
- [ ] Source des données et Licence Ouverte (Etalab)"

issue "Conteneur PostgreSQL avec un volume nommé" "type: feature,P1,data,devops" "$S1" D \
"**Critères de fin**
- [ ] Image PostgreSQL avec une version précise
- [ ] Données dans un volume nommé
- [ ] Mot de passe lu depuis le fichier .env"

issue "Tester la persistance des données" "type: chore,P1,data" "$S1" D \
"**Critères de fin**
- [ ] Après suppression puis recréation du conteneur, les données sont toujours là
- [ ] Procédure notée dans docs/"

issue "ETL : appeler l'API des carburants et enregistrer les relevés datés" "type: feature,P1,data" "$S1" R \
"Voir docs/adr/0001-donnees-via-etl-et-api.md.

**Critères de fin**
- [ ] L'ETL appelle l'API « Prix des carburants – Flux instantané – v2 »
- [ ] Chaque relevé est enregistré avec sa date de collecte (historique)
- [ ] En cas d'erreur de l'API, l'ETL s'arrête proprement et l'écrit dans ses logs"

issue "Dockerfile de l'ETL" "type: feature,P1,devops" "$S1" R \
"**Critères de fin**
- [ ] Image python slim avec une version précise
- [ ] Le conteneur exécute l'ETL puis s'arrête proprement"

issue "Tests unitaires de l'ETL (pytest)" "type: feature,P1,data" "$S1" R \
"**Critères de fin**
- [ ] Tests de la transformation des données
- [ ] Les tests passent avec une commande documentée"

issue "Contrôles de qualité des données" "type: feature,P1,data" "$S1" D \
"**Critères de fin**
- [ ] Rejet des prix négatifs ou nuls
- [ ] Pas de doublon pour une même station, un même carburant et une même date de mise à jour
- [ ] Les stations sans coordonnées sont signalées dans les logs"

issue "Release v0.1.0" "type: chore,P1" "$S1" D \
"**Critères de fin**
- [ ] CHANGELOG à jour
- [ ] Tag annoté v0.1.0 et release GitHub
- [ ] Revue + rétro du sprint faites"

# =============================================================================
# SPRINT 2 — Diovani : Metabase et tests de l'API · Rayan : API et utilisateurs de la base
# =============================================================================
issue "API FastAPI en lecture seule" "type: feature,P1,api" "$S2" R \
"**Critères de fin**
- [ ] Endpoint des derniers prix (filtre par carburant et par département)
- [ ] Endpoint /health pour les healthchecks"

issue "Tests de l'API" "type: feature,P1,api" "$S2" D \
"**Critères de fin**
- [ ] Un test par endpoint, y compris les cas d'erreur"

issue "Dockerfile multi-stage et non-root pour l'API" "type: feature,P1,devops,securite" "$S2" D \
"**Critères de fin**
- [ ] Build en deux étapes (multi-stage)
- [ ] Le conteneur tourne avec un utilisateur non-root
- [ ] Hadolint ne signale aucune erreur"

issue "Utilisateurs PostgreSQL à moindre privilège" "type: feature,P1,securite,data" "$S2" R \
"**Critères de fin**
- [ ] Un utilisateur pour l'ETL (écriture sur ses tables seulement)
- [ ] Un utilisateur en lecture seule pour l'API et Metabase
- [ ] Aucun service n'utilise le super-utilisateur postgres"

issue "Metabase : 3 graphiques sur les prix des carburants" "type: feature,P1,data" "$S2" D \
"**Critères de fin**
- [ ] Metabase utilise l'utilisateur en lecture seule
- [ ] Évolution des prix, carte des stations, comparaison par région"

issue "Afficher la source et la licence des données" "type: doc,P1,data" "$S2" R \
"**Critères de fin**
- [ ] Mention de la source et de la Licence Ouverte (Etalab) sur le tableau de bord"

issue "Release v0.2.0" "type: chore,P1" "$S2" D \
"**Critères de fin**
- [ ] CHANGELOG, tag annoté v0.2.0, release GitHub, revue + rétro"

# =============================================================================
# SPRINT 3 — Diovani : proxy et réseaux · Rayan : Compose et healthchecks
# =============================================================================
issue "docker-compose.yml des 5 services" "type: feature,P1,devops" "$S3" R \
"**Critères de fin**
- [ ] proxy, api, dashboard, etl et db dans un seul fichier
- [ ] Tous les secrets viennent du fichier .env"

issue "Healthchecks et redémarrage automatique" "type: feature,P1,devops" "$S3" R \
"**Critères de fin**
- [ ] Chaque service a un healthcheck
- [ ] Politique de redémarrage définie
- [ ] L'API attend que la base soit prête"

issue "Planifier l'ETL toutes les 30 minutes" "type: feature,P1,devops,data" "$S3" D \
"**Critères de fin**
- [ ] L'ETL tourne tout seul toutes les 30 minutes
- [ ] Le choix de la méthode est expliqué dans un ADR"

issue "Réseaux Docker : public et privé" "type: feature,P1,securite,devops" "$S3" D \
"**Critères de fin**
- [ ] Seul le proxy est sur le réseau public et publie un port
- [ ] La base n'est joignable que depuis le réseau privé"

issue "Reverse proxy nginx en HTTPS (certificat local)" "type: feature,P1,securite" "$S3" D \
"**Critères de fin**
- [ ] Le proxy route vers l'API et Metabase
- [ ] HTTP redirige vers HTTPS"

issue "En-têtes de sécurité et limitation des requêtes" "type: feature,P1,securite" "$S3" R \
"**Critères de fin**
- [ ] En-têtes de sécurité configurés sur nginx
- [ ] Limitation du nombre de requêtes par client"

issue "Durcissement des conteneurs" "type: feature,P1,securite" "$S3" R \
"**Critères de fin**
- [ ] Systèmes de fichiers en lecture seule quand c'est possible
- [ ] Privilèges Linux retirés (cap_drop) et no-new-privileges"

issue "Environnements de développement et de production" "type: feature,P1,devops" "$S3" D \
"**Critères de fin**
- [ ] Un fichier Compose de base et une surcouche par environnement
- [ ] En dev : ports de débogage ouverts ; en prod : seul le proxy est exposé"

issue "Sauvegarde quotidienne de PostgreSQL et test de restauration" "type: feature,P1,data,devops" "$S3" R \
"**Critères de fin**
- [ ] Sauvegarde automatique chaque jour
- [ ] Restauration testée sur une base vide, procédure écrite dans docs/"

issue "Test sur une machine neuve" "type: chore,P1,devops" "$S3" E \
"**Critères de fin**
- [ ] git clone, copie du .env.example en .env, docker compose up : tout fonctionne
- [ ] Procédure dans le README"

issue "Release v0.3.0" "type: chore,P1" "$S3" D \
"**Critères de fin**
- [ ] CHANGELOG, tag annoté v0.3.0, release GitHub, revue + rétro"

# =============================================================================
# SPRINT 4 — Diovani : scans de sécurité · Rayan : tests, build et publication
# =============================================================================
issue "CI : lancer les tests à chaque pull request" "type: feature,P1,ci-cd" "$S4" R \
"**Critères de fin**
- [ ] Les tests de l'ETL et de l'API tournent à chaque PR
- [ ] Une PR avec un test en échec ne peut pas être fusionnée"

issue "CI : vérifier les Dockerfiles avec Hadolint" "type: feature,P1,ci-cd,securite" "$S4" D \
"**Critères de fin**
- [ ] Hadolint s'exécute à chaque PR"

issue "CI : rechercher les secrets avec gitleaks" "type: feature,P1,ci-cd,securite" "$S4" D \
"**Critères de fin**
- [ ] gitleaks s'exécute à chaque PR et bloque si un secret est trouvé"

issue "CI : construire les images" "type: feature,P1,ci-cd" "$S4" R \
"**Critères de fin**
- [ ] Les images sont construites à chaque push"

issue "CI : scan de vulnérabilités bloquant avec Trivy" "type: feature,P1,ci-cd,securite" "$S4" D \
"**Critères de fin**
- [ ] Trivy bloque le pipeline en cas de faille critique"

issue "CD : publier les images sur GitHub Container Registry" "type: feature,P1,ci-cd" "$S4" R \
"**Critères de fin**
- [ ] Publication après fusion sur main
- [ ] Chaque image porte le numéro de version"

issue "Activer Dependabot" "type: chore,P1,securite" "$S4" D \
"**Critères de fin**
- [ ] Dependabot surveille les dépendances Python, les images Docker et les actions GitHub"

issue "Release v0.4.0" "type: chore,P1" "$S4" D \
"**Critères de fin**
- [ ] CHANGELOG, tag annoté v0.4.0, release GitHub, revue + rétro"

# =============================================================================
# SPRINT 5 — Diovani : déploiement AWS · Rayan : durcissement EC2 et test d'intrusion
# =============================================================================
issue "Sécuriser le compte AWS : MFA root et utilisateurs IAM" "type: chore,P0,cloud,securite" "$S5" R \
"À faire AVANT toute création de ressource.

**Critères de fin**
- [ ] MFA activé sur le compte root
- [ ] Aucune clé d'accès sur le root
- [ ] Un utilisateur IAM nominatif par membre, avec MFA
- [ ] Droits limités au nécessaire (pas d'AdministratorAccess permanent)
- [ ] Identifiants jamais partagés ni stockés dans Git"

issue "Instance EC2, groupe de sécurité et alerte de budget" "type: feature,P1,cloud,securite" "$S5" D \
"**Critères de fin**
- [ ] Instance dans l'offre gratuite
- [ ] Seuls les ports 443 (et 22 depuis vos adresses IP) sont ouverts
- [ ] Alerte de budget AWS activée"

issue "Accès SSH par clé uniquement" "type: feature,P1,cloud,securite" "$S5" R \
"**Critères de fin**
- [ ] Connexion par mot de passe désactivée
- [ ] Connexion root désactivée"

issue "Déploiement de la stack et HTTPS public" "type: feature,P1,cloud" "$S5" D \
"**Critères de fin**
- [ ] Le tableau de bord est accessible depuis Internet en HTTPS
- [ ] Certificat Let's Encrypt valide"

issue "Test d'intrusion OWASP ZAP et corrections" "type: feature,P1,securite" "$S5" R \
"**Critères de fin**
- [ ] Scan OWASP ZAP sur l'application déployée
- [ ] Chaque alerte haute ou moyenne est corrigée ou justifiée"

issue "README final et démonstration" "type: doc,P1" "$S5" E \
"**Critères de fin**
- [ ] README complet : objectif, architecture, lancement, sécurité, captures
- [ ] Une courte vidéo ou un GIF de démonstration"

issue "Release v1.0.0" "type: chore,P1" "$S5" D \
"**Critères de fin**
- [ ] CHANGELOG, tag annoté v1.0.0, release GitHub, rétro de fin de projet"

# =============================================================================
# VERSION 2
# =============================================================================
issue "Simulation d'incident et post-mortem" "type: chore,P2,devops" "$V2" E \
"Le tech lead provoque une panne sans prévenir ; l'autre membre la détecte, la diagnostique et la répare.

**Critères de fin**
- [ ] Post-mortem écrit : chronologie, cause, correction, actions pour éviter que ça se reproduise"

issue "Supervision avec Prometheus et Grafana" "type: feature,P2,devops" "$V2" E \
"**Critères de fin**
- [ ] Métriques des services visibles dans Grafana
- [ ] Alerte si l'ETL n'a pas tourné depuis une heure"

issue "Politique de conservation des données" "type: feature,P2,data" "$V2" D \
"**Critères de fin**
- [ ] Détail conservé 90 jours, puis agrégé par jour"

issue "Déployer CarbuWatch sur un cluster (Swarm, puis Kubernetes)" "type: feature,P2,devops" "$V2" E \
"**Critères de fin**
- [ ] La stack tourne sur un cluster de 2 nœuds"

issue "Vitrine : vidéo de démonstration et post LinkedIn" "type: doc,P2" "$V2" E \
"**Critères de fin**
- [ ] Vidéo de 2 minutes
- [ ] Post LinkedIn publié par chacun des deux membres"

echo ""
echo "Backlog CarbuWatch créé."
